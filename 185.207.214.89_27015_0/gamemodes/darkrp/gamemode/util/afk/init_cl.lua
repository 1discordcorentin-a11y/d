-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/util/afk/init_cl.lua
hook.Add("HUDPaint", "AFK", function()
	if not LocalPlayer():GetNetVar("AFK") then
		return
	end

	local w, h = ScrW(), ScrH()

	surface.SetDrawColor(ColorAlpha(color_black, 230))
	surface.DrawRect(0, 0, w, h)

	draw.SimpleTextOutlined("AFK", "HUD_Logo", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end)
