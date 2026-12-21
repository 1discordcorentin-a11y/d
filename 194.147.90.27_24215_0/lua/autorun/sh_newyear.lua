-- oink.industries
-- lua source: lua/autorun/sh_newyear.lua
classicbox=classicbox||{}
classicbox.WinterAddon=true





local snow_enabled=CreateClientConVar("classicbox_snowflakes","1",true,nil,nil,0,1)
local snow_reskin=CreateClientConVar("classicbox_snowflakes_reskin","1",true,nil,nil,0,1)
local snow_intensity=CreateClientConVar("classicbox_snowflakes_intensity","10",true,nil,nil,0,100)
local snow_soundscapes=CreateClientConVar("classicbox_snowflakes_soundscapes","1",true,nil,nil,0,1)

hook.Add("InitPostEntity","ClassicBox_Snow",function()
if game.GetMap()~="gm_vyten"&&snow_reskin:GetBool()then
 local change={
["player/footsteps/dirt1.wav"]=true,
["player/footsteps/dirt2.wav"]=true,
["player/footsteps/dirt3.wav"]=true,
["player/footsteps/dirt4.wav"]=true,
["player/footsteps/grass1.wav"]=true,
["player/footsteps/grass2.wav"]=true,
["player/footsteps/grass3.wav"]=true,
["player/footsteps/grass4.wav"]=true
}

hook.Add("EntityEmitSound","ClassicBox_Snow",function(sound_tab)
if change[sound_tab.SoundName]&&sound_tab.Channel==CHAN_BODY&&snow_reskin:GetBool()then
 sound_tab.SoundName="player/footsteps/snow".. math.random(1,6).. ".wav"
return true
 end
 end)

local mat_whitelist={
["grass"]=true,
["dirt"]=true,
["paper"]=true,
["snow"]=true
}

for _,brush in ipairs(game.GetWorld():GetBrushSurfaces())do
 local mat=brush:GetMaterial()
local surfaceprop=mat:GetString("$surfaceprop")

if surfaceprop&&mat_whitelist[string.lower(surfaceprop)]then
 mat:SetTexture("$basetexture","classicbox_snow")
end

 local surfaceprop2=mat:GetString("$surfaceprop2")

if surfaceprop2&&mat_whitelist[string.lower(surfaceprop2)]then
 mat:SetTexture("$basetexture2","classicbox_snow")
end
 end
 end

 local emitter=ParticleEmitter(vector_origin)
local vector_snowflakes=Vector(0,0,0)
local vector_velocity=Vector(20,20,-256)

local velocity_dir=vector_velocity:GetNormalized()*32768
 local velocity_length=vector_velocity:Length()
local vel_x,vel_y,vel_z=velocity_dir:Unpack()

local trace_output={}
local trace_data={start=vector_snowflakes,endpos=velocity_dir,mask=MASK_SOLID,output=trace_output}

timer.Create("ClassicBox_Snowflakes",0.2,0,function()
if snow_enabled:GetBool()then
 local eyepos=MainEyePos()

if util.IsSkyboxVisibleFromPoint(eyepos)then
 emitter:SetPos(eyepos)

for i=1,snow_intensity:GetInt()do
 vector_snowflakes:SetUnpacked(math.Rand(-3000,3000),math.Rand(-3000,3000),math.Rand(1000,2000))
vector_snowflakes:Add(eyepos)

local particle=emitter:Add("particle/particle_glow_04",vector_snowflakes)

if particle then
 local x,y,z=vector_snowflakes:Unpack()
velocity_dir:SetUnpacked(vel_x+x,vel_y+y,vel_z+z)
util.TraceLine(trace_data)

local hitpos=trace_output.HitPos
 hitpos:Sub(vector_snowflakes)

particle:SetDieTime(math.min(hitpos:Length()/ velocity_length,5))
particle:SetVelocity(vector_velocity)
particle:SetRoll(math.random(1,180))

particle:SetStartAlpha(255)
particle:SetEndAlpha(0)

particle:SetStartSize(5)
particle:SetEndSize(10)
end
 end
 end
 end
 end)

timer.Create("ClassicBox_WindSoundscapes",60,0,function()
if snow_soundscapes:GetBool()&&util.IsSkyboxVisibleFromPoint(MainEyePos())then
 surface.PlaySound("ambient/wind/wind_snippet".. math.random(3,5).. ".wav")
end
 end)
end)
