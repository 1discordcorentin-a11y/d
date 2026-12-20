-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cl_event_queue.lua
local red = table.Copy(DankUI.Red)
local green = Color(0, 255, 0, 20)

-- This function was made by AI, god knows what the fuck this is but it fixed the bug
-- Fix for bug: Moving Gradient rendering below end of frame when scrolling.
local function PaintClippedMovingGradient(panel, w, h, color)
	if !render or !render.SetScissorRect then
		DankUI.Element.MovingGradient(panel, w, h, color, 0, 0.3, false, true)
		return
	end

	local scroll = IsValid(panel) and panel:GetParent() and panel:GetParent():GetParent()
	if !IsValid(scroll) then
		DankUI.Element.MovingGradient(panel, w, h, color, 0, 0.3, false, true)
		return
	end

	local panelX, panelY = panel:LocalToScreen(0, 0)
	local scrollX, scrollY = scroll:LocalToScreen(0, scroll.GetStickyTopTall and scroll:GetStickyTopTall() or 0)
	local scrollW = scroll:GetWide()
	local scrollH = scroll.GetViewportTall and scroll:GetViewportTall() or scroll:GetTall()

	local minX = math.max(panelX, scrollX)
	local minY = math.max(panelY, scrollY)
	local maxX = math.min(panelX + w, scrollX + scrollW)
	local maxY = math.min(panelY + h, scrollY + scrollH)

	if maxX <= minX or maxY <= minY then return end

	render.SetScissorRect(minX, minY, maxX, maxY, true)
	DankUI.Element.MovingGradient(panel, w, h, color, 0, 0.3, false, true)
	render.SetScissorRect(0, 0, 0, 0, false)
end

net.Receive("EventQueue.Menu", function(len, ply)
	local payload = net.ReadTable() or {}
	-- Backwards compatible: older servers sent a flat array of upcoming events.
	local current = payload.current or Cloud.DevMode and {
		name = "Test Event",
		endTime = CurTime() + 10,
	} or {}
	local upcoming = payload.upcoming
	if !istable(upcoming) then
		upcoming = payload
	end

	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.3, ScrH() * 0.6)
	fr:SetTitle("Upcoming Events")
	fr:Center()

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)
	scroll:SetPos(0, 30)

	local function FormatDuration(seconds)
		seconds = math.max(0, math.floor(tonumber(seconds) or 0))
		local hours = math.floor(seconds / 3600)
		local minutes = math.floor((seconds % 3600) / 60)
		local secs = math.floor(seconds % 60)

		local str = ""
		if hours > 0 then
			str = str .. hours .. " hour" .. (hours > 1 and "s " or " ")
		end
		if minutes > 0 then
			str = str .. minutes .. " minute" .. (minutes > 1 and "s " or " ")
		end
		if secs > 0 or str == "" then
			str = str .. secs .. " second" .. (secs ~= 1 and "s" or "")
		end
		return string.Trim(str)
	end

	local currently = vgui.Create("DButton", fr)
	local first = current[1]
	currently:SetText("[Active] " .. (first and first.name or "Unknown"))
	currently:SetSize(fr:GetWide(), 70)
	currently:SetPos(0, 30)
	currently:SetVisible(true)
	currently:SetTextColor(DankUI.Red)
	currently.Style = function(self, w, h, col)
		DankUI.Element.MovingGradient(self, w, h, green, 0, 0.3, false, true)
	end

	if !istable(current) or #current < 1 then
		currently:SetVisible(false)
		scroll:SetPos(0, 30)
		scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)
	else
		scroll:SetPos(0, 30 + 70)
		scroll:SetSize(fr:GetWide(), fr:GetTall() - 30 - 70)
	end


	for _, event in ipairs(upcoming) do
		local btn = vgui.Create("DButton", scroll)
		btn:SetHeight((fr:GetTall() - 30) / 8)

		if event.special then
			btn.Style = function(self, w, h, col)
				PaintClippedMovingGradient(self, w, h, red)
			end
		end

		local str = tostring(event.name or "Unknown") .. " | Starting in " .. FormatDuration((event.startTime or 0) - CurTime())

		btn:SetText(str)
		scroll:AddItem(btn)

		btn.DoClick = function()
		end
	end
end)
