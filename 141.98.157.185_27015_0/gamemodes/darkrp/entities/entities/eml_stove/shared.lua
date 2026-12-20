-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/eml_stove/shared.lua
ENT.Base = "base_gmodentity";
ENT.Type = "anim";

ENT.PrintName		= "Stove";
ENT.Category 		= "EML";
ENT.Author			= "EnnX49";

ENT.Contact    		= "";
ENT.Purpose 		= "";
ENT.Instructions 	= "" ;
ENT.Freeze = true 
ENT.SeizeReward = 4000

ENT.Spawnable			= false;
ENT.AdminSpawnable		= false;
ENT.MaxGas = 600

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Int", 1, "Gas")
end
