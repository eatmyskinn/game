-- Project-local raster and mesh data. A single decoded atlas is shared across the HUD.
local A=game:GetService("AssetService")
local E=game:GetService("EncodingService")
local meta=require(script.Parent.Atlas)
local manifest=require(script.Parent:WaitForChild("Manifest"))
local Ink={}
local cache={}
function Ink.bytes(name)
 local folder=script.Parent:WaitForChild("Packed"):WaitForChild(name,12)
 assert(folder, "Missing local texture/mesh "..name)
 local count=manifest[name]
 if count then
  for i=1,count do
   local chunk=folder:WaitForChild(("B%04d"):format(i),23)
   assert(chunk, "Missing local data block "..name)
  end
 end
 local slices=folder:GetChildren()
 table.sort(slices,function(a,b) return a.Name<b.Name end)
 local text={}
 for i,v in ipairs(slices) do text[i]=v.Value end
 local input=E:Base64Decode(buffer.fromstring(table.concat(text)))
 return E:DecompressBuffer(input,Enum.CompressionAlgorithm.Zstd)
end
function Ink.get(name)
 if cache[name]~=nil then return cache[name] end
 local ok,image=pcall(function()
  local s=meta[name]
  local size=Vector2.new(s[1],s[2])
  local raw=Ink.bytes(name)
  assert(buffer.len(raw)==s[1]*s[2]*4,"Incorrect image buffer")
  local canvas=assert(A:CreateEditableImage({Size=size}),"Texture budget")
  canvas:WritePixelsBuffer(Vector2.zero,size,raw)
  return canvas
 end)
 if not ok then
  warn("[Valley] Local texture unavailable",name,image)
  cache[name]=false
  return false
 end
 cache[name]=image
 return image
end
function Ink.draw(view,name,idx)
 local img=Ink.get(name)
 if not img then return false end
 view.ImageContent=Content.fromObject(img)
 if idx then
  local n=name=="vision" and 4 or 5
  local row=math.floor(idx/n)
  local lines=n==4 and {0,.25,.5,.75,1} or {0,.20,.40,.60,.779,1}
  local size=img.Size
  view.ImageRectOffset=Vector2.new(math.floor(idx%n*size.X/n)+1, math.floor(lines[row+1]*size.Y)+1)
  view.ImageRectSize=Vector2.new(math.floor(size.X/n)-2,math.floor((lines[row+2]-lines[row+1])*size.Y)-2)
 else view.ImageRectSize=Vector2.zero view.ImageRectOffset=Vector2.zero end
 return true
end
function Ink.icon(view,i)
 local name=i>=50 and "vision" or i>=25 and "techniques" or "kit"
 return Ink.draw(view,name,i>=50 and i-50 or i%25)
end
return Ink
