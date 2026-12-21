-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_auction_house/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Auction House"
ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true
ENT.CanUse = false
ENT.RenderGroup = RENDERGROUP_BOTH

-- Looking at the entrance, x runs right and y runs into the building.
local function point(x, y, z)
	return Vector(-x, -y, z)
end

local function layout(box)
	local function pillar(x, y, h)
		box("brick", x - 19, y - 12, 0, x + 19, y + 16, h, true)
		box("stone", x - 22, y - 15, 0, x + 22, y + 18, 31)
		box("light", x - 4, y - 16, 31, x + 4, y - 10, 34)
	end

	local function window(left, right, y, bottom, top, count)
		box("glass", left, y, bottom, right, y + 3, top, true)
		for i = 0, count do
			local x = left + (right - left) * i / count
			local w = i % 3 == 0 and 3 or 1
			box("iron", x - w, y - 3, bottom, x + w, y + 6, top)
		end
		for _, z in ipairs({bottom, top - 32, top}) do
			box("iron", left, y - 2, z - 2, right, y + 5, z + 2)
		end
	end

	local function roof(left, right, y, height)
		box("steel", left - 6, y - 6, height, right + 6, 466, height + 20, true)
		box("cap", left - 8, y - 8, height + 20, right + 8, 468, height + 26)
		box("iron", left - 7, y - 7, height, right + 7, y - 5, height + 4)
	end

	box("floor", -344, 0, 0, 224, 460, 4, true)
	box("floor", -328, -20, 0, -180, 0, 4, true)
	box("floor", 224, 86, 0, 792, 460, 4, true)
	box("brick", -344, 444, 4, 792, 460, 288, true)
	box("plaster", -328, 442, 4, 776, 444, 288)
	box("brick", -344, -26, 0, -328, 444, 370, true)
	box("brick", 776, 86, 4, 792, 444, 288, true)
	box("brick", 206, 0, 4, 224, 90, 328, true)
	box("brick", 206, 90, 288, 224, 444, 328, true)
	box("brick", -328, 444, 288, 206, 460, 328, true)
	roof(-344, -180, -32, 370)
	roof(-180, 224, -12, 328)
	roof(224, 792, 76, 288)

	-- Stair tower and mezzanine landing.
	pillar(-325, -24, 370)
	pillar(-199, -24, 370)
	window(-306, -218, -20, 28, 254, 3)
	box("stone", -306, -25, 0, -218, 0, 28, true)
	box("brick", -306, -25, 254, -218, 0, 370, true)
	box("brick", -180, -24, 0, -168, 12, 328, true)
	box("brick", -328, 444, 328, -180, 460, 370, true)
	box("brick", -192, -24, 328, -180, 444, 370, true)
	box("floor", -220, 0, 136, 224, 444, 148, true)
	box("floor", -328, 304, 136, -220, 444, 148, true)
	box("floor", 224, 86, 136, 776, 444, 148, true)
	box("iron", -222, 0, 148, -218, 304, 188, true)
	for _, z in ipairs({159, 182}) do
		box("iron", -168, 24, z, 186, 27, z + 3)
	end
	for x = -164, 182, 34 do
		box("iron", x, 24, 148, x + 2, 27, 184)
	end
	for step = 1, 18 do
		local y = 52 + step * 14
		box("floor", -326, y - 14, 4, -224, y, 4 + step * 8, true)
		box("iron", -326, y - 15, 1 + step * 8, -224, y - 13, 4 + step * 8)
	end

	pillar(205, 0, 328)
	box("steel", -180, -12, 264, 224, 16, 328, true)
	window(-168, 186, 4, 148, 264, 12)
	box("steel", -168, -4, 108, 186, 14, 148, true)
	for _, side in ipairs({-1, 1}) do
		local x = side * 132
		window(x - 36, x + 36, 4, 16, 108, 2)
		box("stone", x - 36, 0, 0, x + 36, 12, 16, true)
		window(side * 72 - 24, side * 72 + 24, 4, 4, 108, 1)
		box("iron", x - 5, -111, 0, x + 5, -101, 112, true)
		box("stone", x - 11, -117, 0, x + 11, -95, 16)
	end
	box("brick", 168, 0, 0, 186, 12, 108, true)
	box("steel", -164, -128, 112, 164, 0, 128, true)
	box("cap", -165, -129, 128, 165, 0, 131)
	for x = -90, 90, 90 do
		box("light", x - 10, -110, 109, x + 10, -94, 112)
	end

	for x = 224, 792, 284 do
		pillar(x, 86, 288)
		if x < 792 then
			box("stone", x + 19, 84, 0, x + 265, 102, 24, true)
			window(x + 19, x + 265, 90, 24, 116, 9)
			box("brick", x + 19, 84, 116, x + 265, 102, 160, true)
			window(x + 19, x + 265, 90, 160, 268, 9)
			box("brick", x + 19, 84, 268, x + 265, 102, 288, true)
		end
	end

	box("rug", -42, 12, 4, 42, 192, 5)
	box("floor", -96, 206, 4, 96, 240, 40, true)
	box("iron", -99, 204, 40, 99, 242, 44)
	box("gold", -96, 205, 31, 96, 206, 33)
	for _, z in ipairs({4, 148}) do
		box("floor", -328, 440, z, 776, 442, z + 32)
		for x = -120, 720, 140 do
			box("iron", x - 39, 438, z + 50, x + 39, 442, z + 92)
			box("gold", x - 36, 437, z + 53, x + 36, 438, z + 89)
			box("steel", x - 35, 436, z + 54, x + 35, 437, z + 88)
		end

		for _, x in ipairs({-120, 0, 120, 364, 648}) do
			local ceiling = z == 4 and 136 or (x > 224 and 288 or 328)
			for y = 120, 360, 240 do
				box("iron", x - 1, y - 1, z + 102, x + 1, y + 1, ceiling)
				box("iron", x - 14, y - 10, z + 100, x + 14, y + 10, z + 105)
				box("light", x - 12, y - 9, z + 98, x + 12, y + 9, z + 100)
			end
		end
		for x = 330, 610, 280 do
			box("floor", x - 64, 266, z, x + 64, 324, z + 31, true)
		end
	end
end

function ENT:CanTool()
	return false
end

function ENT:Initialize()
	if SERVER then self:SetModel("models/hunter/blocks/cube025x025x025.mdl") end
	local hulls = {}
	layout(function(_, x, y, z, right, back, top, solid)
		if not solid then return end
		table.insert(hulls, {
			point(x, y, z), point(right, y, z), point(right, back, z), point(x, back, z),
			point(x, y, top), point(right, y, top), point(right, back, top), point(x, back, top)
		})
	end)

	self:PhysicsInitMultiConvex(hulls)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_VPHYSICS)
	self:EnableCustomCollisions()
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetPos(self:GetPos())
		phys:EnableMotion(false)
	end

	self:DrawShadow(false)
	if CLIENT then self:SetRenderBounds(Vector(-840, -480, -10), Vector(360, 720, 410)) end
end

return layout, point

