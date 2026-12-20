-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/rewards/cl_rewards.lua
local function DrawRewards(frame, lastReward, canClaim)
    local scroll = vgui.Create("dank_ui.scroll", frame)
    scroll:SetSize(frame:GetWide(), frame:GetTall()-80)
    scroll:SetPos(0, 30)
    scroll:SetPadding(-1)
    for k, v in SortedPairs(Cloud.Rewards.Daily) do
        local panel = vgui.Create("DPanel", scroll)
        scroll:AddItem(panel)
        panel:SetHeight(scroll:GetTall() / 10)
        panel:InvalidateParent(true)
        panel.blur_amount = 8

        timer.Simple(0.1, function() -- lol
            if !panel or !IsValid(panel) then return end
            local name = vgui.Create("DLabel", panel)
            name:SetText(k .. " days | " .. v.name)
            name:SetFont("tokens_button")
            name:SizeToContents()
            name:SetPos(10, panel:GetTall() / 2 - name:GetTall() / 2)
            local btn = vgui.Create("DButton", panel)
            btn:SetSize(120, panel:GetTall() - 10)
            btn:SetPos(panel:GetWide() - btn:GetWide() - 10, panel:GetTall() / 2 - btn:GetTall() / 2)       
            if k <= lastReward then
                name:SetColor(Color(50, 200, 50, 100))
                btn:SetText("Complete")
                btn:SetEnabled(false)
            elseif k == lastReward + 1 and canClaim then
                name:SetColor(Color(50, 200, 50, 150))
                btn:SetText("Collect")
                btn.DoClick = function()
                    net.Start("DailyRewards.Complete")
                        net.WriteUInt(k, 5)
                    net.SendToServer()
                    name:SetColor(Color(50, 200, 50, 100))
                    btn:SetText("Complete")
                    btn:SetEnabled(false)
                end
            else
                name:SetColor(Color(200, 50, 50, 100))
                btn:SetText("Locked")
                btn:SetEnabled(false)
            end
        end)
    end
    return scroll
end

net.Receive("Rewards.Menu", function()
    local lastReward = net.ReadInt(5)
    local canClaim = net.ReadBool()
	local not_in_steam_group = net.ReadBool()
	local claimed_discord = net.ReadBool()
	local frame = vgui.Create("dank_ui.frame")
    frame:SetSkin("material_dark")
	frame:SetSize(450, 550)
	frame:Center()
	frame:SetTitle("Daily Rewards")

	local btn = vgui.Create("DButton", frame)
	btn:SetSize(100, 30)
	btn:SetPos(frame.btnClose.x - btn:GetWide(), 0)
	btn:SetText("Workshop")
	btn.DoClick = function()
		gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=2947244898")
	end

    local scroll = DrawRewards(frame, lastReward, canClaim)
    local steam = vgui.Create("DButton", frame)
    steam:SetSize(frame:GetWide() / 2, 50)
    steam:SetPos(0, scroll.y + scroll:GetTall())
    steam:SetText("Steam Group (5 tokens)")
    steam.DoClick = function() Cloud.Rewards.SteamMenu(frame, not_in_steam_group) end
	if !not_in_steam_group then
		steam:SetEnabled(false)
	end
    local discord = vgui.Create("DButton", frame)
    discord:SetSize(steam:GetSize())
    discord:SetPos(steam.x + steam:GetWide(), scroll.y + scroll:GetTall())
    discord:SetText("Discord (25k)")
    discord.DoClick = function() Discord.OpenMenu(frame) end
	if claimed_discord then
		discord:SetEnabled(false)
	end
end)
