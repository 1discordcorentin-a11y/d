-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cl_init.lua
DarkRP = DarkRP || {}
hook.Run("DarkRPStartedLoading")

GM.Version = "1"
GM.Name = "DarkRP"
GM.Author = "By roast + FPtje Falco et al."

DeriveGamemode("sandbox")
DEFINE_BASECLASS("gamemode_sandbox")
GM.Sandbox = BaseClass

GM.Config = {} -- config table
GM.NoLicense = GM.NoLicense or {}

include("libraries/sh_cami.lua")
include("libraries/simplerr.lua")
include("libraries/fn.lua")
include("libraries/tablecheck.lua")
include("libraries/disjointset.lua")

include("darkrp_load.lua")
