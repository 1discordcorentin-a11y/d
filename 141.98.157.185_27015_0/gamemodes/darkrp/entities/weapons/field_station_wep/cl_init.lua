-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/field_station_wep/cl_init.lua
include("shared.lua")

SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false

local RING = Material("cg/medic/md_ring")
local UP = Vector(0, 0, 1)
local HIDDEN_DROP = 200
local SKIN_GREEN, SKIN_AMBER, SKIN_OFF = 0, 1, 2
local ringColor = Color(255, 255, 255, 255)
local heldWeapons = {}
local segmentGroups = {}

function SWEP:TrackHeldRing()
	heldWeapons[self] = true
end

function SWEP:OnRemove()
	heldWeapons[self] = nil
end

function SWEP:ShowsHeldRing()
	local owner = self:GetOwner()
	return IsValid(owner) && owner:Alive() && owner:GetActiveWeapon() == self && !self:IsBlocked() && self:GetPlaceAt() <= 0 && self:GetCharge() > 0
end

function SWEP:DrawHeldRing()
	local size = self.HeldRadius * 2
	render.SetMaterial(RING)
	ringColor.a = 150 + 40 * math.sin(CurTime() * 4)
	render.DrawQuadEasy(self:GetOwner():GetPos() + UP * 1.5, UP, size, size, ringColor, 0)
end

hook.Add("PostDrawTranslucentRenderables", "FieldStation.HeldRings", function(drawingDepth, drawingSkybox)
	if drawingDepth || drawingSkybox then return end
	for weapon in pairs(heldWeapons) do
		if !IsValid(weapon) then
			heldWeapons[weapon] = nil
		elseif weapon:ShowsHeldRing() then
			weapon:DrawHeldRing()
		end
	end
end)

function SWEP:ViewSkin()
	if CurTime() - self:GetDrawStart() < self.SwitchTime then
		return SKIN_OFF
	end
	if self:GetCharge() <= 0 then
		return math.floor(CurTime() * 2) % 2 == 0 && SKIN_AMBER || SKIN_OFF
	end
	return SKIN_GREEN
end

function SWEP:SegmentGroups(viewModel)
	local model = viewModel:GetModel()
	local groups = segmentGroups[model]
	if groups then return groups end
	groups = {}
	for segment = 1, self:StationTable().Segments do
		groups[segment] = viewModel:FindBodygroupByName("seg" .. segment)
	end
	segmentGroups[model] = groups
	return groups
end

function SWEP:SetSegments(viewModel, lit)
	for segment, group in ipairs(self:SegmentGroups(viewModel)) do
		if group >= 0 then
			viewModel:SetBodygroup(group, segment <= lit && 0 || 1)
		end
	end
end

function SWEP:GetViewModelPosition(pos, ang)
	if self:IsBlocked() then
		return pos - ang:Up() * HIDDEN_DROP, ang
	end
	return pos, ang
end

function SWEP:PreDrawViewModel(viewModel)
	viewModel:SetSkin(self:ViewSkin())
	self:SetSegments(viewModel, self:StationTable().LitSegments(self:GetCharge(), self:GetCapacity()))
end

function SWEP:PostDrawViewModel(viewModel)
	viewModel:SetSkin(SKIN_GREEN)
	self:SetSegments(viewModel, self:StationTable().Segments)
end

function SWEP:DrawWorldModel()
	if self:IsBlocked() then return end
	self:DrawModel()
end

function SWEP:HintText()
	if self:IsStationOut() then
		return "Field Station placed. Press E on it to pack it up."
	end
	if self:IsRebuilding() then
		return "New Field Station ready in " .. string.FormattedTime(math.ceil(self:GetRebuildAt() - CurTime()), "%i:%02i")
	end
	if self:GetCharge() <= 0 && self:GetRefillAt() > CurTime() then
		return "Out of charge. Full again in " .. string.FormattedTime(math.ceil(self:GetRefillAt() - CurTime()), "%i:%02i")
	end
end

function SWEP:DrawHUD()
	local text = self:HintText()
	if !text then return end
	draw.SimpleTextOutlined(text, "dank_ui.medium", ScrW() / 2, ScrH() * 0.78, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end

