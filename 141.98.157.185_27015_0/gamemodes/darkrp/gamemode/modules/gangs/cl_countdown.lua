-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/cl_countdown.lua
EventTimer = EventTimer || {}

local countdown
local CD_PAD = 12

local function DrawCountdown()
	if !countdown then return end
	local left = countdown.ends_at - CurTime()
	if left <= 0 then return end

	surface.SetFont("dank_ui.small")
	local title_w = surface.GetTextSize(countdown.label)
	local tag_w = surface.GetTextSize(countdown.tag)
	local min_w = countdown.active && 155 || 190
	local w = math.max(min_w, CD_PAD + title_w + (tag_w > 0 && 14 || 0) + tag_w + CD_PAD)
	local h = 52
	local x, y = ScrW() - w - 24, ScrH() * 0.5 - h * 0.5

	draw.RoundedBox(0, x, y, w, h, DankUI.FrameBG)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(x, y, w, h)
	draw.RoundedBox(0, x, y, 3, h, DankUI.CloudBlue)

	draw.SimpleText(countdown.label, "dank_ui.small", x + CD_PAD, y + 13, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(countdown.tag, "dank_ui.small", x + w - CD_PAD, y + 13, DankUI.CloudBlue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	draw.SimpleText(string.ToMinutesSeconds(math.ceil(left)), "dank_ui.medium", x + CD_PAD, y + 34, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if !countdown.active then
		draw.SimpleText("STARTS IN", "dank_ui.small", x + w - CD_PAD, y + 36, DankUI.TextColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	draw.RoundedBox(0, x, y + h - 2, w, 2, DankUI.CloudBlueFaint)
	draw.RoundedBox(0, x, y + h - 2, w * math.Clamp(left / countdown.total, 0, 1), 2, DankUI.CloudBlue)
end
hook.Remove("HUDPaint", "Event.Countdown")

net.Receive("Event.Countdown", function()
	if !net.ReadBool() then
		countdown = nil
		hook.Remove("HUDPaint", "Event.Countdown")
		return
	end

	local label = net.ReadString()
	local tag = net.ReadString()
	local seconds = net.ReadUInt(16)
	local active = net.ReadBool()

	countdown = {
		label = string.upper(label),
		tag = tag,
		ends_at = CurTime() + seconds,
		total = math.max(seconds, 1),
		active = active,
	}
	hook.Add("HUDPaint", "Event.Countdown", DrawCountdown)
end)

