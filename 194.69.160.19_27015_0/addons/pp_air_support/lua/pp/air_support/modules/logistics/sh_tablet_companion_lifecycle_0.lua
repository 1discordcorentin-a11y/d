-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/logistics/sh_tablet_companion_lifecycle.lua
local COMPANION_HEALTH = 500
local REMAINS = "pp_tablet_companion_wreck"
local CHASSIS = "models/mw4_combat_drone/drone.mdl"
local FRAGMENTS = {"models/gibs/manhack_gib01.mdl", "models/gibs/manhack_gib03.mdl"}
local KEEP, FADE, MAX_FALL = 10, 1.5, 12
local MIN_BOUNDS, MAX_BOUNDS = Vector(-22, -22, -10), Vector(22, 22, 10)
local SHELL_MIN, SHELL_MAX = Vector(-19, -19, -13), Vector(19, 19, 7)
local wreck = {
	Type = "anim",
	Base = "base_anim",
	PrintName = "Débris du compagnon",
	Spawnable = false,
	AdminOnly = true,
	DoNotDuplicate = true,
	PhysgunDisabled = true,
	RenderGroup = RENDERGROUP_TRANSLUCENT,
}

function wreck:SetupDataTables()
	self:NetworkVar("Float", 0, "CompanionFadeAt")
end

if SERVER then
	local function setFade(ent, at)
		ent:SetCompanionFadeAt(at)
		ent:NextThink(at + FADE)
	end

	function wreck:Initialize()
		self:DrawShadow(false)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		if self:GetModel() == CHASSIS then
			self:PhysicsInitBox(SHELL_MIN, SHELL_MAX, "metal")
			local rotors = self:FindBodygroupByName("rotors")
			if rotors >= 0 then self:SetBodygroup(rotors, 0) end
		else
			self:PhysicsInit(SOLID_VPHYSICS)
		end
		self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
		local phys = self:GetPhysicsObject()
		if not IsValid(phys) then
			self:Remove()
			return
		end
		phys:AddGameFlag(bit.bor(FVPHYSICS_NO_IMPACT_DMG, FVPHYSICS_NO_PLAYER_PICKUP))
		phys:SetMass(self:GetModel() == CHASSIS and 9 or 0.6)
		phys:Wake()
		setFade(self, CurTime() + MAX_FALL + KEEP)
	end

	function wreck:PhysicsCollide(data)
		if not self.CompanionPieces or self.CompanionTouchedGround then return end
		if math.abs(data.HitNormal.z) < 0.4 or data.HitPos.z > self:GetPos().z + 2 then return end
		self.CompanionTouchedGround = true
		local at = CurTime() + KEEP
		setFade(self, at)
		for _, part in ipairs(self.CompanionPieces) do
			if IsValid(part) then setFade(part, at) end
		end
		self:EmitSound("physics/metal/metal_box_impact_hard1.wav", 67, 103, 0.56)
	end

	function wreck:Think()
		local finish = self:GetCompanionFadeAt() + FADE
		if CurTime() >= finish then
			self:Remove()
			return
		end
		self:NextThink(finish)
		return true
	end
else
	function wreck:DrawTranslucent()
		local at = self:GetCompanionFadeAt()
		if at <= 0 or CurTime() <= at then
			self:DrawModel()
			return
		end
		local opacity = math.Clamp(1 - (CurTime() - at) / FADE, 0, 1)
		if opacity <= 0 then return end
		local oldBlend = render.GetBlend()
		render.SetBlend(oldBlend * opacity)
		self:DrawModel()
		render.SetBlend(oldBlend)
	end
end

scripted_ents.Register(wreck, REMAINS)

local function piece(model, pos, angles)
	local ent = ents.Create(REMAINS)
	if not IsValid(ent) then return end
	ent:SetPos(pos)
	ent:SetAngles(angles)
	ent:SetModel(model)
	ent:Spawn()
	if not IsValid(ent) or ent:IsMarkedForDeletion() then return end
	return ent, ent:GetPhysicsObject()
end

local function retire(care, destroyed)
	if care.CompanionRetired then return end
	care.CompanionRetired = true
	local owner = care.CareRecipient
	if IsValid(owner) and owner.PPTabletPersonalCare == care then owner.PPTabletPersonalCare = nil end
	care.CareRecipient = nil
	local pos, angles = care:GetPos(), care:GetAngles()
	care:SetNotSolid(true)
	care:SetNoDraw(true)
	care:Remove()
	local shell, phys = piece(CHASSIS, pos, angles)
	if not shell then return end
	shell.CompanionPieces = {}
	phys:SetVelocity(Vector(0, 0, -26))
	phys:AddAngleVelocity(Vector(28, 12, 8))
	if not destroyed then
		shell:EmitSound("ambient/machines/spindown.wav", 69, 108, 0.55)
		return
	end
	shell:EmitSound("ambient/energy/spark2.wav", 72, 92, 0.8)
	local spark = EffectData()
	spark:SetEntity(shell)
	spark:SetOrigin(pos)
	spark:SetNormal(vector_up)
	spark:SetMagnitude(1)
	spark:SetScale(1)
	util.Effect("StunstickImpact", spark, true, true)
	util.Effect("Sparks", spark, true, true)
	for i, model in ipairs(FRAGMENTS) do
		local side = i == 1 and -1 or 1
		local spread = angles:Right() * side
		local part, body = piece(model, pos + spread * 8, angles)
		if part then
			shell.CompanionPieces[#shell.CompanionPieces + 1] = part
			shell:DeleteOnRemove(part)
			body:SetVelocity(spread * 67 + Vector(0, 0, 39))
			body:AddAngleVelocity(Vector(95 * side, 36, 58))
		end
	end
end

return function(definition)
	local setup = definition.SetupDataTables
	function definition:SetupDataTables()
		setup(self)
		self:NetworkVar("Entity", 2, "CompanionOperator")
	end
	if not SERVER then return end
	local initialize, step = definition.Initialize, definition.Think
	function definition:Initialize()
		initialize(self)
		if not IsValid(self.CareRecipient) or self:IsMarkedForDeletion() then return end
		self.PPTabletBurnable = true
		if self.SupportMode == "guard" then self:AddFlags(FL_OBJECT) end
		self:SetCompanionOperator(self.CareRecipient)
		self:SetOwner(NULL)
		self:SetMaxHealth(COMPANION_HEALTH)
		self:SetHealth(COMPANION_HEALTH)
		self.CompanionRemainingHP = COMPANION_HEALTH
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(MIN_BOUNDS, MAX_BOUNDS)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	end

	function definition:OnTakeDamage(info)
		if self.CompanionRetired or self:GetNoDraw() or not IsValid(self.CareRecipient) then return 0 end
		local loss = info:GetDamage()
		if loss <= 0 then return 0 end
		local rest = math.max(0, self.CompanionRemainingHP - loss)
		self.CompanionRemainingHP = rest
		self:SetHealth(math.ceil(rest))
		if rest == 0 then retire(self, true) end
		return loss
	end

	function definition:Think()
		local ply = self.CareRecipient
		if IsValid(ply) and ply.PPTabletPersonalCare == self and CurTime() >= self.ExpiresAt then
			retire(self, false)
			return
		end
		local hidden = self:GetNoDraw()
		local result = step(self)
		if not self:IsMarkedForDeletion() and self:GetNoDraw() ~= hidden then self:SetNotSolid(self:GetNoDraw()) end
		return result
	end
end

