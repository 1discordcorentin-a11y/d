-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/basecard/cl_labels.lua
local titleFont, detailFont = "CardTableSeatTitle", "CardTableSeatDetail"
local titleShadow, detailShadow = titleFont .. "Shadow", detailFont .. "Shadow"
local ivory = Color(255, 247, 228)
local secondary = Color(240, 231, 206)
local gold = Color(255, 207, 110)
local backplate = Color(15, 23, 28, 185)
local accent = Color(237, 190, 91, 210)

surface.CreateFont(titleFont, {font = "Roboto", size = 40, weight = 700, extended = true})
surface.CreateFont(detailFont, {font = "Roboto", size = 30, weight = 600, extended = true})
surface.CreateFont(titleShadow, {font = "Roboto", size = 40, weight = 700, extended = true, blursize = 2})
surface.CreateFont(detailShadow, {font = "Roboto", size = 30, weight = 600, extended = true, blursize = 2})

-- localPos is the inner edge of the reserved strip; canvas Y points toward the seat.
function BaseCardGame:drawSeatCaption(localPos, localAng, title, detail, active, maxWidth)
	local padding, maxHeight = .2, 2.5
	maxWidth = maxWidth or 14
	surface.SetFont(titleFont)
	local titleWidth, titleHeight = surface.GetTextSize(title)
	local detailWidth, detailHeight = 0, 0
	if detail and detail ~= "" then
		surface.SetFont(detailFont)
		detailWidth, detailHeight = surface.GetTextSize(detail)
	end

	local textWidth = math.max(.01, maxWidth - padding * 2)
	local titleScale = math.min(.035, textWidth / math.max(1, titleWidth))
	local detailScale = math.min(.035, textWidth / math.max(1, detailWidth))
	local height = titleHeight * titleScale + detailHeight * detailScale
	local heightFit = math.min(1, (maxHeight - padding * 2) / math.max(.01, height))
	titleScale, detailScale = titleScale * heightFit, detailScale * heightFit
	local titleRow, detailRow = titleHeight * titleScale, detailHeight * detailScale
	local width = math.max(titleWidth * titleScale, detailWidth * detailScale) + padding * 2
	height = titleRow + detailRow + padding * 2
	local ang = self.ent:LocalToWorldAngles(localAng)

	cam.Start3D2D(self.ent:LocalToWorld(localPos), ang, .035)
		draw.RoundedBox(6, -width / .07, 0, width / .035, height / .035, backplate)
		if active then draw.RoundedBox(1, -width / .07 + 6, 1, width / .035 - 12, 2, accent) end
	cam.End3D2D()

	local titlePos = localPos + localAng:Right() * (padding + titleRow / 2)
	cam.Start3D2D(self.ent:LocalToWorld(titlePos), ang, titleScale)
		draw.BeautyText(title, titleFont, titleShadow, 0, 0, active and gold or ivory, .5, .5)
	cam.End3D2D()
	if detailHeight == 0 then return end

	local detailPos = localPos + localAng:Right() * (padding + titleRow + detailRow / 2)
	cam.Start3D2D(self.ent:LocalToWorld(detailPos), ang, detailScale)
		draw.BeautyText(detail, detailFont, detailShadow, 0, 0, secondary, .5, .5)
	cam.End3D2D()
end

