-- oink.industries
-- lua source: addons/formula_pm/lua/autorun/formula_exe_pm.lua
local modelName = "Formula.exe"
local modelPath = "player/formula_exe/formula_exe"

list.Set( "PlayerOptionsModel", modelName, 	"models/" .. modelPath .. ".mdl" )
player_manager.AddValidModel( 	modelName, 	"models/" .. modelPath .. ".mdl" )
player_manager.AddValidHands( 	modelName, 	"models/" .. modelPath .. "_arms.mdl", 0, "00000000" )
