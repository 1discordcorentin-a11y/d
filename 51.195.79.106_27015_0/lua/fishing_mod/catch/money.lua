-- oink.industries
-- lua source: lua/fishing_mod/catch/money.lua
fishingmod.AddCatch{
	friendly = "Small Money",
	type = "fishing_mod_catch_money",
	rareness = 2000,
	yank = 100,
	mindepth = 0,
	maxdepth = 20000,
	expgain = 50,
	levelrequired = 0,
	remove_on_release = false,
	bait = {
		"models/props_c17/cashregister01a.mdl",
	}
}

local ENT = {}

ENT.Type = "anim"
ENT.Base = "fishing_mod_base"

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/props/cs_assault/Money.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
	end

	function ENT:SellValue(ply, value)
		return math.random(300)
	end
end

scripted_ents.Register(ENT, "fishing_mod_catch_money", true)

fishingmod.AddCatch{
	friendly = "Big Money",
	type = "fishing_mod_catch_money_big",
	rareness = 200000,
	yank = 100,
	force = 0,
	mindepth = 0,
	maxdepth = 20000,
	expgain = 50,
	levelrequired = 0,
	remove_on_release = false,
	bait = {
		"models/props_c17/cashregister01a.mdl",
		"models/props_misc/cash_register.mdl",
	}
}


local ENT = {}

ENT.Type = "anim"
ENT.Base = "fishing_mod_base"

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/props/cs_assault/MoneyPalletA.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
	end

	function ENT:SellValue(ply, value)
		return math.random(10000, 15000)
	end

	function ENT:PostSell(ply, value)
		timer.Create("Fishingmod:BigMoneyCatch" .. ply:EntIndex(), 0.1, 50, function()
			if not ply:IsValid() then return end
			ply:EmitSound("ambient/levels/labs/coinslot1.wav", 100, math.random(90, 110))
		end)
	end
end

scripted_ents.Register(ENT, "fishing_mod_catch_money_big", true)
