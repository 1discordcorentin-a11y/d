-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/climb_swep2/shared.lua
SWEP.Author              = "Wilton"
SWEP.Contact             = ""
SWEP.Purpose             = "Climb walls, wall jump, avoid fall damage or gain mad speed."
SWEP.Instructions        = "You can reset jumps by doing wide strafes but keep your eyes on the wall you are climbing, when strafing make sure you press mouse 1. You should only need to jump once to get yourself initially off the ground. Right click to grab ledges."
SWEP.Category = "Roast's SWEPs"

SWEP.Spawnable                  = true
SWEP.AdminSpawnable             = false

SWEP.ViewModel                  = ""
SWEP.HoldType                   = "normal"

SWEP.Primary.ClipSize           = 1
SWEP.Primary.DefaultClip        = 1
SWEP.Primary.Automatic          = false
SWEP.Primary.Ammo               = "none"

SWEP.Secondary.ClipSize         = -1
SWEP.Secondary.DefaultClip      = -1
SWEP.Secondary.Automatic        = true
SWEP.Secondary.Ammo             = "none"

nw.Register "climbJumps"
	:Write(net.WriteUInt, 3)
	:Read(net.ReadUInt, 3)
    :SetLocalPlayer()
