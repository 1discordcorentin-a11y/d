-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/eml_macid/shared.lua
ENT.Base = "base_gmodentity";
ENT.Type = "anim";

ENT.PrintName		= "Muriatic Acid";
ENT.Category 		= "EML";
ENT.Author			= "EnnX49";

ENT.Contact    		= "";
ENT.Purpose 		= "";
ENT.Instructions 	= "" ;

ENT.Spawnable			= true;
ENT.AdminSpawnable		= true;
ENT.SmallEnt = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Int", 1, "Amount")
end
