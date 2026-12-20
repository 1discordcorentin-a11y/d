-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/turfs/sh_turfs.lua
Gangs.Turfs = Gangs.Turfs or {}

Gangs.Turfs.Spots = {
    ["residential"] = true,
    ["farm"] = true,
    ["beach"] = true,
    ["industrial"] = true,
    -- ["sand island"] = true,
    ["hoboville"] = true,
    ["meth buyer"] = true,
    ["underground garage"] = true,
    ["suburban"] = true,
    ["sewers"] = true,
    -- ["grass island"] = true
}

function Gangs.GetTurfZone(ply)
	for k, v in pairs(Gangs.Turfs.Spots) do
		if Cloud.Zone.InMapArea(ply, k) then
			return k
		end
	end
end

-- Lives per gang for "gang_lives" mode (no NLR until gang runs out of lives, then they get NLR)
Gangs.Turfs.LivesPerGang = Cloud.DevMode && 2 || 20

timer.Simple(1, function()
	Turfs.Register("gang", function(ply) return ply:GetGang() end, function(gang) return Gangs.GetColor(gang) end, SERVER && Gangs.Turfs.Start, SERVER && Gangs.Turfs.End, 2, Color(160, 0, 0, 50), nil, nil, nil, "Gang Turf - Zone Control")
	-- Kill-based battle (no NLR, score by kills only) - map turf that runs on the same spots
	Turfs.Register("gang_kills", function(ply) return ply:GetGang() end, function(gang) return Gangs.GetColor(gang) end, SERVER && Gangs.Turfs.Start, SERVER && Gangs.Turfs.End, 2, Color(100, 0, 160, 50), "kills", 30, nil, "Gang Turf - Kill Race")
	-- Limited lives: no NLR, each gang has X lives; when a gang hits 0 lives they get NLR (cannot return to zone)
	Turfs.Register("gang_lives", function(ply) return ply:GetGang() end, function(gang) return Gangs.GetColor(gang) end, SERVER && Gangs.Turfs.Start, SERVER && Gangs.Turfs.End, 2, Color(160, 80, 0, 50), "lives", nil, Gangs.Turfs.LivesPerGang, "Gang Turf - Limited Lives")
end)
