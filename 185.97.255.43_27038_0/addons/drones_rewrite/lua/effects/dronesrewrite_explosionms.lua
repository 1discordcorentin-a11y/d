-- oink.industries
-- lua source: addons/drones_rewrite/lua/effects/dronesrewrite_explosionms.lua
AddCSLuaFile()

function EFFECT:Init(data)
	local pos = data:GetOrigin()

	sound.Play("ambient/explosions/explode_8.wav", pos, 140, 100)
	util.ScreenShake(pos, 10, 5, 2, 3000)

	local eff = EffectData()
	eff:SetOrigin(pos)
	util.Effect("Explosion", eff)
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end
