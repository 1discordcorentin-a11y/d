-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_collector/shared.lua
ENT.Base = "npc_base" 
ENT.Type = "ai" 
ENT.PrintName= "Collector NPC"
ENT.Category= "Roast"
ENT.Spawnable = true
ENT.AdminOnly = true

ENT.Name = "Gazza"
ENT.Model = "models/Humans/Group01/male_02.mdl"

ENT.Presets = {
	[1] = {name="Bertie", model="models/Humans/Group02/male_03.mdl", multiplyers={["meth"]=1.3}},
	[2] = {name="Gazza", model="models/Humans/Group01/male_02.mdl", multiplyers={["weed"]=1.1}},
	[3] = {name="Jamie B", model="models/Humans/Group03/Male_01.mdl", multiplyers={["cocaine"]=1.2}},
	[4] = {name="Sharon", model="models/Humans/Group03m/Female_02.mdl"},
	[5] = {name="Megan", model="models/Humans/Group02/Female_01.mdl"},
	-- Reserved for map / Pharmacy.AutoSpawn only (excluded from Cloud.NPC rotation picks — see Cloud.NPC.ReservedPresets.collector)
	-- Note: "models/player/..." models often T-pose on base_ai NPCs. Use an NPC-ready citizen model.
	[6] = {name="Pharmacy", model="models/Humans/Group01/male_04.mdl"},
}

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Preset")
end 


