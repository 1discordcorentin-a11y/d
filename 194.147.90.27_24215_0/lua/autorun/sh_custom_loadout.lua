-- oink.industries
-- lua source: lua/autorun/sh_custom_loadout.lua





CreateConVar(
"custom_loadout_max_items",
"40",
bit.bor(FCVAR_ARCHIVE,FCVAR_REPLICATED,FCVAR_NOTIFY),
"Limits how many weapons a single loadout can have.",
0,100
)

CreateConVar(
"custom_loadout_primary_limit",
"5000",
bit.bor(FCVAR_ARCHIVE,FCVAR_REPLICATED,FCVAR_NOTIFY),
"Limits how much primary ammo is given to players.",
0,9999
)

CreateConVar(
"custom_loadout_secondary_limit",
"50",
bit.bor(FCVAR_ARCHIVE,FCVAR_REPLICATED,FCVAR_NOTIFY),
"Limits how much secondary ammo is given to players.",
0,9999
)

CLoadout={}

function CLoadout.PrintF(str,...)
MsgC(Color(255,94,0),"[Custom Loadout] ",Color(255,255,255),string.format(str,...),"\n")
end

function CLoadout:GetWeaponLimit()
if game.SinglePlayer()then return 200 end

 local cvarWeaponLimit=GetConVar("custom_loadout_max_items")

return cvarWeaponLimit&&cvarWeaponLimit:GetInt()||40
end

function CLoadout:IsBlacklisted(ply,class)
local blacklisted=hook.Run("CustomLoadout.IsWeaponBlacklisted",ply,class)
if tobool(blacklisted)then return true end


 if URS&&URS.Check then
 return URS.Check(ply,"swep",class)==false
 end


 if WUMA then




 if CLIENT&&WUMA.HasRestriction then
 return WUMA.HasRestriction(ply:GetUserGroup(),"swep",class)
end
 end

 return false
end











 do
 require("styled_theme_utils")

include("custom_loadout/cl_main.lua")
include("custom_loadout/cl_weapon_icon.lua")
include("custom_loadout/cl_ui.lua")
end
