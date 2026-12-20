-- oink.industries
-- lua source: addons/drones_rewrite/lua/effects/dronesrewrite_explosionbig.lua
AddCSLuaFile()

function EFFECT:Init(data)
	local pos = data:GetOrigin()

	sound.Play("ambient/explosions/explode_1.wav", pos, 120, 100)
	util.ScreenShake(pos, 7, 5, 1.5, 2000)

	local eff = EffectData()
	eff:SetOrigin(pos)
	util.Effect("Explosion", eff)
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end
