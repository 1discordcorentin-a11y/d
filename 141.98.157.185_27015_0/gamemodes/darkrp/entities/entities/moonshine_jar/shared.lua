-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/moonshine_jar/shared.lua
ENT.Type = "anim"

ENT.PrintName = "Moonshine"
ENT.Author = ""
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = "models/cg/moonshine_rack/moonshine_jar.mdl"
ENT.SmallEnt = true
ENT.NoOwner = true

MoonshineJar = MoonshineJar or {}
MoonshineJar.DrinkTime = 40
MoonshineJar.MaxDrunkTime = 160
MoonshineJar.SickJars = 4
MoonshineJar.DeathJars = 6

Prices.Register("moonshine", 10000, 10000)

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Amount")
end

function ENT:GetSeizeReward()
	return math.Round(Prices.CPEffectedPrice("moonshine") * self:GetAmount() / 2)
end

