-- oink.industries
-- lua source: addons/homelander_swep_2831533127/lua/weapons/sm_weapon_homelander.lua
AddCSLuaFile()

SWEP.Base = "sm_weapon_homelander_base"
SWEP.PrintName = "Homelander's Powers (Laser + Flight)"
SWEP.Category = "ARR - The Boys"
SWEP.Purpose = "You guys are the real heroes!"
SWEP.Instructions = "Double Jump to Fly. Hold Left-Click to fire lasers. Right-click to change laser strength."

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.HL_HasLasers = true
SWEP.HL_HasFlight = true
SWEP.HL_HasDurability = false

if CLIENT then
    SWEP.WepSelectIcon = surface.GetTextureID("weapons/sm_weapon_homelander")
end
