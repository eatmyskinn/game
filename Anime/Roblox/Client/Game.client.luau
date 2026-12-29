-- Client bootstrap. The server receives movement vectors and key transitions only.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local R=game:GetService("ReplicatedStorage"):WaitForChild("Shinobi")
local player=Players.LocalPlayer
local starter=game:GetService("StarterGui")
local function module(name) return require(script.Parent:WaitForChild(name)) end
for _,name in ipairs({"Armory","Balance","Profile","Atlas","Ink","World","Rig","ShinobiRig","HeronRig","Appearance","Poses","Layout","Sync","Effects","Command","State","Manifest"}) do R:WaitForChild(name) end
for _,name in ipairs({"Animation","Brush","Interface","Scene","Hud","Journal","Map","Pages","Effects","Spells","Audio"}) do script.Parent:WaitForChild(name) end
pcall(function()
 starter:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
 starter:SetCoreGuiEnabled(Enum.CoreGuiType.Health,false)
 starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
end)
local V,U,Z=Vector3.new,Vector3.yAxis,Vector3.zero
local W=require(R.World)
local P=require(R.Profile)
local Q=module("Brush")
local ui=module("Interface").new()
local scene=module("Scene").new(ui)
scene.vfx=module("Effects").new(scene,ui)
local cmd=R.Command
local angle,pitch,zoom=0,-.122,5.4
local focus,follow,pressed,alt=nil,nil,{},false
local prev=Z
local lastCamera=0
local cam=workspace.CurrentCamera
local function reset(i) angle=i==2 and math.pi or 0 pitch=-.119 follow=nil focus=nil pressed={} alt=false end
ui.onEnter=reset
local function aim()
 local d=V(-math.sin(angle),0,-math.cos(angle))
 local side=d:Cross(U)
 local move=d*((pressed.w and 1 or 0)-(pressed.s and 1 or 0))+side*((pressed.d and 1 or 0)-(pressed.a and 1 or 0))
 if ui.axis then move+=side*ui.axis.X-d*ui.axis.Y end
 if move.Magnitude>1 then move=move.Unit end
 local direction=d*math.cos(pitch)+U*math.sin(pitch)
 if cam and ui.me and ui.mode=="play" then
  local aimAt=cam.CFrame.Position/3+direction*(zoom+17)
  direction=W.unit(aimAt-ui.me[3]-U*1.14,direction)
 end
 if ui.snapshot and ui.me then
  local id=ui.snapshot.duel and ui.snapshot.duel[1] or focus
  local target=id and ui.rows[id]
  if target and target[5]>0 then
   local delta=target[3]-ui.me[3]+U*(target[2]=="bird" and 2.5 or 0)
   direction=W.unit(delta,d)
   if ui.snapshot.duel then
    local yaw=W.unit(W.flat(direction),d)
    move=yaw*move:Dot(d)+yaw:Cross(U)*move:Dot(side)
   end
  end
 end
 return move,direction
end
local function key(action,down)
 if ui.mode~="play" or not ui.open then return end
 if action=="eye" and P.eye(ui.d)<0 then
  if down and not (ui.snapshot and ui.snapshot.duel) then ui:show("eyes") end
  return
 end
 local move,dir=aim()
 cmd:FireServer("key",action,down,dir,move)
end
ui.onSkill=function(action) key(action,true) key(action,false) end
local function lockOn()
 if focus then focus=nil ui:notify("Свободная камера",1) return end
 if not ui.me then return end
 local best=38
 local _,look=aim()
 for id,row in pairs(ui.rows) do
  if row[2]~="hero" and row[2]~="escort" and row[5]>0 then
   local delta=row[3]-ui.me[3]
   local score=delta.Magnitude+(1-W.unit(delta):Dot(look))*8
   if score<best and W.clear(ui.me[3],row[3]) then focus=id best=score end
  end
 end
 ui:notify(focus and "Цель  •  "..ui.rows[focus][7] or "Подходящей цели рядом нет",1.3)
end
local shortcuts={menu="profile",skills="build",map="map",shop="shop",rewards="boss"}
local function press(a,isDown)
 if UIS:GetFocusedTextBox() or not ui.d then return end
 if a=="alt" then alt=isDown return end
 if a=="back" then if isDown then ui:back() end return end
 local duel=ui.snapshot and ui.snapshot.duel
 if shortcuts[a] then
  if not isDown then return end
  if not ui.open then if ui.mode~="home" then ui:back() end return end
  if duel then if a=="menu" then ui:send("leave") end return end
  if ui.mode=="play" then ui:show(shortcuts[a]) else ui:show("play") end
  return
 end
 if ui.mode~="play" then
  if not isDown then pressed[a]=nil end
  return
 end
 if a=="w" or a=="s" or a=="a" or a=="d" then pressed[a]=isDown return end
 if a=="attack" or a=="heavy" or a=="target" then
  if alt or os.clock()-lastCamera<.09 then return end
 end
 if a=="target" then if isDown then lockOn() end
 elseif a=="guide" then if isDown then ui.guide=not ui.guide ui:notify(ui.guide and "Маршрут включён" or "Маршрут скрыт",1.1) end
 elseif a=="skip" then if isDown and not duel and ui.d.lesson<6 then ui:send("skip") end
 else key(a,isDown) end
end
if UIS.TouchEnabled then module("Touch").bind(ui,press) end
local codes={W="w",S="s",A="a",D="d",Q="dash",LeftShift="run",Space="jump",LeftAlt="alt",F="block",C="charge",X="swap",Z="form",J="eye",
 One=1,Two=2,Three=3,R=4,T=5,Y=6,V=7,B=8,Four=9,Five=10,Six=11,Seven="potion",N="sword",
 M="menu",P="shop",K="map",Tab="skills",G="guide",H="rewards",L="skip",E="use",Backspace="back",
 MouseLeftButton="attack",MouseRightButton="heavy",MouseMiddleButton="target"}
local context=Instance.new("InputContext")
context.Name="ValleyActions" context.Enabled=true context.Priority=3000 context.Parent=player
for keyName,a in pairs(codes) do
 local act=Instance.new("InputAction")
 act.Name="Input_"..keyName act.Type=Enum.InputActionType.Bool act.Parent=context
 local bind=Instance.new("InputBinding") bind.KeyCode=Enum.KeyCode[keyName] bind.Parent=act
 act.Pressed:Connect(function() press(a,true) end)
 act.Released:Connect(function() press(a,false) end)
end
UIS.InputChanged:Connect(function(input,processed)
 if input.UserInputType==Enum.UserInputType.Touch and ((ui.touchHeld and ui.touchHeld(input)) or processed and not ui.drag) then return end
 if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then
  if ui.mode=="play" and not alt and not (ui.snapshot and ui.snapshot.duel) then
   local sensitivity=ui.d.options[1]*.0036
   angle-=input.Delta.X*sensitivity
   pitch=math.clamp(pitch-input.Delta.Y*sensitivity,-1.05,.72)
  elseif ui.drag then ui.turn+=(input.Position.X-ui.drag)*.012 ui.drag=input.Position.X end
 elseif input.UserInputType==Enum.UserInputType.MouseWheel then
  if ui.mode=="play" then zoom=math.clamp(zoom-input.Position.Z*.57,3,10)
  elseif ui.mode=="map" and ui.mapDraw then ui.zoom=math.clamp(ui.zoom+input.Position.Z*.23,1,4) ui.mapDraw() end
 end
end)
UIS.InputEnded:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then ui.drag=nil end
end)
UIS.WindowFocusReleased:Connect(function() pressed={} alt=false ui.drag=nil if ui.open then cmd:FireServer("idle") end end)
R.Sync.OnClientEvent:Connect(function(...) ui:receive(...) end)
R.State.OnClientEvent:Connect(function(packet)
 if ui.open and ui.d then scene:snapshot(packet) end
end)
R.Effects.OnClientEvent:Connect(function(e) if scene.vfx then scene.vfx:play(e) end end)
local function camera(dt)
 if not ui.me or not ui.snapshot then return end
 local s=ui.snapshot
 local actor=scene.models[ui.playerId]
 local p=actor and actor.p or ui.me[3]
 local id=s.duel and s.duel[1] or focus
 local target=id and ui.rows[id]
 if focus and (not target or target[5]<=0 or (target[3]-p).Magnitude>42) then focus=nil target=nil end
 local targetP=target and target[3]
 local air=bit32.btest(ui.me[9],4)
 local charge=bit32.btest(ui.me[9],1)
 local center=p+U*(air and 1.29 or 1.17)
 local distance=zoom
 if targetP then
  local aimDir=W.dir(p,targetP)
  if aimDir.Magnitude>.01 then
   local desired=math.atan2(-aimDir.X,-aimDir.Z)
   local diff=desired-angle
   angle+=math.atan2(math.sin(diff),math.cos(diff))*(1-math.exp(-dt*11))
  end
  if s.duel then
   center=p:Lerp(targetP,.4)+U*1.08
   distance=math.clamp((p-targetP).Magnitude*.4+4.7,5.8,14)
   pitch=-.22
  end
 end
 if not follow or (center-follow).Magnitude>9 then follow=center end
 follow=follow:Lerp(center,1-math.exp(-dt*(air and 15 or 24)))
 local dir=V(-math.sin(angle),0,-math.cos(angle))
 local offset=dir:Cross(U)*(s.duel and 1.97 or .56)
 local look=dir*math.cos(pitch)+U*math.sin(pitch)
 local focusPoint=follow+offset
 local eye=focusPoint-look*distance
 local extra={}
 for _,wall in ipairs(s.walls) do table.insert(extra,W.box(wall[1],wall[2],"wall")) end
 local at=W.ray(follow,eye,extra,.22)
 if not air then at=V(at.X,math.max(W.base(at,s.phase==2)+.32,at.Y),at.Z) end
 local gaze=s.duel and center or focusPoint+look*4
 local bob=(scene.vfx and scene.vfx.shake or 0)*ui.d.options[4]
 local jitter=bob>0 and V(math.sin(os.clock()*103),math.cos(os.clock()*153),0)*bob or Z
 cam.CFrame=CFrame.lookAt(at*3+jitter,gaze*3)
 cam.Focus=CFrame.new(follow*3)
 local fov=s.duel and 49 or s.nextPad>0 and 41 or charge and 46 or bit32.btest(ui.me[9],8) and 63 or 53
 cam.FieldOfView+=(fov-cam.FieldOfView)*(1-math.exp(-dt*8))
 if os.clock()>(scene.leafT or 0) then scene:clearLeaves(at*3,p*3+U*4) scene.leafT=os.clock()+.121 end
end
local syncStep=0
local wasActive=false
Run:BindToRenderStep("ShinobiClient",Enum.RenderPriority.Camera.Value+6,function(dt)
 cam=workspace.CurrentCamera
 if not cam then return end
 cam.CameraType=Enum.CameraType.Scriptable
 local active=ui.mode=="play"
 if active~=wasActive then
  wasActive=active lastCamera=os.clock()
  if not active then pressed={} alt=false if ui.clearTouch then ui.clearTouch() end end
 end
 local capture=active and not alt and UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
 UIS.MouseBehavior=capture and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
 UIS.MouseIconEnabled=not capture
 scene.vfx.audio:update(os.clock())
 if ui.open and ui.snapshot then
  scene:frame(dt,os.clock()) camera(dt)
  syncStep+=dt
  if active and syncStep>=.042 then
   syncStep=0
   local move,direction=aim() cmd:FireServer("input",move,direction)
  end
 else
  if not ui.open and scene.lastRoom then scene:clear() end
  cam.CFrame=CFrame.lookAt(V(0,14,47),V(0,3,-23))
 end
 ui:update(dt)
end)
task.spawn(function()
 for _=1,12 do
  if ui.d then return end
  cmd:FireServer("ready") task.wait(2)
 end
end)
print("[Valley] Client ready")

