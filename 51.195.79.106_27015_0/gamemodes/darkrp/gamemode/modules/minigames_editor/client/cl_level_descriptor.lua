-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/client/cl_level_descriptor.lua
local Level = class(darkrp.SceneComponent)
Level.static.editorTitle = "Minigame Level"
-- An empty representation suppresses the generic axis helper for this nonspatial descriptor.
Level.static.editorRepresentation = {}
darkrp.Scene.RegisterComponent("eventLevel", Level)

