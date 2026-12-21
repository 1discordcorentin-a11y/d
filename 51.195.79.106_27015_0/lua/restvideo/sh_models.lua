-- oink.industries
-- lua source: lua/restvideo/sh_models.lua
-- Geometry uses Forward/Right/Up offsets, not LocalToWorld's positive-Y convention.
local definitions = {
	{
		id = "restvideo_small", name = "RestVideo Small TV", model = "models/props_phx/rt_screen.mdl",
		offset = Vector(6.5, 27.9, 35.3), angle = Angle(-90, 90, 0), width = 56, height = 33,
	},
	{
		id = "restvideo_large", name = "RestVideo Large TV", model = "models/gmod_tower/suitetv_large.mdl",
		offset = Vector(6, 59.49, 103.65), angle = Angle(-90, 90, 0), width = 119, height = 69,
	},
	{
		id = "restvideo_billboard", name = "RestVideo Billboard", model = "models/hunter/plates/plate5x8.mdl",
		offset = Vector(-118.8, 189.8, 2.5), angle = Angle(0, 90, 0), width = 380, height = 238,
	},
	{
		id = "restvideo_cinema", name = "RestVideo Cinema", model = "models/nxserv/cinema_screen.mdl", spawnYaw = 90,
		offset = Vector(-384, 4, 216), angle = Angle(0, 0, 90), width = 768, height = 432, cinema = true,
	},
}

local byModel = {}
for _, definition in ipairs(definitions) do byModel[definition.model] = definition end
local models = {}

function models.Get(model)
	return byModel[model]
end

function models.RegisterSpawnables()
	for _, definition in ipairs(definitions) do
		-- Scripted spawn entries use SpawnFunction instead of Sandbox's generic list spawning.
		scripted_ents.Register({
			Type = "anim", Base = "restvideo_tv", PrintName = definition.name, Category = "RestVideo",
			Spawnable = true, AdminOnly = definition.cinema == true, SpawnClass = "restvideo_tv",
			Model = definition.model, SpawnYaw = definition.spawnYaw,
		}, definition.id)
	end

	list.Set("SpawnableEntities", "restvideo_projector", {
		PrintName = "RestVideo Projector", ClassName = "restvideo_projector", Category = "RestVideo",
		DropToFloor = true, AdminOnly = true,
		KeyValues = {model = "models/props/cs_office/projector.mdl"},
	})
	list.Set("SpawnableEntities", "restvideo_crt", {
		PrintName = "RestVideo CRT TV", ClassName = "restvideo_crt", Category = "RestVideo",
		DropToFloor = true, AdminOnly = false,
		KeyValues = {model = "models/props/de_inferno/tv_monitor01.mdl"},
	})
end

return models

