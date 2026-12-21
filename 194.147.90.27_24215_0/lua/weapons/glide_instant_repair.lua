-- oink.industries
-- lua source: lua/weapons/glide_instant_repair.lua
SWEP.Base="glide_repair"

SWEP.PrintName="#glide.swep.instant_repair"
SWEP.Instructions="#glide.swep.repair.desc"
SWEP.Author="StyledStrike"
SWEP.Category="Glide"

SWEP.Slot=0
SWEP.Spawnable=true
SWEP.AdminOnly=true

 do
 SWEP.WepSelectIcon=surface.GetTextureID("glide/vgui/glide_repair_wrench_icon")
SWEP.IconOverride="glide/vgui/glide_repair_wrench_admin.png"
end

function SWEP:PrimaryAttack()
local user=self:GetOwner()
if!IsValid(user)then return end

 self:SetNextPrimaryFire(CurTime()+0.1)

do return end






























end
