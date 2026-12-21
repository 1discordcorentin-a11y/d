-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/client/race/cl_level_components.lua
local preview = DarkRP.MinigamesEditor.EditorPreview
local enabled, label, arrow, sphereDistance = preview.Enabled, preview.Label, preview.Arrow, preview.SphereDistance
local wireColor, selectedColor = preview.WireColor, preview.SelectedColor
local pointFields = {"a", "b", "roadPoint"}

-- Closest points on finite ray/edge segments, including parallel and end-cap cases.
local function edgeDistance(a, b, origin, ray, length)
	local edge, offset = b - a, origin - a
	local size = edge:LengthSqr()
	if size < .000001 then return sphereDistance(a, 4, origin, ray, length) end
	local dot, along, edgeOffset = ray:Dot(edge), ray:Dot(offset), edge:Dot(offset)
	local denominator = size - dot * dot
	local distance = denominator > .000001 and (dot * edgeOffset - size * along) / denominator or 0
	distance = math.Clamp(distance, 0, length)
	local fraction = math.Clamp((edgeOffset + distance * dot) / size, 0, 1)
	distance = math.Clamp(dot * fraction - along, 0, length)
	if (origin + ray * distance - a - edge * fraction):LengthSqr() <= 16 then return distance end
end

preview.RegisterSpawn("raceSpawn", "Race Spawn", function()
	local vehicleClass = DarkRP.Minigames.scenarios.race.settingsDefaults.scenario.vehicleClass
	local definition = list.Get("Vehicles")[vehicleClass]
	local path = definition and definition.Model
	return path, not path and ("Unknown vehicle definition: " .. tostring(vehicleClass)) or nil
end, function(_, ang)
	return -ang:Right()
end)

local Gate = class(darkrp.SceneComponent)
Gate.static.editorTitle = "Race Gate"

function Gate:Initialize()
	self:Update()
end

function Gate:Update()
	self.gate = nil
	if not enabled(self) then return end
	local scene = self.entity.scene
	local definition, context = DarkRP.Minigames.Levels.ValidateDocument(scene.context.levelScenarioId or "race", scene.definition, {draft = true})
	self.compileWarning = not definition and context or nil
	if not definition then return end
	self.gate = context.projection.gates[self.data.order]
	if not self.gate then return end
	local gate = self.gate
	self.lane = gate.roadPoint - gate.normal * (gate.roadPoint - gate.a):Dot(gate.normal)
	self.approach = self.lane - gate.normal * gate.approachDistance
	self.exit = self.lane + gate.normal * gate.exitDistance
	self.finish = self.data.order == #context.projection.gates
	self.corners = {gate.a - Vector(0, 0, 32), gate.b - Vector(0, 0, 32),
		gate.b + Vector(0, 0, 160), gate.a + Vector(0, 0, 160)}
end

function Gate:UpdateReferences(affected)
	if affected[self.entity] then self:Update() return end
	for _, field in ipairs(pointFields) do
		if affected[self.entity.scene:GetEntity(self.data[field])] then self:Update() return end
	end
end

function Gate:Remove()
	self.removed = true
	self.gate, self.corners, self.lane, self.approach, self.exit = nil, nil, nil, nil, nil
end

Gate.static.editorRepresentation = {
	draw = function(object, selected, viewPos)
		local component = object.entity:GetComponent("raceGate")
		if not enabled(component) or not component.gate then return end
		local color = selected and selectedColor or wireColor
		for index, corner in ipairs(component.corners) do
			render.DrawLine(corner, component.corners[index % 4 + 1], color, true)
		end
		local gate = component.gate
		render.DrawLine(gate.a, gate.b, color, true)
		render.DrawLine(component.approach, component.lane, color, true)
		render.DrawLine(component.lane, component.exit, color, true)
		render.DrawWireframeSphere(component.lane, 6, 8, 6, color, false)
		arrow(component.lane, gate.normal, color)
		label((gate.a + gate.b) * .5 + Vector(0, 0, 176), tostring(component.data.order) .. (component.finish and " | FINISH" or ""), viewPos, color)
	end,
	pick = function(object, origin, ray, length)
		local component = object.entity:GetComponent("raceGate")
		if not enabled(component) or not component.gate then return end
		local gate, nearest = component.gate
		local denominator = ray:Dot(gate.normal)
		if math.abs(denominator) > .000001 then
			local distance = (gate.a - origin):Dot(gate.normal) / denominator
			if distance >= 0 and distance <= length then
				local hit, edge = origin + ray * distance, gate.b - gate.a
				local along = ((hit.x - gate.a.x) * edge.x + (hit.y - gate.a.y) * edge.y) / (edge.x * edge.x + edge.y * edge.y)
				local ground = gate.a.z + edge.z * along
				if along >= 0 and along <= 1 and hit.z >= ground - 32 and hit.z <= ground + 160 then nearest = distance end
			end
		end

		for index, corner in ipairs(component.corners) do
			local distance = edgeDistance(corner, component.corners[index % 4 + 1], origin, ray, length)
			if distance and (not nearest or distance < nearest) then nearest = distance end
		end
		return nearest
	end,
}

local pointRepresentation = {
	draw = function(object, selected)
		local component = object.entity.parent:GetComponent("raceGate")
		if not enabled(component) then return end
		render.DrawWireframeSphere(object.entity:GetWorldTransform(), 6, 8, 6, selected and selectedColor or wireColor, false)
	end,
	pick = function(object, origin, ray, length)
		if not enabled(object.entity.parent:GetComponent("raceGate")) then return end
		return sphereDistance(object.entity:GetWorldTransform(), 6, origin, ray, length)
	end,
}

Gate.static.editorChildRepresentation = function(entity, component)
	for _, field in ipairs(pointFields) do
		if entity.id == component.data[field] then return pointRepresentation, component.data end
	end
end
darkrp.Scene.RegisterComponent("raceGate", Gate)

