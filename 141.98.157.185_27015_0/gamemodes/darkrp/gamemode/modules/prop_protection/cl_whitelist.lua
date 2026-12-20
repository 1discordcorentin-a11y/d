-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/prop_protection/cl_whitelist.lua
http.Fetch('https://cloud-gaming.co.uk/darkrp/whitelist.php', function(body)
	local contents = {}
	for k, v in ipairs(util.JSONToTable(body)) do
		if (v.Model != "") then
			contents[#contents + 1] = {type = 'model', model = v.Model} 
		end
	end
	spawnmenu.AddPropCategory("", "Whitelist", contents, "icon16/cog.png", 1000, 0)
end)

-- button 4 = spawn menu "is this tool allowed?" probe (GMod UpdateToolDisabledStatus).
-- Must return true there or every tool is treated as disabled / hidden.
hook.Add("CanTool", "Cloud.PP.CanTool", function(pl, trace, tool, toolObj, button)
	if button == 4 then return true end

	local ent = trace.Entity
	return !IsValid(ent) or tool == "event_map"
end)

local function IsOnDuty()
	return LocalPlayer():IsStaff() && (LocalPlayer():Team() == TEAM_ADMIN || LocalPlayer():Team() == TEAM_MOD || LocalPlayer():IsSeniorAdmin())
end

hook.Add("PhysgunPickup", "Cloud.PP.PhysgunPickup", function(pl, ent)
	if !IsOnDuty() then return false end
end)

function GM:GravGunPunt(pl, ent)
	return false
end

function ENTITY:CPPIGetOwner()
	if self.Getowning_ent then
		return self:Getowning_ent() or nil
	end
end
