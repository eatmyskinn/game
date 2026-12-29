-- One profile per user. Studio's local place never reads or writes production data.
-- Live profiles have an expiring ownership lease to avoid double spending on rejoin.
local S=game:GetService("RunService")
local P=require(game:GetService("ReplicatedStorage").Shinobi.Profile)
local Data=game:GetService("DataStoreService")
local L={}
L.__index=L
function L.new(provider,token,clock)
 local self=setmetatable({pending={},loaded={},memory={},clock=clock or os.time,token=token or game.JobId},L)
 self.localOnly=not provider and (S:IsStudio() or game.GameId==0)
 if self.localOnly and game and S:IsStudio() then
  self.localKey=game:GetService("ServerStorage"):FindFirstChild("LocalStoryKey")
 end
 if provider then self.store=provider
 elseif not self.localOnly then self.store=Data:GetDataStore("ShinobiValley_1") end
 return self
end
local function restore(data)
 local d=P.new(false)
 if type(data)=="table" then
  for k,v in pairs(data) do if type(v)==type(d[k]) then d[k]=P.copy(v) end end
 end
 d.look=P.look(d.look)
 d.training=false
 P.syncArts(d)
 return d
end
local function disk(self,body)
 local http=game:GetService("HttpService")
 local encoding=game:GetService("EncodingService")
 local index=tostring(body.id)
 if body.op=="load" then
  local saves=http:JSONDecode(game.ServerStorage.StoryProfiles.Value)
  if not saves[index] then return {rev=0} end
  local bytes=encoding:Base64Decode(buffer.fromstring(saves[index]))
  local plain=encoding:DecompressBuffer(bytes,Enum.CompressionAlgorithm.Zstd)
  local record=http:JSONDecode(buffer.tostring(plain))
  if record.data.training or not record.data.created then return nil end
  return record
 end
 local rev=body.rev+1
 local raw=http:JSONEncode({rev=rev,data=body.data})
 local compressed=encoding:CompressBuffer(buffer.fromstring(raw),Enum.CompressionAlgorithm.Zstd,5)
 local payload=buffer.tostring(encoding:Base64Encode(compressed))
 local stamp=DateTime.now().UnixTimestampMillis
 print(("SHINOBI_STORY_V1|%s|%s|%d|%d|%s|END"):format(self.localKey.Value,index,stamp,rev,payload))
 return {rev=rev}
end
function L:load(id)
 if self.localKey then
  local ok,saved=pcall(disk,self,{op="load",id=id})
  if not ok or not saved then return nil end
  self.loaded[id]=saved.rev
  return restore(saved.data)
 end
 if self.localOnly then
  self.loaded[id]=0
  return restore(self.memory[id])
 end
 local now=self.clock()
 local ok,value=pcall(function()
  return self.store:UpdateAsync("User_"..id,function(previous)
   if previous and previous.session~=self.token and (previous.lease or 0)>now then return nil end
   return {session=self.token,lease=now+134,rev=(previous and previous.rev or 0)+1,
    data=restore(previous and previous.data)}, {id}
  end)
 end)
 if not ok or not value or value.session~=self.token then return nil end
 self.loaded[id]=value.rev
 return value.data
end
function L:commit(id,data,release)
 if data.training or not self.loaded[id] or self.pending[id] then return false end
 local snapshot=P.copy(data)
 if self.localKey and snapshot.created then
  self.pending[id]=true
  local ok,result=pcall(disk,self,{op="save",id=id,rev=self.loaded[id],data=snapshot})
  self.pending[id]=nil
  if not ok or not result then return false end
  self.loaded[id]=result.rev
  if release then self.loaded[id]=nil end
  return true
 end
 if self.localOnly then
  self.memory[id]=snapshot
  if release then self.loaded[id]=nil end
  return true
 end
 local expected=self.loaded[id]
 self.pending[id]=true
 local ok,value=pcall(function()
  return self.store:UpdateAsync("User_"..id,function(previous)
   if not previous or previous.session~=self.token or previous.rev~=expected then return nil end
   return {session=release and "" or self.token,lease=release and 0 or self.clock()+134,rev=expected+1,data=snapshot},{id}
  end)
 end)
 self.pending[id]=nil
 if ok and value and value.rev==expected+1 then
  self.loaded[id]=value.rev
  if release then self.loaded[id]=nil end
  return true
 end
 return false
end
return L
