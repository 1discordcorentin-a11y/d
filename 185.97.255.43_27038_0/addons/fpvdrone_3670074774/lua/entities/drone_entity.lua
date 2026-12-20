-- oink.industries
-- lua source: addons/fpvdrone_3670074774/lua/entities/drone_entity.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName		= "Боевой Дрон"
ENT.Category        = "Drones"
ENT.Spawnable		= true

ENT.armor = 400 
ENT.defArmor = nil 
ENT.Enabled = true 
ENT.wait = 0
ENT.AllowControl = false 
ENT.PropellersPitch = 95
ENT.SoundVolume = 100
ENT.nextMissile = 0 
ENT.Exploding = false

if CLIENT then
	function ENT:SetElements(tab)
		tab = tab or {
			["m"] = { type = "Model", model = "models/props_combine/combine_mine01.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
			["mine"] = { type = "Model", model = "models/props_combine/combine_mine01.mdl", bone = "", rel = "", pos = Vector(0, 0, 1), angle = Angle(180, 10, 0), size = Vector(1, 1, 1.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
			["m2"] = { type = "Model", model = "models/props_combine/combinecamera001.mdl", bone = "", rel = "", pos = Vector(10, -10, -3), angle = Angle(40, 45, 0), size = Vector(1.5, 1.5, 1.5), color = Color(0, 0, 0, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
			["m3"] = { type = "Model", model = "models/props_combine/combinecamera001.mdl", bone = "", rel = "", pos = Vector(10, 10, -3), angle = Angle(40, -45, 0), size = Vector(1.5, 1.5, 1.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
			["m4"] = { type = "Model", model = "models/props_combine/combinecamera001.mdl", bone = "", rel = "", pos = Vector(-10, -10, -3), angle = Angle(40, 140, 0), size = Vector(1.5, 1.5, 1.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
			["m5"] = { type = "Model", model = "models/props_combine/combinecamera001.mdl", bone = "", rel = "", pos = Vector(-10, 10, -3), angle = Angle(40, 225, 0), size = Vector(1.5, 1.5, 1.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
			["m6"] = { type = "Model", model = "models/hunter/plates/plate1x1.mdl", bone = "", rel = "", pos = Vector(30, -30, 6), angle = Angle(0, 0, 0), size = Vector(1, 1, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "models/airboat/airboat_blur02", skin = 0, bodygroup = {} },
			["m7"] = { type = "Model", model = "models/hunter/plates/plate1x1.mdl", bone = "", rel = "", pos = Vector(30, 30, 6), angle = Angle(0, 0, 0), size = Vector(1, 1, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "models/airboat/airboat_blur02", skin = 0, bodygroup = {} },
			["m8"] = { type = "Model", model = "models/hunter/plates/plate1x1.mdl", bone = "", rel = "", pos = Vector(-30, -30, 6), angle = Angle(0, 0, 0), size = Vector(1, 1, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "models/airboat/airboat_blur02", skin = 0, bodygroup = {} },
			["m9"] = { type = "Model", model = "models/hunter/plates/plate1x1.mdl", bone = "", rel = "", pos = Vector(-30, 30, 6), angle = Angle(0, 0, 0), size = Vector(1, 1, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "models/airboat/airboat_blur02", skin = 0, bodygroup = {} },
			["m10"] = { type = "Model", model = "models/hunter/tubes/tube2x2x025.mdl", bone = "", rel = "", pos = Vector(30, -30, 6), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(155, 155, 155, 255), surpresslightning = false, material = "phoenix_storms/metalset_1-2", skin = 0, bodygroup = {} },
			["m11"] = { type = "Model", model = "models/hunter/tubes/tube2x2x025.mdl", bone = "", rel = "", pos = Vector(30, 30, 6), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(155, 155, 155, 255), surpresslightning = false, material = "phoenix_storms/metalset_1-2", skin = 0, bodygroup = {} },
			["m12"] = { type = "Model", model = "models/hunter/tubes/tube2x2x025.mdl", bone = "", rel = "", pos = Vector(-30, -30, 6), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(155, 155, 155, 255), surpresslightning = false, material = "phoenix_storms/metalset_1-2", skin = 0, bodygroup = {} },
			["m13"] = { type = "Model", model = "models/hunter/tubes/tube2x2x025.mdl", bone = "", rel = "", pos = Vector(-30, 30, 6), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(155, 155, 155, 255), surpresslightning = false, material = "phoenix_storms/metalset_1-2", skin = 0, bodygroup = {} }
		}

		self.WElements = table.Copy(tab)
		self:CreateModels(self.WElements)
	end
else
	function ENT:Switch(n)
		self.Enabled = n
		self:SetNWBool("disabled", not n)
	end

	function ENT:SetArm(n)
		self.armor = n
		umsg.Start("upd_health_drone")
			umsg.Entity(self)
			umsg.String(tostring(self.armor))
		umsg.End()
	end
end

function ENT:GetUnit() return "UNIT " .. string.upper(string.sub(self:GetClass(), 7, 7)) .. "-" .. self:EntIndex() end
function ENT:GetDriver() return self:GetNWEntity("user") end

function ENT:OnRemove() 
	self:SetDriver(NULL) 
	if self.Sound then self.Sound:Stop() self.Sound = nil end
	
	if SERVER and IsValid(self.ghost) then
		if IsValid(self.ghost.dmg) then self.ghost.dmg:Remove() end
		self.ghost:Remove()
	end

	if CLIENT and self.WElements then
		for k, v in pairs(self.WElements) do
			if IsValid(v.modelEnt) then v.modelEnt:Remove() end
		end
	end
	return true
end

function ENT:SpawnFunction(ply, tr, ClassName)
	if not tr.Hit then return end
	local SpawnPos = tr.HitPos + tr.HitNormal * 32
	local ent = ents.Create(ClassName)
	ent:SetPos(SpawnPos)
	ent:Spawn()
	ent:Activate()
	ent.Owner = ply
	return ent
end

function ENT:SetDriver(ply)
	if CLIENT then return end
	local user = self:GetDriver()
	if IsValid(ply) and CurTime() < self.wait then return end
	self.wait = CurTime() + 0.3

	if IsValid(ply) and IsValid(user) then return end

	if IsValid(ply) then
		local weapon = ply:GetActiveWeapon()
		if IsValid(weapon) then self.plyWep = weapon:GetClass() end 
		if not ply:HasWeapon("weapon_crowbar") then
			ply:Give("weapon_crowbar")
			ply.PlyGotCrowbar = true 
		end
		ply:SelectWeapon("weapon_crowbar")

		local pos = ply:GetPos()
		ply.drones_oldpos = pos
		ply.drones_oldsolid = ply:GetSolid()
		ply:SetNWEntity("drone_", self)
		ply:DrawWorldModel(false)
		ply:DrawViewModel(false)
		ply:SetNoDraw(true)
		ply:SetSolid(SOLID_NONE)
		ply:SetMoveType(MOVETYPE_NOCLIP)
		ply:Flashlight(false)
		ply:AllowFlashlight(false)
		ply:GodEnable()

		self.ghost = ents.Create("entity_ghost_drone")
		if IsValid(self.ghost) then
			self.ghost:SetPos(pos)
			self.ghost:SetModel(ply:GetModel())
			self.ghost:SetAngles(Angle(0, ply:GetAngles().y, 0))
			self.ghost:SetNWEntity("user", ply)
			self.ghost:SetSequence(107)
			self.ghost:Spawn()

			self.ghost.dmg = ents.Create("entity_damager_drone")
			if IsValid(self.ghost.dmg) then
				self.ghost.dmg:SetPos(pos + Vector(0, 0, 35))
				self.ghost.dmg:SetNWEntity("user", ply)
				self.ghost.dmg:Spawn()
				self.ghost:SetParent(self.ghost.dmg)
			end
		end
	elseif IsValid(user) then
		user.drones_stopMoving = true 
		user:SetPos((IsValid(self.ghost) and self.ghost:GetPos()) or user.drones_oldpos or user:GetPos())
		user:SetNWEntity("drone_", NULL)
		
		if user.PlyGotCrowbar then
			if user:HasWeapon("weapon_crowbar") then user:StripWeapon("weapon_crowbar") end
			user.PlyGotCrowbar = nil
		end
		
		if self.plyWep and user:HasWeapon(self.plyWep) then 
			user:SelectWeapon(self.plyWep) 
			self.plyWep = nil
		end

		user:SetVelocity(Vector(0, 0, 0))
		user:DrawWorldModel(true)
		user:DrawViewModel(true)
		user:SetNoDraw(false)
		user:SetSolid(user.drones_oldsolid or SOLID_BBOX) 
		user.drones_oldsolid = nil
		user:SetMoveType(MOVETYPE_WALK)
		user:AllowFlashlight(true)
		
		if IsValid(self.ghost) then
			if IsValid(self.ghost.dmg) then self.ghost.dmg:Remove() end
			self.ghost:Remove()
		end
		
		user:GodDisable()
	end
	
	-- Дополнительная очистка на случай дисконнекта пользователя
	if not IsValid(ply) and IsValid(self.ghost) then
		if IsValid(self.ghost.dmg) then self.ghost.dmg:Remove() end
		self.ghost:Remove()
	end

	self:SetNWEntity("user", ply)
end

function ENT:Initialize()
	if CLIENT then
		self:SetElements()
		return
	end

	self:DrawShadow(false)
	self:SetModel("models/props_phx/construct/metal_plate2x2.mdl")
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)

	local phys = self:GetPhysicsObject()
	if IsValid(phys) then phys:SetMass(200) end

	if not self.Sound then
		self.Sound = CreateSound(self, "npc/manhack/mh_engine_loop1.wav")
		self.Sound:Play()
		self.Sound:ChangeVolume(self.SoundVolume)
	end
	self:StartMotionController()
	if not self.defArmor then self.defArmor = self.armor end
end

function ENT:Kamikaze()
	if CLIENT then return end
	if self.Exploding then return end
	self.Exploding = true

	local driver = self:GetDriver()
	if IsValid(driver) then self:SetDriver(NULL) end

	local pos = self:GetPos()
	
	-- Атрибуция урона владельцу для защиты от RDM в обход логов
	local attacker = IsValid(self.Owner) and self.Owner or self
	util.BlastDamage(self, attacker, pos, 300, 1000)

	local ef = EffectData()
	ef:SetOrigin(pos)
	util.Effect("Explosion", ef)

	self:EmitSound("ambient/explosions/explode_4.wav", 100, 100)
	self:Remove()
end

function ENT:OnTakeDamage(dmg)
	if CLIENT then return end
	self:TakePhysicsDamage(dmg)

	if not self.defArmor then self.defArmor = self.armor end
	if self.armor <= 0 then return end

	self:EmitSound("npc/manhack/grind" .. math.random(1, 5) .. ".wav", 100, 100)
	self:EmitSound("ambient/energy/spark" .. math.random(1, 6) .. ".wav", 100, 110)
	self:SetArm(self.armor - dmg:GetDamage())

	if self.armor <= 0 then 
		self:Kamikaze()
	end
end

function ENT:Draw()
	if SERVER then return end
	if not self.WElements then return end
		
	if not self.wRenderOrder then
		self.wRenderOrder = {}
		for k, v in pairs(self.WElements) do table.insert(self.wRenderOrder, 1, k) end
	end
		
	local driver = self:GetDriver()
	local isLocalDriver = IsValid(driver) and driver:SteamID() == LocalPlayer():SteamID()
		
	for _, name in ipairs(self.wRenderOrder) do
		if isLocalDriver and name == "mine" then continue end

		local v = self.WElements[name]
		if not v then self.wRenderOrder = nil break end
			
		local pos = self:GetPos()
		local ang = self:GetAngles()
		local model = v.modelEnt
		if not IsValid(model) then continue end
			
		model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z )
		ang:RotateAroundAxis(ang:Up(), v.angle.y)
		ang:RotateAroundAxis(ang:Right(), v.angle.p)
		ang:RotateAroundAxis(ang:Forward(), v.angle.r)
		model:SetAngles(ang)

		local matrix = Matrix()
		matrix:Scale(v.size)
		model:EnableMatrix("RenderMultiply", matrix)
		model:SetMaterial(v.material)
				
		render.SetColorModulation(v.color.r/255, v.color.g/255, v.color.b/255)
		render.SetBlend(v.color.a/255)
		model:DrawModel()
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
	end
end

function ENT:Use(activator, caller)
	if CLIENT then return end
	if not self.Enabled then return end
	if not activator:IsPlayer() then return end
	self:SetDriver(activator)
end

function ENT:FindTarget()
	if CLIENT then return end
	
	-- Оптимизация: сканирование радара 4 раза в секунду вместо каждого тика
	if (self.NextTargetFind or 0) > CurTime() then return end
	self.NextTargetFind = CurTime() + 0.25

	local driver = self:GetDriver()
	local bestTarget = NULL
	local maxDot = 0.80
	
	local myPos = self:GetPos()
	local myDir = self:GetForward()

	for _, ent in ipairs(ents.FindInSphere(myPos, 3000)) do
		if (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) and ent ~= driver and ent:Health() > 0 then
			local toTarget = (ent:WorldSpaceCenter() - myPos):GetNormalized()
			local dot = myDir:Dot(toTarget)
			
			if dot > maxDot then
				local tr = util.TraceLine({
					start = myPos,
					endpos = ent:WorldSpaceCenter(),
					filter = {self, driver}
				})
				
				if tr.Entity == ent then
					maxDot = dot
					bestTarget = ent
				end
			end
		end
	end
	self:SetNWEntity("Target", bestTarget)
end

function ENT:_Think()
	if CLIENT then
		if self:GetNWBool("nightvision") then
			local dlight = DynamicLight(self:EntIndex())
			if dlight then
				dlight.pos = self:GetPos()
				dlight.r = 255
				dlight.g = 255
				dlight.b = 255
				dlight.brightness = 1
				dlight.Decay = 1000
				dlight.Size = 1500
				dlight.DieTime = CurTime() + 0.2
			end
		end
		return
	end

	local user = self:GetDriver()
	if IsValid(user) and not user:Alive() then self:SetDriver(NULL) end

	if not self.Enabled then
		local ef = EffectData()
		ef:SetOrigin(self:GetPos())
		ef:SetAngles(self:GetAngles())
		util.Effect("drone_sparks", ef)
	end

	local phys = self:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end

	local vel = self:GetVelocity():Length()
	if self.Sound then
		self.Sound:ChangePitch(math.Clamp(vel * 0.255, self.PropellersPitch, 255))
	end
end

function ENT:Think()
	self:_Think()

	if CLIENT then
		self.WElements["m6"].angle = Angle(0, CurTime() * 1500, 0)
		self.WElements["m7"].angle = Angle(0, CurTime() * 1500, 0)
		self.WElements["m8"].angle = Angle(0, CurTime() * 1500, 0)
		self.WElements["m9"].angle = Angle(0, CurTime() * 1500, 0)
		return 
	end

	local user = self:GetDriver()
	if IsValid(user) then
		user:DrawWorldModel(false)
		user:DrawViewModel(false)
		user:SetNoDraw(true)
		
		local weapon = user:GetActiveWeapon()
		if IsValid(weapon) then
			weapon:SetNextPrimaryFire(CurTime() + 2)
			weapon:SetNextSecondaryFire(CurTime() + 2)
		end

		self:FindTarget()

		if user:KeyDown(IN_ATTACK) then
			self:Kamikaze()
		end

		if user:KeyDown(IN_ATTACK2) and CurTime() > self.nextMissile then
			local missile = ents.Create("entity_drone_missile")
			if IsValid(missile) then
				missile:SetPos(self:GetPos() + self:GetForward() * 60 - self:GetUp() * 15)
				missile:SetAngles(self:GetAngles())
				missile:SetOwner(user)
				missile:SetTarget(self:GetNWEntity("Target")) 
				missile:Spawn()
			end
			self.nextMissile = CurTime() + 2.5
			self:EmitSound("weapons/rpg/rocketfire1.wav", 90, 110)
		end
	end

	self:NextThink(CurTime())
	return true
end

function ENT:PhysicsSimulate(phys, delta)
	if CLIENT then return end
	if not self.Enabled then return SIM_NOTHING end

	local ang = phys:GetAngles()
	local avel = phys:GetAngleVelocity()
	local vel = phys:GetVelocity()
	local vecf = Vector(0, 0, 0)
	local angf = Vector(0, 0, 0)

	vecf = vecf + self:GetUp() * (573 + math.sin(CurTime() * 2) * 3)
	local vec = VectorRand()
	vec.z = 0
	vecf = vecf + vec * math.sin(CurTime()) * 20
	angf = angf + vec * math.sin(CurTime()) * 20
 
	local angp = math.NormalizeAngle(ang.p)
	local angr = math.NormalizeAngle(ang.r)
	local user = self:GetDriver()

	if IsValid(user) then
		local speed = user:KeyDown(IN_SPEED) and 2.5 or 1
		if user:KeyDown(IN_MOVELEFT) then angf = angf + Vector(-100, 0, 150) * speed end
		if user:KeyDown(IN_MOVERIGHT) then angf = angf + Vector(100, 0, -150) * speed end
		if user:KeyDown(IN_JUMP) then vecf = vecf + vector_up * 500 * speed end
		if user:KeyDown(IN_DUCK) then vecf = vecf - vector_up * 500 * speed end
		if user:KeyDown(IN_FORWARD) then
			vecf = vecf + self:GetForward() * 1000 * speed + self:GetUp() * 75 * speed
			angf = angf + Vector(0, 10 * speed, 0)
		end
		if user:KeyDown(IN_BACK) then
			vecf = vecf - self:GetForward() * 1000 * speed + self:GetUp() * 75 * speed
			angf = angf - Vector(0, 10 * speed, 0)
		end
	end

	angf = angf - Vector(angr, angp, 0) * 7
	angf = angf - avel * delta * 90
	vecf = vecf - vel * delta * 200

	return angf, vecf, SIM_GLOBAL_ACCELERATION
end

if CLIENT then
	ENT.wRenderOrder = nil
	function ENT:CreateModels(tab)
		if not tab then return end
		for k, v in pairs(tab) do
			if (v.type == "Model" and v.model and v.model != "" and (not IsValid(v.modelEnt) or v.createdModel != v.model) and string.find(v.model, ".mdl") and file.Exists(v.model, "GAME")) then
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
end
