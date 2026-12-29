-- Logical canvas 1600 x 900, converted to physical pixels by a shared UIScale.
local Ink=require(game:GetService("ReplicatedStorage").Shinobi.Ink)
local Q={}
local pos=UDim2.fromOffset
local V=Vector2.new
local C=Color3.fromHex
Q.C=C
Q.cream="fff2d6" Q.muted="c1c9db" Q.ink="181c31" Q.gold="ffd268" Q.orange="ff8137"
Q.font=Enum.Font.GothamBold
Q.bold=Enum.Font.GothamBlack
Q.regular=Enum.Font.GothamMedium
function Q.new(kind,parent,x,y,w,h)
 local n=Instance.new(kind)
 n.BackgroundTransparency=1 n.BorderSizePixel=0 n.Position=pos(x,y) n.Size=pos(w,h)
 n.Parent=parent return n
end
function Q.frame(parent,x,y,w,h,hex,alpha)
 local f=Q.new("Frame",parent,x,y,w,h)
 if hex then f.BackgroundColor3=C(hex) f.BackgroundTransparency=alpha or 0 end
 return f
end
function Q.edge(n,c,w,alpha)
 local s=Instance.new("UIStroke")
 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Color=C(c) s.Thickness=w or 1 s.Transparency=alpha or 0 s.Parent=n return s
end
function Q.round(f,r)
 local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r) c.Parent=f return c
end
function Q.fade(f,one,two,angle,mid)
 local g=Instance.new("UIGradient")
 g.Color=mid and ColorSequence.new({ColorSequenceKeypoint.new(0,C(one)),ColorSequenceKeypoint.new(.46,C(mid)),ColorSequenceKeypoint.new(1,C(two))}) or ColorSequence.new(C(one),C(two))
 g.Rotation=angle or 90 g.Parent=f return g
end
function Q.shade(parent,x,y,w,h,c,from,to,angle)
 local f=Q.frame(parent,x,y,w,h,c)
 local g=Instance.new("UIGradient")
 g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,from),NumberSequenceKeypoint.new(1,to)})
 g.Rotation=angle or 0 g.Parent=f
 return f
end
function Q.text(parent,x,y,w,h,str,fs,color,align,shadow,font)
 local label=Q.new("TextLabel",parent,x,y,w,h)
 label.Font=font or Q.font label.TextColor3=C(color or Q.cream)
 label.TextSize=fs or 24 label.TextXAlignment=align=="center" and Enum.TextXAlignment.Center or align=="right" and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
 label.TextWrapped=false label.Text=tostring(str)
 if shadow then
  label.TextStrokeTransparency=.12 label.TextStrokeColor3=C("100e1c")
  local s=Instance.new("UIStroke") s.Color=C("130e21") s.Thickness=math.max(1.05,(fs or 24)/20) s.LineJoinMode=Enum.LineJoinMode.Round s.Parent=label
 end
 return label
end
function Q.wrap(parent,x,y,w,h,str,fs,color,align)
 local t=Q.text(parent,x,y,w,h,str,fs,color,align,false,Q.regular)
 t.TextYAlignment=Enum.TextYAlignment.Top t.TextWrapped=true t.LineHeight=1.12 return t
end
function Q.fit(label)
 label.TextScaled=true
 local c=Instance.new("UITextSizeConstraint") c.MaxTextSize=label.TextSize c.MinTextSize=8 c.Parent=label
 return label
end
function Q.panel(parent,x,y,w,h,fill,edge,a)
 local n=Q.frame(parent,x,y,w,h,fill or "121727",a or .07)
 Q.round(n,5) Q.edge(n,edge or "525c75",1.56,.19) return n
end
function Q.sprite(parent,x,y,w,h,name,id)
 local im=Q.new("ImageLabel",parent,x,y,w,h)
 local ok
 if type(name)=="number" then ok=Ink.icon(im,name)
 else ok=Ink.draw(im,name,id) end
 if not ok then im.Visible=false end
 return im
end
function Q.diamond(parent,x,y,r,color)
 local f=Q.frame(parent,x-r*.5,y-r*.5,r,r,color) f.Rotation=45 return f
end
function Q.rule(parent,x,y,w,color)
 Q.frame(parent,x,y,w,2,color or "8d6a49",.44)
 Q.diamond(parent,x+w*.5,y+1,7,color or "d58038")
end
function Q.streak(parent,x,y,w,h,c,tilt)
 local f=Q.frame(parent,x,y,w,h)
 f.Rotation=tilt or -2
 local rng=Random.new(math.floor(170+y+x))
 for i=0,13 do
  local start=rng:NextInteger(1,math.max(2,math.floor(w*.066)))
  local stop=rng:NextInteger(1,math.max(2,math.floor(w*.09)))
  Q.frame(f,start,h*i/14,w-start-stop,h/14+1.4,c)
 end
 return f
end
local styles={
 gold={"fff0a5","ed6928","ffb337","ffc15e","311c22"},
 fire={"ff9255","b5331a","e55323","ffc35f","fff6d0"},
 dark={"394261","171a2c","262f49","696f92","fff4df"},
 blue={"54b7ee","165b97","297ebc","8adfff","faffff"},
 dim={"26293d","15192b","1b2136","383c58","b2b9d1"},
 paper={"e8c889","b7854c","deb478","84492c","302031"},
 red={"f06348","791e22","b53225","f77c44","ffeacc"},
 teal={"56d5c8","147170","229a89","74f6c6","f6ffdf"}
}
function Q.hit(parent,x,y,w,h,click)
 local f=Q.new("TextButton",parent,x,y,w,h)
 f.Text="" f.AutoButtonColor=false
 if click then f.Activated:Connect(function()
  if not f:IsDescendantOf(game) then return end
  if Q.audio then Q.audio("confirm") end
  click()
 end) end
 return f
end
function Q.button(parent,x,y,w,h,text,fn,style,fs)
 local pal=styles[style or "dark"]
 local b=Q.hit(parent,x,y,w,h,fn)
 b.BackgroundColor3=Color3.new(1,1,1) b.BackgroundTransparency=0
 b.Name="Действие · "..text
 Q.round(b,4) Q.fade(b,pal[1],pal[2],84,pal[3])
 local stroke=Q.edge(b,pal[4],1.7,.1)
 Q.frame(b,4,2,w-8,1,"fff5cf",.59)
 Q.frame(b,5,h-3,w-10,2,"1a0d23",.52)
 local label=Q.fit(Q.text(b,6,0,w-12,h,text,fs or 23,pal[5],"center",false,Q.bold))
 b.MouseEnter:Connect(function()
  stroke.Color=C("fff2ae") stroke.Thickness=2.6
  label.TextColor3=C("ffffff")
  if Q.audio then Q.audio("hover") end
 end)
 b.MouseLeave:Connect(function()
  stroke.Color=C(pal[4]) stroke.Thickness=1.7 label.TextColor3=C(pal[5])
 end)
 return b,label
end
function Q.disk(parent,x,y,size,c,edge,width)
 local f=Q.frame(parent,x,y,size,size,c)
 Q.round(f,1000)
 if edge then Q.edge(f,edge,width or 2) end
 return f
end
function Q.icon(parent,x,y,size,id,tint,fn,circle)
 local f=Q.hit(parent,x,y,size,size,fn)
 f.BackgroundColor3=C("131424") f.BackgroundTransparency=.01
 Q.round(f,circle and 999 or 6)
 local edge=Q.edge(f,tint or "b9976b",2)
 local img=Q.sprite(f,3,3,size-6,size-6,id)
 Q.round(img,circle and 999 or 4)
 if not img.Visible then Q.text(f,2,2,size-4,size-4,tostring(id+1),18,tint,"center") end
 if fn then
  f.MouseEnter:Connect(function() edge.Thickness=3 edge.Color=C("ffe3a2") end)
  f.MouseLeave:Connect(function() edge.Thickness=2 edge.Color=C(tint or "b9976b") end)
 end
 return f,img
end
function Q.bar(parent,x,y,w,h,top,bot)
 local base=Q.frame(parent,x,y,w,h,"101321",.04)
 Q.round(base,2) Q.edge(base,"0a0c18",2)
 local meter=Q.frame(base,0,0,w,h,"ffffff")
 Q.fade(meter,top,bot,91)
 Q.frame(meter,0,1,w-1,2,"fff2da",.69).Size=UDim2.new(1,0,0,2)
 base.ClipsDescendants=true
 return function(value) meter.Size=UDim2.fromScale(math.clamp(value,0,1),1) end,base
end
function Q.tag(parent,x,y,w,text,color)
 local f=Q.panel(parent,x,y,w,32,"151625",color or Q.gold,.03)
 Q.fit(Q.text(f,5,0,w-10,32,text,18,color or Q.cream,"center",false,Q.bold))
 return f
end
function Q.scroll(parent,x,y,w,h)
 local f=Q.frame(parent,x,y,w,h)
 Q.frame(f,17,17,w-34,h-34,"f8dfab")
 Q.sprite(f,0,0,w,h,"scroll")
 return f
end
function Q.title(parent,x,y,w,str,fs)
 local n=Q.streak(parent,x,y+7,w,65,"151627",-2.5)
 Q.streak(parent,x+22,y+56,w*.84,12,"ce3418",-2.2)
 local t=Q.fit(Q.text(parent,x+17,y,w-48,70,str,fs or 46,Q.gold,"center",true,Q.bold))
 t.Rotation=-2.5
 return n
end
return Q
