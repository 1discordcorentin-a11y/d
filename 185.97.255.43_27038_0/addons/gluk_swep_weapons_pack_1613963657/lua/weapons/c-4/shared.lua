-- oink.industries
-- lua source: addons/gluk_swep_weapons_pack_1613963657/lua/weapons/c-4/shared.lua
SWEP.Author       = "Killua"
SWEP.PrintName    = "C-4 Rainbow"
SWEP.Category     = "Gluk Weapons"
SWEP.Contact      = "Type:Assault rifle Class:Color"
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
SWEP.ViewModel = "models/weapons/cstrike/c_snip_g3sg1.mdl"
SWEP.WorldModel = "models/weapons/w_snip_g3sg1.mdl"
SWEP.ViewModelFlip  = false
SWEP.ShowWorldModel = false

SWEP.ViewModelBoneMods = {
	["v_weapon.g3sg1_Parent"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}
SWEP.VElements = {
	["body+++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-1.18, 16.2, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(0, 255, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x2x025.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-0.5, -9.851, 2), angle = Angle(0, 0, 90), size = Vector(0.079, 0.025, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/middle", skin = 0, bodygroup = {} },
	["body+++++++++++"] = { type = "Model", model = "models/props_c17/oildrum001.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-1, -9.87, 1.2), angle = Angle(0, 0, 90), size = Vector(0.079, 0.079, 0.18), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/middle", skin = 0, bodygroup = {} },
	["body+++++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-1.18, 21, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(0, 0, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-1.18, 11.399, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(255, 120, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-1.18, 18.6, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(0, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-1.18, 13.8, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(255, 255, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++++++"] = { type = "Model", model = "models/props_c17/oildrum001.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-1, -9.87, 3.9), angle = Angle(0, 0, 111.039), size = Vector(0.079, 0.079, 0.18), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/middle", skin = 0, bodygroup = {} },
	["body+"] = { type = "Model", model = "models/hunter/blocks/cube025x150x025.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-0.5, 0, 5), angle = Angle(0, 0, 68.96), size = Vector(0.09, 0.1, 0.15), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/officewindow_1-1", skin = 0, bodygroup = {} },
	["clip"] = { type = "Model", model = "models/hunter/blocks/cube025x150x025.mdl", bone = "v_weapon.g3sg1_Clip", rel = "", pos = Vector(0, -1, -1.201), angle = Angle(0, 0, 6), size = Vector(0.079, 0.1, 0.239), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/officewindow_1-1", skin = 0, bodygroup = {} },
	["body+++++++++"] = { type = "Model", model = "models/hunter/triangles/trapezium3x3x1a.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-1.121, 6, -0.301), angle = Angle(180, 180, 0), size = Vector(0.016, 0.125, 0.014), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/officewindow_1-1", skin = 0, bodygroup = {} },
	["body"] = { type = "Model", model = "models/hunter/blocks/cube025x150x025.mdl", bone = "v_weapon.g3sg1_Parent", rel = "", pos = Vector(1.1, -6, 1.7), angle = Angle(0, 0, 90), size = Vector(0.189, 0.17, 0.189), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/officewindow_1-1", skin = 0, bodygroup = {} },
	["body++++++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-1.18, 23.399, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(140, 0, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "v_weapon.g3sg1_Parent", rel = "body", pos = Vector(-1.18, 9, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(255, 0, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} }
}
SWEP.WElements = {
	["body+++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1.18, 16.2, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(0, 255, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1.18, 9, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(255, 0, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+"] = { type = "Model", model = "models/hunter/blocks/cube025x150x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, 0, 5), angle = Angle(0, 0, 68.96), size = Vector(0.09, 0.1, 0.15), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/officewindow_1-1", skin = 0, bodygroup = {} },
	["body+++++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1.18, 21, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(0, 0, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1.18, 11.399, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(255, 120, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1.18, 18.6, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(0, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body+++++++++++"] = { type = "Model", model = "models/props_c17/oildrum001.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1, -9.87, 1.2), angle = Angle(0, 0, 90), size = Vector(0.079, 0.079, 0.18), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/middle", skin = 0, bodygroup = {} },
	["body"] = { type = "Model", model = "models/hunter/blocks/cube025x150x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(1, -0.5, -4), angle = Angle(0, 89.8, 9), size = Vector(0.189, 0.17, 0.189), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/officewindow_1-1", skin = 0, bodygroup = {} },
	["body++++++++++"] = { type = "Model", model = "models/props_c17/oildrum001.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1, -9.87, 3.9), angle = Angle(0, 0, 111.039), size = Vector(0.079, 0.079, 0.18), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/middle", skin = 0, bodygroup = {} },
	["body+++++++++"] = { type = "Model", model = "models/hunter/triangles/trapezium3x3x1a.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1.121, 6, -0.301), angle = Angle(180, 180, 0), size = Vector(0.016, 0.125, 0.014), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/officewindow_1-1", skin = 0, bodygroup = {} },
	["clip"] = { type = "Model", model = "models/hunter/blocks/cube025x150x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1.5, 6, 5), angle = Angle(12.857, 90, 90), size = Vector(0.2, 0.09, 0.09), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/officewindow_1-1", skin = 0, bodygroup = {} },
	["body++++++++++++"] = { type = "Model", model = "models/hunter/blocks/cube025x2x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-0.5, -9.851, 2), angle = Angle(0, 0, 90), size = Vector(0.079, 0.025, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/middle", skin = 0, bodygroup = {} },
	["body++++++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1.18, 23.399, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(140, 0, 255, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} },
	["body++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(-1.18, 13.8, 1), angle = Angle(0, 0, 90), size = Vector(0.05, 0.07, 0.025), color = Color(255, 255, 0, 255), surpresslightning = false, material = "phoenix_storms/fender_white", skin = 0, bodygroup = {} }
}

SWEP.Primary.Sound = Sound("ambient/levels/outland/stalactitehit03.wav") 
SWEP.Primary.Damage = 44
SWEP.Primary.TakeAmmo = 1
SWEP.Primary.ClipSize = 28
SWEP.Primary.Ammo = "smg1"
SWEP.Primary.DefaultClip = 140
SWEP.Primary.Spread = 0.06
SWEP.Primary.NumberofShots = 1
SWEP.Primary.Automatic = true
SWEP.Primary.Recoil = 0.1
SWEP.Primary.Delay = 0.12
SWEP.Primary.Force = 1

SWEP.Secondary.ClipSize = 0
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.IronSightsPos = Vector(-3, 0, 0.239)
SWEP.IronSightsAng = Vector(-0.292, -0.211, 0)
local IRONSIGHT_TIME = 0.1

SWEP.Zoomed = true

function SWEP:Deploy()
end
 
function SWEP:Initialize()
	self:SetWeaponHoldType( self.HoldType )
end
 	
function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end
	
	local clip = self:Clip1()
	local tracerColor = clip % 7
	local tracerName = "red_laser"
	
	if tracerColor == 6 then tracerName = "orange_laser"
	elseif tracerColor == 5 then tracerName = "yellow_laser"
	elseif tracerColor == 4 then tracerName = "green_laser"
	elseif tracerColor == 3 then tracerName = "cyan_laser"
	elseif tracerColor == 2 then tracerName = "blue_laser"
	elseif tracerColor == 1 then tracerName = "purple_laser"
	end

	local bullet = {
		Num = self.Primary.NumberofShots,
		Src = self.Owner:GetShootPos(),
		Dir = self.Owner:GetAimVector(),
		Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0),
		Tracer = 1,
		TracerName = tracerName,
		Force = self.Primary.Force,
		Damage = self.Primary.Damage,
		AmmoType = self.Primary.Ammo
	}

	local rnda = self.Primary.Recoil * -1 
	local rndb = self.Primary.Recoil * math.random(-1, 1) 
	 
	self:ShootEffects()
	 
	self.Owner:FireBullets( bullet ) 
	self:EmitSound(Sound(self.Primary.Sound)) 
	
	-- ИСПРАВЛЕНО: Проверяем, что владелец это игрок, перед применением отдачи экрана
	if IsValid(self.Owner) and self.Owner:IsPlayer() then
		self.Owner:ViewPunch( Angle( rnda,rndb,rnda ) ) 
	end
	
	self:TakePrimaryAmmo(self.Primary.TakeAmmo) 
	 
	self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
	self:SetNextSecondaryFire( CurTime() + self.Primary.Delay ) 
	self:SetHoldType( self.HoldType )
end

function SWEP:CheckWeaponsAndAmmo()
	if SERVER and IsValid(self) then 
		timer.Simple(.01, function() 
			-- ИСПРАВЛЕНО: Проверяем, что владелец это игрок, перед вызовом StripWeapon
			if not IsValid(self) or not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
			self.Owner:StripWeapon(self:GetClass())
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

	local Offset = self.IronSightsPos
	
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
	
	local bIronsights = not self.Weapon:GetNetworkedBool( "Ironsights", true )
	self:SetIronsights( bIronsights )
	self.NextSecondaryAttack = CurTime() + 0
	
 	if not self.Zoomed then 
		self.Zoomed = true 
		-- ИСПРАВЛЕНО: Проверяем, что владелец это игрок, перед изменением FOV
		if SERVER and IsValid(self.Owner) and self.Owner:IsPlayer() then
			self.Owner:SetFOV( 75, 0.3 ) 
		end
	else
		self.Zoomed = false
		if SERVER and IsValid(self.Owner) and self.Owner:IsPlayer() then
			self.Owner:SetFOV( 0, 0.3 ) 
		end
	end
end
 
function SWEP:Reload()
	self.Weapon:DefaultReload( ACT_VM_RELOAD )
	if ( self:Clip1() == self.Primary.ClipSize or self:Ammo1() == 0 ) then return end 

	self.Weapon:EmitSound( "weapons/pistol/pistol_empty.wav", 500, 100, 1, 1 )
	timer.Simple(0.9, function()
		if ( not IsValid( self ) ) then return end
		self.Weapon:EmitSound( "physics/metal/metal_grenade_impact_hard"..math.random( 1,2 )..".wav" )
	end)
end
	
/********************************************************
	SWEP Construction Kit base code
		Created by Clavus
********************************************************/

local function FullCopy( tab )
	if (!tab) then return nil end
	
	local res = {}
	for k, v in pairs( tab ) do
		if (type(v) == "table") then
			res[k] = FullCopy(v) 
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

function SWEP:Initialize()
	if CLIENT then
		self:SetWeaponHoldType( self.HoldType )	
		
		self.VElements = FullCopy( self.VElements )
		self.WElements = FullCopy( self.WElements )
		self.ViewModelBoneMods = FullCopy( self.ViewModelBoneMods )

		self:CreateModels(self.VElements) 
		self:CreateModels(self.WElements) 
		
		-- ИСПРАВЛЕНО: Убеждаемся, что GetViewModel вызывается только у игрока
		if IsValid(self.Owner) and self.Owner:IsPlayer() then
			local vm = self.Owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
			end
		end
	end
end

function SWEP:Holster()
	-- ИСПРАВЛЕНО: Защита вызова GetViewModel
	if CLIENT and IsValid(self.Owner) and self.Owner:IsPlayer() then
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
		-- ИСПРАВЛЕНО: Предотвращаем краш на клиенте, если владельца нет или он не игрок
		if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
		
		local vm = self.Owner:GetViewModel()
		if !IsValid(vm) then return end
		if (!self.VElements) then return end
		
		self:UpdateBonePositions(vm)

		if (!self.vRenderOrder) then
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
				ang.r = -ang.r 
			end
		end
		return pos, ang
	end

	function SWEP:CreateModels( tab )
		if (!tab) then return end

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
			
			for k, v in pairs( loopthrough ) do
				local bone = vm:LookupBone(k)
				if (!bone) then continue end
				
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
end
