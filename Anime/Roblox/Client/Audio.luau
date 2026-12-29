-- Local mix. The portable place uses only sound files shipped with Roblox.
-- Optional replacements use the names of the source WAVs in Project/audio.
local sound=game:GetService("SoundService")
local Q=require(script.Parent.Brush)
local Audio={}
Audio.__index=Audio
local files={tick="volume_slider.ogg",step="action_footsteps_plastic.mp3",cloth="action_get_up.mp3",jump="action_jump.mp3",land="action_jump_land.mp3",boom="impact_explosion_03.mp3",water="impact_water.mp3",air="action_falling.ogg",swim="action_swim.mp3"}
local uploads={} -- e.g. hit = "rbxassetid://..." after importing that original recording.
-- Sample, pitch, gain, source offset, duration, optional delay, final speed, fade-in.
local mix={
 hover={{"tick",2.5,.075,0,.054}},
 confirm={{"jump",1.94,.2,.04,.16},{"tick",1.34,.16,0,.23}},
 spin={{"tick",2.28,.14,0,.07},{"step",2.33,.16,0,.061}},
 bell={{"tick",.84,.16,0,.71},{"tick",1.39,.09,0,.46,.095}},
 step={{"step",1.17,.23,.041,.105},{"cloth",1.75,.09,.16,.085}},
 warn={{"tick",.7,.095,0,.32,0,.4},{"cloth",.7,.3,.11,.34}},
 slash={{"cloth",2,.76,.14,.15,0,.86},{"air",2.4,1.3,3.8,.18,0,.67},{"tick",2.6,.062,.025,.15,.035,1.65}},
 punch={{"cloth",1.45,.63,.156,.17,0,.72},{"jump",1.77,.4,.065,.09,.018,.82}},
 dual={{"cloth",2.4,.74,.13,.125,0,1.15},{"cloth",2.16,.65,.131,.15,.097,.94},{"tick",2.9,.1,.015,.15,.105,1.17}},
 dash={{"jump",1.3,.57,.064,.125,0,.54},{"air",2.35,1.8,4,.32,0,.52},{"cloth",1.96,.79,.119,.225,.022,.59},{"land",1.48,.21,.045,.099,.15}},
 land={{"land",.89,.65,.039,.22,0,.64},{"cloth",.68,.37,.14,.28,.036}},
 hit={{"land",1.12,1,.04,.16,0,.5},{"step",1.52,.62,.042,.08},{"boom",2.6,.092,.047,.145,.012,.63}},
 heavy={{"land",.85,1.27,.041,.255,0,.42},{"boom",1.52,.169,.049,.46,.014,.39},{"cloth",.86,.6,.18,.27,.078,.52}},
 block={{"land",1.58,.81,.04,.14},{"cloth",1.72,.56,.165,.135},{"tick",2.14,.11,.025,.15,0,1.13}},
 parry={{"land",1.94,.76,.04,.12},{"tick",2.71,.22,0,.25,0,2.4},{"tick",1.49,.18,0,.45,.027,1.46},{"tick",1.48,.06,0,.39,.148},{"air",1.86,1.01,4,.31}},
 ["break"]={{"boom",2.18,.165,.066,.34,0,.51},{"tick",2.23,.12,0,.21,.012,.54},{"step",1.78,.5,.041,.09,.11},{"land",1.45,.3,.048,.12,.19}},
 water={{"water",1.57,.365,.061,.55,0,.88},{"swim",1.25,1.1,1.26,.79}},
 wave={{"water",.86,.34,.06,1.04,0,.58},{"air",1.13,1.22,5,.82},{"water",1.58,.138,.26,.4,.27}},
 swap={{"cloth",2.11,.8,.126,.19,0,.68},{"step",.83,.56,.041,.19,.04},{"land",1.61,.53,.04,.13,.083}},
 mirror={{"air",.77,1.4,4.14,.54,0,1.71},{"tick",.66,.14,0,.68,.032,.31},{"jump",.86,.52,.06,.24}},
 flock={{"cloth",1.89,.69,.134,.18},{"cloth",1.7,.59,.117,.21,.12},{"cloth",2.21,.56,.129,.19,.23},{"cloth",1.48,.45,.16,.21,.36}},
 charge={{"air",.78,1.75,4.3,.73,0,1.48,.16},{"tick",.34,.096,.018,.53,0,.68,.09},{"cloth",.67,.43,.109,.42,.055,1.27}},
 fire={{"boom",1.73,.14,.092,.65,0,.64},{"air",1.29,1.77,4.3,.66},{"cloth",1.78,.59,.149,.27,0,.64}},
 bolt={{"step",2.46,.91,.042,.07},{"boom",2.72,.115,.119,.19,0,1.29},{"tick",2.8,.138,.01,.14,0,.58},{"step",2.12,.84,.042,.08,.102}},
 crash={{"boom",.92,.216,.048,1.34,0,.51},{"land",.73,.89,.043,.3},{"boom",2.06,.084,.144,.27,.18,.66}},
 stone={{"land",.65,.84,.04,.34},{"boom",1.75,.116,.21,.46,0,.71},{"step",.8,.47,.042,.19,.14}},
 surge={{"jump",.53,.61,.038,.45,0,1.35},{"air",.94,1.9,4,.86,0,2.18,.24},{"tick",.53,.16,.018,.54,0,1.74},{"boom",1.33,.115,.084,.46,.22,.52}},
 wind={{"air",2.68,2,3.5,.51,0,.71,.054},{"cloth",1.37,.78,.104,.34,0,.72}},
 gather={{"tick",.48,.102,.008,.36,0,1.32},{"air",1.31,1.37,4,.46,0,2.6,.14}},
 eye10={{"tick",1.98,.16,0,.29,0,.64},{"air",1.58,1.56,4,.62,0,.53},{"cloth",2.04,.56,.14,.17,.1},{"cloth",1.43,.46,.143,.19,.24}},
 eye11={{"air",.54,1.82,5,.72,0,2.44,.205},{"tick",.42,.19,0,.65,0,1.21},{"land",.71,.91,.043,.27,.29,.45}},
 eye12={{"tick",2.68,.18,0,.18,0,1.5},{"step",2.63,.88,.042,.114},{"step",1.98,.68,.042,.085,.081},{"tick",1.72,.128,.02,.4,.13,.64}},
 eye13={{"land",.63,1.07,.041,.28,0,.34},{"tick",.51,.19,0,.78,0,.26},{"boom",.92,.116,.053,.68,.084,.44}},
 vortex={{"air",.53,2.21,4,.91,0,2.54,.18},{"water",1.13,.14,.32,.72,0,.55},{"tick",.34,.11,.034,.58,.14,1.35},{"land",.65,.91,.044,.27,.65}},
 blackfire={{"boom",.74,.139,.054,.78,0,.42},{"cloth",.83,.73,.147,.45,0,1.58},{"tick",.39,.104,.026,.55,0,.24}},
 thunder={{"step",2.4,.89,.042,.079},{"tick",2.79,.138,0,.18,0,.5},{"boom",2.53,.175,.057,.25,.056,.56},{"boom",.75,.167,.101,.89,.18,.44}},
 meteor={{"air",.48,2.6,4,1.28,0,2.14,.37},{"boom",.6,.081,.65,1.24,0,.42,.41},{"tick",.38,.074,.03,.69,.12,1.07}},
}
local map={
 cut="slash",gust="wind",palm="heavy",burst="heavy",lightning="bolt",conduct="bolt",
 wall="stone",ring="wave",windup="gather",form="surge",eye="mirror",heal="bell",prison="mirror",
 tide="wave",firebird="fire",pool="water",phase="swap",rift="slash",exchange="mirror",fan="wind",shade="swap",
 plane="parry",thread="slash",node="bell",smoke="dash",
}
local quiet={step=true,hover=true,charge=true,gather=true}
local accents={heavy=true,thunder=true,crash=true,parry=true,surge=true}
local function connect(source,target)
 local w=Instance.new("Wire") w.SourceInstance=source w.TargetInstance=target w.Parent=source
end
function Audio.new(ui)
 local self=setmetatable({ui=ui,pool={},last={},clock=0,version=0,duckUntil=0},Audio)
 local bus=Instance.new("Folder") bus.Name="Долина" bus.Parent=sound self.bus=bus
 local out=Instance.new("AudioDeviceOutput") out.Parent=bus self.out=out
 -- Keep the local output usable if a Studio build lacks effects.
 local ok,fx=pcall(function()
  local compressor=Instance.new("AudioCompressor")
  compressor.Threshold=-12 compressor.Ratio=4 compressor.Attack=.006 compressor.Release=.14
  compressor.Parent=bus connect(compressor,out)
  local routes={}
  for source,gains in pairs({boom={2,-3,-5},cloth={-2,2,3},air={-3,2,5},land={4,0,1},step={-1,2,3},tick={-3,-1,1}}) do
   local eq=Instance.new("AudioEqualizer")
   eq.LowGain=gains[1] eq.MidGain=gains[2] eq.HighGain=gains[3]
   eq.Parent=bus connect(eq,compressor) routes[source]=eq
  end
  routes.master=compressor
  return routes
 end)
 self.routes=ok and fx or {master=out}
 Q.audio=function(key) self:cue(key) end
 Q.listen=function(track)
  self:reset()
  local generation=self.version
  for _,event in ipairs(track) do
   local delay,key,code=table.unpack(event)
   task.delay(delay,function()
    if self.version==generation and self.ui.mode=="settings" then self:cue(key,nil,code) end
   end)
  end
 end
 for k in pairs(files) do self:channel(k) end
 return self
end
function Audio:channel(k)
 local group=self.pool[k]
 if not group then group={} self.pool[k]=group end
 for _,c in ipairs(group) do if c.untilTime<os.clock() then return c end end
 if #group>=4 then
  local min=group[1]
  for _,c in ipairs(group) do if c.untilTime<min.untilTime then min=c end end
  return min
 end
 local p=Instance.new("AudioPlayer")
 p.Name=k p.Asset=uploads[k] or "rbxasset://sounds/"..files[k] p.AutoLoad=true p.Parent=self.bus
 connect(p,self.routes[k] or self.routes.master)
 local c={p=p,untilTime=0}
 table.insert(group,c)
 return c
end
function Audio:one(layer,gain,tag)
 if tag~=self.version then return end
 local channel=self:channel(layer[1])
 local p=channel.p
 local now=os.clock()
 if p.IsPlaying then p:Stop() end
 channel.startSpeed=layer[2]*gain.pitch
 channel.endSpeed=(layer[7] or layer[2])*gain.pitch
 channel.attack=layer[8] or 0
 channel.quiet=gain.quiet
 p.PlaybackSpeed=channel.startSpeed
 p.TimePosition=layer[4]
 channel.gain=layer[3]*gain.volume
 channel.untilTime=now+layer[5]
 channel.length=layer[5]
 p.Volume=channel.attack>0 and 0 or channel.gain*(self.ui.d and self.ui.d.options[2] or .55)
 p:Play()
end
function Audio:cue(key,pos,k)
 local now=os.clock()
 if key=="eye" and k and mix["eye"..k] then key="eye"..k
 elseif key=="cut" and k and k<0 and k~=-8 then key="punch"
 elseif key=="hit" and (k or 0)>=20 then key="heavy"
 elseif key=="burst" and k==132 then key="crash" end
 key=map[key] or key
 if now-(self.last[key] or -2)<(key=="hover" and .089 or key=="fire" and .18 or key=="blackfire" and .32 or .044) then return end
 local dist=pos and self.ui.me and (pos-self.ui.me[3]).Magnitude or 0
 if dist>41 then return end
 local base=self.ui.d and self.ui.d.options[2] or .55
 if base<=0 then return end
 local layers=uploads[key] and {{key,1,1,0,5}} or mix[key]
 if not layers then return end
 self.last[key]=now
 if accents[key] and dist<14 then self.duckUntil=now+.21 end
 local gain={quiet=quiet[key],pitch=1+(pos and math.random(-5,5)*.01 or 0),volume=math.max(0,1-math.max(0,dist-3)/39)^1.55}
 for _,layer in ipairs(layers) do
  if layer[6] then task.delay(layer[6],self.one,self,layer,gain,self.version) else self:one(layer,gain,self.version) end
 end
end
function Audio:reset()
 self.version+=1 self.duckUntil=0 self.last={}
 for _,group in pairs(self.pool) do
  for _,c in ipairs(group) do
   if c.untilTime>0 then c.p:Stop() c.untilTime=0 end
  end
 end
end
function Audio:update(t)
 local ui=self.ui
 local gain=ui.d and ui.d.options[2] or .55
 for _,group in pairs(self.pool) do
  for _,c in ipairs(group) do
   if c.untilTime>0 then
    local left=c.untilTime-t
    if left<=0 then c.p:Stop() c.untilTime=0
    else
     local age=math.max(0,c.length-left)
     local u=math.min(1,age/c.length)
     if c.startSpeed~=c.endSpeed then c.p.PlaybackSpeed=c.startSpeed+(c.endSpeed-c.startSpeed)*u*(2-u) end
     local attack=c.attack>0 and math.min(1,age/c.attack) or 1
     local duck=c.quiet and t<self.duckUntil and .43 or 1
     c.p.Volume=c.gain*gain*attack*duck*math.min(1,left/math.min(c.length*.44,.205))
    end
   end
  end
 end
 if self.lastMode=="settings" and ui.mode~="settings" then self:reset() end
 self.lastMode=ui.mode
 if ui.mode~="play" or not ui.me then return end
 local row=ui.me
 if row[8]>0 and not bit32.btest(row[9],4+8+32) and row[5]>0 and t>self.clock then
  self.clock=t+(row[8]==2 and .19 or .27)
  self:cue("step",row[3])
 end
 if bit32.btest(row[9],1) and t-(self.last.charge or 0)>.54 then self:cue("charge",row[3]) end
end
return Audio
