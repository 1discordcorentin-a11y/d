-- oink.industries
-- lua source: addons/m9k/lua/autorun/sh_copy_stats.lua
local stats_to_copy = {
	["Damage"] = true,
	["TickDelay"] = true,
	["RPM"] = true,
	["KickUp"] = true,
	["KickDown"] = true,
	["KickHorizontal"] = true,
	["NumShots"] = true,
	["Spread"] = true,
	["IronAccuracy"] = true,
	["DefaultClip"] = true,
	["ClipSize"] = true,
	["FireModes"] = true,
	["SelectiveFire"] = true,

}

local function CopyStats()
	for k, v in pairs(weapons.GetList()) do
		if v.CopyStats then
			local wep_to_copy = weapons.GetStored(v.CopyStats)
			for stat, _ in pairs(stats_to_copy) do

				if stat == "RPM" && wep_to_copy.TickRate then
					continue
				end

				if v then
					local wep = weapons.GetStored(v.ClassName)
					wep.Primary[stat] = wep_to_copy.Primary[stat]
				end
			end
			print("M9K | Copied stats from " .. v.CopyStats .. " to " .. v.ClassName)
		end
	end
end
hook.Add("InitPostEntity", "M9K.CopyStats", CopyStats)
