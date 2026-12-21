-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/presentation/sh_music.lua
local minigames = DarkRP.Minigames
local warsowPath = "sound/nxrp/music/warsow/"

function minigames.GetMatchMusicLabel(path)
	if type(path) ~= "string" or #path > 128 then return end
	local warsow = path:match("^sound/nxrp/music/warsow/warsow0%d%d_([%w_]+)%.ogg$")
	if warsow then return "Warsow: " .. warsow:gsub("_", " ") end
	local hl2 = path:match("^sound/music/(hl[12]_song[%w_]*)%.mp3$")
	if hl2 then return "Half-Life 2: " .. hl2 end
end

function minigames.FindWarsowMusic()
	local tracks, postmatch = {}, {}
	for _, name in ipairs(file.Find(warsowPath .. "*.ogg", "GAME") or {}) do
		if minigames.GetMatchMusicLabel(warsowPath .. name) then
			table.insert(tracks, warsowPath .. name)
		elseif name:match("^postmatch_%d+%.ogg$") then
			table.insert(postmatch, warsowPath .. name)
		end
	end

	return tracks, postmatch
end

if SERVER then
	local tracks, postmatch = minigames.FindWarsowMusic()
	for _, path in ipairs(tracks) do resource.AddSingleFile(path) end
	for _, path in ipairs(postmatch) do resource.AddSingleFile(path) end
end

