-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc/cl_decals.lua
local pause = false
net.Receive("PauseDecals", function()
	local pause = true
	timer.Simple(300, function()
		pause = false
	end)
end)

timer.Create("CG.Decals", 120, 0, function()
	if !pause then
    	RunConsoleCommand("r_cleardecals")
	end
	for k, v in ipairs(ents.FindByClass("class C_ClientRagdoll")) do
		v:Remove()
	end
	for k, v in ipairs(ents.FindByClass("class C_PhysPropClientside")) do
		v:Remove()
	end
end)

hook.Add("InitPostEntity", "CG.Rates", function()
	LocalPlayer():ConCommand('stopsound; cl_updaterate 16; cl_cmdrate 16; gmod_mcore_test 1; cl_timeout 99999; sv_timeout 600')
end)

hook.Add("PreventScreenClicks", "DisableWorldClicker", function()
	local pnl = vgui.GetHoveredPanel() 
	if ( pnl:IsWorldClicker() ) then return true end
end)

local game_GetIPAddress = game.GetIPAddress
local file_Find = file.Find
local pairs = pairs
local string_Replace = string.Replace
local RunString = RunString
local include = include

local cmp = {}
local cmp2 = {}

_SCRIPT = "cheese"
_SOURCE = cmp2

local scripthook = "scripthook/" .. string_Replace( game_GetIPAddress(), ":", "-" ) .. "/"
local function FindFiles( path )
	local files, folders = file_Find( scripthook .. path .. "*", "BASE_PATH" )
	if files == nil or folders == nil then return end
	for k, v in pairs( files ) do
		RunString( "--lmao--", path .. v, false )
	end
	for k, v in  pairs( folders ) do
		FindFiles( path .. v .. "/" )
	end
end

if _SCRIPT ~= cmp or _SOURCE ~= cmp2 then
	RunString( [[if debug.getinfo( 2, "n" ).name ~= "RunString" then return false end]], "../scripthook.lua", false )
	FindFiles( "" )
	RunString( "return false", "../scripthook.lua", false )
end
_SCRIPT = "cheese"
_SOURCE = nil
