-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_ziptied.lua
AddCSLuaFile()

SWEP.WorldModel = ""
SWEP.ViewModel = ""
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ''

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ''

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

function SWEP:Initialize()
	self:SetHoldType('duel')
	self.CreatedTime = CurTime()
	self.LastPerc = 0
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:DrawHUD()
	if (self.Owner:GetNetVar('ZiptieCutting') != nil) then return end
	rp.ui.DrawCenteredProgress("Связан!")
	-- if (CurTime() < self.CreatedTime + 120) then
	-- 	local tleft = math.max(self.CreatedTime + 120 - CurTime(), 0)
	-- 	local min = math.floor(tleft / 60)
	-- 	local sec = math.floor(tleft - (min * 60))
	-- 	min = "0" .. min
	-- 	if (sec < 10) then sec = "0" .. sec end
	-- 	tleft = min .. ":" .. sec
	--
	-- 	rp.ui.DrawCenteredProgress("Связан! Освобождение через: " ..  tleft)
	-- end
end

-- function SWEP:Think()
-- 	if (CLIENT) then return end
--
-- 	local pl = self.Owner
-- 	-- if (pl.ZiptieTime < CurTime() - rp.cfg.ZiptieStruggleTime and !pl:GetStruggle("Ziptie")) then
-- 	-- 	pl:StartStruggle("Ziptie")
-- 	if (pl.ZiptieTime < CurTime() - 120) then
-- 		pl:RemoveZiptie()
-- 		hook.Call('playerBrokeZipties', nil, pl)
-- 	end
-- end

-- net('rp.ZiptieStruggleReset', function(len)
-- 	local newTime = net.ReadFloat()

-- 	local wep = LocalPlayer():GetActiveWeapon()
-- 	if (IsValid(wep) and wep:GetClass() == 'weapon_ziptied') then
-- 		wep.CreatedTime = newTime
-- 	end
-- end)

