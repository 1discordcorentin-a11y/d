-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/eml_spot/shared.lua
ENT.Base = "base_gmodentity";
ENT.Type = "anim";

ENT.PrintName		= "Special Pot";
ENT.Category 		= "EML";
ENT.Author			= "EnnX49";

ENT.Contact    		= "";
ENT.Purpose 		= "";
ENT.Instructions 	= "" ;
ENT.Freeze = true

ENT.Spawnable			= true;
ENT.AdminSpawnable		= true;

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Int", 1, "RedP")
    self:NetworkVar("Int", 2, "Ciodine")
    self:NetworkVar("Int", 3, "Time")
    self:NetworkVar("Int", 4, "MaxTime")
    self:NetworkVar("Int", 5, "Status")
end
