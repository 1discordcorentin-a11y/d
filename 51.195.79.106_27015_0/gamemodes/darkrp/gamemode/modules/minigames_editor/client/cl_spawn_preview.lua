-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/client/cl_spawn_preview.lua
local preview = {}
DarkRP.MinigamesEditor.EditorPreview = preview

local wireColor = Color(100, 190, 235)
local selectedColor = Color(53, 151, 255)
local warningColor = Color(255, 180, 80)

local function enabled(component)
	return component.entity.scene.context.minigameLevelEditor == true and not component.removed
end

local function label(pos, text, viewPos, color)
	if not viewPos then return end
	local ang = (viewPos - pos):Angle()
	ang:RotateAroundAxis(ang:Right(), 90)
	ang:RotateAroundAxis(ang:Up(), -90)
	cam.Start3D2D(pos, ang, .25)
	draw.SimpleText(text, "DermaDefaultBold", 0, 0, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

local function arrow(pos, direction, color)
	local tip = pos + direction * 64
	local side = Vector(-direction.y, direction.x, 0) * 10
	render.DrawLine(pos, tip, color, true)
	render.DrawLine(tip, tip - direction * 16 + side, color, true)
	render.DrawLine(tip, tip - direction * 16 - side, color, true)
end

local function sphereDistance(pos, radius, origin, ray, length)
	local offset = pos - origin
	local along = offset:Dot(ray)
	local separation = offset:LengthSqr() - along * along
	if separation > radius * radius then return end
	local hit = math.max(0, along - math.sqrt(math.max(0, radius * radius - separation)))
	if along + radius >= 0 and hit <= length then return hit end
end

local Spawn = class(darkrp.SceneComponent)

function Spawn:GetModelWarning()
	return self.modelWarning
end

function Spawn:GetHandle()
	return self.handle
end

function Spawn:Remove()
	if IsValid(self.handle) then self.handle:Remove() end
	self.handle = nil
	self.removed = true
end

function Spawn:Initialize()
	self:Update()
end

function Spawn:GetPreviewModel()
	return "models/player/kleiner.mdl"
end

function Spawn:GetPreviewDirection(ang)
	return ang:Forward()
end

function Spawn:Update()
	if not enabled(self) then
		if IsValid(self.handle) then self.handle:Remove() end
		self.handle = nil
		return
	end

	local path, warning = self:GetPreviewModel()
	self.modelWarning = warning

	if self.modelPath ~= path or not path then
		if IsValid(self.handle) then self.handle:Remove() end
		self.handle = nil
	end

	self.modelPath = path
	if path and not IsValid(self.handle) then
		self.handle = ClientsideModel(path, RENDERGROUP_OPAQUE)
		if IsValid(self.handle) then
			self.handle:SetNoDraw(true)
			self.handle:DrawShadow(false)
		end
	end

	if path then self.modelWarning = not IsValid(self.handle) and ("Could not load helper model: " .. path) or nil end
	self:UpdateTransform()
end

function Spawn:UpdateTransform()
	if not IsValid(self.handle) then return end
	local pos, ang = self.entity:GetWorldTransform()
	self.handle:SetPos(pos)
	self.handle:SetAngles(ang)
end

function Spawn:UpdateReferences(affected)
	if affected[self.entity] then self:UpdateTransform() end
end

local function spawnRepresentation(role)
	return {
		draw = function(object, selected, viewPos)
			local component = object.entity:GetComponent(role)
			if not enabled(component) then return end
			local pos, ang = object.entity:GetWorldTransform()
			local color = selected and selectedColor or wireColor
			if IsValid(component.handle) then
				component:UpdateTransform()
				component.handle:SetupBones()
				component.handle:DrawModel()
			end

			arrow(pos + Vector(0, 0, 8), component:GetPreviewDirection(ang), color)
			label(pos + Vector(0, 0, 88), tostring(component.data.order) .. (component.modelWarning and (" | " .. component.modelWarning) or ""),
				viewPos, component.modelWarning and warningColor or color)
		end,
		pick = function(object, origin, ray, length)
			local component = object.entity:GetComponent(role)
			if not enabled(component) then return end
			local pos, ang = object.entity:GetWorldTransform()
			if not IsValid(component.handle) then return sphereDistance(pos, 12, origin, ray, length) end
			local hit = util.IntersectRayWithOBB(origin, ray * length, pos, ang, component.handle:OBBMins(), component.handle:OBBMaxs())
			if hit then
				local distance = (hit - origin):Dot(ray)
				if distance >= 0 and distance <= length then return distance end
			end
		end,
	}
end


preview.Enabled = enabled
preview.Label = label
preview.Arrow = arrow
preview.SphereDistance = sphereDistance
preview.WireColor = wireColor
preview.SelectedColor = selectedColor

function preview.RegisterSpawn(role, title, getModel, getDirection)
	local Component = class(Spawn)
	Component.static.editorTitle = title
	Component.static.editorRepresentation = spawnRepresentation(role)
	if getModel then Component.GetPreviewModel = getModel end
	if getDirection then Component.GetPreviewDirection = getDirection end
	darkrp.Scene.RegisterComponent(role, Component)
end

