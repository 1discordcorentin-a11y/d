-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/eml_jar/shared.lua
ENT.Base = "base_gmodentity";
ENT.Type = "anim";

ENT.PrintName		= "Jar";
ENT.Category 		= "EML";
ENT.Author			= "EnnX49";

ENT.Contact    		= "";
ENT.Purpose 		= "";
ENT.Instructions 	= "" ;

ENT.Spawnable			= false;
ENT.AdminSpawnable		= false;

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Int", 1, "Macid")
    self:NetworkVar("Int", 2, "Iodine")
    self:NetworkVar("Int", 3, "Water")
    self:NetworkVar("Int", 4, "Progress")
    self:NetworkVar("Int", 5, "Status")
end
