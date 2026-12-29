local R=game:GetService("ReplicatedStorage").Shinobi
local Q=require(script.Parent.Brush)
local B=require(R.Balance)
local P=require(R.Profile)
local W=require(R.World)
local V=Vector2.new
local function crop(t,v) if t.Text~=tostring(v) then t.Text=tostring(v) end end
local function visible(t,yes) if t.Visible~=yes then t.Visible=yes end end
return function(UI)
function UI:buildHud()
 local d=self.d
 local h=self.hud h:ClearAllChildren()
 if self.buildTouch then self.buildTouch(h) end
 local w={}
 self.widgets=w self.bindCode=table.concat(d.bar,",")
 w.roam=Q.frame(h,0,0,1600,900)
 Q.streak(w.roam,12,93,315,38,"822238",-2)
 Q.text(w.roam,22,89,293,41,"ОСЕННИЙ ПРАЗДНИК",18,"ffe0ad","center",true,Q.bold).Rotation=-2
 local box=Q.frame(w.roam,16,766,374,130)
 local colors={{"ff684c","a51e26"},{"53d5fe","1652a6"},{"adf559","469529"}}
 w.stats={}
 for i,c in ipairs(colors) do
  local width=296-i*12
  local y=11+(i-1)*32
  local set,base=Q.bar(box,81,y,width,i==1 and 31 or 25,c[1],c[2])
  Q.diamond(box,119,y+14,11,"fff0dd")
  local t=Q.text(box,136,y-1,188,i==1 and 32 or 28,"",i==1 and 21 or 17,Q.cream,nil,true,Q.bold)
  w.stats[i]={set,t}
 end
 local coin=Q.disk(box,6,6,108,"121527","161524",6)
 Q.fade(coin,"3d4960","14142a")
 Q.disk(coin,8,8,92,"202338","fcaa31",3)
 Q.text(coin,8,14,92,28,"УР.",17,Q.gold,"center",true,Q.bold)
 w.level=Q.text(coin,9,36,90,54,P.level(d),41,Q.cream,"center",true,Q.bold)
 local rank=Q.diamond(box,20,99,31,"af3028") Q.edge(rank,"ffc463",1)
 w.rank=Q.text(box,1,80,38,38,d.exam and "A" or d.bell and "C" or "F",21,Q.cream,"center",true,Q.bold)
 w.xp=Q.bar(box,128,105,217,5,"ffdf89","e69928")
 local actions={{"МЕНЮ   M","profile"},{"ЛАВКА   P","shop"},{"КАРТА   K","map"}}
 for i,v in ipairs(actions) do
  Q.button(w.roam,25+(i-1)*115,701,109,42,v[1],function() self:show(v[2]) end,i==2 and "teal" or "dark",15)
 end
 Q.icon(w.roam,27,659,31,12,"ffcc61",nil,true)
 w.wallet=Q.text(w.roam,69,656,361,35,"",20,"ffe2a2",nil,true,Q.bold)
 w.raid=Q.text(w.roam,1050,265,515,45,"",20,Q.gold,"right",true,Q.bold)
 w.task=Q.panel(w.roam,1174,84,397,111,"131628","8f7856",.22)
 Q.text(w.task,19,7,312,30,"ЦЕЛЬ     /     G — МАРШРУТ",16,Q.gold)
 w.goal=Q.fit(Q.text(w.task,18,35,362,38,"",22,Q.cream,nil,true,Q.bold))
 w.dist=Q.text(w.task,18,73,340,29,"",17,"e3d5bc")
 w.pin=Q.frame(w.roam,750,300,142,58)
 Q.diamond(w.pin,71,12,18,"fd9d36") Q.diamond(w.pin,71,12,7,"fff5c3")
 w.pinLabel=Q.text(w.pin,0,25,142,28,"",18,Q.gold,"center",true,Q.bold)
 w.prompt=Q.tag(w.roam,517,636,566,"E  •  Действие",Q.cream)
 w.promptText=w.prompt:FindFirstChildOfClass("TextLabel")
 w.skip=Q.button(w.roam,1240,210,327,39,"Пропустить обучение   L",function() self:send("skip") end,"dark",17)
 w.trial=Q.tag(w.roam,490,141,620,"Тренировка",Q.gold)
 w.trialText=w.trial:FindFirstChildOfClass("TextLabel")
 w.awake=Q.bar(h,425,793,786,9,"dfb1ff","8727f1")
 w.formText=Q.text(h,422,758,757,33,"",18,Q.cream,nil,true,Q.bold)
 w.buttons={}
 for i,key in ipairs(P.keys) do
  local x=424+(i-1)*61
  local k=d.bar[i] or -99
  local icon=i==7 and 5+d.gear[2] or i==12 and (P.eye(d)>=0 and P.crest(P.eye(d)) or 50) or i==13 and 14 or P.icon(k)
  local color=i==12 and "ff5465" or i==13 and "7be0ad" or i>=9 and "ca80fb" or i>=4 and "e9944c" or "76c9ea"
  local action=i==12 and "eye" or i==13 and "potion" or i
  local locked=i<=11 and k==-99 or i==12 and P.eye(d)<0
  local f
  if locked then
   f=Q.hit(h,x,813,54,function() if self.onSkill then self.onSkill(action) end end)
   Q.edge(f,"61667c",1)
  else
   f=Q.icon(h,x,813,54,icon,color,function() if self.onSkill then self.onSkill(action) end end)
  end
  if (i>=7 and i<=11 and k==-99) or (i==12 and P.eye(d)<0) then
   Q.frame(f,0,0,54,54,"141628",0)
   Q.text(f,0,0,54,46,i==12 and "—" or "Ур. "..(P.artLevels[i-8] or 2),15,"b9bdca","center")
  end
  if i<=6 and k==-99 then Q.frame(f,0,0,54,54,"141628",.03) Q.text(f,1,0,52,44,"+",24,"a19ca9","center") end
  local cover=Q.frame(f,1,1,52,52,"100d21",.18)
  local num=Q.text(f,1,0,52,47,"",18,"fff4d5","center",true,Q.bold)
  Q.tag(f,9,44,36,key,Q.cream).Size=UDim2.fromOffset(36,28)
  local tip=Q.tag(f,-99,-58,245,locked and "Не открыто" or i==7 and P.weaponArts[d.gear[2]].name or i==12 and "Шаринган" or i==13 and "Настой травницы" or P.skill(k),Q.gold)
  tip.Visible=false
  f.MouseEnter:Connect(function() tip.Visible=true f.ZIndex=4 end)
  f.MouseLeave:Connect(function() tip.Visible=false f.ZIndex=1 end)
  w.buttons[i]={cover,num,f}
 end
 w.stance=Q.bar(h,676,722,248,7,"ffe58e","dc9228")
 w.hint=Q.fit(Q.text(h,537,674,526,39,"",22,Q.cream,"center",true,Q.bold))
 w.combo=Q.text(h,62,256,413,59,"",39,Q.gold,nil,true,Q.bold)
 w.damage=Q.text(h,68,318,430,47,"",21,Q.cream,nil,true,Q.bold)
 w.cross=Q.frame(h,800,451,1,1)
 Q.edge(Q.diamond(w.cross,0,0,11,"ffc465"),"38263f",1.3)
 Q.diamond(w.cross,0,0,4,"fff5d5")
 w.boss=Q.panel(w.roam,452,88,692,63,"101125","897143",.18)
 w.bossHealth=Q.bar(w.boss,14,39,664,13,"ffbf3e","a02d21")
 w.bossText=Q.text(w.boss,17,0,648,39,"",21,Q.cream,"center",true)
 w.duel=Q.frame(h,0,0,1600,900)
 w.sides={}
 for i=1,2 do
  local left=i==1 local x=left and 107 or 890
  local f=Q.frame(w.duel,x,69,601,106)
  Q.streak(f,-17,27,641,58,left and "941e22" or "1e4785",left and -1 or 1)
  local bx=left and 73 or 10
  local hp=Q.bar(f,bx,39,517,22,"ffec86","cf751d")
  local mp=Q.bar(f,bx,67,517,10,"92f8ff","2374c3")
  local name=Q.text(f,bx+10,1,491,34,"",26,Q.cream,left and "left" or "right",true,Q.bold)
  local portrait=Q.disk(f,left and -13 or 511,-1,96,"1b1b2b","ffd486",3)
  local im=Q.sprite(portrait,1,1,94,94,"p"..(i-1)) Q.round(im,99)
  w.sides[i]={hp,mp,name,im}
 end
 w.timer=Q.text(w.duel,714,63,172,78,"99",62,"6fd1ff","center",true,Q.bold)
 w.start=Q.text(w.duel,516,288,568,147,"",94,Q.gold,"center",true,Q.bold)
 Q.button(w.duel,1371,783,184,47,"Уйти  •  M",function() self:send("leave") end,"dark",17)
 w.art=Q.fit(Q.text(w.roam,1233,741,341,37,"",20,Q.cream,"right",true))
 w.sword=Q.fit(Q.text(w.roam,1233,779,341,37,"N  •  Достать меч",19,Q.gold,"right",true))
 w.tip=Q.fit(Q.text(w.roam,1233,819,341,37,"Alt — курсор     Tab — техники",17,Q.cream,"right",true))
end
function UI:updateHud(_)
 local d=self.d local state=self.snapshot local w=self.widgets
 local a=self.me if not a or not w then return end
 visible(w.roam,not state.duel) visible(w.duel,state.duel~=nil)
 local meters={{state.hp,state.maxhp},{state.mp,state.maxmp},{state.sp,100}}
 for i,rec in ipairs(meters) do
  w.stats[i][1](rec[1]/rec[2]) crop(w.stats[i][2],math.ceil(rec[1]).." / "..rec[2])
 end
 crop(w.wallet,("%d монет   •   %d печатей"):format(d.coins,d.seals))
 crop(w.level,P.level(d)) crop(w.rank,d.exam and "A" or d.bell and "C" or "F")
 w.xp((d.xp%100)/100) w.awake(state.awake/100) w.stance(state.guard/100)
 local msg=state.form>=0 and "Пробуждение  •  "..B.names[state.form] or (d.exam and "Z  /  Пробуждение" or "Пробуждение после экзамена")
 if state.eye>0 then msg=P.title(P.eye(d)).."   •   "..math.ceil(state.eye).." с" end
 crop(w.formText,msg.."    "..math.floor(state.awake).."%")
 crop(w.hint,state.hp<=0 and "Возвращение в школу…" or state.chase>0 and "Q   •   Воздушное продолжение" or state.nextPad>0 and "Отпусти пробел  •  Опора "..state.nextPad or state.lap>0 and ("Маршрут   %.1f с"):format(state.lap) or state.swim and "Зажми C для бега по воде" or "")
 crop(w.combo,state.hits>0 and state.hits.."  ×  СЕРИЯ" or "")
 crop(w.damage,state.hits>0 and "Урон  "..state.total..(state.escape>0 and ("   •   Выход через %.2f с"):format(state.escape) or "") or "")
 for i,b in ipairs(w.buttons) do
  local key=i==12 and "eye" or i==13 and "heal" or tostring(i==4 and state.test or d.bar[i])
  local left=state.cool[key] or 0
  visible(b[1],left>0)
  crop(b[2],left>0 and (left<1 and string.format("%.1f",left) or math.ceil(left)) or (i==13 and d.flasks or ""))
  visible(b[3],not state.duel or i<13)
 end
 if state.duel then
  local foe=self.rows[state.duel[1]]
  if foe then
   for i,x in ipairs({a,foe}) do
    local v=w.sides[i] v[1](x[5]/x[6]) v[2](i==1 and state.mp/state.maxmp or x[21]/100)
    crop(v[3],x[7])
    local idx=type(x[15])=="number" and x[15] or (i==1 and self.pick or self.rival)
    if v.pic~=idx then require(R.Ink).draw(v[4],"p"..(idx-1)) v.pic=idx end
   end
  end
  crop(w.timer,math.ceil(state.duel[3])) crop(w.start,state.duel[2]>0 and math.ceil(state.duel[2]) or state.duel[3]>98.45 and "БОЙ" or "")
  return
 end
 crop(w.raid,state.raid and ("%s • Врагов: %d • %d с"):format(state.raid[1],state.raid[4],state.raid[3]) or "")
 visible(w.skip,d.lesson<6)
 local target=self.waypoint and self.waypoint.p or state.goal
 if self.waypoint and (self.waypoint.p-a[3]).Magnitude<2.8 then self.waypoint=nil end
 local dist=(target-a[3]).Magnitude
 crop(w.goal,self.waypoint and self.waypoint.name or state.notice)
 crop(w.dist,math.floor(dist+.5).." м   /   K — карта")
 local pt,on=workspace.CurrentCamera:WorldToViewportPoint(target*3+Vector3.yAxis*6.8)
 visible(w.pin,on and dist>3)
 if on and dist>3 then
  local point=self:localPoint(pt.X,pt.Y)
  w.pin.Position=UDim2.fromOffset(math.clamp(point.X-71,10,1448),math.clamp(point.Y,113,619))
  crop(w.pinLabel,math.ceil(dist).." м")
 end
 local spot=W.spots[state.spot]
 local action=spot and spot[4] or nil
 for i,v in ipairs(W.secrets) do if not P.has(d.scrolls,i) and (a[3]-v).Magnitude<2.86 then action="Поднять тайный свиток" end end
 if state.job==3 and dist<4 then action="Освободить пленника" end
 if state.merchant and not spot then action="Странник • настой за 15 монет" end
 visible(w.prompt,action~=nil)
 if action then crop(w.promptText,"E   •   "..action) end
 visible(w.trial,state.test~=nil or state.training)
 if state.test or state.training then crop(w.trialText,state.test and "ПРОБА   /   R — "..P.skill(state.test) or "ТРЕНИРОВКА    •    Все школы доступны через Tab") end
 crop(w.art,d.bar[7]==-8 and "V  •  "..P.weaponArts[d.gear[2]].name or "Оружейный приём  •  Ур. 2")
 crop(w.sword,a[26] and ("N  •  Убрать меч    ЛКМ +"..P.edge(self.d)) or "N  •  Достать меч")
 local bird=self.bird
 local best=bird and bird[5]>0 and (bird[3]-a[3]).Magnitude or math.huge
 for _,enemy in pairs(self.rows) do
  if (enemy[27] or 0)>0 and enemy[5]>0 then
   local dist=(enemy[3]-a[3]).Magnitude
   if dist<math.min(19,best) then bird=enemy best=dist end
  end
 end
 local bossActive=bird~=nil and bird[5]>0 and (bird[3]-a[3]).Magnitude<43
 visible(w.boss,bossActive)
 if bossActive then w.trial.Visible=false end
 if bossActive then
  w.bossHealth(bird[5]/bird[6])
  crop(w.bossText,bird[7].."    •    "..(bird[2]=="bird" and state.phase==2 and "Колоколов "..state.rings.."  /  Парируй на F" or bird[5].." / "..bird[6]))
 end
end
end
