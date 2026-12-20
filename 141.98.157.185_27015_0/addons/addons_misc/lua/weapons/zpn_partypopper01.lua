-- oink.industries
-- lua source: addons/addons_misc/lua/weapons/zpn_partypopper01.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

AddCSLuaFile()

include("sh_zpn_config_main.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

DEFINE_BASECLASS("zpn_partypopper")

SWEP.Base = "zpn_partypopper"
SWEP.PrintName = "Pumpkin Slayer" // The name of your SWEP
SWEP.Category = "Zeros PumpkinNight"
SWEP.ViewModelFOV = 90
SWEP.ViewModel = "models/zerochain/props_pumpkinnight/zpn_partypopper_vm.mdl"
SWEP.WorldModel = "models/zerochain/props_pumpkinnight/zpn_partypopper.mdl"
SWEP.AdminSpawnable = true
SWEP.Spawnable = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

SWEP.PartyPopperID = 2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

if CLIENT then
	SWEP.WepSelectIcon = surface.GetTextureID("zerochain/zpn/vgui/zpn_swep_partypopper01")
    SWEP.BounceWeaponIcon = false
end

