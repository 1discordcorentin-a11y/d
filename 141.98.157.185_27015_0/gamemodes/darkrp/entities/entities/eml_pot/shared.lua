-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/eml_pot/shared.lua
ENT.Base = "base_gmodentity";
ENT.Type = "anim";

ENT.PrintName		= "Pot";
ENT.Category 		= "EML";
ENT.Author			= "EnnX49";

ENT.Contact    		= "";
ENT.Purpose 		= "";
ENT.Instructions 	= "" ;

ENT.Spawnable			= false;
ENT.AdminSpawnable		= false;
ENT.Freeze = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Int", 1, "Macid")
    self:NetworkVar("Int", 2, "Sulfur")
    self:NetworkVar("Int", 3, "Time")
    self:NetworkVar("Int", 4, "MaxTime")
    self:NetworkVar("Int", 5, "Status")
end
