-- Pose blending and secondary motion. Animation clips were keyed on Shinobi.blend.
local R=game:GetService("ReplicatedStorage").Shinobi
local B=require(R.Balance)
local timeline=require(R.Poses)
local T={}
local A,C=CFrame.Angles,CFrame.new
local sin,cos,pi=math.sin,math.cos,math.pi
local clips={[210]=1,[211]=2,[212]=3,[-8]=4,[-3]=5,[-7]=6,[100]=2,[101]=9,[102]=9,[110]=3,[111]=2,[112]=4,[120]=1,[121]=3,[122]=2,[130]=4,[131]=3,[132]=2}
local function blend(rot,index,f,weight)
 local seq=timeline.clips[index]
 local x=math.clamp(f,0,.99999)*(#seq-1)
 local start=math.floor(x)+1
 for i,joint in ipairs(timeline.names) do
  local a,b=seq[start][i],seq[start+1][i]
  local one=C(0,0,0,a[1],a[2],a[3],a[4])
  local two=C(0,0,0,b[1],b[2],b[3],b[4])
  rot[joint]=(rot[joint] or CFrame.identity):Lerp(one:Lerp(two,x%1),weight)
 end
end
local function flag(bits,k) return bit32.band(bits,k)~=0 end
function T.pose(rig,origin,row,t,demo,dt)
 if row[2]=="bird" then
  local airborne=row[3].Y>1
  local flap=(airborne and .87 or .22)*sin(t*(airborne and 7 or 2.4))+.31
  local rot={Neck=A(.22*sin(t*2.35)+(row[12]>0 and -.42 or 0),.18*cos(t*1.36),0)}
  for _,sign in ipairs({-1,1}) do
   local side=sign<0 and "L" or "R"
   rot["Wing"..side]=A(0,.12*sign,flap*sign)
   rot["Bell"..side]=A(.21*sin(t*6),0,-flap*sign*.81)
  end
  rig:draw(origin*C(0,sin(t*4.77)*(airborne and 1.4 or .18),0),rot)
  return
 end
 local flags=row[9]
 local speed=row[8]==2 and 1 or row[8]==1 and .57 or 0
 local air=flag(flags,4)
 local dash=flag(flags,8)
 local charge=flag(flags,1)
 local block=flag(flags,2)
 local wall=flag(flags,16)
 local launch=flag(flags,32)
 local swim=flag(flags,64)
 local attack=row[10]
 local f=row[11]
 local wind=row[12]>0
 local hurt=row[14]/.19
 local ready=demo or wind or block or f>=0 or row[13]>0
 local step=math.min(dt or .0167,.1)
 -- Ease acceleration and preserve foot phase when slowing to a stop.
 rig.pace=(rig.pace or speed)+(speed-(rig.pace or speed))*(1-math.exp(-step*17))
 speed=rig.pace<.015 and 0 or rig.pace
 rig.stride=(rig.stride or 0)+step*math.min(1,speed*2)*(5+11.8*speed)
 local cycle=rig.stride
 local velocity=row[25] or Vector3.zero
 if rig.wasAir and not air then rig.impact=math.clamp(-(rig.falling or 0)/13,.24,1) end
 rig.wasAir=air rig.falling=velocity.Y
 rig.impact=math.max(0,(rig.impact or 0)-step*4.9)
 local land=sin(rig.impact*pi*.88)
 if not air and not swim and not demo then origin*=C(0,-.16*land,0) end
 local fall=math.clamp(-velocity.Y/10,0,1)
 local glide=math.clamp(velocity.Y/11,0,1)
 local idle=sin(t*3.23)
 local swing=f>=0 and sin(math.clamp(f*1.34,0,1)*pi) or row[19]>0 and sin(math.min(1,row[19]*3.2)*pi) or 0
 local lean=-speed*.59-.16*(air and 1 or 0)-swing*.32+hurt*.38
 if wall then lean=-.14 elseif dash then lean=-1.05 elseif charge then lean=-.32 elseif swim then lean=-1.16 end
 local twist=ready and .28 or (.115*speed*sin(cycle))
 twist+=swing*((attack%2==0 and 1 or -1)*.86)
 if demo then twist=.24 end
 local rot={
  Spine=C(0,.11*speed*sin(cycle*2)+idle*.017-(ready and .124 or 0),0)*A(lean+.019*idle,twist,hurt*.26),
  Head=A(-lean*.76+.013*idle,-twist*.59,-.018*sin(t*.71)),
 }
 for _,j in ipairs({-1,1}) do
  local side=j<0 and "L" or "R"
  local u=j*sin(cycle)*speed
  local elbow=(attack%2==0)==(j==1) and 1 or .18
  local arm=A(-.096-u*.88,.04*j,j*(.147+idle*.025))
  local wrist=A(.22+.39*speed,0,0)
  if ready then arm=A(.46+.22*j,j*.05,j*.34) wrist=A(1.37,j*.24,0) end
  if speed>.78 then arm=A(-.76+u*.21,.19*j,j*.29) wrist=A(.11,0,0) end
  if air then arm=A(-.35+glide*.68-j*.48,.03*j,(.55+fall*.67)*j) end
  if wall then arm=A(.92-u*.87,0,j*.21) end
  if wind then arm=A(j<0 and 1.82 or -.75,j*.47,j*.53) end
  if demo then
   arm=A(j<0 and .48 or -.13,j*.16,j<0 and -.27 or .22)
   wrist=A(j<0 and 1.38 or .24,j<0 and -.94 or .05,j<0 and .29 or -.076)
  end
  if block or charge then arm=A(.82,.36*j,-.37*j) wrist=A(1.43,0,0) end
  if swing>0 then
   arm=arm:Lerp(A(attack==-6 and 2.98 or 1.94,j*.19,-j*.15),swing*elbow)
   wrist=wrist:Lerp(A(.046,.036,0),swing*elbow)
  end
  rot["Arm"..side]=arm rot["Hand"..side]=wrist
  rot["Leg"..side]=A((air and (j>0 and .93 or -.41) or u*1.13+.095)+(ready and (.32*j+.13) or 0),0,j*.083)
  rot["Shin"..side]=A(-.15-math.max(0,-cos(cycle)*j)*speed*.93-(air and .53 or 0)-(ready and .29 or 0),0,0)
  rot["Ribbon"..tostring(j+1)]=A(.77-speed*.82+sin(t*9+j)*.21,sin(t*6)*.18,0)
  rot["Knot"..side]=A(.28-.62*speed+sin(t*4.3+j)*.14,.11*sin(t*3+j),.27*sin(t*4.5+j))
 end
 if f>=0 and clips[attack] then blend(rot,clips[attack],f,math.clamp(math.min(f,1-f)*9,0,1))
 elseif row[18]>.015 then blend(rot,7,row[18],math.clamp(row[18]*4,0,1))
 elseif launch then blend(rot,8,.69,.97)
 elseif flag(flags,1024) then blend(rot,9,.56,.82)
 elseif flag(flags,512) then blend(rot,10,.53,.9) end
 -- Coordinate torso, pelvis and all four limbs around the server contact frame.
 if not demo and not swim and not wall and not launch and row[5]>0 then
  local root=CFrame.identity
  if dash then
   root=C(0,-.43,0)*A(0,-.24,.11)
   rot.LegL=A(1.37,0,-.18) rot.ShinL=A(-1.54,0,0)
   rot.LegR=A(-.85,0,.24) rot.ShinR=A(-.34,0,0)
   rot.ArmR=A(-1.2,0,.37) rot.ArmL=A(.64,0,-.16) rot.HandL=A(1.63,0,0)
  elseif f>=0 and attack>=-6 and attack<=-1 then
   local m=B.moves[attack]
   local contact=m[1]/(m[1]+m[2]+m[3])
   local anticipation=sin(pi*math.clamp(f/contact,0,1))
   local hit=f<contact and math.clamp((f/contact-.46)/.54,0,1)^2 or (1-math.clamp((f-contact-.14)/(.86-contact),0,1))^2
   local weight=math.min(1,anticipation+hit)
   local lead=attack==-2 or attack==-4
   local sign=lead and -1 or 1
   local power=attack==-5
   local kick=attack==-4
   local upper=attack==-6
   local turn=sign*(hit*(kick and 1.21 or .84)-anticipation*.59)
   local dip=anticipation*(power and .56 or .22)
   root=C(.12*turn,-dip+(upper and .26 or 0)*hit,-hit*(power and .76 or .38))*A(0,turn*.34,-turn*.09)
   rot.Spine=rot.Spine:Lerp(A(-hit*(kick and -.41 or power and .63 or .24),turn*.76,-sign*.17*hit),weight)
   rot.Head=A(.11,-turn*.62,sign*.08*hit)
   for _,j in ipairs({-1,1}) do
    local suffix=j<0 and "L" or "R"
    local front=j==sign
    local ext=front and hit or 0
    local arm=A(.48+(upper and 2.26 or 1.14)*ext-(front and .81 or -.16)*anticipation,
     -.24*j,.21*j+(attack==-3 and j*.94*anticipation or 0))
    rot["Arm"..suffix]=rot["Arm"..suffix]:Lerp(arm,weight)
    rot["Hand"..suffix]=A(1.45-1.42*ext,-j*.21,0)
    if kick and front then
     rot.LegL=A(1.05*anticipation+2.01*hit,.39*hit,-.3*hit)
     rot.ShinL=A(-1.86*anticipation-.12*hit,0,0)
    else
     rot["Leg"..suffix]=A((front and -.29 or .47)*weight+.43*anticipation,0,j*.21)
     rot["Shin"..suffix]=A(-.23-.67*anticipation,0,0)
    end
   end
  elseif air and f<0 then
   rot.LegR=A(.65+glide*.85-.4*fall,0,.16)
   rot.ShinR=A(-1.35+.87*fall,0,0)
   rot.LegL=A(-.39+.72*fall,0,-.19)
   rot.ShinL=A(-.6,0,0)
   root=A(-glide*.25+.1*fall,.21,0)
  elseif f<0 and not charge then
   root=C(0,-.47*land-.088*speed*(1+cos(cycle*2)),0)*A(0,.15*speed*sin(cycle),.047*speed*sin(cycle))
   if land>.01 then
    for _,suffix in ipairs({"L","R"}) do
     rot["Leg"..suffix]*=A(.67*land,0,0)
     rot["Shin"..suffix]*=A(-1.29*land,0,0)
    end
    rot.Spine*=A(-.51*land,0,0)
   end
  end
  rig.body=(rig.body or root):Lerp(root,1-math.exp(-step*38))
  origin*=rig.body
 end
 local drawn=row[26]==true and row[5]>0
 if drawn and row[13]<=0 and not flag(flags,2) then
  local tier=row[28] or 0
  if f>=0 and attack==-8 then
   local sweep=math.sin(math.clamp(f*1.35,0,1)*pi)
   rot.ArmR=A(.55+.97*sweep,(tier==3 and 0 or .86)*(1-2*sweep),.31)
   rot.HandR=A(-.47-.95*sweep,0,0)
   if tier==2 then rot.ArmL=A(1.34,-.6+1.24*sweep,-.38) rot.HandL=A(-1.11,0,0) end
   rot.Spine=A((tier==1 and -.66 or -.26)*sweep,.55-.98*sweep,0)
  elseif f>=0 and attack>=-4 and attack<=-1 then
   local side=attack%2==0 and -1 or 1
   local phase=math.clamp((f-.10)*1.75,0,1)
   local arc=side*(1-2*phase*phase*(3-2*phase))
   rot.ArmR=A(1.05+.47*arc,.76*arc,.36)
   rot.HandR=A(-.76-.34*arc,.32*arc,-.3*side)
   if tier==2 then rot.ArmL=A(.92-.5*arc,-.74*arc,-.37) rot.HandL=A(-.8+.28*arc,0,.26) end
   if tier==3 then rot.ArmR=A(1.5-.36*arc*arc,.1*arc,.19) rot.HandR=A(-1.21,0,0) end
   local drive=sin(pi*phase)
   if attack==-3 and tier~=3 then
    rot.ArmR=A(1.5-.84*arc,.36*arc,.39)
    rot.HandR=A(-.94-.59*arc,.12,.18)
   elseif attack==-4 then
    rot.ArmR=A(1.22+.58*arc,.94*arc,.38)
    rot.HandR=A(-1.12,-.12,.52)
    rot.ArmL=A(-.64*drive,.32,-.61)
   end
   rot.Spine=(rot.Spine or CFrame.identity)*A(-.23*drive,(attack==-4 and .61 or .26)*arc,-.14*drive*side)
   origin*=C(0,-drive*.13,-drive*(attack==-4 and .58 or .25))
  elseif f<0 and speed==0 and row[12]<=0 then
   local breathe=.045*sin(t*2.7)
   rot.ArmR=A(.19+breathe,-.38,.41) rot.HandR=A(.12,-.55,-.15)
   if tier==2 then rot.ArmL=A(.19-breathe,.38,-.41) rot.HandL=A(.12,.55,.15) end
   if tier==3 then rot.HandR=A(.57,-.44,-.09) end
  elseif f<0 and speed>0 and not air and not dash then
   rot.ArmR=A(-.47+sin(cycle)*.16,-.55,.43)
   rot.HandR=A(.37,-.59,.05)
   if tier==2 then rot.ArmL=A(-.47-sin(cycle)*.16,.55,-.43) rot.HandL=A(.37,.59,-.05) end
  end
 end
 if row[5]<=0 then origin=origin*C(0,.69,0)*A(-1.43,0,.17) end
 if dt and rig.lastPose then
  local rate=f>=0 and 54 or air and 32 or 23
  local amount=1-math.exp(-dt*rate)
  for joint,previous in pairs(rig.lastPose) do
   if not rot[joint] and amount<.99 then rot[joint]=previous:Lerp(CFrame.identity,amount) end
  end
  for joint,cf in pairs(rot) do rot[joint]=(rig.lastPose[joint] or cf):Lerp(cf,amount) end
 end
 rig.lastPose=rot
 rig:draw(origin,rot,rig.blinkable and f<0 and (t+1.24)%4.71<.099)
 rig:weapon(drawn,row[28] or 0,f>.09 and f<.76 and (attack==-8 or attack>=-4 and attack<=-1) or (row[27]==1 and row[19]>0))
end
function T.stand()
 return {0,"hero",Vector3.zero,-Vector3.zAxis,1,1,"",0,0,-1,-1,0,0,0,1,-1,-1,0,0}
end
return T
