-- oink.industries
-- lua source: addons/gluk_swep_weapons_pack_1613963657/lua/weapons/c-3/shared.lua
SWEP.Author       = "Killua"
SWEP.PrintName    = "C-3 Spectrum"
SWEP.Category     = "Gluk Weapons"
SWEP.Contact      = "Type:SMG Class:Color"
SWEP.Purpose      = ""
SWEP.Instructions = "LMB to shoot, RBM to zoom"
 
SWEP.AdminSpawnable = true
SWEP.AutoSwitchTo   = false
SWEP.Spawnable      = true
SWEP.AutoSwitchFrom = false
SWEP.FiresUnderwater= false
SWEP.Weight         = 5
SWEP.DrawCrosshair  = true
SWEP.Slot           = 2
SWEP.SlotPos        = 1
SWEP.DrawAmmo       = true
SWEP.ReloadSound    = "weapons/smg1/smg1_reload.wav"
SWEP.base           = "weapon_base"
SWEP.HoldType       = "smg"

SWEP.UseHands = true
SWEP.ViewModelFOV = 60
SWEP.ViewModel = "models/weapons/cstrike/c_smg_tmp.mdl"
SWEP.WorldModel = "models/weapons/w_smg_tmp.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false

SWEP.ViewModelBoneMods = {
	["v_weapon.TMP_Parent"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}
SWEP.VElements = {
	["body+++++++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(0, 3.5, 1), angle = Angle(0, 0, -5.844), size = Vector(0.115, 0.059, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["body+++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(-0.5, 16.2, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(255, 255, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x1to2x2.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(-0.5, 10.5, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(-0.5, 12.399, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(255, 0, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(0.009, 0.5, 0.5), angle = Angle(0, 0, 90), size = Vector(0.129, 0.009, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+"] = { type = "Model", model = "models/props_c17/canister_propane01a.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(-0.5, 8.831, 0), angle = Angle(0, 0, 10.6), size = Vector(0.059, 0.059, 0.119), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["body"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "v_weapon.TMP_Parent", rel = "", pos = Vector(0.699, -4.6, 6), angle = Angle(0, 0, 90), size = Vector(0.119, 0.319, 0.2), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["body++++++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(0.009, 0.5, 2), angle = Angle(0, 0, 90), size = Vector(0.129, 0.009, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(0.009, 0.5, 1.5), angle = Angle(0, 0, 90), size = Vector(0.129, 0.009, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["clip"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "v_weapon.TMP_Clip", rel = "", pos = Vector(0.518, 0, -0.801), angle = Angle(0, 0, -5.844), size = Vector(0.09, 0.25, 0.129), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body++++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(-0.5, 18.1, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(0, 255, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(-0.5, 14.3, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(255, 165, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++++++"] = { type = "Model", model = "models/hunter/tubes/circle2x2.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(-0.5, 24.68, 1.2), angle = Angle(0, 0, -90), size = Vector(0.039, 0.039, 0.039), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/trains/track_beamend", skin = 0, bodygroup = {} },
	["body+++++++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(-0.5, 23.799, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(128, 0, 128, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(0.009, 0.5, 1), angle = Angle(0, 0, 90), size = Vector(0.129, 0.009, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(-0.5, 21.899, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(0, 0, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "v_weapon.TMP_Parent", rel = "body", pos = Vector(-0.5, 20, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(0, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} }
}
SWEP.WElements = {
	["body+++++++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, -0.5, 0), angle = Angle(0, 0, -5.844), size = Vector(0.115, 0.059, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["body+++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 16.2, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(255, 255, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x1to2x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 10.5, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 12.399, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(255, 0, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0.009, 0.5, 0.5), angle = Angle(0, 0, 90), size = Vector(0.129, 0.009, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+"] = { type = "Model", model = "models/props_c17/canister_propane01a.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 9.8, 0), angle = Angle(0, 0, 10.6), size = Vector(0.059, 0.059, 0.119), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["body"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3, 0.2, -4.901), angle = Angle(0, 88, 9.5), size = Vector(0.119, 0.319, 0.2), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/iron_rails", skin = 0, bodygroup = {} },
	["body++++++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0.009, 0.5, 2), angle = Angle(0, 0, 90), size = Vector(0.129, 0.009, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0.009, 0.5, 1.5), angle = Angle(0, 0, 90), size = Vector(0.129, 0.009, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 18.1, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(0, 255, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 14.3, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(255, 165, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++++++"] = { type = "Model", model = "models/hunter/tubes/circle2x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 24.68, 1.2), angle = Angle(0, 0, -90), size = Vector(0.039, 0.039, 0.039), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/trains/track_beamend", skin = 0, bodygroup = {} },
	["body+++++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 20, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(0, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x075x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0.009, 0.5, 1), angle = Angle(0, 0, 90), size = Vector(0.129, 0.009, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 21.899, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(0, 0, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++++++++"] = { type = "Model", model = "models/hunter/tubes/tube4x4x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 23.799, 1.2), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.019), color = Color(128, 0, 128, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} }
}

SWEP.Primary.Sound = Sound("ambient/levels/outland/stalactitehit02.wav") 
SWEP.Primary.Damage = 36
SWEP.Primary.TakeAmmo = 1
SWEP.Primary.ClipSize = 35
SWEP.Primary.Ammo = "smg1"
SWEP.Primary.DefaultClip = 175
SWEP.Primary.Spread = 0.1
SWEP.Primary.NumberofShots = 1
SWEP.Primary.Automatic = true
SWEP.Primary.Recoil = 0.1
SWEP.Primary.Delay = 0.06
SWEP.Primary.Force = 1

 
SWEP.Secondary.ClipSize = 0
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.IronSightsPos = Vector(-4.72, 0, 0.239)
SWEP.IronSightsAng = Vector(-0.292, -0.211, 0)
local IRONSIGHT_TIME = 0.1

SWEP.Zoomed = true


function SWEP:Deploy()
end
 
 function SWEP:Initialize()
	self:SetWeaponHoldType( self.HoldType )
end
 	
function SWEP:PrimaryAttack()
if ( !self:CanPrimaryAttack() ) then return end
local bullet = {}
if (self:Clip1() == 7 or self:Clip1() == 14 or self:Clip1() == 21 or self:Clip1() == 28 or self:Clip1() == 35) then
bullet = {} 
bullet.Num = self.Primary.NumberofShots 
bullet.Src = self.Owner:GetShootPos() 
bullet.Dir = self.Owner:GetAimVector() 
bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
bullet.Tracer = 1
bullet.TracerName = "red_laser"
bullet.Force = self.Primary.Force 
bullet.Damage = self.Primary.Damage 
bullet.AmmoType = self.Primary.Ammo 
end
if (self:Clip1() == 6 or self:Clip1() == 13 or self:Clip1() == 20 or self:Clip1() == 27 or self:Clip1() == 34) then
bullet = {} 
bullet.Num = self.Primary.NumberofShots 
bullet.Src = self.Owner:GetShootPos() 
bullet.Dir = self.Owner:GetAimVector() 
bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
bullet.Tracer = 1
bullet.TracerName = "orange_laser"
bullet.Force = self.Primary.Force 
bullet.Damage = self.Primary.Damage 
bullet.AmmoType = self.Primary.Ammo 
end
if (self:Clip1() == 5 or self:Clip1() == 12 or self:Clip1() == 19 or self:Clip1() == 26 or self:Clip1() == 33) then
bullet = {} 
bullet.Num = self.Primary.NumberofShots 
bullet.Src = self.Owner:GetShootPos() 
bullet.Dir = self.Owner:GetAimVector() 
bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
bullet.Tracer = 1
bullet.TracerName = "yellow_laser"
bullet.Force = self.Primary.Force 
bullet.Damage = self.Primary.Damage 
bullet.AmmoType = self.Primary.Ammo 
end
if (self:Clip1() == 4 or self:Clip1() == 11 or self:Clip1() == 18 or self:Clip1() == 25 or self:Clip1() == 32) then
bullet = {} 
bullet.Num = self.Primary.NumberofShots 
bullet.Src = self.Owner:GetShootPos() 
bullet.Dir = self.Owner:GetAimVector() 
bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
bullet.Tracer = 1
bullet.TracerName = "green_laser"
bullet.Force = self.Primary.Force 
bullet.Damage = self.Primary.Damage 
bullet.AmmoType = self.Primary.Ammo 
end
if (self:Clip1() == 3 or self:Clip1() == 10 or self:Clip1() == 17 or self:Clip1() == 24 or self:Clip1() == 31) then
bullet = {} 
bullet.Num = self.Primary.NumberofShots 
bullet.Src = self.Owner:GetShootPos() 
bullet.Dir = self.Owner:GetAimVector() 
bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
bullet.Tracer = 1
bullet.TracerName = "cyan_laser"
bullet.Force = self.Primary.Force 
bullet.Damage = self.Primary.Damage 
bullet.AmmoType = self.Primary.Ammo 
end
if (self:Clip1() == 2 or self:Clip1() == 9 or self:Clip1() == 16 or self:Clip1() == 23 or self:Clip1() == 30) then
bullet = {} 
bullet.Num = self.Primary.NumberofShots 
bullet.Src = self.Owner:GetShootPos() 
bullet.Dir = self.Owner:GetAimVector() 
bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
bullet.Tracer = 1
bullet.TracerName = "blue_laser"
bullet.Force = self.Primary.Force 
bullet.Damage = self.Primary.Damage 
bullet.AmmoType = self.Primary.Ammo 
end
if (self:Clip1() == 1 or self:Clip1() == 8 or self:Clip1() == 15 or self:Clip1() == 22 or self:Clip1() == 29) then
bullet = {} 
bullet.Num = self.Primary.NumberofShots 
bullet.Src = self.Owner:GetShootPos() 
bullet.Dir = self.Owner:GetAimVector() 
bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
bullet.Tracer = 1
bullet.TracerName = "purple_laser"
bullet.Force = self.Primary.Force 
bullet.Damage = self.Primary.Damage 
bullet.AmmoType = self.Primary.Ammo 
end
local rnda = self.Primary.Recoil * -1 
local rndb = self.Primary.Recoil * math.random(-1, 1) 
 
self:ShootEffects()
 
self.Owner:FireBullets( bullet ) 
self:EmitSound(Sound(self.Primary.Sound)) 
if IsValid(self.Owner) and self.Owner:IsPlayer() then
	self.Owner:ViewPunch( Angle( rnda,rndb,rnda ) ) 
end
self:TakePrimaryAmmo(self.Primary.TakeAmmo) 
 
self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
self:SetNextSecondaryFire( CurTime() + self.Primary.Delay ) 
self:SetHoldType( self.HoldType )
end



function SWEP:CheckWeaponsAndAmmo()
	if SERVER and self.Weapon != nil then 
		local wepClass = self:GetClass()
		timer.Simple(.01, function() if not IsValid(self) then return end 
			if not IsValid(self.Owner) then return end
			if self.Owner:IsPlayer() then
				self.Owner:StripWeapon(wepClass)
			end
		end)	
	end
end

function SWEP:GetViewModelPosition( pos, ang )

	if ( !self.IronSightsPos ) then return pos, ang end

	local bIron = self.Weapon:GetNetworkedBool( "Ironsights" )
	
	if ( bIron != self.bLastIron ) then
	
		self.bLastIron = bIron 
		self.fIronTime = CurTime()
		
		if ( bIron ) then 
			self.SwayScale 	= 0.3
			self.BobScale 	= 0.1
		else 
			self.SwayScale 	= 1.0
			self.BobScale 	= 1.0
		end
	
	end
	
	local fIronTime = self.fIronTime or 0

	if ( !bIron && fIronTime < CurTime() - IRONSIGHT_TIME ) then 
		return pos, ang 
	end
	
	local Mul = 1.0
	
	if ( fIronTime > CurTime() - IRONSIGHT_TIME ) then
	
		Mul = math.Clamp( (CurTime() - fIronTime) / IRONSIGHT_TIME, 0, 1 )
		
		if (!bIron) then Mul = 1 - Mul end
	
	end

	local Offset	= self.IronSightsPos
	
	if ( self.IronSightsAng ) then
	
		ang = ang * 1
		ang:RotateAroundAxis( ang:Right(), 		self.IronSightsAng.x * Mul )
		ang:RotateAroundAxis( ang:Up(), 		self.IronSightsAng.y * Mul )
		ang:RotateAroundAxis( ang:Forward(), 	self.IronSightsAng.z * Mul )
	
	
	end
	
	local Right 	= ang:Right()
	local Up 		= ang:Up()
	local Forward 	= ang:Forward()
	
	

	pos = pos + Offset.x * Right * Mul
	pos = pos + Offset.y * Forward * Mul
	pos = pos + Offset.z * Up * Mul

	return pos, ang
	
end

function SWEP:SetIronsights( b )

	self.Weapon:SetNetworkedBool( "Ironsights", b )

end

SWEP.NextSecondaryAttack = 1



function SWEP:SecondaryAttack()

	if ( !self.IronSightsPos ) then return end
	if ( self.NextSecondaryAttack > CurTime() ) then return end
	
	local bIronsights = !self.Weapon:GetNetworkedBool( "Ironsights", true )
	
	self:SetIronsights( bIronsights )
	
	self.NextSecondaryAttack = CurTime() + 0
	
 	if !self.Zoomed then -- The player is not zoomed in.
		self.Zoomed = true -- Now he is
		if SERVER and IsValid(self.Owner) and self.Owner:IsPlayer() then
			self.Owner:SetFOV( 75, 0.3 ) -- SetFOV is serverside only
		end
	else
		self.Zoomed = false
		if SERVER and IsValid(self.Owner) and self.Owner:IsPlayer() then
			self.Owner:SetFOV( 0, 0.3 ) -- Setting to 0 resets the FOV
		end
	end
end

 
function SWEP:Reload()
	self.Weapon:DefaultReload( ACT_VM_RELOAD )
	// SAGA's edit
	if ( self:Clip1() == self.Primary.ClipSize or self:Ammo1() == 0 ) then return end -- this stops sound spam if we press reload with no ammo or full clip

	self.Weapon:EmitSound( "weapons/pistol/pistol_empty.wav",500, 100, 1, 1 )
	timer.Simple(0.9, function()
		if ( not IsValid( self ) ) then return end
		self.Weapon:EmitSound( "physics/metal/metal_grenade_impact_hard"..math.random( 1,2 )..".wav" )
	end)
end
	


/********************************************************
	SWEP Construction Kit base code
		Created by Clavus
	Available for public use, thread at:
	   facepunch.com/threads/1032378
	   
	   
	DESCRIPTION:
		This script is meant for experienced scripters 
		that KNOW WHAT THEY ARE DOING. Don't come to me 
		with basic Lua questions.
		
		Just copy into your SWEP or SWEP base of choice
		and merge with your own code.
		
		The SWEP.VElements, SWEP.WElements and
		SWEP.ViewModelBoneMods tables are all optional
		and only have to be visible to the client.
********************************************************/

function SWEP:Initialize()

	// other initialize code goes here

	if CLIENT then
		
		self:SetWeaponHoldType( self.HoldType )	
		// Create a new table for every weapon instance
		self.VElements = table.FullCopy( self.VElements )
		self.WElements = table.FullCopy( self.WElements )
		self.ViewModelBoneMods = table.FullCopy( self.ViewModelBoneMods )

		self:CreateModels(self.VElements) // create viewmodels
		self:CreateModels(self.WElements) // create worldmodels
		
		// init view model bone build function
		if IsValid(self.Owner) then
			local vm = self.Owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
				
				--[[// Init viewmodel visibility
				if (self.ShowViewModel == nil or self.ShowViewModel) then
					vm:SetColor(Color(255,255,255,255))
				else
					// we set the alpha to 1 instead of 0 because else ViewModelDrawn stops being called
					vm:SetColor(Color(255,255,255,1))
					// ^ stopped working in GMod 13 because you have to do Entity:SetRenderMode(1) for translucency to kick in
					// however for some reason the view model resets to render mode 0 every frame so we just apply a debug material to prevent it from drawing
					vm:SetMaterial("Debug/hsv")			
				end]]--
			end
		end
		
	end

end

function SWEP:Holster()
	
	if CLIENT and IsValid(self.Owner) then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end
	
	return true
end

function SWEP:OnRemove()
	self:Holster()
end

if CLIENT then

	SWEP.vRenderOrder = nil
	function SWEP:ViewModelDrawn()
		
		local vm = self.Owner:GetViewModel()
		if !IsValid(vm) then return end
		
		if (!self.VElements) then return end
		
		self:UpdateBonePositions(vm)

		if (!self.vRenderOrder) then
			
			// we build a render order because sprites need to be drawn after models
			self.vRenderOrder = {}

			for k, v in pairs( self.VElements ) do
				if (v.type == "Model") then
					table.insert(self.vRenderOrder, 1, k)
				elseif (v.type == "Sprite" or v.type == "Quad") then
					table.insert(self.vRenderOrder, k)
				end
			end
			
		end

		for k, name in ipairs( self.vRenderOrder ) do
		
			local v = self.VElements[name]
			if (!v) then self.vRenderOrder = nil break end
			if (v.hide) then continue end
			
			local model = v.modelEnt
			local sprite = v.spriteMaterial
			
			if (!v.bone) then continue end
			
			local pos, ang = self:GetBoneOrientation( self.VElements, v, vm )
			
			if (!pos) then continue end
			
			if (v.type == "Model" and IsValid(model)) then

				model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z )
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				model:SetAngles(ang)
				//model:SetModelScale(v.size)
				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix( "RenderMultiply", matrix )
				
				if (v.material == "") then
					model:SetMaterial("")
				elseif (model:GetMaterial() != v.material) then
					model:SetMaterial( v.material )
				end
				
				if (v.skin and v.skin != model:GetSkin()) then
					model:SetSkin(v.skin)
				end
				
				if (v.bodygroup) then
					for k, v in pairs( v.bodygroup ) do
						if (model:GetBodygroup(k) != v) then
							model:SetBodygroup(k, v)
						end
					end
				end
				
				if (v.surpresslightning) then
					render.SuppressEngineLighting(true)
				end
				
				render.SetColorModulation(v.color.r/255, v.color.g/255, v.color.b/255)
				render.SetBlend(v.color.a/255)
				model:DrawModel()
				render.SetBlend(1)
				render.SetColorModulation(1, 1, 1)
				
				if (v.surpresslightning) then
					render.SuppressEngineLighting(false)
				end
				
			elseif (v.type == "Sprite" and sprite) then
				
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				render.SetMaterial(sprite)
				render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)
				
			elseif (v.type == "Quad" and v.draw_func) then
				
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)
				
				cam.Start3D2D(drawpos, ang, v.size)
					v.draw_func( self )
				cam.End3D2D()

			end
			
		end
		
	end

	SWEP.wRenderOrder = nil
	function SWEP:DrawWorldModel()
		
		if (self.ShowWorldModel == nil or self.ShowWorldModel) then
			self:DrawModel()
		end
		
		if (!self.WElements) then return end
		
		if (!self.wRenderOrder) then

			self.wRenderOrder = {}

			for k, v in pairs( self.WElements ) do
				if (v.type == "Model") then
					table.insert(self.wRenderOrder, 1, k)
				elseif (v.type == "Sprite" or v.type == "Quad") then
					table.insert(self.wRenderOrder, k)
				end
			end

		end
		
		local bone_ent
		if (IsValid(self.Owner)) then
			bone_ent = self.Owner
		else
			// when the weapon is dropped
			bone_ent = self
		end
		
		for k, name in pairs( self.wRenderOrder ) do
		
			local v = self.WElements[name]
			if (!v) then self.wRenderOrder = nil break end
			if (v.hide) then continue end
			
			local pos, ang
			
			if (v.bone) then
				pos, ang = self:GetBoneOrientation( self.WElements, v, bone_ent )
			else
				pos, ang = self:GetBoneOrientation( self.WElements, v, bone_ent, "ValveBiped.Bip01_R_Hand" )
			end
			
			if (!pos) then continue end
			
			local model = v.modelEnt
			local sprite = v.spriteMaterial
			
			if (v.type == "Model" and IsValid(model)) then

				model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z )
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				model:SetAngles(ang)
				//model:SetModelScale(v.size)
				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix( "RenderMultiply", matrix )
				
				if (v.material == "") then
					model:SetMaterial("")
				elseif (model:GetMaterial() != v.material) then
					model:SetMaterial( v.material )
				end
				
				if (v.skin and v.skin != model:GetSkin()) then
					model:SetSkin(v.skin)
				end
				
				if (v.bodygroup) then
					for k, v in pairs( v.bodygroup ) do
						if (model:GetBodygroup(k) != v) then
							model:SetBodygroup(k, v)
						end
					end
				end
				
				if (v.surpresslightning) then
					render.SuppressEngineLighting(true)
				end
				
				render.SetColorModulation(v.color.r/255, v.color.g/255, v.color.b/255)
				render.SetBlend(v.color.a/255)
				model:DrawModel()
				render.SetBlend(1)
				render.SetColorModulation(1, 1, 1)
				
				if (v.surpresslightning) then
					render.SuppressEngineLighting(false)
				end
				
			elseif (v.type == "Sprite" and sprite) then
				
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				render.SetMaterial(sprite)
				render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)
				
			elseif (v.type == "Quad" and v.draw_func) then
				
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)
				
				cam.Start3D2D(drawpos, ang, v.size)
					v.draw_func( self )
				cam.End3D2D()

			end
			
		end
		
	end

	function SWEP:GetBoneOrientation( basetab, tab, ent, bone_override )
		
		local bone, pos, ang
		if (tab.rel and tab.rel != "") then
			
			local v = basetab[tab.rel]
			
			if (!v) then return end
			
			// Technically, if there exists an element with the same name as a bone
			// you can get in an infinite loop. Let's just hope nobody's that stupid.
			pos, ang = self:GetBoneOrientation( basetab, v, ent )
			
			if (!pos) then return end
			
			pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
			ang:RotateAroundAxis(ang:Up(), v.angle.y)
			ang:RotateAroundAxis(ang:Right(), v.angle.p)
			ang:RotateAroundAxis(ang:Forward(), v.angle.r)
				
		else
		
			bone = ent:LookupBone(bone_override or tab.bone)

			if (!bone) then return end
			
			pos, ang = Vector(0,0,0), Angle(0,0,0)
			local m = ent:GetBoneMatrix(bone)
			if (m) then
				pos, ang = m:GetTranslation(), m:GetAngles()
			end
			
			if (IsValid(self.Owner) and self.Owner:IsPlayer() and 
				ent == self.Owner:GetViewModel() and self.ViewModelFlip) then
				ang.r = -ang.r // Fixes mirrored models
			end
		
		end
		
		return pos, ang
	end

	function SWEP:CreateModels( tab )

		if (!tab) then return end

		// Create the clientside models here because Garry says we can't do it in the render hook
		for k, v in pairs( tab ) do
			if (v.type == "Model" and v.model and v.model != "" and (!IsValid(v.modelEnt) or v.createdModel != v.model) and 
					string.find(v.model, ".mdl") and file.Exists (v.model, "GAME") ) then
				
				v.modelEnt = ClientsideModel(v.model, RENDER_GROUP_VIEW_MODEL_OPAQUE)
				if (IsValid(v.modelEnt)) then
					v.modelEnt:SetPos(self:GetPos())
					v.modelEnt:SetAngles(self:GetAngles())
					v.modelEnt:SetParent(self)
					v.modelEnt:SetNoDraw(true)
					v.createdModel = v.model
				else
					v.modelEnt = nil
				end
				
			elseif (v.type == "Sprite" and v.sprite and v.sprite != "" and (!v.spriteMaterial or v.createdSprite != v.sprite) 
				and file.Exists ("materials/"..v.sprite..".vmt", "GAME")) then
				
				local name = v.sprite.."-"
				local params = { ["$basetexture"] = v.sprite }
				// make sure we create a unique name based on the selected options
				local tocheck = { "nocull", "additive", "vertexalpha", "vertexcolor", "ignorez" }
				for i, j in pairs( tocheck ) do
					if (v[j]) then
						params["$"..j] = 1
						name = name.."1"
					else
						name = name.."0"
					end
				end

				v.createdSprite = v.sprite
				v.spriteMaterial = CreateMaterial(name,"UnlitGeneric",params)
				
			end
		end
		
	end
	
	local allbones
	local hasGarryFixedBoneScalingYet = false

	function SWEP:UpdateBonePositions(vm)
		
		if self.ViewModelBoneMods then
			
			if (!vm:GetBoneCount()) then return end
			
			// !! WORKAROUND !! //
			// We need to check all model names :/
			local loopthrough = self.ViewModelBoneMods
			if (!hasGarryFixedBoneScalingYet) then
				allbones = {}
				for i=0, vm:GetBoneCount() do
					local bonename = vm:GetBoneName(i)
					if (self.ViewModelBoneMods[bonename]) then 
						allbones[bonename] = self.ViewModelBoneMods[bonename]
					else
						allbones[bonename] = { 
							scale = Vector(1,1,1),
							pos = Vector(0,0,0),
							angle = Angle(0,0,0)
						}
					end
				end
				
				loopthrough = allbones
			end
			// !! ----------- !! //
			
			for k, v in pairs( loopthrough ) do
				local bone = vm:LookupBone(k)
				if (!bone) then continue end
				
				// !! WORKAROUND !! //
				local s = Vector(v.scale.x,v.scale.y,v.scale.z)
				local p = Vector(v.pos.x,v.pos.y,v.pos.z)
				local ms = Vector(1,1,1)
				if (!hasGarryFixedBoneScalingYet) then
					local cur = vm:GetBoneParent(bone)
					while(cur >= 0) do
						local pscale = loopthrough[vm:GetBoneName(cur)].scale
						ms = ms * pscale
						cur = vm:GetBoneParent(cur)
					end
				end
				
				s = s * ms
				// !! ----------- !! //
				
				if vm:GetManipulateBoneScale(bone) != s then
					vm:ManipulateBoneScale( bone, s )
				end
				if vm:GetManipulateBoneAngles(bone) != v.angle then
					vm:ManipulateBoneAngles( bone, v.angle )
				end
				if vm:GetManipulateBonePosition(bone) != p then
					vm:ManipulateBonePosition( bone, p )
				end
			end
		else
			self:ResetBonePositions(vm)
		end
		   
	end
	 
	function SWEP:ResetBonePositions(vm)
		
		if (!vm:GetBoneCount()) then return end
		for i=0, vm:GetBoneCount() do
			vm:ManipulateBoneScale( i, Vector(1, 1, 1) )
			vm:ManipulateBoneAngles( i, Angle(0, 0, 0) )
			vm:ManipulateBonePosition( i, Vector(0, 0, 0) )
		end
		
	end

	/**************************
		Global utility code
	**************************/

	// Fully copies the table, meaning all tables inside this table are copied too and so on (normal table.Copy copies only their reference).
	// Does not copy entities of course, only copies their reference.
	// WARNING: do not use on tables that contain themselves somewhere down the line or you'll get an infinite loop
	function table.FullCopy( tab )

		if (!tab) then return nil end
		
		local res = {}
		for k, v in pairs( tab ) do
			if (type(v) == "table") then
				res[k] = table.FullCopy(v) // recursion ho!
			elseif (type(v) == "Vector") then
				res[k] = Vector(v.x, v.y, v.z)
			elseif (type(v) == "Angle") then
				res[k] = Angle(v.p, v.y, v.r)
			else
				res[k] = v
			end
		end
		
		return res
		
	end
	
end
