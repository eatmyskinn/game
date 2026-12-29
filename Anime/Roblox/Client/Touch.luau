local UIS=game:GetService("UserInputService")
local Q=require(script.Parent.Brush)
local Touch={}
function Touch.bind(ui,press)
 local contacts={}
 local stick,knob
 local function reset()
  contacts={} stick=nil ui.axis=Vector2.zero
  if knob and knob.Parent then knob.Position=UDim2.fromOffset(69,69) end
 end
 local function drag(input)
  local v=(Vector2.new(input.Position.X,input.Position.Y)-stick.AbsolutePosition-stick.AbsoluteSize/2)/(stick.AbsoluteSize.X*.34)
  ui.axis=v.Magnitude<.13 and Vector2.zero or v/math.max(1,v.Magnitude)
  knob.Position=UDim2.fromOffset(69+ui.axis.X*66,69+ui.axis.Y*66)
 end
 ui.touchHeld=function(input) return contacts[input]~=nil end
 ui.clearTouch=reset
 ui.buildTouch=function(h)
  if next(contacts) then ui:send("idle") end
  reset()
  stick=Q.hit(h,67,421,210,210)
  stick.BackgroundColor3=Color3.fromRGB(20,29,44)
  stick.BackgroundTransparency=.36 Q.round(stick,105)
  knob=Q.frame(stick,69,69,72,72,"ffda91",.25) Q.round(knob,36)
  stick.InputBegan:Connect(function(input)
   if input.UserInputType==Enum.UserInputType.Touch then contacts[input]="stick" drag(input) end
  end)
  local keys={{"Удар","attack"},{"Блок","block"},{"Рывок","dash"},{"Прыжок","jump"},
   {"Сила","heavy"},{"Чакра","charge"},{"Меч","sword"},{"Действие","use"},
   {"Бег","run"},{"Цель","target"},{"Подмена","swap"},{"Форма","form"}}
  for i,item in ipairs(keys) do
   local x=1200+((i-1)%3)*127
   local y=697-math.floor((i-1)/3)*85
   local b=Q.button(h,x,y,120,77,item[1],function() end,i==1 and "fire" or "dark",21)
   b.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch then
     contacts[input]=item[2] press(item[2],true)
    end
   end)
  end
 end
 UIS.InputChanged:Connect(function(input) if contacts[input]=="stick" then drag(input) end end)
 UIS.InputEnded:Connect(function(input)
  local action=contacts[input]
  contacts[input]=nil
  if action=="stick" then ui.axis=Vector2.zero knob.Position=UDim2.fromOffset(69,69)
  elseif action then press(action,false) end
 end)
 UIS.WindowFocusReleased:Connect(function()
  reset()
  if ui.mode=="play" then ui:send("idle") end
 end)
end
return Touch
