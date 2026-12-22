-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/client/cl_pp_500kg.lua
local function load()
net.Receive("PP500kg.Blast",function()
 local pos=net.ReadVector()
 local distance=EyePos():Distance(pos)
 if distance>40000 or PPLimbo and PPLimbo.InDimension(LocalPlayer()) then return end
 local fx=EffectData() fx:SetOrigin(pos) util.Effect("pp_500kg_blast",fx)
 local strength=math.Clamp(1-distance/30000,0,1)
 local delay=math.min(distance/13504,.8)
 timer.Simple(delay,function()
  if not IsValid(LocalPlayer()) or PPLimbo and PPLimbo.InDimension(LocalPlayer()) then return end
  sound.Play("ambient/explosions/explode_8.wav",pos,150,70,1)
  LocalPlayer():EmitSound("ambient/explosions/explode_4.wav",75,65,strength*.8,CHAN_AUTO)
  util.ScreenShake(EyePos(),strength*16,5,6,512)
 end)
end)

end
load()
return true

