-- oink.industries
-- lua source: addons/drones_rewrite/lua/effects/dronesrewrite_rockboom.lua
AddCSLuaFile()

function EFFECT:Init(data)
	local pos = data:GetOrigin()

	-- Звук разлетающихся камней
	sound.Play("physics/concrete/boulder_impact_hard1.wav", pos, 100, 100)

	-- Стандартный мощный взрыв
	local eff = EffectData()
	eff:SetOrigin(pos)
	util.Effect("HelicopterMegaBomb", eff) 
end

function EFFECT:Think()
	return false 
end

function EFFECT:Render()
end
