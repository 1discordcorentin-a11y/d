-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/basecard/cl_basecard.lua
local cardModelPath = "models/nxrp/cards/card.mdl"
local tableTone = Vector(.8, 1, 1)
local lightDirections = {
	Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0),
	Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1),
}

function BaseCardGame:isSeated()
	local pl = LocalPlayer()
	if self.removed or not IsValid(pl) or not pl:Alive() or pl:GetViewEntity() ~= pl then return false end
	local vehicle = pl:GetVehicle()
	return IsValid(vehicle) and vehicle:GetParent() == self.ent and self.ent.game == self
end

function BaseCardGame:ownsHand()
	return self:isSeated() and self.handVehicle == LocalPlayer():GetVehicle() and self.myPlayer > 0
end

function BaseCardGame:inputBlocked()
	local pl = LocalPlayer()
	if gui.IsGameUIVisible() or pl:IsTyping() or IsValid(vgui.GetKeyboardFocus()) then return true end
	if IsValid(self.ent.settingsFrame) then return true end
	if not vgui.CursorVisible() then return false end
	local panel = vgui.GetHoveredPanel()
	return IsValid(panel) and panel ~= vgui.GetWorldPanel() and panel:GetName() ~= "CGModBase"
end

function BaseCardGame:initializeClient()
	self.poses, self.cardGhosts = {}, {}
	self.cardModel = ClientsideModel(cardModelPath, RENDERGROUP_OTHER)
	if IsValid(self.cardModel) then self.cardModel:SetNoDraw(true) end
end

function BaseCardGame:poseTransform(pose)
	local pos, ang, card = self:cardLocalTransform(pose)
	pos = self.ent:LocalToWorld(pos)
	if pose.hand then pos = pos + self.ent:GetUp() * (pose.lift or 0) end
	return pos, self.ent:LocalToWorldAngles(ang), card
end

function BaseCardGame:beginModelDraw()
	local tone = render.GetToneMappingScaleLinear()
	local red, green, blue = render.GetColorModulation()
	local daylight = tod and math.Clamp(tod.GetLight(), 0, 1) or 1
	render.SetToneMappingScaleLinear(tableTone)
	render.SuppressEngineLighting(true)
	render.SetLocalModelLights()
	render.SetColorModulation(1, 1, 1)
	return tone, red, green, blue, .12 + .06 * daylight, .48 + .42 * daylight
end

function BaseCardGame:modelLight(ang, side, face)
	local up = ang:Up()
	for direction, normal in ipairs(lightDirections) do
		local light = side + (face - side) * math.abs(up:Dot(normal))
		render.SetModelLighting(direction - 1, light, light, light)
	end
end

function BaseCardGame:drawCardModel(pos, ang, card, scale)
	if scale then self.cardModel:SetModelScale(scale, 0) end
	self.cardModel:SetPos(pos)
	self.cardModel:SetAngles(ang)
	self.cardModel:SetSkin(card)
	self.cardModel:InvalidateBoneCache()
	self.cardModel:SetupBones()
	self.cardModel:DrawModel()
end

function BaseCardGame:endModelDraw(red, green, blue)
	render.SetColorModulation(red, green, blue)
	render.ResetModelLighting(0, 0, 0)
	render.SuppressEngineLighting(false)
end

function BaseCardGame:onRemove()
	self.removed = true
	self.poses, self.cardGhosts = {}, {}
	self:clearCardSounds()
	if IsValid(self.cardModel) then self.cardModel:Remove() end
end

