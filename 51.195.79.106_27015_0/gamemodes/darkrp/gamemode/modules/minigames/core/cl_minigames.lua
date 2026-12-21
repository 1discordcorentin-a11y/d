-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/core/cl_minigames.lua
local minigames = DarkRP.Minigames
if minigames.active then minigames.active:Finish("reload") end

hook.Add("HUDDrawDoorData", "DarkRP.Minigames.HideDoorTargetID", function(ent)
	if ent:isDoor() and LocalPlayer():GetNWInt("match_instance", 0) > 0 then return true end
end)

local current, scenario, instance, missingRegistration, missingSettings
hook.Add("Think", "DarkRP.Minigames", function()
	local pl = LocalPlayer()
	if not IsValid(pl) then
		local active = minigames.GetActive()
		if active then active:Finish("reload") end
		return
	end
	local name, id, revision, confirmed = minigames.GetClientIdentity(pl)
	if not name then return end
	if id == instance and name ~= scenario and current and current.settingsRevision and not confirmed then return end

	if name == scenario and id == instance
		and not (missingRegistration and minigames.scenarios[name])
		and not missingSettings
		and (not current or not current.settingsRevision or revision == 0 or current.settingsRevision == revision)
		and (not current or current:IsActive() or current.finishReason ~= "reload") then
		return
	end

	local active = minigames.GetActive()
	if active then active:Finish("left") end
	if id ~= instance then minigames.CloseClientSettings(instance, id) end
	current, scenario, instance, missingRegistration, missingSettings = nil, name, id, nil, nil
	if name == "" then return end
	-- Readiness is a registry lookup, not a repeated attempt to run failing effects.
	if not minigames.scenarios[name] then missingRegistration = true return end
	if not minigames.EnsureClientSettings(name, id, revision) then missingSettings = true return end

	current = minigames.Create(name, id)
	if current then current:Start() end
end)

