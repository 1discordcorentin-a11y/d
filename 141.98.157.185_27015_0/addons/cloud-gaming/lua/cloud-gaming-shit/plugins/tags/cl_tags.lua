-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/tags/cl_tags.lua
local function OpenTagViewer(tag, players)
	if IsValid(Tags.TagViewerFrame) then
		Tags.TagViewerFrame:Remove()
	end

	local frame = vgui.Create("dank_ui.frame")
	Tags.TagViewerFrame = frame
	frame:SetSize(math.min(560, ScrW() - 80), math.min(680, ScrH() - 80))
	frame:SetTitle("Players with tag | " .. tag)
	frame:Center()

	local info = DankUI.CreateLabel(frame, tostring(#players) .. " player(s) found", "dank_ui.small")
	info:SetPos(10, 36)

	local scroll = vgui.Create("dank_ui.scroll", frame)
	scroll:SetPos(10, 56)
	scroll:SetSize(frame:GetWide() - 20, frame:GetTall() - 66)

	if #players == 0 then
		local empty = vgui.Create("DPanel", scroll)
		empty:SetTall(42)
		empty.Paint = function(_, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local label = DankUI.CreateLabel(empty, "No players currently have this tag.", "dank_ui.small")
		label:SetPos(10, 11)
		empty:SetTall(label:GetTall() + 22)
		scroll:AddItem(empty)
		return
	end

	for _, entry in ipairs(players) do
		local row = vgui.Create("DPanel", scroll)
		row:SetTall(30)
		row.Paint = function(_, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)

			if entry.online then
				draw.RoundedBox(0, 0, 0, w, h, Color(0, 60, 0, 40))
			end

			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local name = DankUI.CreateLabel(row, entry.display or entry.steamid or "Unknown player", "dank_ui.small")
		name:SetPos(10, 6)

		local status = DankUI.CreateLabel(row, entry.online and "Online" or "Offline", "dank_ui.small")
		status:SizeToContents()
		status:SetTextColor(entry.online and Color(120, 220, 120) or Color(190, 190, 190))

		local copyBtn = vgui.Create("DButton", row)
		copyBtn:SetText("Copy")
		copyBtn:SetFont("dank_ui.small")
		copyBtn:SetTooltip("Copy SteamID64 to clipboard")
		copyBtn:SetSize(60, 20)
		copyBtn.DoClick = function()
			local sid = entry.steamid or ""
			if sid != "" then
				SetClipboardText(util.SteamIDTo64(sid))
			end
		end

		row.PerformLayout = function(_, w, _)
			status:SetPos(w - status:GetWide() - 10, 6)
			copyBtn:SetPos(w - status:GetWide() - 10 - copyBtn:GetWide() - 8, 6)
		end

		scroll:AddItem(row)
	end
end

net.Receive("Tags.Menu", function()
	local tag = net.ReadString()
	local players = net.ReadTable()

	OpenTagViewer(tag, players or {})
end)

