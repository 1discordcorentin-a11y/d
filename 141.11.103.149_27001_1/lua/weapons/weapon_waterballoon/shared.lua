-- oink.industries
-- lua source: lua/weapons/weapon_waterballoon/shared.lua
if (SERVER) then --the init.lua stuff goes in here
 
   AddCSLuaFile ("shared.lua");
 
   SWEP.Weight = 5;
   SWEP.AutoSwitchTo = false;
   SWEP.AutoSwitchFrom = false;
 
end
 
if (CLIENT) then --the cl_init.lua stuff goes in here
 
   SWEP.PrintName = "Water Balloons";
   SWEP.Slot = 4;
   SWEP.SlotPos = 4;
   SWEP.DrawAmmo = true;
   SWEP.DrawCrosshair = false;
 
end

SWEP.Instructions = "Left click throws water balloons, these extinguish fires. Right click to rapid fire balloons. Reload to pick a new balloon color.";
SWEP.Category = "Sgt. Ownage"
 
SWEP.Spawnable = true;
SWEP.AdminSpawnable = true;
 
SWEP.ViewModel = "models/weapons/c_bugbait.mdl";
SWEP.WorldModel = "models/weapons/w_bugbait.mdl";
SWEP.ViewModelFOV = 54
SWEP.HoldType = "grenade"
SWEP.UseHands = true
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.ViewModelBoneMods = {
    ["ValveBiped.cube3"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(-30, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.Primary.ClipSize = 100;
SWEP.Primary.DefaultClip = 100;
SWEP.Primary.Automatic = false;
SWEP.Primary.Ammo = "balloons";
SWEP.Primary.Delay = 0.75


SWEP.Secondary.ClipSize = -1;
SWEP.Secondary.DefaultClip = -1;
SWEP.Secondary.Automatic = true;
SWEP.Secondary.Ammo = "none";
SWEP.Secondary.Delay = 0

function SWEP:Deploy() 
	self.Weapon:SetNWVector("MyColor",Vector(255, 0, 0)) --Red Generation
	self.Weapon:SetNWBool("HideBalloon", false)
end

function SWEP:Reload()
	if self.Weapon:GetNWBool("HideBalloon", false) then return end
	local Received = self.Weapon:GetNWVector("MyColor", Vector( 255, 0, 0))
	local h, s, v = ColorToHSV( Color( Received.x, Received.y, Received.z, 255))
	local Generation = HSVToColor(h + 20, 1, 1)
	self.Weapon:SetNWVector("MyColor",Vector(Generation.r, Generation.g, Generation.b))
	self.Weapon:SetNWBool("HideBalloon", true)
	self.Weapon:SendWeaponAnim(ACT_VM_HAULBACK)
	self.Weapon:SetHoldType( "slam" )
	timer.Simple(0.3, function() if not IsValid(self) or not IsValid(self.Owner) then return end self.Weapon:SendWeaponAnim(ACT_VM_IDLE) self.Weapon:SetNWBool("HideBalloon", false) self.Weapon:SetHoldType( "grenade" ) end)
end

function SWEP:Think()
	if CLIENT then
		local Received = self.Weapon:GetNWVector("MyColor",Vector( 255, 255, 255))
		local Translation = Color(Received.x, Received.y, Received.z, 255)
		if self.Weapon:GetNWBool("HideBalloon", false) then
			self.Weapon.VElements["balloon_view"].color = Color( 0, 0, 0, 0)
			self.Weapon.WElements["balloon_world"].color = Color( 0, 0, 0, 0)
		else
			self.Weapon.VElements["balloon_view"].color = Translation
			self.Weapon.WElements["balloon_world"].color = Translation
		end
	end
	
	if self.Owner:KeyDown(1) then
		if self.Weapon:Clip1() > 0 and self.Weapon:GetNextPrimaryFire() <= CurTime() and not self.Weapon:GetNWBool("HideBalloon", false) then
			self.Weapon:SendWeaponAnim( ACT_VM_HAULBACK )
			local p = self.Weapon:GetNWInt("Force", 0)
			self.Weapon:SetNWInt("Force", math.Clamp(p + 1, 0, 200))
			if p > 50 then
				EmitSound( Sound( "buttons/blip1.wav" ), self.Owner:GetPos(), 1, CHAN_AUTO, 1, 25, 0, p - 25 )
			end
		end
	end
	if self.Owner:KeyReleased(1) then
		if self.Weapon:Clip1() > 0 and self.Weapon:GetNextPrimaryFire() <= CurTime() and not self.Weapon:GetNWBool("HideBalloon", false) then
		self.Weapon:SetNextPrimaryFire(CurTime() + self.Primary.Delay * 1.25)
		self:SetClip1(self:Clip1() - 1)
			if SERVER then
				local Received = self.Weapon:GetNWVector("MyColor", Vector( 255, 0, 0))
				local h, s, v = ColorToHSV( Color( Received.x, Received.y, Received.z, 255))
				local Generation = HSVToColor(h + 20, 1, 1)
				self.Weapon:SetNWVector("MyColor",Vector(Generation.r, Generation.g, Generation.b))
				local balloon = ents.Create("ent_wballoon") 
				local vec = Vector(0, 0, 8)
				if self.Owner:Crouching() then vec = Vector(0, 0, 4) end
				balloon:SetPos((self.Owner:EyePos() - vec) + (self.Owner:GetForward() * 16)) 
				balloon:SetAngles(Angle(math.random(0, 360),math.random(0, 360),0))
				balloon:SetColor( Color(Received.x, Received.y, Received.z, 255) )
				balloon:Spawn()
				local balloonphys = balloon:GetPhysicsObject()
				balloonphys:Wake()
				--print(self.Weapon:GetNWInt("Force", 0))
				balloonphys:SetVelocity(self.Owner:GetAimVector():GetNormalized() * 50 * (10 + self.Weapon:GetNWInt("Force", 0)))
				self.Weapon:SetNWInt("Force", 0)
				balloonphys:SetBuoyancyRatio( 0.03 )
				self.Owner:SetAnimation( PLAYER_ATTACK1 )
				self.Weapon:SendWeaponAnim(ACT_VM_IDLE)
				self.Weapon:SetNWBool("HideBalloon", true)
				timer.Simple(0.1, function() if not IsValid(self) or not IsValid(self.Owner) then return end self.Weapon:SendWeaponAnim( ACT_VM_THROW ) end) 
				timer.Simple(0.5, function() if not IsValid(self) or not IsValid(self.Owner) then return end self.Weapon:SetNWBool("HideBalloon", false) self.Weapon:SendWeaponAnim(ACT_VM_DRAW) end)
				if self.Weapon:Clip1() <= 0 then
					self.Owner:StripWeapon("weapon_waterballoon")
				end
			end
		end
	end
	--return false
end

function SWEP:PrimaryAttack()
	return false
--	if self.Weapon:Clip1() > 0 and not self.Weapon:GetNWBool("HideBalloon", false) then
--		self.Weapon:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
--		self:SetClip1(self:Clip1() - 1)
--			if SERVER then
--				local Received = self.Weapon:GetNWVector("MyColor", Vector( 255, 0, 0))
--			local h, s, v = ColorToHSV( Color( Received.x, Received.y, Received.z, 255))
--				local Generation = HSVToColor(h + 20, 1, 1)
--				self.Weapon:SetNWVector("MyColor",Vector(Generation.r, Generation.g, Generation.b))
--				local balloon = ents.Create("ent_wballoon") 
--				local vec = Vector(0, 0, 8)
--				if self.Owner:Crouching() then vec = Vector(0, 0, 4) end
--				balloon:SetPos((self.Owner:EyePos() - vec) + (self.Owner:GetForward() * 16)) 
--				balloon:SetAngles(Angle(math.random(0, 360),math.random(0, 360),0))
--				balloon:SetColor( Color(Received.x, Received.y, Received.z, 255) )
--				balloon:Spawn()
--				local balloonphys = balloon:GetPhysicsObject()
--				balloonphys:Wake()
--				balloonphys:SetVelocity(self.Owner:GetAimVector():GetNormalized() * 1000)
--				balloonphys:SetBuoyancyRatio( 0.03 )
--				self.Owner:SetAnimation( PLAYER_ATTACK1 )
--				self.Weapon:SendWeaponAnim( ACT_VM_THROW )
--				self.Weapon:SetNWBool("HideBalloon", true)
--				timer.Simple(0.5, function() if not IsValid(self) or not IsValid(self.Owner) then return end self.Weapon:SetNWBool("HideBalloon", false) self.Weapon:SendWeaponAnim(ACT_VM_DRAW) end)
--				if self.Weapon:Clip1() <= 0 then
--					self.Owner:StripWeapon("weapon_waterballoon")
--				end
--			end
--		return true
--	end
	--if CLIENT then
	--	timer.Simple(0.5, function()
	--	local Received = self.Weapon:GetNWVector("Colorss",Vector( 255, 255, 255))
	--	local Translation = Color(Received.x, Received.y, Received.z, 255)
	--	self.Weapon.VElements["balloon_view"].color = Translation
	--	self.Weapon.WElements["balloon_world"].color = Translation end)
	--end
end

function SWEP:SecondaryAttack()
	if self.Weapon:Clip1() > 0 and self.Weapon:GetNextPrimaryFire() <= CurTime() and not self.Weapon:GetNWBool("HideBalloon", false) then
		self.Weapon:SetNextPrimaryFire(CurTime() + self.Primary.Delay )
		self:SetClip1(self:Clip1() - 1)
			if SERVER then
				local Received = self.Weapon:GetNWVector("MyColor", Vector( 255, 0, 0))
				local h, s, v = ColorToHSV( Color( Received.x, Received.y, Received.z, 255))
				local Generation = HSVToColor(h + 20, 1, 1)
				self.Weapon:SetNWVector("MyColor",Vector(Generation.r, Generation.g, Generation.b))
				local balloon = ents.Create("ent_wballoon") 
				local vec = Vector(0, 0, 8)
				if self.Owner:Crouching() then vec = Vector(0, 0, 4) end
				balloon:SetPos((self.Owner:EyePos() - vec) + (self.Owner:GetForward() * 16)) 
				balloon:SetAngles(Angle(math.random(0, 360),math.random(0, 360),0))
				balloon:SetColor( Color(Received.x, Received.y, Received.z, 255) )
				balloon:Spawn()
				local balloonphys = balloon:GetPhysicsObject()
				balloonphys:Wake()
				balloonphys:SetVelocity(self.Owner:GetAimVector():GetNormalized() * 1000)
				balloonphys:SetBuoyancyRatio( 0.03 )
				self.Owner:SetAnimation( PLAYER_ATTACK1 )
				self.Weapon:SendWeaponAnim( ACT_VM_THROW )
				self.Weapon:SetNWBool("HideBalloon", true)
				timer.Simple(0.5, function() if not IsValid(self) or not IsValid(self.Owner) then return end self.Weapon:SetNWBool("HideBalloon", false) self.Weapon:SendWeaponAnim(ACT_VM_IDLE) end)
				if self.Weapon:Clip1() <= 0 then
					self.Owner:StripWeapon("weapon_waterballoon")
				end
			end
		return true
	end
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

self:SetHoldType(self.HoldType)

	if CLIENT then
	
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
				
				// Init viewmodel visibility
				if (self.ShowViewModel == nil or self.ShowViewModel) then
					vm:SetColor(Color(255,255,255,255))
				else
					// we set the alpha to 1 instead of 0 because else ViewModelDrawn stops being called
					vm:SetColor(Color(255,255,255,1))
					// ^ stopped working in GMod 13 because you have to do Entity:SetRenderMode(1) for translucency to kick in
					// however for some reason the view model resets to render mode 0 every frame so we just apply a debug material to prevent it from drawing
					vm:SetMaterial("Debug/hsv")			
				end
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

SWEP.VElements = {
	["balloon_view"] = { type = "Model", model = "models/maxofs2d/balloon_classic.mdl", bone = "ValveBiped.cube", rel = "", pos = Vector(-9.87, -7.792, 28.57), angle = Angle(3.506, 8.182, 68.96), size = Vector(0.5, 0.5, 0.4), color = Color(255,0,0,255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}
SWEP.WElements = {
    ["balloon_world"] = { type = "Model", model = "models/maxofs2d/balloon_classic.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(2.596, 3.635, -5.715), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.4), color = Color(255,0,0,255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}
