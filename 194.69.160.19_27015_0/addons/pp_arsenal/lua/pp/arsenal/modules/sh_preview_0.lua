-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/sh_preview.lua
if SERVER then AddCSLuaFile() end

local P = {MaxModelPath = 192, MaxImagePath = 40}
local CDN = "https://i.imgur.com/"
local worldFields = {"WorldModelOverride", "WorldModel", "WorldModelMirror", "WorldModelPath",
	"WModel", "WM", "worldmodel", "world_model", "Model", "model"}

function P.ModelPath(value)
	if type(value) ~= "string" or #value > P.MaxModelPath then return end
	local path = value:gsub("\\", "/")
	local lower = path:lower()
	if lower:match("^models/[%w%._/ %-]+%.mdl$") and not path:find("/../", 1, true)
		and not path:find("/./", 1, true) and not path:find("//", 1, true) and lower ~= "models/error.mdl" then
		return path
	end
end

function P.MountedModel(value)
	local path = P.ModelPath(value)
	if not path then return end
	if file.Exists(path, "GAME") then return path end
	local lower = path:lower()
	if path ~= lower and file.Exists(lower, "GAME") then return lower end
end

function P.ImagePath(value)
	if type(value) ~= "string" or #value > #CDN + P.MaxImagePath then return end
	local token = value:sub(1, #CDN) == CDN and value:sub(#CDN + 1) or value
	local id, extension = token:match("^([A-Za-z0-9]+)%.([a-z]+)$")
	if not id and token:match("^[A-Za-z0-9]+$") then id, extension = token, "png" end
	if id and #id >= 5 and #id <= 12 and (extension == "png" or extension == "jpg" or extension == "jpeg") then
		return id .. "." .. extension
	end
end

local function modelFrom(definition)
	if not definition then return end
	for _, field in ipairs(worldFields) do
		local model = P.MountedModel(definition[field])
		if model then return model end
	end
end

function P.ClassModel(class, isEntity, definition)
	if isEntity then
		for _, field in ipairs(worldFields) do
			local model = P.MountedModel(scripted_ents.GetMember(class, field))
			if model then return model end
		end
		return modelFrom(definition)
	end
	local stored = definition or weapons.GetStored(class)
	local model = modelFrom(stored)
	if model then return model end
	local inherited = weapons.Get(class)
	model = modelFrom(inherited)
	if model then return model end
	local view = inherited and inherited.ViewModel or stored and stored.ViewModel
	if type(view) ~= "string" then return end
	local derived, changed = view:gsub("([/\\])[vV]_", "%1w_", 1)
	if changed > 0 then return P.MountedModel(derived) end
end

if not CLIENT then return P end

function P.ModelPanel(UI, parent, options)
	options.minimumExtent = .25
	options.stableRotation = true
	local panel, holder = UI.ModelPreview(parent, options)
	if IsValid(panel.PPHelp) then panel.PPHelp:Remove() end
	local fit = panel.FrameModel
	panel.FrameModel = function(p, reset, skipDeferred)
		fit(p, reset, skipDeferred)
		if not IsValid(p:GetEntity()) or not p.PP_BaseDistance then return end
		local required = (5 + p.PP_BaseSize / math.sqrt(2)) * 2.5
		if p.PP_BaseDistance >= required then return end
		local tangent = math.tan(math.rad((options.fov or 30) / 2)) * p.PP_BaseDistance / required
		p.PP_BaseDistance = required
		p:SetFOV(math.deg(2 * math.atan(tangent)))
		p:UpdateCamera()
	end
	return panel, holder
end

function P.SetModel(panel, model)
	if panel.PPPreviewModel == model then return IsValid(panel:GetEntity()) end
	panel.PPPreviewModel = model
	if not model then
		local entity = panel:GetEntity()
		if IsValid(entity) then entity:Remove() end
		panel:SetEntity(nil)
		return false
	end
	panel:SetModel(model)
	local entity = panel:GetEntity()
	if not IsValid(entity) then return false end
	if (entity:GetModel() or ""):lower() ~= model:lower() then
		entity:SetModel(model)
		entity:SetModelName(model)
		if (entity:GetModel() or ""):lower() ~= model:lower() then
			P.SetModel(panel, nil)
			return false
		end
	end
	return true
end

function P.ImagePanel(UI, parent, changed)
	local panel = UI.Canvas(parent)
	panel:SetMouseInputEnabled(false)
	panel:SetKeyboardInputEnabled(false)
	function panel:SetSource(value)
		local token = P.ImagePath(value)
		if token == self.PPImagePath then return end
		self.PPImagePath, self.PPMaterial = token, nil
		if IsValid(self.PPSource) then self.PPSource:Remove() end
		self.PPSource = nil
		self.PPNextCheck = 0
		if token and vgui.GetControlTable("SAM.Image") then
			self.PPSource = vgui.Create("SAM.Image", self)
			self.PPSource:SetVisible(false)
			self.PPSource:SetImage(CDN .. token)
		end
		changed(false)
	end
	panel.Think = function(p)
		if not p.PPImagePath or p.PPMaterial or (p.PPNextCheck or 0) > RealTime() then return end
		p.PPNextCheck = RealTime() + .35
		local material
		if IsValid(p.PPSource) then
			material = p.PPSource.image
		elseif MSD and MSD.ImgLib and p.PPImagePath:sub(-4) == ".png" then
			material = MSD.ImgLib.GetMaterial(CDN .. p.PPImagePath)
			if material == MSD.ImgLib.NoMaterial then return end
		end
		if not material or material:IsError() or material:GetName() == "___error" then return end
		p.PPMaterial = material
		changed(true)
	end
	panel.Paint = function(p, w, h)
		local material = p.PPMaterial
		if not material then return end
		local mw, mh = material:Width(), material:Height()
		if mw <= 0 or mh <= 0 then return end
		local size = math.min(w / mw, h / mh) * .78
		surface.SetMaterial(material)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect((w - mw * size) / 2, (h - mh * size) / 2, mw * size, mh * size)
	end
	return panel
end

return P

