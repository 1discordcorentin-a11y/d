-- oink.industries
-- lua source: addons/drones_rewrite/lua/effects/dronesrewrite_nuke.lua
AddCSLuaFile()

function EFFECT:Init(data)
	local pos = data:GetOrigin()

	sound.Play("ambient/explosions/explode_4.wav", pos, 100, 100)
	util.ScreenShake(pos, 5, 5, 1, 1000)

	local eff = EffectData()
	eff:SetOrigin(pos)
	eff:SetFlags(0)
	util.Effect("Explosion", eff)
end

function EFFECT:Think()
	return false 
end

function EFFECT:Render()
end
