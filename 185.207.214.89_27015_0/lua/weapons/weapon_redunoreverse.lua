-- oink.industries
-- lua source: lua/weapons/weapon_redunoreverse.lua
if SERVER then
	AddCSLuaFile()
else -- CLIENT
	SWEP.PrintName			= "RED UNO Reverse"			
	SWEP.Slot			= 2
	SWEP.SlotPos			= 7
	SWEP.ViewModelFOV		= 100
	SWEP.WepSelectIcon		= surface.GetTextureID("models/redunoreverse")
	language.Add("weapon_redunoreverse", "RED UNO Reverse")
	killicon.Add( "weapon_redunoreverse", "models/redunoreverse", Color( 255, 255, 255, 255 ) );
end

list.Add( "NPCUsableWeapons", { class = "weapon_redunoreverse", title = "RED UNO Reverse", category = "Other" } )


SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.BounceWeaponIcon = false

SWEP.Purpose        = "Makes yu invincible and reflects damage, thats it."
SWEP.Instructions   = "Simply hold it and any attacker receives their damage."
SWEP.Author			= "NextKurome76TheSoldier" -- yall should stop stealing my shit for real
SWEP.Contact		= "Steam"

SWEP.Spawnable      = false
SWEP.AdminSpawnable  = true
--SWEP.Category 		= "Other"
SWEP.UseHands		= true
SWEP.HoldType		= "magic"

SWEP.ViewModel      = "models/jaanus/c_shuriken.mdl"
SWEP.WorldModel   = "models/weapons/w_grenade.mdl"
-----------------------------------------------

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic   	= true	--Pistol fire (false) or SMG fire (true)
SWEP.Primary.Ammo         	= "none"	--Ammo Type

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic   	= false
SWEP.Secondary.Ammo         = "none"

SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false

SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_R_UpperArm"] = {
		scale = Vector(1, 1, 1),
		pos = Vector(0, 0, 0),
		angle = Angle(-52.432, -34.477, 49.641)
	},
	["shuriken"] = {
		scale = Vector(0.009, 0.009, 0.009),
		pos = Vector(0, 0, 0),
		angle = Angle(0, 0, 0)
	}
}

SWEP.VElements = {
	["v_element"] = {
		type = "Model",
		model = "models/hunter/plates/plate1x1.mdl",
		bone = "shuriken",
		rel = "",
		pos = Vector(-1.159, 1.25, 0.5),
		angle = Angle(-136.754, -15.195, 127.732),
		size = Vector(0.1, 0.05, 0.02),
		color = color_white,
		surpresslightning = false,
		material = "models/redunoreverse",
		skin = 0,
		bodygroup = {}
	}
}

SWEP.WElements = {
	["w_element"] = {
		type = "Model",
		model = "models/hunter/plates/plate1x1.mdl",
		bone = "ValveBiped.Bip01_R_Hand",
		rel = "",
		pos = Vector(3.944, 0.808, 0),
		angle = Angle(112.514, 0, 90),
		size = Vector(0.15, 0.079, 0.02),
		color = color_white,
		surpresslightning = false,
		material = "models/redunoreverse",
		skin = 0,
		bodygroup = {}
	}
}
 
if ( CLIENT ) then
	function SWEP:GetViewModelPosition( pos, ang )
		pos = pos + ang:Forward()*4
		return pos, ang
	end 
end

function SWEP:GetCapabilities()
	return bit.bor(CAP_WEAPON_RANGE_ATTACK1, CAP_INNATE_RANGE_ATTACK1, CAP_WEAPON_RANGE_ATTACK2, CAP_INNATE_RANGE_ATTACK2)
end

function SWEP:Initialize()

	self:SetHoldType(self.HoldType)
	self:SetWeaponHoldType(self.HoldType)
	
	if CLIENT then
	
		-- Create a new table for every weapon instance
		self.VElements = table.FullCopy( self.VElements )
		self.WElements = table.FullCopy( self.WElements )
		self.ViewModelBoneMods = table.FullCopy( self.ViewModelBoneMods )
		self:SetWeaponHoldType( self.HoldType )
		
		self:CreateModels(self.VElements) -- create viewmodels
		self:CreateModels(self.WElements) -- create worldmodels
		
		-- init view model bone build function
		if IsValid(self.Owner) and not self.Owner:IsNPC() then
			local vm = self.Owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
				
				-- Init viewmodel visibility
				if (self.ShowViewModel == nil or self.ShowViewModel) then
					vm:SetColor(Color(255,255,255,255))
				else
					-- we set the alpha to 1 instead of 0 because else ViewModelDrawn stops being called
					vm:SetColor(Color(255,255,255,1))
					-- ^ stopped working in GMod 13 because you have to do Entity:SetRenderMode(1) for translucency to kick in
					-- however for some reason the view model resets to render mode 0 every frame so we just apply a debug material to prevent it from drawing
					vm:SetMaterial("Debug/hsv")			
				end
			end
		end
		
	end

end

----------------------------------------------------
if CLIENT then

	SWEP.vRenderOrder = nil
	function SWEP:ViewModelDrawn()
		if self.Owner:IsNPC() then return false end
		local vm = self.Owner:GetViewModel()
		if !IsValid(vm) then return end
		
		if (!self.VElements) then return end
		
		self:UpdateBonePositions(vm)

		if (!self.vRenderOrder) then
			
			-- we build a render order because sprites need to be drawn after models
			self.vRenderOrder = {}

			for k, v in pairs( self.VElements ) do
				if (v.type == "Model") then
					table.insert(self.vRenderOrder, 1, k)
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
				--model:SetModelScale(v.size)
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
				end
			end

		end
		
		if (IsValid(self.Owner)) then
			bone_ent = self.Owner
		else
			-- when the weapon is dropped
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
				--model:SetModelScale(v.size)
				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix( "RenderMultiply", matrix )
				
				if (v.material == "") then
					model:SetMaterial("")
				elseif (model:GetMaterial() != v.material) then
					model:SetMaterial( v.material )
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
			
			if (IsValid(self.Owner) and self.Owner:IsPlayer() and not self.Owner:IsNPC() and 
				ent == self.Owner:GetViewModel() and self.ViewModelFlip) then
				ang.r = -ang.r -- Fixes mirrored models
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
				
			end
		end
		
	end
	
	local allbones
	local hasGarryFixedBoneScalingYet = false

	function SWEP:UpdateBonePositions(vm)
		if self.Owner:IsNPC() then return false end
		if self.ViewModelBoneMods then
			
			if (!vm:GetBoneCount()) then return end
			
			-- !! WORKAROUND !! --
			-- We need to check all model names :/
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
			-- !! ----------- !! --
			
			for k, v in pairs( loopthrough ) do
				local bone = vm:LookupBone(k)
				if (!bone) then continue end
				
				-- !! WORKAROUND !! --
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
				-- !! ----------- !! --
				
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
		if self.Owner:IsNPC() then return false end
		if (!vm:GetBoneCount()) then return end
		for i=0, vm:GetBoneCount() do
			vm:ManipulateBoneScale( i, Vector(1, 1, 1) )
			vm:ManipulateBoneAngles( i, Angle(0, 0, 0) )
			vm:ManipulateBonePosition( i, Vector(0, 0, 0) )
		end
		
	end


	function table.FullCopy( tab )

		if (!tab) then return nil end
		
		local res = {}
		for k, v in pairs( tab ) do
			if (type(v) == "table") then
				res[k] = table.FullCopy(v)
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
----------------------------------------------------

function SWEP:PrimaryAttack()
	if !IsValid(self) then return end
	if !IsValid(self.Owner) then return end

end

function SWEP:SecondaryAttack()
end
local function redUnoAllowed( ply )
	if not IsValid( ply ) then return false end
	if ply:HasConfigAccess("red_uno") then return true end
	return ( ply:GetNetVar( 'mb_products' ) or { } )['weapon_redunoreverse'] ~= nil
end
function SWEP:Deploy()
	self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
	if SERVER and IsValid(self.Owner) and (not redUnoAllowed( self.Owner )) then
		self.Owner:StripWeapon("weapon_redunoreverse")
	end
	return true
end

function SWEP:Holster()
	if CLIENT and IsValid(self.Owner) and !self.Owner:IsNPC() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end
	return true
end

function SWEP:Think()

end

function SWEP:OnRemove()

	self:Holster()
end

function SWEP:OnDrop()
	self:Holster()
end

hook.Add( "EntityTakeDamage", "UNOReverseDMGNullifier", function( holder, dmginfo )
	if (holder:IsPlayer() or holder:IsNPC()) and IsValid(holder:GetActiveWeapon()) then
		
 		local hasReverse = false
 		for _, wep in ipairs(holder:GetWeapons()) do
 			if IsValid(wep) and wep:GetClass() == "weapon_redunoreverse" then
 				hasReverse = true
 				break
 			end
 		end
 		if not hasReverse then return end
		if holder:GetActiveWeapon():GetClass() ~= "weapon_redunoreverse" then return end
		if not redUnoAllowed( holder ) then 
			holder:Kill()
			return
		end
		if holder:IsNPC() and holder:Health() < 0 then return end
		if dmginfo:GetAttacker():IsNPC() then return end
		
		if IsValid(dmginfo:GetAttacker()) and dmginfo:GetAttacker() ~= holder then
			if holder:GetNWBool("DoesUNODMG") == false then
				local attacker = dmginfo:GetAttacker()
			
				holder:SetNWBool("DoesUNODMG",true)
				local dmginfo2 = DamageInfo()
				dmginfo2:SetAttacker(holder)
				dmginfo2:SetInflictor(holder:GetActiveWeapon())
				if attacker:IsNPC() or attacker.Type == "nextbot" then -- make NPCs die faster, it gets quite boring
					attacker.GodMode = false
					if attacker.MeleeAttackDamage ~= nil then
						if attacker:VJ_GetDifficultyValue(attacker.MeleeAttackDamage) > 70 then
							attacker.MeleeAttackKnockBack_Forward1 = 10
							attacker.MeleeAttackKnockBack_Forward2 = 10
							attacker.MeleeAttackKnockBack_Up1 = 10
							attacker.MeleeAttackKnockBack_Up2 = 10
							attacker.MeleeAttackDamage = 10
						end
					end
					attacker:SetHealth(attacker:Health()/1.2)
					dmginfo2:SetDamage(dmginfo:GetDamage()*5)
				else
					dmginfo2:SetDamage(dmginfo:GetDamage())
				end
				if attacker:IsNPC() and (attacker:GetClass():find("strider") or attacker:GetClass():find("combinegunship") or attacker:GetClass():find("helicopter") or attacker:GetClass():find("roller")) then
					if math.random() < 0.5 then
						dmginfo:SetDamageType(DMG_AIRBOAT)
					else
						dmginfo:SetDamageType(DMG_BLAST)
					end
				else
					dmginfo2:SetDamageType(dmginfo:GetDamageType())
				end
				dmginfo2:SetDamageForce(dmginfo:GetDamageForce()*2)
				dmginfo2:SetDamagePosition(dmginfo:GetDamagePosition())
				dmginfo2:SetReportedPosition(dmginfo:GetReportedPosition())
				if attacker:Health() < dmginfo2:GetDamage() and attacker:IsNPC() then

				end
				
				attacker:TakeDamageInfo( dmginfo2 )
				holder:SendLua([[RunConsoleCommand("pp_mat_overlay","")]])
				holder:SetNWBool("DoesUNODMG",false)
			end
		end
		
		dmginfo:ScaleDamage(0)
		dmginfo:SetDamage(0)
		return true
	end
end )





