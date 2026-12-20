-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/games/cl_menu.lua
local function DrawOptions(panel, panels)
    for k, v in pairs(Tokens.Games.Modes) do
        local game = vgui.Create("DButton", panel)
        local w = panel:GetWide() / #Tokens.Games.Modes
        game:SetEnabled(v.enabled)
        game:SetSize(w + 1, 25)
        game:SetPos((k - 1) * w, 0)
        game:SetText(v.name)
		if isfunction(panels[v.name]) then
        	game.DoClick = panels[v.name]
		else
			game.DoClick = function()
				panels[v.name]:SetVisible(true)
				for k, pnl in pairs(panels) do
					if k == v.name then continue end
					pnl:SetVisible(false)
				end
			end
		end
        if k==1 then
            panels[v.name]:SetVisible(true)
        end
    end
end

hook.Add("Tokens.Menu.LoadOptions", "Tokens.Games.MenuOption", function()
	local panel = vgui.Create("DPanel", Tokens.Menu)
	Tokens.AddMenuOption("Games", panel)
    local panels = {
        ["Versus"] = Tokens.Games.VersusPanel(panel),
        ["Jackpot"] = function() Tokens.Frame:Close() Jackpot.Open(4) end,
        ["Crash"] = function()
            Tokens.Frame:Close()
            Crash.Open(Tokens.Games.CrashMenuId)
        end,
    }
	DrawOptions(panel, panels)
end)
