-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/weapons/zmlab_extractor/cl_init.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/

include("shared.lua")
SWEP.PrintName = "Meth Extractor" -- The name of your SWEP
SWEP.Slot = 1
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true -- Do you want the SWEP to have a crosshair?

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

local vmAnims = {ACT_VM_HITCENTER, ACT_VM_HITKILL}

function SWEP:SecondaryAttack()
	self:SendWeaponAnim(vmAnims[math.random(#vmAnims)])
	self.Owner:SetAnimation(PLAYER_ATTACK1)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f6244d299fb5b9238406aecb708c65decf8a9547f8074bf76fd4ec2ecf678467

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

--Tells the script what to do when the player "Initializes" the SWEP.
function SWEP:Equip()
	self:SendWeaponAnim(ACT_VM_DRAW) -- View model animation
	self.Owner:SetAnimation(PLAYER_IDLE) -- 3rd Person Animation
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

