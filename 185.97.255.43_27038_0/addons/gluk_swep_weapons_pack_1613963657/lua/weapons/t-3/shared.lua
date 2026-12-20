-- oink.industries
-- lua source: addons/gluk_swep_weapons_pack_1613963657/lua/weapons/t-3/shared.lua
SWEP.Author          = "Killua"
SWEP.PrintName       = "T-3 Vanguard"
SWEP.Category        = "Gluk Weapons"
SWEP.Contact         = "Type:SMG Class:Tesla"
SWEP.Purpose         = ""
SWEP.Instructions    = "LMB to shoot, RMB to zoom"

SWEP.AdminSpawnable  = true
SWEP.AutoSwitchTo    = false
SWEP.Spawnable       = true
SWEP.AutoSwitchFrom  = false
SWEP.FiresUnderwater = false
SWEP.Weight          = 5
SWEP.DrawCrosshair   = true
SWEP.Slot            = 2
SWEP.SlotPos         = 1
SWEP.DrawAmmo        = true
SWEP.ReloadSound     = "weapons/smg1/smg1_reload.wav"
SWEP.Base            = "weapon_base"
SWEP.HoldType        = "rpg"

SWEP.UseHands        = true
SWEP.ViewModelFOV    = 54
SWEP.ViewModel       = "models/weapons/c_smg1.mdl"
SWEP.WorldModel      = "models/weapons/w_smg1.mdl"
SWEP.ViewModelFlip   = false
SWEP.ShowWorldModel  = false

SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_R_Finger1"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(-32.45, -2.733, 0) },
	["ValveBiped.base"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_UpperArm"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0.3, 0), angle = Angle(-5.081, 5.513, 0.583) },
	["ValveBiped.Bip01_L_Finger42"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 61.909, 0) },
	["ValveBiped.Bip01_L_Finger01"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, -24.421, 0) },
	["ValveBiped.Bip01"] = { scale = Vector(0.144, 0.144, 0.144), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Finger0"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(-11.377, -7.797, 33.639) },
	["ValveBiped.Bip01_L_Hand"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(-2.597, -67.633, -84.401) }
}

SWEP.VElements = {
	["3+"] = { type = "Model", model = "models/hunter/misc/roundthing2.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -5.1, 14.25), angle = Angle(0, 180, 5), size = Vector(0.017, 0.017, 0.017), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["handle"] = { type = "Model", model = "models/hunter/blocks/cube025x025x025.mdl", bone = "ValveBiped.base", rel = "", pos = Vector(0, 4.592, -2.178), angle = Angle(0, 0, 4.829), size = Vector(0.101, 0.238, 0.127), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["1+"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -4.6, 5), angle = Angle(-5.023, 90, 0), size = Vector(0.2, 0.2, 0.2), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["trigger"] = { type = "Model", model = "models/hunter/tubes/tube1x1x1.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0.24, -2.162, 2.696), angle = Angle(90, 0, 0), size = Vector(0.035, 0.035, 0.009), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["body+"] = { type = "Model", model = "models/hunter/tubes/tube1x1x1c.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0.2, -3.336, 0.407), angle = Angle(89.962, 4.756, -4.915), size = Vector(0.034, 0.034, 0.009), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["1++++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(-0.301, -3.3, 1.5), angle = Angle(0, -180, 5.022), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body"] = { type = "Model", model = "models/hunter/blocks/cube025x025x025.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -3.826, 7.664), angle = Angle(0, 0, -5.023), size = Vector(0.119, 0.158, 1.266), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["handle+"] = { type = "Model", model = "models/hunter/blocks/cube025x025x025.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -1.744, 0.365), angle = Angle(0, 0, 20.735), size = Vector(0.101, 0.199, 0.127), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["2++"] = { type = "Model", model = "models/hunter/geometric/hex05x1.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -4.5, 5), angle = Angle(5.022, -90, 180), size = Vector(0.016, 0.016, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["1"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -5, 10), angle = Angle(-5.023, 90, 0), size = Vector(0.2, 0.2, 0.2), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["pump"] = { type = "Model", model = "models/props_c17/oildrum001.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -2.8, 5.546), angle = Angle(0, 0, -4.711), size = Vector(0.082, 0.11, 0.187), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["1++++++++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0.3, -3.8, 1.5), angle = Angle(0, 0, -5.023), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["1+++++++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0.3, -3.3, 1.5), angle = Angle(0, 0, -5.023), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["1++++++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(-0.301, -2.8, 1.5), angle = Angle(0, -180, 5.022), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["3"] = { type = "Model", model = "models/items/combine_rifle_ammo01.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -4.5, 14), angle = Angle(0, 0, -5.023), size = Vector(0.189, 0.189, 0.189), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["1+++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -4.1, 0), angle = Angle(-5.023, 90, 0), size = Vector(0.2, 0.2, 0.2), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["2"] = { type = "Model", model = "models/hunter/geometric/hex05x1.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -5.401, 15), angle = Angle(5.022, -90, 180), size = Vector(0.016, 0.016, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["1++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(-0.301, -3.8, 1.5), angle = Angle(0, -180, 5.022), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["1+++++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0.3, -2.8, 1.5), angle = Angle(0, 0, -5.023), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["2+"] = { type = "Model", model = "models/hunter/geometric/hex05x1.mdl", bone = "ValveBiped.base", rel = "handle", pos = Vector(0, -4.981, 10), angle = Angle(5.022, -90, 180), size = Vector(0.016, 0.016, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["3+"] = { type = "Model", model = "models/hunter/misc/roundthing2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -5.1, 14.25), angle = Angle(0, 180, 5), size = Vector(0.017, 0.017, 0.017), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["handle"] = { type = "Model", model = "models/hunter/blocks/cube025x025x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(2.884, 1.003, 0.737), angle = Angle(0, -90.033, -103.711), size = Vector(0.101, 0.238, 0.127), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["1+"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -4.6, 5), angle = Angle(-5.023, 90, 0), size = Vector(0.2, 0.2, 0.2), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["trigger"] = { type = "Model", model = "models/hunter/tubes/tube1x1x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0.24, -2.162, 2.696), angle = Angle(90, 0, 0), size = Vector(0.035, 0.035, 0.009), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["body+"] = { type = "Model", model = "models/hunter/tubes/tube1x1x1c.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0.2, -3.336, 0.407), angle = Angle(89.962, 4.756, -4.915), size = Vector(0.034, 0.034, 0.009), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["1++++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(-0.301, -3.3, 1.5), angle = Angle(0, -180, 5.022), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body"] = { type = "Model", model = "models/hunter/blocks/cube025x025x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -3.826, 7.664), angle = Angle(0, 0, -5.023), size = Vector(0.119, 0.158, 1.266), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["handle+"] = { type = "Model", model = "models/hunter/blocks/cube025x025x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -1.744, 0.365), angle = Angle(0, 0, 20.735), size = Vector(0.101, 0.199, 0.127), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["2++"] = { type = "Model", model = "models/hunter/geometric/hex05x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -4.5, 5), angle = Angle(5.022, -90, 180), size = Vector(0.016, 0.016, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["1"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -5, 10), angle = Angle(-5.023, 90, 0), size = Vector(0.2, 0.2, 0.2), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["pump"] = { type = "Model", model = "models/props_c17/oildrum001.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -3.145, 5.546), angle = Angle(0, 0, -4.711), size = Vector(0.082, 0.082, 0.187), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["1++++++++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0.3, -3.8, 1.5), angle = Angle(0, 0, -5.023), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["1+++++++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0.3, -3.3, 1.5), angle = Angle(0, 0, -5.023), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["1++++++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(-0.301, -2.8, 1.5), angle = Angle(0, -180, 5.022), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["3"] = { type = "Model", model = "models/items/combine_rifle_ammo01.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -4.5, 14), angle = Angle(0, 0, -5.023), size = Vector(0.189, 0.189, 0.189), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["1+++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -4.1, 0), angle = Angle(-5.023, 90, 0), size = Vector(0.2, 0.2, 0.2), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["2"] = { type = "Model", model = "models/hunter/geometric/hex05x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -5.401, 15), angle = Angle(5.022, -90, 180), size = Vector(0.016, 0.016, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} },
	["1++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(-0.301, -3.8, 1.5), angle = Angle(0, -180, 5.022), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["1+++++"] = { type = "Model", model = "models/items/battery.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0.3, -2.8, 1.5), angle = Angle(0, 0, -5.023), size = Vector(0.2, 0.2, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["2+"] = { type = "Model", model = "models/hunter/geometric/hex05x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "handle", pos = Vector(0, -4.981, 10), angle = Angle(5.022, -90, 180), size = Vector(0.016, 0.016, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/grey_chrome", skin = 0, bodygroup = {} }
}

SWEP.Primary.Sound         = Sound("weapons/fx/rics/ric5.wav")
SWEP.Primary.Damage        = 31
SWEP.Primary.TakeAmmo      = 1
SWEP.Primary.ClipSize      = 30
SWEP.Primary.Ammo          = "smg1"
SWEP.Primary.DefaultClip   = 120
SWEP.Primary.Spread        = 0.12
SWEP.Primary.NumberofShots = 1
SWEP.Primary.Automatic     = true
SWEP.Primary.Recoil        = 0.05
SWEP.Primary.Delay         = 0.09
SWEP.Primary.Force         = 1

SWEP.Secondary.ClipSize    = 0
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.IronSightsPos         = Vector(-6.5, -6, 2.3)
SWEP.IronSightsAng         = Vector(0, 0, 0)
local IRONSIGHT_TIME       = 0.1

SWEP.Zoomed                = false
SWEP.NextSecondaryAttack   = 0

function SWEP:ResetZoom()
	self:SetIronsights(false)
	self.Zoomed = false

	local owner = self:GetOwner()
	if SERVER and IsValid(owner) and owner:IsPlayer() then
		owner:SetFOV(0, 0.3)
	end
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	self:ResetZoom()
	return true
end

function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local bullet = {}
	bullet.Num        = self.Primary.NumberofShots
	bullet.Src        = owner:GetShootPos()
	bullet.Dir        = owner:GetAimVector()
	bullet.Spread     = Vector(self.Primary.Spread * 0.1, self.Primary.Spread * 0.1, 0)
	bullet.Tracer     = 1
	bullet.TracerName = "tooltracer"
	bullet.Force      = self.Primary.Force
	bullet.Damage     = self.Primary.Damage
	bullet.AmmoType   = self.Primary.Ammo

	local rnda = self.Primary.Recoil * -1
	local rndb = self.Primary.Recoil * math.random(-1, 1)

	self:ShootEffects()

	owner:FireBullets(bullet)
	self:EmitSound(self.Primary.Sound)

	if IsValid(owner) and owner:IsPlayer() then
		owner:ViewPunch(Angle(rnda, rndb, rnda))
	end

	self:TakePrimaryAmmo(self.Primary.TakeAmmo)

	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:SetNextSecondaryFire(CurTime() + self.Primary.Delay)
end

function SWEP:CheckWeaponsAndAmmo()
	if SERVER then
		timer.Simple(0.01, function()
			if not IsValid(self) then return end
			local owner = self:GetOwner()
			if not IsValid(owner) or not owner:IsPlayer() then return end
			owner:StripWeapon(self.Gun or self:GetClass())
		end)
	end
end

function SWEP:GetViewModelPosition(pos, ang)
	if not self.IronSightsPos then return pos, ang end

	local bIron = self:GetNWBool("Ironsights", false)

	if bIron ~= self.bLastIron then
		self.bLastIron = bIron
		self.fIronTime = CurTime()

		if bIron then
			self.SwayScale = 0.3
			self.BobScale  = 0.1
		else
			self.SwayScale = 1.0
			self.BobScale  = 1.0
		end
	end

	local fIronTime = self.fIronTime or 0

	if not bIron and fIronTime < CurTime() - IRONSIGHT_TIME then
		return pos, ang
	end

	local Mul = 1.0

	if fIronTime > CurTime() - IRONSIGHT_TIME then
		Mul = math.Clamp((CurTime() - fIronTime) / IRONSIGHT_TIME, 0, 1)
		if not bIron then Mul = 1 - Mul end
	end

	local Offset = self.IronSightsPos

	if self.IronSightsAng then
		ang = ang * 1
		ang:RotateAroundAxis(ang:Right(),   self.IronSightsAng.x * Mul)
		ang:RotateAroundAxis(ang:Up(),      self.IronSightsAng.y * Mul)
		ang:RotateAroundAxis(ang:Forward(), self.IronSightsAng.z * Mul)
	end

	local Right   = ang:Right()
	local Up      = ang:Up()
	local Forward = ang:Forward()

	pos = pos + Offset.x * Right * Mul
	pos = pos + Offset.y * Forward * Mul
	pos = pos + Offset.z * Up * Mul

	return pos, ang
end

function SWEP:SetIronsights(b)
	self:SetNWBool("Ironsights", b)
end

function SWEP:SecondaryAttack()
	if not self.IronSightsPos then return end
	if self.NextSecondaryAttack > CurTime() then return end

	local bIronsights = not self:GetNWBool("Ironsights", false)
	self:SetIronsights(bIronsights)

	self.NextSecondaryAttack = CurTime() + 0.3
	self:SetNextSecondaryFire(self.NextSecondaryAttack)

	local owner = self:GetOwner()
	self.Zoomed = bIronsights

	if SERVER and IsValid(owner) and owner:IsPlayer() then
		if self.Zoomed then
			owner:SetFOV(75, 0.3)
		else
			owner:SetFOV(0, 0.3)
		end
	end
end

function SWEP:Reload()
	if self:Clip1() >= self.Primary.ClipSize or self:Ammo1() <= 0 then return end
	if not self:DefaultReload(ACT_VM_RELOAD) then return end

	self:ResetZoom()

	self:EmitSound("weapons/crossbow/reload1.wav", 100, 100, 1, CHAN_ITEM)
	timer.Simple(0.9, function()
		if not IsValid(self) then return end
		self:EmitSound("physics/metal/metal_grenade_impact_hard" .. math.random(1, 2) .. ".wav")
	end)
end

/********************************************************
	SWEP Construction Kit base code
		Created by Clavus
********************************************************/

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)

	if CLIENT then
		self.VElements = table.FullCopy(self.VElements)
		self.WElements = table.FullCopy(self.WElements)
		self.ViewModelBoneMods = table.FullCopy(self.ViewModelBoneMods)

		self:CreateModels(self.VElements)
		self:CreateModels(self.WElements)

		local owner = self:GetOwner()
		if IsValid(owner) and owner:IsPlayer() then
			local vm = owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
			end
		end
	end
end

function SWEP:Holster()
	self:ResetZoom()

	if CLIENT then
		local owner = self:GetOwner()
		if IsValid(owner) and owner:IsPlayer() then
			local vm = owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
			end
		end
	end

	return true
end

function SWEP:OnDrop()
	self:ResetZoom()
end

function SWEP:OnRemove()
	self:Holster()

	if CLIENT then
		if self.VElements then
			for _, v in pairs(self.VElements) do
				if IsValid(v.modelEnt) then
					v.modelEnt:Remove()
				end
			end
		end
		if self.WElements then
			for _, v in pairs(self.WElements) do
				if IsValid(v.modelEnt) then
					v.modelEnt:Remove()
				end
			end
		end
	end
end

if CLIENT then

	SWEP.vRenderOrder = nil
	function SWEP:ViewModelDrawn()
		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:IsPlayer() then return end

		local vm = owner:GetViewModel()
		if not IsValid(vm) then return end

		if not self.VElements then return end

		self:UpdateBonePositions(vm)

		if not self.vRenderOrder then
			self.vRenderOrder = {}

			for k, v in pairs(self.VElements) do
				if v.type == "Model" then
					table.insert(self.vRenderOrder, 1, k)
				elseif v.type == "Sprite" or v.type == "Quad" then
					table.insert(self.vRenderOrder, k)
				end
			end
		end

		for k, name in ipairs(self.vRenderOrder) do
			local v = self.VElements[name]
			if not v then self.vRenderOrder = nil break end
			if v.hide then continue end

			local model = v.modelEnt
			local sprite = v.spriteMaterial

			if not v.bone then continue end

			local pos, ang = self:GetBoneOrientation(self.VElements, v, vm)

			if not pos then continue end

			if v.type == "Model" and IsValid(model) then
				model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z)
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				model:SetAngles(ang)
				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix("RenderMultiply", matrix)

				if v.material == "" then
					model:SetMaterial("")
				elseif model:GetMaterial() ~= v.material then
					model:SetMaterial(v.material)
				end

				if v.skin and v.skin ~= model:GetSkin() then
					model:SetSkin(v.skin)
				end

				if v.bodygroup then
					for bg_k, bg_v in pairs(v.bodygroup) do
						if model:GetBodygroup(bg_k) ~= bg_v then
							model:SetBodygroup(bg_k, bg_v)
						end
					end
				end

				if v.surpresslightning then
					render.SuppressEngineLighting(true)
				end

				render.SetColorModulation(v.color.r / 255, v.color.g / 255, v.color.b / 255)
				render.SetBlend(v.color.a / 255)
				model:DrawModel()
				render.SetBlend(1)
				render.SetColorModulation(1, 1, 1)

				if v.surpresslightning then
					render.SuppressEngineLighting(false)
				end

			elseif v.type == "Sprite" and sprite then
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				render.SetMaterial(sprite)
				render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)

			elseif v.type == "Quad" and v.draw_func then
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				cam.Start3D2D(drawpos, ang, v.size)
					v.draw_func(self)
				cam.End3D2D()
			end
		end
	end

	SWEP.wRenderOrder = nil
	function SWEP:DrawWorldModel()
		if self.ShowWorldModel == nil or self.ShowWorldModel then
			self:DrawModel()
		end

		if not self.WElements then return end

		if not self.wRenderOrder then
			self.wRenderOrder = {}

			for k, v in pairs(self.WElements) do
				if v.type == "Model" then
					table.insert(self.wRenderOrder, 1, k)
				elseif v.type == "Sprite" or v.type == "Quad" then
					table.insert(self.wRenderOrder, k)
				end
			end
		end

		local owner = self:GetOwner()
		local bone_ent = IsValid(owner) and owner or self

		for k, name in pairs(self.wRenderOrder) do
			local v = self.WElements[name]
			if not v then self.wRenderOrder = nil break end
			if v.hide then continue end

			local pos, ang

			if v.bone then
				pos, ang = self:GetBoneOrientation(self.WElements, v, bone_ent)
			else
				pos, ang = self:GetBoneOrientation(self.WElements, v, bone_ent, "ValveBiped.Bip01_R_Hand")
			end

			if not pos then continue end

			local model = v.modelEnt
			local sprite = v.spriteMaterial

			if v.type == "Model" and IsValid(model) then
				model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z)
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				model:SetAngles(ang)
				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix("RenderMultiply", matrix)

				if v.material == "" then
					model:SetMaterial("")
				elseif model:GetMaterial() ~= v.material then
					model:SetMaterial(v.material)
				end

				if v.skin and v.skin ~= model:GetSkin() then
					model:SetSkin(v.skin)
				end

				if v.bodygroup then
					for bg_k, bg_v in pairs(v.bodygroup) do
						if model:GetBodygroup(bg_k) ~= bg_v then
							model:SetBodygroup(bg_k, bg_v)
						end
					end
				end

				if v.surpresslightning then
					render.SuppressEngineLighting(true)
				end

				render.SetColorModulation(v.color.r / 255, v.color.g / 255, v.color.b / 255)
				render.SetBlend(v.color.a / 255)
				model:DrawModel()
				render.SetBlend(1)
				render.SetColorModulation(1, 1, 1)

				if v.surpresslightning then
					render.SuppressEngineLighting(false)
				end

			elseif v.type == "Sprite" and sprite then
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				render.SetMaterial(sprite)
				render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)

			elseif v.type == "Quad" and v.draw_func then
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				cam.Start3D2D(drawpos, ang, v.size)
					v.draw_func(self)
				cam.End3D2D()
			end
		end
	end

	function SWEP:GetBoneOrientation(basetab, tab, ent, bone_override)
		local bone, pos, ang
		if tab.rel and tab.rel ~= "" then
			local v = basetab[tab.rel]
			if not v then return end

			pos, ang = self:GetBoneOrientation(basetab, v, ent)
			if not pos then return end

			pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
			ang:RotateAroundAxis(ang:Up(), v.angle.y)
			ang:RotateAroundAxis(ang:Right(), v.angle.p)
			ang:RotateAroundAxis(ang:Forward(), v.angle.r)
		else
			if not IsValid(ent) then return end
			bone = ent:LookupBone(bone_override or tab.bone)
			if not bone then return end

			pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
			local m = ent:GetBoneMatrix(bone)
			if m then
				pos, ang = m:GetTranslation(), m:GetAngles()
			end

			local owner = self:GetOwner()
			if IsValid(owner) and owner:IsPlayer() and ent == owner:GetViewModel() and self.ViewModelFlip then
				ang.r = -ang.r
			end
		end

		return pos, ang
	end

	function SWEP:CreateModels(tab)
		if not tab then return end

		for k, v in pairs(tab) do
			if v.type == "Model" and v.model and v.model ~= "" and (not IsValid(v.modelEnt) or v.createdModel ~= v.model) and
				string.find(v.model, ".mdl") and file.Exists(v.model, "GAME") then

				if IsValid(v.modelEnt) then
					v.modelEnt:Remove()
				end

				v.modelEnt = ClientsideModel(v.model, RENDER_GROUP_VIEW_MODEL_OPAQUE)
				if IsValid(v.modelEnt) then
					v.modelEnt:SetPos(self:GetPos())
					v.modelEnt:SetAngles(self:GetAngles())
					v.modelEnt:SetParent(self)
					v.modelEnt:SetNoDraw(true)
					v.createdModel = v.model
				else
					v.modelEnt = nil
				end

			elseif v.type == "Sprite" and v.sprite and v.sprite ~= "" and (not v.spriteMaterial or v.createdSprite ~= v.sprite) and
				file.Exists("materials/" .. v.sprite .. ".vmt", "GAME") then

				local name = v.sprite .. "-"
				local params = { ["$basetexture"] = v.sprite }
				local tocheck = { "nocull", "additive", "vertexalpha", "vertexcolor", "ignorez" }
				for i, j in pairs(tocheck) do
					if v[j] then
						params["$" .. j] = 1
						name = name .. "1"
					else
						name = name .. "0"
					end
				end

				v.createdSprite = v.sprite
				v.spriteMaterial = CreateMaterial(name, "UnlitGeneric", params)
			end
		end
	end

	local allbones
	local hasGarryFixedBoneScalingYet = false

	function SWEP:UpdateBonePositions(vm)
		if self.ViewModelBoneMods then
			if not vm:GetBoneCount() then return end

			local loopthrough = self.ViewModelBoneMods
			if not hasGarryFixedBoneScalingYet then
				allbones = {}
				for i = 0, vm:GetBoneCount() do
					local bonename = vm:GetBoneName(i)
					if self.ViewModelBoneMods[bonename] then
						allbones[bonename] = self.ViewModelBoneMods[bonename]
					else
						allbones[bonename] = {
							scale = Vector(1, 1, 1),
							pos = Vector(0, 0, 0),
							angle = Angle(0, 0, 0)
						}
					end
				end

				loopthrough = allbones
			end

			for k, v in pairs(loopthrough) do
				local bone = vm:LookupBone(k)
				if not bone then continue end

				local s = Vector(v.scale.x, v.scale.y, v.scale.z)
				local p = Vector(v.pos.x, v.pos.y, v.pos.z)
				local ms = Vector(1, 1, 1)
				if not hasGarryFixedBoneScalingYet then
					local cur = vm:GetBoneParent(bone)
					while cur >= 0 do
						local pscale = loopthrough[vm:GetBoneName(cur)].scale
						ms = ms * pscale
						cur = vm:GetBoneParent(cur)
					end
				end

				s = s * ms

				if vm:GetManipulateBoneScale(bone) ~= s then
					vm:ManipulateBoneScale(bone, s)
				end
				if vm:GetManipulateBoneAngles(bone) ~= v.angle then
					vm:ManipulateBoneAngles(bone, v.angle)
				end
				if vm:GetManipulateBonePosition(bone) ~= p then
					vm:ManipulateBonePosition(bone, p)
				end
			end
		else
			self:ResetBonePositions(vm)
		end
	end

	function SWEP:ResetBonePositions(vm)
		if not vm:GetBoneCount() then return end
		for i = 0, vm:GetBoneCount() do
			vm:ManipulateBoneScale(i, Vector(1, 1, 1))
			vm:ManipulateBoneAngles(i, Angle(0, 0, 0))
			vm:ManipulateBonePosition(i, Vector(0, 0, 0))
		end
	end

	function table.FullCopy(tab)
		if not tab then return nil end

		local res = {}
		for k, v in pairs(tab) do
			if type(v) == "table" then
				res[k] = table.FullCopy(v)
			elseif type(v) == "Vector" then
				res[k] = Vector(v.x, v.y, v.z)
			elseif type(v) == "Angle" then
				res[k] = Angle(v.p, v.y, v.r)
			else
				res[k] = v
			end
		end

		return res
	end

end
