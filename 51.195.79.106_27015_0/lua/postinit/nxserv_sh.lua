-- oink.industries
-- lua source: lua/postinit/nxserv_sh.lua
server = {
	region = {
		area = "ru",
		lang = "ru",
		shop = "ru",
	},
}

if file.Exists("gserv-settings.lua", "LUA") then
	local data = include("gserv-settings.lua")
	if data then
		table.Merge(server, data)
	end
	if SERVER then
		AddCSLuaFile("gserv-settings.lua")

		if file.Exists("gserv-settings-sv.lua", "LUA") then
			local data = include("gserv-settings-sv.lua")
			if data then
				table.Merge(server, data)
			end
		end
	end
end

nxserv = {}

nxserv.region_area = server.region.area
nxserv.region_lang = server.region.lang
nxserv.region_shop = server.region.shop

nxserv.geoip_whitelist = {
	ru = {"Azerbaijan", "Belarus", "Estonia", "Israel", "Kazakhstan", "Kyrgyzstan", "Latvia", "Republic of Lithuania", "Republic of Moldova", "Russia", "Ukraine"},
	us = {"Canada", "United States"},
	fr = {"Belgium", "Canada", "France", "Luxembourg", "Mauritius", "Morocco", "Réunion", "Senegal", "Switzerland"},
}

nxserv.publicChannels = tokeys{
	"all",
	"city",
	"advert",
}

file.CreateDir("nxserv")


function server.whatgm(gamemode)
	gamemode = gamemode:lower()

	local gm = {name = gamemode}
	gm.sandbox = gamemode == "sandbox" or gamemode == "darkrp"
	gm.darkrp = gamemode == "darkrp"
	gm.terrortown = gamemode == "terrortown" or gamemode == "nx_trouble"
	return gm
end

if SERVER then
	server.gm = server.whatgm(GetConVarString("gamemode"))
	-- as early as autorun possible only on server
	-- keep nil on client on purpose so that it errors if used before being valid
end
hook.Add("PreGamemodeLoaded", "server.gm", function()
	server.gm = server.whatgm(GAMEMODE_NAME)
end)

