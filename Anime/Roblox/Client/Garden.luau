local Lighting=game:GetService("Lighting")
local Garden={}
Garden.__index=Garden
function Garden.new()
 return setmetatable({lamps={},waves={},nextLight=0,nextWave=0},Garden)
end
function Garden:add(p)
 if p.Name=="Огонёк" then
  local light=Instance.new("PointLight")
  light.Enabled=false light.Range=13 light.Brightness=1.35
  light.Shadows=false light.Color=Color3.fromRGB(255,169,82)
  light.Parent=p
  table.insert(self.lamps,light)
 elseif p.Name=="Рябь" then
  table.insert(self.waves,{part=p,base=p.CFrame,lake=p.Position.Z< -354})
 elseif p.Name=="Река" or p.Name=="Рукав" or p.Name=="Водохранилище" then
  p.Reflectance=.115
 end
end
function Garden:quality(q)
 self.q=q
 Lighting.ClockTime=16.28
 Lighting.GlobalShadows=q>.19
 for _,effect in ipairs(Lighting:GetChildren()) do
  if effect:IsA("SunRaysEffect") then effect.Enabled=q>.55 end
  if effect:IsA("BloomEffect") then effect.Enabled=q>.25 end
 end
 self.nextLight=0 self.nextWave=0
end
function Garden:update(t,pos,raised)
 local q=self.q or 1
 if t>=self.nextLight then
  self.nextLight=t+.45
  for _,light in ipairs(self.lamps) do
   light.Enabled=q>.29 and (light.Parent.Position-pos).Magnitude<28+q*22
  end
 end
 if t<self.nextWave and self.raised==raised then return end
 self.nextWave=t+1/(6+12*q)
 local transition=self.raised~=raised
 self.raised=raised
 for i,w in ipairs(self.waves) do
  local p=w.part
  if transition or (q>.09 and p.LocalTransparencyModifier<1 and (w.base.Position-pos).Magnitude<75+100*q) then
   local phase=t*1.52+i*2.39
   p.CFrame=w.base+Vector3.new(.73*math.sin(phase),raised and w.lake and 5.4 or 0,.22*math.cos(phase))
   p.Transparency=.65+.23*math.sin(phase*1.7)
  end
 end
end
return Garden
