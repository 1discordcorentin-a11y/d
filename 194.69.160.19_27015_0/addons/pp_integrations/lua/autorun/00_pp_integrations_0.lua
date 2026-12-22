-- oink.industries
-- lua source: addons/pp_integrations/lua/autorun/00_pp_integrations.lua
if SERVER then
	PP = PP or {}
	local excluded = {
		["2206993805"] = true,
		["2480817151"] = true,
		["2696785946"] = true,
		["2888113484"] = true,
		["3172610890"] = true,
		["3172611631"] = true,
	}
	-- La collection, son cache et les autoruns tiers peuvent tous déclarer ces anciennes bibliothèques.
	PP.WorkshopExcluded = excluded
	if not PP.WorkshopFilter then
		local original = resource.AddWorkshop
		PP.WorkshopFilter = function(id, ...)
			if PP.WorkshopExcluded[tostring(id)] then return end

			return original(id, ...)
		end
		resource.AddWorkshop = PP.WorkshopFilter
	end
end

if SERVER then AddCSLuaFile() end
return include("pp/integrations/bootstrap.lua").Early()

