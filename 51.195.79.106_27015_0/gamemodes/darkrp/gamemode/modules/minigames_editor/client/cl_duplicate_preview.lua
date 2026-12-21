-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/client/cl_duplicate_preview.lua
local editor = DarkRP.MinigamesEditor
local preview = editor.EditorPreview
local Duplicate = class(darkrp.SceneComponent)
Duplicate.static.editorTitle = "Duplicate"

function Duplicate:ClearModels()
	for _, handle in ipairs(self.handles or {}) do
		if IsValid(handle) then handle:Remove() end
	end
	self.parts, self.startPos, self.warning = nil, nil, nil
	self.groups, self.handles, self.poses = nil, nil, nil
end

function Duplicate:Remove()
	self:ClearModels()
	self.removed = true
end

function Duplicate:GetAnchor()
	local pos, ang = self.entity:GetWorldTransform()
	local transform = self.entity.data.components.transform
	return transform.originalPosition and self.startPos or pos, transform.originalAngles and angle_zero or ang
end

function Duplicate:UpdateTransform()
	if not self.parts then return end
	local pos, ang = self:GetAnchor()
	for index, part in ipairs(self.parts) do
		local pose = self.poses[index]
		pose.pos, pose.ang = DarkRP.SceneDocument.ComposeTransform(part.pos, part.ang, pos, ang)
	end
end

function Duplicate:UpdateReferences(affected)
	if affected[self.entity] then self:UpdateTransform() end
end

function Duplicate:UseModel(path)
	local handle = self.handles[1]
	if not IsValid(handle) then
		handle = ClientsideModel(path, RENDERGROUP_OTHER)
		if not IsValid(handle) then return end
		self.handles[1] = handle
		handle:SetNoDraw(true)
		handle:DrawShadow(false)
	elseif handle:GetModel() ~= path then
		handle:SetModel(path)
	end
	return handle
end

function Duplicate:Think()
	if not preview.Enabled(self) then return end
	if self.path ~= self.data.path then
		self:ClearModels()
		self.path = self.data.path
	end
	if self.parts or self.warning then return end
	local entry = editor.DuplicateLibrary.GetPreview(self.entity.scene, self.data)
	if not entry then return end
	self.warning = entry.error
	if not entry.parts then return end
	self.parts, self.startPos = entry.parts, entry.startPos
	self.poses, self.groups, self.handles = {}, {}, {}
	local byModel = {}
	for index, part in ipairs(self.parts) do
		local group = byModel[part.model]
		if not group then
			group = {model = part.model, indices = {}}
			local handle = part.model ~= "" and self:UseModel(part.model)
			if handle then group.mins, group.maxs = handle:GetModelBounds() end
			byModel[part.model] = group
			table.insert(self.groups, group)
		end
		self.poses[index] = {group = group}
		table.insert(group.indices, index)
	end
	self:UpdateTransform()
end

function Duplicate:Update()
	self:Think()
	self:UpdateTransform()
end

-- Draw model groups serially. Even a 2,048-entity duplicate needs only one native handle.
function Duplicate:DrawParts(marker)
	for _, group in ipairs(self.groups) do
		local handle = group.mins and self:UseModel(group.model)
		for _, index in ipairs(group.indices) do
			local pose = self.poses[index]
			if group.mins and group.maxs and IsValid(handle) then
				local part = self.parts[index]
				handle:SetPos(pose.pos)
				handle:SetAngles(pose.ang)
				handle:SetMaterial(part.material)
				handle:SetSkin(part.skin)
				render.SetColorModulation(part.color.r / 255, part.color.g / 255, part.color.b / 255)
				render.SetBlend(part.color.a / 255)
				handle:InvalidateBoneCache()
				handle:SetupBones()
				handle:DrawModel()
			else
				render.SetColorModulation(1, 1, 1)
				render.SetBlend(1)
				render.DrawWireframeSphere(pose.pos, 8, 8, 4, marker, true)
			end
		end
	end
end

Duplicate.static.editorRepresentation = {
	draw = function(object, selected, viewPos)
		local component = object.entity:GetComponent("duplicate")
		if not preview.Enabled(component) then return end
		local marker = selected and preview.SelectedColor or preview.WireColor
		if component.groups then
			local r, g, b = render.GetColorModulation()
			local blend = render.GetBlend()
			component:DrawParts(marker)
			render.SetColorModulation(r, g, b)
			render.SetBlend(blend)
		end
		local pos = component:GetAnchor()
		render.DrawWireframeSphere(pos, 10, 8, 4, marker, true)
		local noSource = component.parts and not component.startPos and object.entity.data.components.transform.originalPosition
		if selected or noSource or component.warning or not component.parts then
			local status = component.warning or (noSource and "No source position; turn off Use original position") or (not component.parts and "Loading preview...")
			preview.Label(pos + Vector(0, 0, 14), component.data.path .. (status and ": " .. status or ""), viewPos, marker)
		end
	end,
	pick = function(object, origin, ray, length)
		local component = object.entity:GetComponent("duplicate")
		if not preview.Enabled(component) then return end
		local nearest = preview.SphereDistance(component:GetAnchor(), 10, origin, ray, length)
		if not component.poses then return nearest end
		local delta = ray * length
		for _, pose in ipairs(component.poses) do
			local group, distance = pose.group
			if group.mins and group.maxs then
				local hit = util.IntersectRayWithOBB(origin, delta, pose.pos, pose.ang, group.mins, group.maxs)
				if hit then distance = (hit - origin):Dot(ray) end
			else
				distance = preview.SphereDistance(pose.pos, 8, origin, ray, length)
			end
			if distance and distance >= 0 and distance <= (nearest or length) then nearest = distance end
		end
		return nearest
	end,
}

darkrp.Scene.RegisterComponent("duplicate", Duplicate)

