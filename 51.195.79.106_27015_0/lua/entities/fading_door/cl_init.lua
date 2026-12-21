-- oink.industries
-- lua source: lua/entities/fading_door/cl_init.lua
include("shared.lua")

function ENT:Initialize()

end

function ENT:OnRemove()

end

local mats = {}
for id, path in pairs(FadingLists and FadingLists.Materials or {}) do
	mats[id] = Material(path)
end
local mat_fallback = select(2, next(mats))
function ENT:FadeMaterial()
	return mats[self:GetFadeMaterial()] or mat_fallback
end

function ENT:DoorDraw(flags)
	local active = self:GetFadeActive()

	if active then
		render.MaterialOverride(self:FadeMaterial())
	end

	self:DrawModel(flags)

	if active then
		render.MaterialOverride()
	end
end

function ENT:Draw(flags)
	self:DoorDraw(flags)
end

function ENT:DrawTranslucent(flags)
	self:DoorDraw(flags)
end
