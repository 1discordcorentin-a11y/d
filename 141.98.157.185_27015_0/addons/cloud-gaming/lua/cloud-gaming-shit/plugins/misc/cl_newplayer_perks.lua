-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc/cl_newplayer_perks.lua
-- Popup showing new player perks when the server grants trial VIP (< 10 hours).
-- Button list on scroll, one row per perk (pattern from cl_polls.lua / .ai/examples/ui/03_list_row_pattern.lua).
local VIP_PERK = "Free Ultimate VIP trial for your first 10 hours of play"

local PROTECTION_PERKS = {
	"Your keypads cannot be hacked with the hack phone (keypad cracker still works)",
	"Your doors cannot be shot down by other players",
	"Your doors take twice as long to lockpick",
}

local GANG_RULES = {
	"Make your own gang or join one made by a new player to keep these perks. Joining any other gang removes them for good.",
	"Doors and keypads you share with players who do not have these perks are not protected while those players are online.",
}

local function CreatePerksFrame(title, lines)
	if IsValid(Cloud.NewPlayerPerksFrame) then
		Cloud.NewPlayerPerksFrame:Remove()
	end

	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.4, ScrH() * 0.6)
	fr:SetTitle(title)
	fr:Center()
	Cloud.NewPlayerPerksFrame = fr

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetPos(0, 30)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 80)

	for _, text in ipairs(lines) do
		local btn = vgui.Create("DPanel", scroll)
		local word_wrap = DankUI.WordWrap("dank_ui.20", text, scroll:GetWide() - 30)
		local lbl = DankUI.CreateLabel(btn, table.concat(word_wrap, "\n"), "dank_ui.20")
		lbl:SetPos(10, 10)
		btn:SetTall(lbl.y + lbl:GetTall() - 10)
		btn:SetCursor("hand")
		btn.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		scroll:AddItem(btn)
	end

	return fr
end

local function ShowNewPlayerPerksPopup()
	local lines = {VIP_PERK}
	table.Add(lines, PROTECTION_PERKS)
	table.Add(lines, GANG_RULES)
	local fr = CreatePerksFrame("New Player Perks", lines)

	local gotit = vgui.Create("DButton", fr)
	gotit:SetText("Got it")
	gotit:SetPos(0, fr:GetTall() - 50)
	gotit:SetSize(fr:GetWide(), 50)
	gotit.DoClick = function()
		fr:Close()
	end
end

local function JoinGang(gang, gangId, fromListing)
	if fromListing then
		RunConsoleCommand("gw_join_from_listing", gangId, "confirm")
	else
		RunConsoleCommand("gw_join_gang", gang, "confirm")
	end
end

local function ShowJoinWarningPopup(gang, gangId, fromListing)
	local lines = {"If you join " .. gang .. ", you will lose these perks for good:"}
	table.Add(lines, PROTECTION_PERKS)
	local fr = CreatePerksFrame("Join " .. gang .. "?", lines)

	local join = vgui.Create("DButton", fr)
	join:SetText("Join and lose perks")
	join:SetPos(0, fr:GetTall() - 50)
	join:SetSize(fr:GetWide() / 2, 50)
	join:SetEnabled(false)
	join.DoClick = function()
		JoinGang(gang, gangId, fromListing)
		fr:Close()
	end
	timer.Simple(2, function()
		if IsValid(join) then
			join:SetEnabled(true)
		end
	end)

	local cancel = vgui.Create("DButton", fr)
	cancel:SetText("Cancel")
	cancel:SetPos(join:GetWide() - 1, fr:GetTall() - 50)
	cancel:SetSize(fr:GetWide() / 2 + 1, 50)
	cancel.DoClick = function()
		fr:Close()
	end
end

net.Receive("Cloud.NewPlayerPerks.Show", function()
	ShowNewPlayerPerksPopup()
end)

net.Receive("Cloud.NewPlayerPerks.ConfirmJoin", function()
	local gang = net.ReadString()
	local gangId = net.ReadUInt(13)
	local fromListing = net.ReadBool()
	ShowJoinWarningPopup(gang, gangId, fromListing)
end)

