-- oink.industries
-- lua source: addons/personal_spawn_pad_2072879129/lua/weapons/personal-spawn-pad-swep/shared.lua
AddCSLuaFile()
SWEP.Author = "DedJo_07"
SWEP.Instructions = "ЛКМ (Primary Fire) - установить точку. Клавиша (E) - забрать."

SWEP.Category = "Other"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.HoldType = "slam"
SWEP.ViewModelFOV = 70.954773869347
SWEP.ViewModelFlip = false
SWEP.UseHands = false
SWEP.ViewModel = "models/props_phx/misc/egg.mdl" 
SWEP.WorldModel = "models/maxofs2d/hover_plate.mdl"
SWEP.ShowViewModel = false
SWEP.ShowWorldModel = false

SWEP.ViewModelBoneMods = {
	["static_prop"] = {scale = Vector(1, 1, 1), pos = Vector(-10, 0, 0), angle = Angle(0, 0, 0)}
}

SWEP.VElements = {
	["vwoot"] = {
		type = "Model",
		model = "models/maxofs2d/hover_plate.mdl",
		bone = "static_prop",
		rel = "",
		pos = Vector(-6.581, 5.56, 21.886),
		angle = Angle(-129.271, 19.937, -26.121),
		size = Vector(0.5, 0.5, 0.5),
		color = Color(255, 255, 255, 255),
		surpresslightning = false,
		material = "",
		skin = 0,
		bodygroup = {}
	}
}

SWEP.WElements = {
	["wwoot"] = {
		type = "Model",
		model = "models/maxofs2d/hover_plate.mdl",
		bone = "ValveBiped.Bip01_R_Hand",
		rel = "",
		pos = Vector(9.088, 2.614, -6.164),
		angle = Angle(145.759, -36.877, 28.533),
		size = Vector(1, 1, 1),
		color = Color(255, 255, 255, 255),
		surpresslightning = false,
		material = "",
		skin = 0,
		bodygroup = {}
	}
}

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = ""
SWEP.Primary.Delay = 0.5

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Weight = 5
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.PrintName = "Personal Spawn Pad"
SWEP.Slot = 3
SWEP.SlotPos = 4
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

-- [Ironclad] Базовые значения состояния, чтобы исключить nil до вызова Deploy/Initialize
SWEP.WeaponState = 0
SWEP.NextAction = 0

if CLIENT then
	SWEP.WepSelectIcon = surface.GetTextureID("weapons/portalgun_inventory")
end

function SWEP:Deploy()
	self:SetNWString("CanMelee", true)
	self.WeaponState = 0 -- 0 = Idle, 1 = Primed, 2 = Ready to throw
	self.NextAction = CurTime()
	
	if SERVER and IsValid(self.Owner) then
		self.Owner.Pads = self.Owner.Pads or {}
	end
	return true
end

function SWEP:Equip(NewOwner)
end

function SWEP:PrimaryAttack()
	-- [Ironclad] Двойная защита от nil из-за десинхронизации предикшена
	self.WeaponState = self.WeaponState or 0
	self.NextAction = self.NextAction or 0

	if self.WeaponState > 0 then return end
	if self.NextAction > CurTime() then return end
	
	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self.WeaponState = 1
	self.NextAction = CurTime() + 1

	if IsValid(self.Owner) and self.Owner:Alive() then
		local wep = self
		timer.Simple(0.0, function() if IsValid(wep) then wep:EmitSound("npc/turret_floor/click1.wav", 55, math.random(100, 105)) end end)
		timer.Simple(0.2, function() if IsValid(wep) then wep:EmitSound("garrysmod/ui_click.wav", 100, math.random(120, 150)) end end)
		timer.Simple(0.4, function() if IsValid(wep) then wep:EmitSound("garrysmod/ui_click.wav", 100, math.random(120, 150)) end end)
		timer.Simple(0.6, function() if IsValid(wep) then wep:EmitSound("garrysmod/ui_click.wav", 100, math.random(120, 150)) end end)
		timer.Simple(0.8, function() if IsValid(wep) then wep:EmitSound("buttons/lever7.wav", 55, math.random(100, 105)) end end)

		self:SendWeaponAnim(ACT_VM_PULLPIN)
	end
end

hook.Add("PlayerSpawn", "Ironclad_SpawnPadSpawner", function(ply)
	if not SERVER then return end
	if ply.Pads then
		-- Сначала безопасно чистим таблицу от уничтоженных падов
		local validPads = {}
		for _, v in pairs(ply.Pads) do
			if IsValid(v) then table.insert(validPads, v) end
		end
		ply.Pads = validPads
		
		if #ply.Pads > 0 then
			local pad = ply.Pads[1]
			-- Задержка 0.1 гарантирует, что движок или другие аддоны не перепишут позицию
			timer.Simple(0.1, function()
				if IsValid(ply) and ply:Alive() and IsValid(pad) then
					-- Сдвиг Z на 10 юнитов, чтобы игрок не застревал ногами в пропах и земле
					ply:SetPos(pad:GetPos() + Vector(0, 0, 10))
					local ang = pad:GetAngles()
					-- Корректный поворот камеры по направлению установки
					ply:SetEyeAngles(Angle(0, ang.y + 90, 0)) 
				end
			end)
		end
	end
end)

function SWEP:DeployShield()
	if not SERVER then return end
	local ply = self.Owner
	if not IsValid(ply) or not ply:Alive() then return end
	
	ply.Pads = ply.Pads or {}
	for _, v in pairs(ply.Pads) do
		if IsValid(v) then v:Remove() end
	end
	ply.Pads = {} 

	local ent = ents.Create("personal-spawn-pad")
	if IsValid(ent) then
		-- Устанавливаем спавн пад корректно
		ent:SetPos(ply:GetPos() + Vector(0,0,5))
		
		local pAngles = ply:GetAngles()
		ent:SetAngles(Angle(0, pAngles.y - 90, 0))
		
		ent:Spawn()
		ent:Activate()
		
		ent.SpawnPadOwner = ply
		ent.Owner = ply
		ent:SetNWString("SpawnPadOwner", ply:Nick())
		
		table.insert(ply.Pads, ent)
	end

	-- Безопасное удаление оружия
	timer.Simple(0.1, function()
		if IsValid(ply) and ply:HasWeapon(self:GetClass()) then
			ply:StripWeapon(self:GetClass())
		end
	end)
end

function SWEP:Think()
	-- [Ironclad] Защита от nil
	self.WeaponState = self.WeaponState or 0
	self.NextAction = self.NextAction or 0

	if self.WeaponState == 0 then return end

	-- Ожидание отпускания ЛКМ
	if self.WeaponState == 1 then
		if IsValid(self.Owner) and not self.Owner:KeyDown(IN_ATTACK) then
			self.WeaponState = 2
			self.NextAction = CurTime() + 0.5
		end
	end
	
	-- Бросок и размещение
	if self.WeaponState == 2 and CurTime() >= self.NextAction then
		self.WeaponState = 0
		self:SendWeaponAnim(ACT_VM_THROW)
		if SERVER then
			self:DeployShield()
		end
	end
end

function SWEP:SecondaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1.1)
	self:SetNextSecondaryFire(CurTime() + 1.2)
end

function SWEP:ShouldDropOnDie()
	return false
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self.WeaponState = 0
	self.NextAction = 0
	
	if CLIENT then
		self.VElements = table.FullCopy(self.VElements)
		self.WElements = table.FullCopy(self.WElements)
		self.ViewModelBoneMods = table.FullCopy(self.ViewModelBoneMods)

		self:CreateModels(self.VElements) 
		self:CreateModels(self.WElements) 

		if IsValid(self.Owner) then
			local vm = self.Owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
				if (self.ShowViewModel == nil or self.ShowViewModel) then
					vm:SetColor(Color(255, 255, 255, 255))
				end
			end
		end
	end
end

function SWEP:Holster()
	self.WeaponState = 0
	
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
		if not IsValid(vm) then return end
		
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
			self.ShowWorldModel = false
		else
			bone_ent = self
			self.ShowWorldModel = true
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
