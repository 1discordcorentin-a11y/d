-- oink.industries
-- lua source: lua/fishing_mod/catch/present.lua
fishingmod.AddCatch{
	friendly = "Present",
	type = "fishing_mod_catch_present",
	rareness = 20000,
	yank = 100,
	force = 0,
	mindepth = 0,
	maxdepth = 20000,
	expgain = 50,
	levelrequired = 0,
	remove_on_release = false,
	bait = "none"
}

local ENT = {}

ENT.Type = "anim"
ENT.Base = "fishing_mod_base"

PrecacheParticleSystem("bday_confetti")

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/effects/bday_gib0" .. math.random(1, 4) .. ".mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)

		self:SetSkin(math.random(0, 1))
	end

	function ENT:SellValue(ply, value)
		return math.random(100, 2000)
	end

	function ENT:PostSell(ply, value)
		ParticleEffect("bday_confetti", ply:GetPos(), angle_zero, ply)
		ply:EmitSound("misc/happy_birthday.wav", 100, 100)
		timer.Create("Fishingmod:Present" .. ply:EntIndex(), 0.2, math.Round(value / 100), function()
			if not ply:IsValid() then return end
			ply:EmitSound("ambient/levels/labs/coinslot1.wav", 100, math.random(90, 110))
		end)
	end
end
scripted_ents.Register(ENT, "fishing_mod_catch_present", true)

