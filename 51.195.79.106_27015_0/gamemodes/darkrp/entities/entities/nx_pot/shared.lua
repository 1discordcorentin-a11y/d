-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_pot/shared.lua
ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.Type = "anim"
ENT.RenderGroup = RENDERGROUP_BOTH

nxpot = nxpot or {}
nxpot.plants = {}

nxpot.plants.weed = {
	model = "models/grinchfox/rp/weed.mdl",
	seedbag_skin = 0,
	needs_light = false,
	grow_time = 8 * 60,
	max_age = 1,
	fert_loose_chance = 3,
	loose_plant = true,
	name = DarkRP.getPhrase("weed")
}

nxpot.plants.orange = {
	model = "models/grinchfox/rp/orangetree.mdl",
	seedbag_skin = 1,
	needs_light = false,
	grow_time = 5 * 60,
	fruit_grow_time = 1 * 60,
	fert_loose_chance = 10,
	fruits = 5,
	max_age = 2,
	postharvest_age = 1,
	loose_plant = false,
	age_scaledown = 0.02,
	name = DarkRP.getPhrase("orange")
}

function ENT:SetupDataTables()
	self:NetworkVar( "Float", 0, "Age" )
	self:NetworkVar( "Float", 1, "Fruit" )
	self:NetworkVar( "Float", 2, "Light" )
	self:NetworkVar( "String", 0, "Plant" )

	--[[if CLIENT then -- This shit isnt working, now I have to check manually
		self:NetworkVarNotify( "Age", self.OnAgeChanged )
		self:NetworkVarNotify( "Plant", self.OnPlantChanged )
	end]]
end

ENT.ANIM_SHAKE = 0
ENT.ANIM_FERT = 1


