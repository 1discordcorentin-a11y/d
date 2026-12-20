-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/selection_event/sh_cfg.lua
Cloud.Questions.Register("join_gang_selection", "Gang Event", "Join %s?", 1, true, 40, 1)

nw.Register "inGangEvent"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetLocalPlayer()

function PLAYER:InGangEvent()
	return self:GetNetVar("inGangEvent")
end

Gangs.TeamSelectionTime = 40

-- Infer arena block size from a map file name (e.g. turf_forest_2x2 -> 2, 2).
function Gangs.InferTurfMapSize(mapName)
	if not mapName or mapName == "" then return nil, nil end
	local lower = string.lower(mapName)
	if string.find(lower, "2x2", 1, true) then return 2, 2 end
	if string.find(lower, "1x1", 1, true) then return 1, 1 end
	return nil, nil
end

function Gangs.ParseTurfMapSizeInput(text)
	if not text or text == "" then return nil, nil end
	local w, h = string.match(string.lower(text), "(%d+)x(%d+)")
	if w and h then return tonumber(w), tonumber(h) end
	return nil, nil
end
