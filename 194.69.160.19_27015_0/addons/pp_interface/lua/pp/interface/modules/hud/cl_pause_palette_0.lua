-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_pause_palette.lua
local UI = PP.UI.Modern or PP.UI
local G = UI.Graphite
local S = UI.Scale
local muted = UI.Themes.menu.muted

function UI.StylePausePanel(root)
	return G.StylePanel(root, true)
end

function UI.StylePauseAction(button, kind)
	button.Paint = function(p, w, h)
		local enabled
		if p.IsEnabled then enabled = p:IsEnabled() else enabled = not p:GetDisabled() end
		local primary = (p.PPActionKind or kind) == "primary"
		local hovered = enabled and p:IsHovered()
		local target = primary and (hovered and 0.88 or 1) or (hovered and 0.72 or 0)
		p.PPPauseEmphasis = enabled and UI.Approach(p.PPPauseEmphasis or 0, target, 24) or 0
		G.Row(0, 0, w, h, p.PPPauseEmphasis)

		local ink = enabled and (p.PPPauseEmphasis > 0.5 and G.Ink or G.Text) or muted
		if not p.PPActionLabel then
			UI.Text(p:GetText(), "body", w / 2, h / 2, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return true
		end

		local icon = p.PPIcon
		local role = p.PPActionRole or "body"
		local lines, lineH = p.PPActionLines, p.PPActionLineH
		if not lines then lines, lineH = UI.Wrap(p.PPActionLabel, role, math.max(S(40), w - S(icon and 64 or 28))) end
		if icon then
			local c = UI.Themes.controls
			UI.DrawIcon(icon, S(14), h / 2 - S(10), S(20), enabled and (hovered and c.selected or c.icon) or muted)
		end
		local x = S(icon and 48 or 14)
		local y = (h - #lines * lineH) / 2
		for _, line in ipairs(lines) do
			UI.Text(line, role, x, y, ink)
			y = y + lineH
		end

		return true
	end

	return button
end

return true

