-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/client/deathmatch/cl_level_components.lua
local preview = DarkRP.MinigamesEditor.EditorPreview
local enabled, label, arrow, sphereDistance = preview.Enabled, preview.Label, preview.Arrow, preview.SphereDistance
local wireColor, selectedColor = preview.WireColor, preview.SelectedColor

local DMArena = class(darkrp.SceneComponent)
DMArena.static.editorTitle = "DM Arena"
darkrp.Scene.RegisterComponent("dmArena", DMArena)

preview.RegisterSpawn("dmSpawn", "DM Spawn")

local function registerPickupSpawn(role, title)
	local PickupSpawn = class(darkrp.SceneComponent)
	PickupSpawn.static.editorTitle = title
	PickupSpawn.static.editorRepresentation = {
		draw = function(object, selected, viewPos)
			local component = object.entity:GetComponent(role)
			if not enabled(component) then return end
			local pos, ang = object.entity:GetWorldTransform()
			local color = selected and selectedColor or wireColor
			render.DrawWireframeSphere(pos, 10, 8, 6, color, true)
			arrow(pos, ang:Forward(), color)
			label(pos + Vector(0, 0, 22), component.data.class .. " | " .. component.data.delay .. "s", viewPos, color)
		end,
		pick = function(object, origin, ray, length)
			if not enabled(object.entity:GetComponent(role)) then return end
			return sphereDistance(object.entity:GetWorldTransform(), 10, origin, ray, length)
		end,
	}
	darkrp.Scene.RegisterComponent(role, PickupSpawn)
end

registerPickupSpawn("weaponSpawn", "Weapon Spawn")
registerPickupSpawn("itemSpawn", "Item Spawn")

