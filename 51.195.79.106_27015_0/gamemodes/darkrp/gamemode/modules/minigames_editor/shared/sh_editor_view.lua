-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/shared/sh_editor_view.lua
local editor = DarkRP.MinigamesEditor
editor.RestrictEditorViewToWorld = false

function editor.IsEditorPosition(pos)
	if not isvector(pos) then return false end

	for axis = 1, 3 do
		local coordinate = pos[axis]
		if coordinate ~= coordinate or coordinate < -32768 or coordinate > 32768 then return false end
	end

	return true
end

function editor.CanUseEditor(pl)
	if not IsValid(pl) or not pl:IsPlayer() or pl:IsBot() then return false, "invalid_player" end
	if not pl:HasAccess("minigames") then return false, "access_denied" end
	if not pl:Alive() then return false, "dead" end
	if pl:InVehicle() then return false, "in_vehicle" end
	if pl:IsRPSuspended() then return false, "rp_suspended" end
	if pl:GetObserverMode() ~= OBS_MODE_NONE or pl:GetMoveType() == MOVETYPE_OBSERVER then return false, "observer" end
	if pl:GetNWBool("RaySpectating") then return false, "spectating" end
	if pl:GetViewEntity() ~= pl then return false, "view_entity" end

	if SERVER then
		if pl.mid_spawn then return false, "spawning" end
	else
		local calcView = hook.GetTable().CalcView
		if not pl:GetNWBool("ExitSpawnView") or (SpawnView and SpawnView.forcedShow) or (calcView and calcView.SpawnView) then
			return false, "spawn_view"
		end
	end

	return true
end

