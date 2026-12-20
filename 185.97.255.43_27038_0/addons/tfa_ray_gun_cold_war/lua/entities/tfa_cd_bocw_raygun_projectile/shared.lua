-- oink.industries
-- lua source: addons/tfa_ray_gun_cold_war/lua/entities/tfa_cd_bocw_raygun_projectile/shared.lua
ENT.Base = "base_entity"
ENT.Type = "anim"

ENT.PrintName = "Raygun Projectile"
ENT.Author	= "Chtidino"

ENT.Spawnable = false

ENT.AutomaticFrameAdvance = false

if CLIENT then
	killicon.Add( "tfa_cd_bocw_raygun_projectile", "models/weapons/chtidino/bocw/c_raygun/icon_raygun_kill.vmt", Color( 255, 255, 255, 255 ) )
end

ENT.ignore_ent = {
	["nz_barricade"] = true,
	["nz_barricade_trigger"] = true,
	["breakable_entry"] = true,
	["drop_perk_bottle"] = true,
	["drop_powerup"] = true,
	["drop_tombstone"] = true,
	["drop_vulture"] = true,
	["invis_damage_wall"] = true,
	["invis_wall"] = true,
	["nz_dropped_weapon"] = true,
	["player_spawns"] = true,
	["wall_block"] = true,
	["wall_block"] = true,
	["nz_spawn_zombie"] = true,
	["nz_spawn_zombie_normal"] = true,
	["nz_spawn_zombie_special"] = true,
}

hook.Add( "EntityTakeDamage", "tfa_cd_bocw_raygun_projectile_prevent_prop_kill", function( target, dmginfo )
	if IsValid(dmginfo:GetInflictor()) and dmginfo:GetInflictor():GetClass() == "tfa_cd_bocw_raygun_projectile" and dmginfo:GetDamageType() == DMG_BLAST and target:IsPlayer() and dmginfo:GetAttacker() == target then
		target:SetVelocity(Vector(0,0,-100))
	end
end )

hook.Add( "ShouldCollide", "tfa_cd_bocw_raygun_projectile_prevent_prop_collide", function( ent1, ent2 )
	
	if IsValid(ent1) and IsValid(ent2) and (ent1:GetClass() == "tfa_cd_bocw_raygun_projectile" or ent2:GetClass() == "tfa_cd_bocw_raygun_projectile") then
		if ent1:GetClass() == "tfa_cd_bocw_raygun_projectile" and (ent1.ignore_ent and ent1.ignore_ent[ent2:GetClass()] or table.IsEmpty(ent2:GetMaterials() or ent2:GetNoDraw())) 
		or ent2:GetClass() == "tfa_cd_bocw_raygun_projectile" and (ent2.ignore_ent and ent2.ignore_ent[ent1:GetClass()] or table.IsEmpty(ent1:GetMaterials() or ent1:GetNoDraw())) then 
			return false
		end
	end

end )
