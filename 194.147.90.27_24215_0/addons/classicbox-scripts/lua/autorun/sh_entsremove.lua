-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/sh_entsremove.lua
local admin_sweps={
["m9k_davy_crockett"]=true,
["m9k_ex41"]=true,
["m9k_m202"]=true,
["m9k_m79gl"]=true,
["m9k_matador"]=true,
["m9k_milkormgl"]=true,
["m9k_nerve_gas"]=true,
["m9k_orbital_strike"]=true,
["m9k_rpg7"]=true
}

hook.Add("PreRegisterSWEP","ClassicBox_Patches",function(swep,class)
if admin_sweps[class]then
 swep.Category="M9K Specialties (Admin)"
end

 if class=="m9k_gun_base"then
 swep.CanShootWhileRunning=true
 elseif class=="m9k_scoped_base"then
 swep.DrawCrosshair=nil
 end
end)

local blacklisted_sents={
["base_edit"]=true,
["lua_run"]=true,
["mediaplayer_spatial_anchor"]=true
}

hook.Add("PlayerSpawnNPC","ClassicBox_Patches",function(ply,npc_type,weapon)
local swep=list.GetForEdit("Weapon")[weapon]
if!swep then return end

 local is_admin=ply:IsAdmin()||game.SinglePlayer()
if(!swep.Spawnable&&!is_admin)||(swep.AdminOnly&&!is_admin)then return false end

 local swep=weapons.Get(swep.ClassName)
if swep&&swep.WorldModel==""&&!is_admin then return false end
 if!gamemode.Call("PlayerSpawnSWEP",ply,weapon,swep)then return false end
end)

hook.Add("PreRegisterSENT","ClassicBox_Patches",function(ent,class)
if blacklisted_sents[class]then
 return false
 end

 if class=="m9k_ammo_nervegas"||class=="m9k_ammo_orbitalstrike"then
 ent.AmmoGiveWeapon=nil
 return
 end

 if class=="edit_fog"then
 hook.Remove("PlayerSpawnedSENT","CopyOverEditFogSettings")
return false
 end

 if class=="edit_sky"then
 hook.Remove("PlayerSpawnedSENT","CopyOverEditSkySettings")
return false
 end

 if class=="edit_sun"then
 hook.Remove("PlayerSpawnedSENT","CopyOverEditSunSettings")
return false
 end

 if class=="ent_gpaint_base"||ent.Base=="ent_gpaint_base"then
 ent.Category="#spawnmenu.category.fun_games"

do
 list.RemoveEntry("ContentCategoryIcons","GPaint")
end

 return
 end

 if CLIENT&&class=="base_tanktracktool"then
 list.Set("ContentCategoryIcons","Tank Track Tool","icon16/tank.png")
return
 end

 if class=="sent_ball"then
 function ent:Use(activator,caller)
self:Remove()

if activator:IsPlayer()then
 activator:SetHealth(math.min(activator:Health()+5,activator:GetMaxHealth()))
activator:SendLua("achievements.EatBall()")
end
 end
















 end
end)

hook.Add("PreRegisterTOOL","RemoveUseless",function(tool,class)
if class=="mediaplayer_mimic"then
 hook.Remove("PostRenderVGUI","MediaPlayerDupe")
hook.Remove("PostRender","MediaPlayerDupe")

return false
 end

 if class=="mediaplayer_spatial"then
 return false
 end
end)
