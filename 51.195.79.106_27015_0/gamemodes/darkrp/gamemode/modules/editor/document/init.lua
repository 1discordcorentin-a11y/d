-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/editor/document/init.lua
local root = engine.ActiveGamemode() .. "/gamemode/modules/editor/document/"
if SERVER then
	AddCSLuaFile(root .. "init.lua")
	AddCSLuaFile(root .. "graph.lua")
	AddCSLuaFile(root .. "codec.lua")
	AddCSLuaFile(root .. "polygon.lua")
end

local document = include(root .. "graph.lua")
document.Codec = include(root .. "codec.lua")
include(root .. "polygon.lua")(document)
DarkRP.SceneDocument = document

