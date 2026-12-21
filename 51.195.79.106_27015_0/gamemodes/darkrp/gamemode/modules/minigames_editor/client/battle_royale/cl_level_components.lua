-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/client/battle_royale/cl_level_components.lua
local preview = DarkRP.MinigamesEditor.EditorPreview

local BRArena = class(darkrp.SceneComponent)
BRArena.static.editorTitle = "BR Arena"
darkrp.Scene.RegisterComponent("brArena", BRArena)

preview.RegisterSpawn("brSpawn", "BR Spawn")

