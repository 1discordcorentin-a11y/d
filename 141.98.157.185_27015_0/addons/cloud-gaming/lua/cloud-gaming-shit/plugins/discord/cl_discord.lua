-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/discord/cl_discord.lua
local function CreateFrame()
	local w, h = 450, 125

	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(w, h)
	frame:Center()
	frame:SetTitle("Discord")
	return frame
end

local entry

net.Receive("Discord.Token", function()
    local key = net.ReadString()
    if IsValid(entry) then
        entry:SetValue(key)
        SetClipboardText(key)
        chat.AddText(Color(176,224,230), "Cloud | ", color_white, "Token copied to clipboard!")
    end
end)

function Discord.OpenMenu(fr)
    fr:SetVisible(false)
    local frame  = CreateFrame()
    frame.OnClose = function()
        fr:SetVisible(true)
    end

    entry = vgui.Create("DTextEntry", frame)
    entry:SetSize(frame:GetWide() - 10, 30)
    entry:SetPos(5, 35)

    local generate = vgui.Create("DButton", frame)
    generate:SetText("Generate Token")
    generate:SetSize(frame:GetWide() / 2 - 7.5, 50)
    generate:SetPos(5, entry.y + entry:GetTall() + 5)
    generate.DoClick = function()
        RunConsoleCommand("generate_key")
    end

    local claim = vgui.Create("DButton", frame)
    claim:SetText("Claim (25k)")
    claim:SetSize(frame:GetWide() / 2 - 7.5, 50)
    claim:SetPos(generate.x + generate:GetWide() + 5, entry.y + entry:GetTall() + 5)
    claim.DoClick = function()
        RunConsoleCommand("claim_discord")
    end

    local relink = vgui.Create("DButton", frame)
    relink:SetText("Relink")
    relink:SetSize(100, 30)
    relink:SetPos(frame:GetWide() - relink:GetWide() - 31, 0)
    relink.DoClick = function()
        RunConsoleCommand("relink_discord")
    end
end
