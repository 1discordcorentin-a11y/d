-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/util/greenzone/init_cl.lua
local col = Color(128, 221, 94)
local outline = ColorAlpha(color_black, 150)

local lastZone, lastDelay
local statusText, statusWidth, statusHeight
local titleText, titleWidth, titleHeight

local function drawOutlined(text, x, y, color)
	surface.SetTextColor(outline.r, outline.g, outline.b, outline.a)
	for ox = -1, 1 do
		for oy = -1, 1 do
			surface.SetTextPos(x + ox, y + oy)
			surface.DrawText(text)
		end
	end
	surface.SetTextPos(x, y)
	surface.SetTextColor(color.r, color.g, color.b, color.a)
	surface.DrawText(text)
end

hook.Add("OnScreenSizeChanged", "GreenZone", function()
	lastZone = nil
end)

hook.Add("HUDPaint", "GreenZone", function()
	local client = LocalPlayer()
	if not IsValid(client) then return end
	local zone = client:GetTouchingGreenZone()
	if not zone then return end

	local left = zone.delay and client:GetNetVar("GreenZoneDelay")
	if lastZone ~= zone or lastDelay ~= left then
		lastZone, lastDelay = zone, left
		statusText = left and ("Защита через %s секунд"):format(zone.delay - left) or "В этой зоне урон не наносится"
		titleText = zone.title or "GreenZone"
		surface.SetFont("HUD_Bar")
		statusWidth, statusHeight = surface.GetTextSize(statusText)
		surface.SetFont("HUD_Logo")
		titleWidth, titleHeight = surface.GetTextSize(titleText)
	end

	local x, y = ScrW() - 8, ScrH() - 8
	surface.SetFont("HUD_Bar")
	drawOutlined(statusText, x - statusWidth, y - statusHeight, color_white)
	surface.SetFont("HUD_Logo")
	drawOutlined(titleText, x - titleWidth, y - statusHeight - titleHeight, col)
end)

