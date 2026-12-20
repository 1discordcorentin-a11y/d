-- oink.industries
-- lua source: addons/gluk_swep_weapons_pack_1613963657/lua/weapons/p-7/shared.lua
SWEP.Author         = "Killua"
SWEP.PrintName      = "P-7 Storm"
SWEP.Category       = "Gluk Weapons"
SWEP.Contact        = "Type:Machine gun Class:Pulse"
SWEP.Purpose        = ""
SWEP.Instructions   = "LMB to shoot"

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
SWEP.base           = "weapon_base"
SWEP.HoldType       = "ar2"

SWEP.UseHands       = true
SWEP.ViewModelFOV   = 70
SWEP.ViewModel      = "models/weapons/cstrike/c_smg_p90.mdl"
SWEP.WorldModel     = "models/weapons/w_smg_p90.mdl"
SWEP.ShowViewModel  = true
SWEP.ShowWorldModel = false

SWEP.ViewModelBoneMods = {
	["v_weapon.p90_Parent"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.VElements = {
	["body++++"] = { type = "Model", model = "models/props_combine/headcrabcannister01b.mdl", bone = "v_weapon.p90_Parent", rel = "body", pos = Vector(0, -0.519, -4.801), angle = Angle(3.506, 90, 0), size = Vector(0.059, 0.039, 0.039), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body+"] = { type = "Model", model = "models/props_combine/headcrabcannister01b.mdl", bone = "v_weapon.p90_Parent", rel = "body", pos = Vector(0, 0, -4.301), angle = Angle(45, 90, 0), size = Vector(0.039, 0.039, 0.039), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body+++++"] = { type = "Model", model = "models/props_combine/headcrabcannister01b.mdl", bone = "v_weapon.p90_Parent", rel = "body", pos = Vector(0, -6, -2.3), angle = Angle(-132.079, 90, 0), size = Vector(0.039, 0.039, 0.039), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["clip"] = { type = "Model", model = "models/props_combine/combine_train02a.mdl", bone = "v_weapon.p90_Clip", rel = "", pos = Vector(0, 0, -3.5), angle = Angle(0, 0, -90), size = Vector(0.019, 0.019, 0.009), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body++"] = { type = "Model", model = "models/props_combine/headcrabcannister01b.mdl", bone = "v_weapon.p90_Parent", rel = "body", pos = Vector(0, 2, -4.801), angle = Angle(170, 90, 0), size = Vector(0.039, 0.039, 0.039), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body"] = { type = "Model", model = "models/props_combine/combine_train02b.mdl", bone = "v_weapon.p90_Parent", rel = "", pos = Vector(0, -5.6, 0), angle = Angle(0, 0, -90), size = Vector(0.024, 0.024, 0.028), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body+++"] = { type = "Model", model = "models/props_combine/combine_train02a.mdl", bone = "v_weapon.p90_Parent", rel = "body", pos = Vector(0, 7.5, -2.3), angle = Angle(180, 0, 0), size = Vector(0.029, 0.017, 0.019), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body++++++"] = { type = "Model", model = "models/props_combine/combine_teleportplatform.mdl", bone = "v_weapon.p90_Parent", rel = "body", pos = Vector(0, -7.1, -1.3), angle = Angle(-90, 90, 0), size = Vector(0.019, 0.019, 0.019), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["body++++"] = { type = "Model", model = "models/props_combine/headcrabcannister01b.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, -0.519, -4.801), angle = Angle(3.506, 90, 0), size = Vector(0.059, 0.039, 0.039), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body+++++"] = { type = "Model", model = "models/props_combine/headcrabcannister01b.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, -6, -2.3), angle = Angle(-132.079, 90, 0), size = Vector(0.039, 0.039, 0.039), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body+"] = { type = "Model", model = "models/props_combine/headcrabcannister01b.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, 0, -4.301), angle = Angle(45, 90, 0), size = Vector(0.039, 0.039, 0.039), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body++"] = { type = "Model", model = "models/props_combine/headcrabcannister01b.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, 2, -4.801), angle = Angle(170, 90, 0), size = Vector(0.039, 0.039, 0.039), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body"] = { type = "Model", model = "models/props_combine/combine_train02b.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(10, 0, -6), angle = Angle(180, -90, 8), size = Vector(0.024, 0.024, 0.028), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["clip"] = { type = "Model", model = "models/props_combine/combine_train02a.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.019, 0.019, 0.009), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body+++"] = { type = "Model", model = "models/props_combine/combine_train02a.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, 7.5, -2.3), angle = Angle(180, 0, 0), size = Vector(0.029, 0.017, 0.019), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["body++++++"] = { type = "Model", model = "models/props_combine/combine_teleportplatform.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "body", pos = Vector(0, -7.1, -1.3), angle = Angle(-90, 90, 0), size = Vector(0.019, 0.019, 0.019), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.Primary.Sound         = Sound("weapons/ar2/fire1.wav")
SWEP.Primary.Damage        = 24
SWEP.Primary.TakeAmmo      = 1
SWEP.Primary.ClipSize      = 140
SWEP.Primary.Ammo          = "Ar2"
SWEP.Primary.DefaultClip   = 280
SWEP.Primary.Spread        = 0.3
SWEP.Primary.NumberofShots = 1
SWEP.Primary.Automatic     = true
SWEP.Primary.Recoil        = 0.4
SWEP.Primary.Delay         = 0.07
SWEP.Primary.DelayPlus     = 0.07
SWEP.Primary.Force         = 1

SWEP.Secondary.ClipSize    = 0
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:Deploy()
	self.Primary.DelayPlus = self.Primary.Delay
	self:SetHoldType(self.HoldType)
	return true
end

function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local spread = self.Primary.Spread * 0.1
	local bullet = {
		Num        = self.Primary.NumberofShots,
		Src        = owner:GetShootPos(),
		Dir        = owner:GetAimVector(),
		Spread     = Vector(spread, spread, 0),
		Tracer     = 1,
		TracerName = "Ar2Tracer",
		Force      = self.Primary.Force,
		Damage     = self.Primary.Damage,
		AmmoType   = self.Primary.Ammo
	}

	self:ShootEffects()
	owner:FireBullets(bullet)
	self:EmitSound(self.Primary.Sound)

	if owner:IsPlayer() then
		local rnda = self.Primary.Recoil * -1
		local rndb = self.Primary.Recoil * math.random(-1, 1)
		owner:ViewPunch(Angle(rnda, rndb, rnda))
	end

	self:TakePrimaryAmmo(self.Primary.TakeAmmo)

	local curTime = CurTime()
	self:SetNextPrimaryFire(curTime + self.Primary.DelayPlus)
	self:SetNextSecondaryFire(curTime + self.Primary.Delay)

	-- Защита от ухода задержки в 0 или отрицательные значения
	self.Primary.DelayPlus = math.max(0.02, self.Primary.DelayPlus - 0.0005)
end

function SWEP:SecondaryAttack()
end

function SWEP:CheckWeaponsAndAmmo()
	if SERVER and IsValid(self) and isstring(self.Gun) then
		timer.Simple(0.01, function()
			if not IsValid(self) then return end
			local owner = self:GetOwner()
			if not IsValid(owner) or not owner:IsPlayer() then return end
			owner:StripWeapon(self.Gun)
		end)
	end
end

function SWEP:Reload()
	-- DefaultReload возвращает true только в момент фактического старта перезарядки,
	-- что полностью блокирует спам звуками и таймерами при зажатии клавиши R
	if not self:DefaultReload(ACT_VM_RELOAD) then return end

	self.Primary.DelayPlus = self.Primary.Delay
	self:EmitSound("weapons/pistol/pistol_empty.wav", 100, 100, 1, CHAN_ITEM)

	timer.Simple(0.2, function()
		if not IsValid(self) then return end
		self:EmitSound("physics/metal/metal_grenade_impact_hard" .. math.random(1, 2) .. ".wav")
	end)
end

/********************************************************
	SWEP Construction Kit base code
		Created by Clavus
	Available for public use, thread at:
	   facepunch.com/threads/1032378
********************************************************/

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:SetWeaponHoldType(self.HoldType)
	self.Primary.DelayPlus = self.Primary.Delay

	if CLIENT then
		-- Create a new table for every weapon instance
		self.VElements = table.FullCopy(self.VElements)
		self.WElements = table.FullCopy(self.WElements)
		self.ViewModelBoneMods = table.FullCopy(self.ViewModelBoneMods)

		self:CreateModels(self.VElements) -- create viewmodels
		self:CreateModels(self.WElements) -- create worldmodels

		-- init view model bone build function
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

function SWEP:OnRemove()
	self:Holster()

	if CLIENT then
		self:RemoveModels(self.VElements)
		self:RemoveModels(self.WElements)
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
			-- we build a render order because sprites need to be drawn after models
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
			bone = ent:LookupBone(bone_override or tab.bone)
			if not bone then return end

			pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
			local m = ent:GetBoneMatrix(bone)
			if m then
				pos, ang = m:GetTranslation(), m:GetAngles()
			end

			local owner = self:GetOwner()
			if IsValid(owner) and owner:IsPlayer() and ent == owner:GetViewModel() and self.ViewModelFlip then
				ang.r = -ang.r -- Fixes mirrored models
			end
		end

		return pos, ang
	end

	function SWEP:CreateModels(tab)
		if not tab then return end

		for k, v in pairs(tab) do
			if v.type == "Model" and v.model and v.model ~= "" and (not IsValid(v.modelEnt) or v.createdModel ~= v.model) and
				string.find(v.model, ".mdl") and file.Exists(v.model, "GAME") then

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

			elseif v.type == "Sprite" and v.sprite and v.sprite ~= "" and (not v.spriteMaterial or v.createdSprite ~= v.sprite)
				and file.Exists("materials/" .. v.sprite .. ".vmt", "GAME") then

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

	function SWEP:RemoveModels(tab)
		if not tab then return end
		for k, v in pairs(tab) do
			if IsValid(v.modelEnt) then
				v.modelEnt:Remove()
				v.modelEnt = nil
			end
		end
	end

	local allbones
	local hasGarryFixedBoneScalingYet = false

	function SWEP:UpdateBonePositions(vm)
		if self.ViewModelBoneMods then
			local boneCount = vm:GetBoneCount()
			if not boneCount or boneCount <= 0 then return end

			local loopthrough = self.ViewModelBoneMods
			if not hasGarryFixedBoneScalingYet then
				allbones = {}
				for i = 0, boneCount - 1 do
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
						local parentBoneData = loopthrough[vm:GetBoneName(cur)]
						if parentBoneData then
							ms = ms * parentBoneData.scale
						end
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
		local boneCount = vm:GetBoneCount()
		if not boneCount or boneCount <= 0 then return end
		for i = 0, boneCount - 1 do
			vm:ManipulateBoneScale(i, Vector(1, 1, 1))
			vm:ManipulateBoneAngles(i, Angle(0, 0, 0))
			vm:ManipulateBonePosition(i, Vector(0, 0, 0))
		end
	end

	/**************************
		Global utility code
	**************************/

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
