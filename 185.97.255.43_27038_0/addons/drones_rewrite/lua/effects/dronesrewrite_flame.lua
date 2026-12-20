-- oink.industries
-- lua source: addons/drones_rewrite/lua/effects/dronesrewrite_flame.lua
AddCSLuaFile()

function EFFECT:Init(data)
	local pos = data:GetOrigin()
	local norm = data:GetNormal()
	
	if not pos then return end

	-- Легкий стандартный эффект попадания/искр вместо спама огнем
	local eff = EffectData()
	eff:SetOrigin(pos)
	if norm then eff:SetNormal(norm) end
	eff:SetMagnitude(1)
	eff:SetScale(1)
	util.Effect("cball_bounce", eff)
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end
