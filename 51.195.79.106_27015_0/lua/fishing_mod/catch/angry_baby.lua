-- oink.industries
-- lua source: lua/fishing_mod/catch/angry_baby.lua
fishingmod.AddCatch{
	friendly = "Angry Baby",
	type = "fishing_mod_catch_angry_baby",
	rareness = 2000,
	yank = 0,
	mindepth = 200,
	maxdepth = 20000,
	expgain = 50,
	levelrequired = 3,
	remove_on_release = false,
	value = 150,
	scalable = "box",
	bait = {
		"models/props_junk/watermelon01.mdl",
		"models/props_junk/watermelon01_chunk01a.mdl",
		"models/props_junk/watermelon01_chunk01b.mdl",
		"models/props_junk/watermelon01_chunk01c.mdl",
	},
}

local ENT = {}

ENT.Type = "anim"
ENT.Base = "fishing_mod_base"

if SERVER then
	fishingmod.AngryBabies = fishingmod.AngryBabies or {}

	function ENT:Initialize()
		self:SetModel("models/props_c17/doll01.mdl")
		self:SetMoveType( MOVETYPE_VPHYSICS )
		self:SetSolid( SOLID_VPHYSICS )
		self:SetCollisionGroup(COLLISION_GROUP_INTERACTIVE)
		self:StartMotionController()
		self.is_recatchable = true

		local phys = self:GetPhysicsObject()
		if phys:IsValid() then
			phys:SetMass(100)
			phys:SetDamping(0,0)
			phys:Wake()
			phys:SetBuoyancyRatio( 0 )
		end

		fishingmod.AngryBabies[self] = true
	end

	timer.Create("AngryBaby:FindTarget", 1, 0, function()
		local entities = {}
		for entity in ValidPairs(fishingmod.AngryBabies) do
			table.insert(entities, entity)
		end
		if #entities == 0 then return end
		local self = table.iRandom(entities)
		for _, entity in ipairs(ents.FindInSphere(self:GetPos(), 10000)) do
			if entity:GetClass() == "prop_physics" and entity:WaterLevel() >= 1 and string.find(entity:GetModel() or "", "melon", nil, true) then
				fishingmod.AngryBabyTarget = entity
			elseif entity:GetClass() == "prop_physics" and string.find(entity:GetModel() or "", "melon", nil, true) then
				fishingmod.AngryBabyTarget = entity
			elseif entity:GetClass() == "prop_physics" and (entity:GetClass() ~= "fishing_mod_catch_angry_baby" and entity:GetVelocity():Length() > 20) then
				fishingmod.AngryBabyTarget = entity
			end
		end
	end)

	function ENT:PhysicsSimulate(phys, deltatime)
		if self.dead then return end
		phys:Wake()

		if self:WaterLevel() >= 3 then
			phys:SetDamping(3,0)
			if constraint.FindConstraint(self, "Weld") then
				phys:AddVelocity(VectorRand()*1000)
				phys:AddAngleVelocity(VectorRand()*5000)
				return
			end

			if IsValid(self.target) then
				phys:AddVelocity((self.target:GetPos() - self:GetPos()))
				phys:AddAngleVelocity(VectorRand()*2000)
			else
				phys:AddVelocity(VectorRand()*200)
				phys:AddAngleVelocity(VectorRand()*2000)
			end
		else
			phys:SetDamping(1, 0)
			if math.random() > 0.95 then
				if IsValid(self.target) then
					phys:AddVelocity((self.target:GetPos() - self:GetPos()):GetNormalized()*100)
					phys:AddAngleVelocity(VectorRand()*2000)
				else
					phys:AddVelocity(VectorRand()*200)
					phys:AddAngleVelocity(VectorRand()*2000)
				end
			end
		end
	end

	function ENT:Revive()
		self.dead = false
	end

	function ENT:OnTakeDamage(dmginfo)
		self:TakePhysicsDamage(dmginfo)
		if (dmginfo:GetDamageType() == DMG_BURN or dmginfo:GetDamage() > 10) and not self.dead then
			self.dead = true
			self:GetPhysicsObject():SetBuoyancyRatio( 1 )
			self:EmitSound("ambient/creatures/teddy.wav", 100, math.random(90,110))
		end
	end

	function ENT:Think()
		if self.dead then return end

		self.target = fishingmod.AngryBabyTarget

		self:PhysWake()

		self:NextThink(CurTime()+0.3)
		return true
	end

end

scripted_ents.Register(ENT, "fishing_mod_catch_angry_baby", true)
