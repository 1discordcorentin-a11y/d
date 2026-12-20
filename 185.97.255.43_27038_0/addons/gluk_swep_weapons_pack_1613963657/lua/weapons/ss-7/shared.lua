-- oink.industries
-- lua source: addons/gluk_swep_weapons_pack_1613963657/lua/weapons/ss-7/shared.lua
SWEP.Author       = "Killua"
SWEP.PrintName    = "SS-7 Splash"
SWEP.Category     = "Gluk Weapons"
SWEP.Contact      = "Type:Machine gun Class:Shotgun Style"
SWEP.Purpose      = ""
SWEP.Instructions = "LMB to shoot"
 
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
SWEP.Base           = "weapon_base"
SWEP.HoldType       = "shotgun"

SWEP.UseHands = true
SWEP.ViewModelFOV = 70
SWEP.ViewModel = "models/weapons/cstrike/c_mach_m249para.mdl"
SWEP.WorldModel = "models/weapons/w_mach_m249para.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false

SWEP.ViewModelBoneMods = {
	["v_weapon.m249"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}
SWEP.VElements = {
	["body+++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x1.mdl", bone = "v_weapon.m249", rel = "body", pos = Vector(0, -13, -1.5), angle = Angle(0, 0, -90), size = Vector(0.029, 0.029, 0.107), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/metal_wheel", skin = 0, bodygroup = {} },
	["body++"] = { type = "Model", model = "models/hunter/blocks/cube1x1x1.mdl", bone = "v_weapon.m249", rel = "body", pos = Vector(0, -7, 0), angle = Angle(0, 0, 0), size = Vector(0.05, 0.129, 0.079), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/middle", skin = 0, bodygroup = {} },
	["rec"] = { type = "Model", model = "models/hunter/blocks/cube05x075x025.mdl", bone = "v_weapon.receiver", rel = "", pos = Vector(-2.6, 0, 0.2), angle = Angle(0, 90, 0), size = Vector(0.079, 0.2, 0.05), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/middle", skin = 0, bodygroup = {} },
	["body+"] = { type = "Model", model = "models/hunter/blocks/cube1x1x1.mdl", bone = "v_weapon.m249", rel = "body", pos = Vector(0, 4.675, 3), angle = Angle(0, 0, 15), size = Vector(0.019, 0.05, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/trains/track_plateside", skin = 0, bodygroup = {} },
	["bullet+"] = { type = "Model", model = "models/weapons/shotgun_shell.mdl", bone = "v_weapon.bullet5", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["bullet+++++++++"] = { type = "Model", model = "models/weapons/shotgun_shell.mdl", bone = "v_weapon.bullet1", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body"] = { type = "Model", model = "models/hunter/blocks/cube1x6x1.mdl", bone = "v_weapon.m249", rel = "", pos = Vector(0, 0, 5.699), angle = Angle(0, 0, 90), size = Vector(0.029, 0.046, 0.059), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/torpedo", skin = 0, bodygroup = {} },
	["bullet+++++"] = { type = "Model", model = "models/weapons/shotgun_shell.mdl", bone = "v_weapon.bullet9", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["bullet+++++++"] = { type = "Model", model = "models/weapons/shotgun_shell.mdl", bone = "v_weapon.bullet3", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["bullet++++"] = { type = "Model", model = "models/weapons/shotgun_shell.mdl", bone = "v_weapon.bullet8", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body++++++"] = { type = "Model", model = "models/hunter/blocks/cube1x1x1.mdl", bone = "v_weapon.m249", rel = "body", pos = Vector(0, -11, -2.401), angle = Angle(0, 0, 0), size = Vector(0.009, 0.1, 0.009), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/side2", skin = 0, bodygroup = {} },
	["body++++"] = { type = "Model", model = "models/hunter/triangles/05x05x05.mdl", bone = "v_weapon.m249", rel = "body", pos = Vector(0, 5.5, -1.601), angle = Angle(0, 180, -90), size = Vector(0.07, 0.05, 0.09), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/metal_plate", skin = 0, bodygroup = {} },
	["body+++"] = { type = "Model", model = "models/hunter/blocks/cube1x1x1.mdl", bone = "v_weapon.m249", rel = "body", pos = Vector(0, -5, -1.5), angle = Angle(0, 0, 0), size = Vector(0.03, 0.4, 0.03), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/metal_plate", skin = 0, bodygroup = {} },
	["bullet++++++++"] = { type = "Model", model = "models/weapons/shotgun_shell.mdl", bone = "v_weapon.bullet2", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["bullet++"] = { type = "Model", model = "models/weapons/shotgun_shell.mdl", bone = "v_weapon.bullet6", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["clip"] = { type = "Model", model = "models/hunter/blocks/cube1x1x1.mdl", bone = "v_weapon.ammobox", rel = "", pos = Vector(0, -0.601, 0), angle = Angle(0, 0, 0), size = Vector(0.129, 0.14, 0.059), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/top", skin = 0, bodygroup = {} },
	["bullet"] = { type = "Model", model = "models/weapons/shotgun_shell.mdl", bone = "v_weapon.bullet4", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["bullet+++"] = { type = "Model", model = "models/weapons/shotgun_shell.mdl", bone = "v_weapon.bullet7", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["bullet++++++"] = { type = "Model", model = "models/weapons/shotgun_shell.mdl", bone = "v_weapon.bullet10", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}
SWEP.WElements = {
	["body+++++"] = { type = "Model", model = "models/hunter/tubes/tube1x1x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, -13, -1.5), angle = Angle(0, 0, -90), size = Vector(0.029, 0.029, 0.107), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/metal_wheel", skin = 0, bodygroup = {} },
	["body++"] = { type = "Model", model = "models/hunter/blocks/cube1x1x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, -7, 0), angle = Angle(0, 0, 0), size = Vector(0.05, 0.129, 0.079), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/middle", skin = 0, bodygroup = {} },
	["rec"] = { type = "Model", model = "models/hunter/blocks/cube05x075x025.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, 0, -2), angle = Angle(0, 0, 0), size = Vector(0.079, 0.2, 0.05), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/middle", skin = 0, bodygroup = {} },
	["body+"] = { type = "Model", model = "models/hunter/blocks/cube1x1x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, 4.675, 3), angle = Angle(0, 0, 15), size = Vector(0.019, 0.05, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/trains/track_plateside", skin = 0, bodygroup = {} },
	["clip"] = { type = "Model", model = "models/hunter/blocks/cube1x1x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, 0, 3), angle = Angle(90, 90, 0), size = Vector(0.129, 0.14, 0.059), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/top", skin = 0, bodygroup = {} },
	["body++++++"] = { type = "Model", model = "models/hunter/blocks/cube1x1x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, -11, -2.401), angle = Angle(0, 0, 0), size = Vector(0.009, 0.1, 0.009), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/side2", skin = 0, bodygroup = {} },
	["body++++"] = { type = "Model", model = "models/hunter/triangles/05x05x05.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, 5.5, -1.601), angle = Angle(0, 180, -90), size = Vector(0.07, 0.05, 0.09), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/metal_plate", skin = 0, bodygroup = {} },
	["body+++"] = { type = "Model", model = "models/hunter/blocks/cube1x1x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, -5, -1.5), angle = Angle(0, 0, 0), size = Vector(0.03, 0.4, 0.03), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/metal_plate", skin = 0, bodygroup = {} },
	["body"] = { type = "Model", model = "models/hunter/blocks/cube1x6x1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(8.5, 1.1, -4), angle = Angle(0, -90, -10), size = Vector(0.029, 0.046, 0.059), color = Color(255, 255, 255, 255), surpresslightning = false, material = "phoenix_storms/torpedo", skin = 0, bodygroup = {} }
}

SWEP.Primary.Sound = Sound("weapons/357_fire2.wav") 
SWEP.Primary.Damage = 10
SWEP.Primary.TakeAmmo = 1
SWEP.Primary.ClipSize = 45
SWEP.Primary.Ammo = "Buckshot"
SWEP.Primary.DefaultClip = 225
SWEP.Primary.Spread = 1
SWEP.Primary.NumberofShots = 7
SWEP.Primary.Automatic = true
SWEP.Primary.Recoil = 0.6
SWEP.Primary.Delay = 0.12
SWEP.Primary.Force = 1
 
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Deploy()
	return true
end
 
function SWEP:Initialize()
	self:SetHoldType( self.HoldType )
end
 	
function SWEP:PrimaryAttack()
	if ( not self:CanPrimaryAttack() ) then return end
	
	local owner = self:GetOwner()
	if ( not IsValid(owner) ) then return end
	
	local bullet = {} 
	bullet.Num = self.Primary.NumberofShots 
	bullet.Src = owner:GetShootPos() 
	bullet.Dir = owner:GetAimVector() 
	bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
	bullet.Tracer = 1
	bullet.TracerName = "Tracer"
	bullet.Force = self.Primary.Force 
	bullet.Damage = self.Primary.Damage 
	bullet.AmmoType = self.Primary.Ammo 
	
	local rnda = self.Primary.Recoil * -1 
	local rndb = self.Primary.Recoil * math.random(-1, 1) 
	
	self:ShootEffects()
	
	owner:FireBullets( bullet ) 
	self:EmitSound(Sound(self.Primary.Sound)) 
	
	-- Исправление уязвимости nil value для ViewPunch (работает только для игроков)
	if owner:IsPlayer() then
		owner:ViewPunch( Angle( rnda, rndb, rnda ) ) 
	end
	
	self:TakePrimaryAmmo(self.Primary.TakeAmmo) 
	
	self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
	self:SetNextSecondaryFire( CurTime() + self.Primary.Delay ) 
	self:SetHoldType( self.HoldType )
end

function SWEP:SecondaryAttack()
end

function SWEP:CheckWeaponsAndAmmo()
	if SERVER and IsValid(self) then 
		timer.Simple(0.01, function() 
			if not IsValid(self) then return end 
			local owner = self:GetOwner()
			if not IsValid(owner) then return end
			
			-- Использовано GetClass() вместо неопределенной переменной self.Gun
			owner:StripWeapon(self:GetClass())
		end)	
	end
end

function SWEP:Reload()
	self:DefaultReload( ACT_VM_RELOAD )
	
	if ( self:Clip1() == self.Primary.ClipSize or self:Ammo1() == 0 ) then return end

	self:EmitSound( "weapons/pistol/pistol_empty.wav", 500, 100, 1, 1 )
	timer.Simple(0.2, function()
		if ( not IsValid( self ) ) then return end
		self:EmitSound( "physics/metal/metal_grenade_impact_hard"..math.random( 1,2 )..".wav" )
	end)
end
	

/********************************************************
	SWEP Construction Kit base code
********************************************************/

if CLIENT then

	-- Безопасное локальное копирование таблиц SCK (вместо перезаписи глобальной table.FullCopy)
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
		self:SetHoldType( self.HoldType )	

		self.VElements = FullCopy( self.VElements )
		self.WElements = FullCopy( self.WElements )
		self.ViewModelBoneMods = FullCopy( self.ViewModelBoneMods )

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

	function SWEP:Holster()
		local owner = self:GetOwner()
		if IsValid(owner) and owner:IsPlayer() then
			local vm = owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
			end
		end
		return true
	end

	function SWEP:OnRemove()
		self:Holster()
	end

	SWEP.vRenderOrder = nil
	function SWEP:ViewModelDrawn()
		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:IsPlayer() then return end
		
		local vm = owner:GetViewModel()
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
					for key, val in pairs( v.bodygroup ) do
						if (model:GetBodygroup(key) != val) then
							model:SetBodygroup(key, val)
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
		
		local owner = self:GetOwner()
		local bone_ent
		if (IsValid(owner)) then
			bone_ent = owner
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
					for key, val in pairs( v.bodygroup ) do
						if (model:GetBodygroup(key) != val) then
							model:SetBodygroup(key, val)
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
			
			local owner = self:GetOwner()
			if (IsValid(owner) and owner:IsPlayer() and 
				ent == owner:GetViewModel() and self.ViewModelFlip) then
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
