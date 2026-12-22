-- oink.industries
-- lua source: addons/bank_vault/lua/entities/br_money_case/shared.lua
ENT.Base = "base_gmodentity";
ENT.Type = "anim";

ENT.PrintName		= "Money Case";
ENT.Category 		= "JustRP #1 - Найкращий РП сервер";
ENT.Author			= "EnnX49";

ENT.Contact    		= "";
ENT.Purpose 		= "";
ENT.Instructions 	= "" ;

ENT.Spawnable			= true;
ENT.AdminSpawnable		= true;

hook.Add("ShouldCollide", "Money Case Collision", function(a, b)
	if a:GetClass() == "br_money_case" and b:GetClass() == "br_money_case" then
		return false
	end
end)
