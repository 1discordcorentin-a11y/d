-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/entries/sh_pp_weapon_gasmask.lua
if SERVER then AddCSLuaFile("pp/events/modules/events/entries/sh_pp_weapon_gasmask.lua") end
PPWeaponGasMask=PPWeaponGasMask or {}
local G=PPWeaponGasMask
G.Classes={arc9_cod2019_gas=true,m9k_released_poison=true,m9k_poison_parent=true}
-- Le fantassin VJ peut avoir un sang désactivé sans être un automate.
-- Garder les immunités explicites et les véhicules hors des effets respiratoires.
function G.Breathes(ent)
	if ent.Immune_Toxic or ent.IsVJBaseSNPC_Tank then return false end
	local blood = ent:GetBloodColor()
	if blood == BLOOD_COLOR_MECH then return false end
	if ent:IsPlayer() or ent.IsVJBaseSNPC_Human then return true end

	return blood ~= DONT_BLEED or ent.IsVJBaseSNPC and ent.BloodColor ~= false
end

function G.Protected(p)
    return PPMiniEvents and PPMiniEvents.HasGasMask and PPMiniEvents.HasGasMask(p)==true
end
function G.IsGasDamage(dmg)
    local inf=dmg:GetInflictor()
    if not IsValid(inf) then return false end

    if inf:GetClass()=="m9k_released_poison" then return true end
    if inf:GetClass()=="arc9_cod2019_gas" then return dmg:IsDamageType(DMG_NERVEGAS) end
    local m9kToxic=dmg:IsDamageType(DMG_NERVEGAS) or dmg:IsDamageType(DMG_RADIATION)
    if inf:GetClass()=="m9k_poison_parent" then return m9kToxic end
    local parent=inf:GetParent()
    return inf:GetClass()=="point_hurt" and IsValid(parent)

        and parent:GetClass()=="m9k_poison_parent" and m9kToxic
end
if SERVER then
    hook.Add("EntityTakeDamage","PP.GasMask.WeaponGas",function(p,dmg)
        if G.IsGasDamage(dmg) and G.Protected(p) then dmg:SetDamage(0) return true end
    end)
end

return true

