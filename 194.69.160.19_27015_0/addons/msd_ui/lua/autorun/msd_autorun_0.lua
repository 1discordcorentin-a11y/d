-- oink.industries
-- lua source: addons/msd_ui/lua/autorun/msd_autorun.lua
if MSD and MSD.Version ~= "1.0.2" then MsgC(Color(255, 8, 0), "[MSD] Une autre version de MSD a été détectée.\n") return end

local configContract=MSD and MSD.ConfigContract
MSD = {ConfigContract=configContract}
MSD.Version = "1.0.2"
MSD.Config = {}
MSD.Modules = {}
MSD.ModuleIds = {}
MSD.Language = {}

if SERVER then
	util.AddNetworkString( "MSD.GetConfigData" )
	util.AddNetworkString( "MSD.SaveConfig" )
end

function MSD.Load()
	MsgC(Color(174, 0, 255), "[MSD] Initialisation en cours…\n")
	if !file.Exists("msd_data", "DATA") then
		file.CreateDir("msd_data")
		MsgC(Color(174, 0, 255), "[MSD] Dossier de données créé.\n")
	end

	if SERVER then
		include("msd/sh_config.lua")
		include("msd/sh_language.lua")
		AddCSLuaFile("msd/sh_config.lua")
		AddCSLuaFile("msd/sh_language.lua")

		local f = file.Find( "msd/ui/*", "LUA" )
		for k,v in ipairs( f ) do
			AddCSLuaFile( "msd/ui/" .. v )
		end

	else
		include("msd/sh_config.lua")
		include("msd/sh_language.lua")

		local f = file.Find( "msd/ui/*", "LUA" )
		for k,v in ipairs( f ) do
			include( "msd/ui/" .. v )
		end

		list.Set( "DesktopWindows", "MSDModulesSetup", {
			title		= "Configuration MSD",
			icon		= "msd/macnco.png",
			width		= 960,
			height		= 700,
			onewindow	= true,
			init		= function( icon, window )
				window:Close()
				icon.Window = MSD.OpenMenuManager(g_ContextMenu)
			end
		} )
	end

	MsgC(Color(174, 0, 255), "[MSD] Initialisation terminée.\n")
end

MSD.Load()

