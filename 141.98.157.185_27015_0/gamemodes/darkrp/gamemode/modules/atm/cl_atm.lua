-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/atm/cl_atm.lua
ATM = ATM or {}

ATM.UI = ATM.UI or {}
ATM.UI.Active = ATM.UI.Active or false
ATM.UI.Entity = ATM.UI.Entity or nil
ATM.UI.Mode = ATM.UI.Mode or "menu" -- menu|deposit|withdraw|send_pick|send_amount|history

ATM.UI.InputAmount = ATM.UI.InputAmount or ""
ATM.UI.InputTarget = ATM.UI.InputTarget or ""
ATM.UI.SendListScroll = ATM.UI.SendListScroll or 0

ATM.UI.Balance = ATM.UI.Balance or 0
ATM.UI.History = ATM.UI.History or {}

local function inRange(ent)
	if not IsValid(ent) then return false end
	local ply = LocalPlayer()
	if not IsValid(ply) then return false end
	return ent:GetPos():DistToSqr(ply:GetPos()) <= (ATM.SCREEN_DISTANCE_SQR or (220 * 220))
end

-- Debounce aim+USE like `entities/printr/cl_init.lua` (no screen clicker / mouse capture).
local atmNextPanelUse = 0
local atmNextKeyAt = 0

local function bumpInputCooldown()
	atmNextKeyAt = CurTime() + (ATM.INPUT_COOLDOWN or 0.15)
end

local function setActive(ent)
	ATM.UI.Active = true
	ATM.UI.Entity = ent
	ATM.UI.Mode = "menu"
	ATM.UI.InputAmount = ""
	ATM.UI.InputTarget = ""
	ATM.UI.SendListScroll = 0
	atmNextPanelUse = CurTime() + 0.55
	atmNextKeyAt = 0
	ATM.UI.LastLookAt = CurTime()
end

-- UI only: server `ATM.InFlight` locks are tied to in-flight MySQL work and must
-- never be cleared from a client net message (closing the UI does not end an op).
local function clearActive()
	ATM.UI.Active = false
	ATM.UI.Entity = nil
	ATM.UI.Mode = "menu"
	ATM.UI.InputAmount = ""
	ATM.UI.InputTarget = ""
	ATM.UI.SendListScroll = 0
	atmNextKeyAt = 0
end

local function sendAction(action, amount, target)
	local ent = ATM.UI.Entity
	if not IsValid(ent) then return end

	net.Start("ATM.Action")
		net.WriteEntity(ent)
		net.WriteUInt(action, 3)
		if action == 1 or action == 2 then
			net.WriteInt(tonumber(amount) or 0, 32)
		elseif action == 3 then
			net.WriteInt(tonumber(amount) or 0, 32)
			net.WriteString(target or "")
		end
		-- action 4: history refresh - no amount / target
	net.SendToServer()
end

-- Server fires this when the player uses a cloud_atm (+use); client Think on SENTs is not reliable.
net.Receive("ATM.ClientBegin", function()
	local ent = net.ReadEntity()
	if not IsValid(ent) or ent:GetClass() ~= "cloud_atm" then return end
	if ATM.OnUse then ATM.OnUse(ent) end
end)

net.Receive("ATM.Balance", function()
	local _sid64 = net.ReadString()
	local bal = net.ReadUInt(32)
	ATM.UI.Balance = tonumber(bal) or 0
end)

net.Receive("ATM.History", function()
	net.ReadUInt(6) -- limit, unused clientside
	ATM.UI.History = net.ReadTable() or {}
end)

hook.Add("Think", "ATM.UI.RangeClose", function()
	if not ATM.UI.Active then return end
	local ent = ATM.UI.Entity
	if not IsValid(ent) or not inRange(ent) then
		clearActive()
	end
end)

ATM.UI.LastLookAt = ATM.UI.LastLookAt or 0

-- Simple keyboard input capture (numbers for amount, free text for target).
hook.Add("PlayerButtonDown", "ATM.UI.Input", function(ply, btn)
	if ply ~= LocalPlayer() then return end
	if not ATM.UI.Active then return end
	local ent = ATM.UI.Entity

	if btn == KEY_ESCAPE then
		-- Don't bind ESC to ATM behavior (ESC opens the game menu).
		-- ATM closes automatically when the player looks away.
		return
	end

	-- backspace
	if btn == KEY_BACKSPACE then
		if CurTime() < atmNextKeyAt then return end
		if ATM.UI.Mode == "deposit" or ATM.UI.Mode == "withdraw" or ATM.UI.Mode == "send_amount" then
			ATM.UI.InputAmount = string.sub(ATM.UI.InputAmount, 1, math.max(#ATM.UI.InputAmount - 1, 0))
			bumpInputCooldown()
		end
		return
	end

	-- enter submits in sub-modes
	if btn == KEY_ENTER then
		if CurTime() < atmNextKeyAt then return end
		local amt = tonumber(ATM.UI.InputAmount) or 0
		if ATM.UI.Mode == "deposit" then
			sendAction(1, amt, "")
			bumpInputCooldown()
		elseif ATM.UI.Mode == "withdraw" then
			sendAction(2, amt, "")
			bumpInputCooldown()
		elseif ATM.UI.Mode == "send_amount" then
			sendAction(3, tonumber(ATM.UI.InputAmount) or 0, ATM.UI.InputTarget)
			bumpInputCooldown()
		end
		return
	end

	-- numeric input for amount (top row + numpad)
	local digit = nil
	if btn >= KEY_0 and btn <= KEY_9 then digit = tostring(btn - KEY_0) end
	if btn >= KEY_PAD_0 and btn <= KEY_PAD_9 then digit = tostring(btn - KEY_PAD_0) end
	if digit then
		if CurTime() < atmNextKeyAt then return end
		if ATM.UI.Mode == "deposit" or ATM.UI.Mode == "withdraw" or ATM.UI.Mode == "send_amount" then
			if #ATM.UI.InputAmount < 10 then
				ATM.UI.InputAmount = ATM.UI.InputAmount .. digit
				bumpInputCooldown()
			end
		end
		return
	end
end)

-- 3D2D hit testing helpers
local function getScreenTransform(ent)
	-- Match the legacy monitor-based crypto ATM placement so the 3D2D plane
	-- and crosshair hit testing line up on `models/props_wasteland/controlroom_monitor001b.mdl`.
	local pos = ent:GetPos()
	local ang = ent:GetAngles()

	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 103)

	-- These offsets come from `entities/entities/npc_crypto_atm.lua`.
	local screenPos = (pos + ang:Up() * 18) - ang:Right() * 5 - ang:Forward() * 15
	local screenAng = ang

	local scale = ATM.SCREEN_SCALE or 0.06
	return screenPos, screenAng, scale
end

local function worldToScreen2D(worldHit, screenPos, screenAng, scale)
	local localPos = WorldToLocal(worldHit, angle_zero, screenPos, screenAng)
	-- 3D2D: x=local.x, y=-local.y
	return (localPos.x / scale), (-localPos.y / scale)
end

local function isInRect(x, y, rx, ry, rw, rh)
	return x >= rx and x <= (rx + rw) and y >= ry and y <= (ry + rh)
end

local function drawButton(x, y, w, h, text, hovered)
	draw.RoundedBox(0, x, y, w, h, hovered and Color(61, 61, 61, 255) or (DankUI and DankUI.Panel or Color(46, 46, 46, 255)))
	surface.SetDrawColor(DankUI and DankUI.Outline or Color(10, 10, 10, 150))
	surface.DrawOutlinedRect(x, y, w, h)
	draw.SimpleText(text, "dank_ui.small", x + w / 2, y + h / 2, DankUI and DankUI.TextColor or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Crosshair on the same plane as `cam.Start3D2D` (see `entities/printr/cl_init.lua`).
local function getAimPanelCoords(ent)
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return nil end

	local screenPos, screenAng, scale = getScreenTransform(ent)
	local aim = ply:GetAimVector()
	-- For Start3D2D(pos, ang, scale), the plane normal is `ang:Up()`.
	local hitPos = util.IntersectRayWithPlane(ply:GetShootPos(), aim, screenPos, screenAng:Up())
	if not hitPos then return nil end
	if (hitPos - ply:GetShootPos()):Dot(aim) < 0 then return nil end

	local w, h = ATM.SCREEN_W or 420, ATM.SCREEN_H or 280
	local x, y = worldToScreen2D(hitPos, screenPos, screenAng, scale)
	-- Ignore hits far outside the drawn panel (avoids bogus plane hits).
	if x < -40 or x > (w + 40) or y < -40 or y > (h + 40) then return nil end

	return x, y
end

-- Eye trace often does not return the ATM entity while aiming at the 3D2D plane (buttons / keypad).
-- Treat "still using" as: trace hits the entity OR crosshair intersects the same screen plane as clicks.
local function atmUiShouldStayOpen(ent)
	if not IsValid(ent) or ent:GetClass() ~= "cloud_atm" then return false end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return false end
	if not inRange(ent) then return false end

	local tr = ply:GetEyeTrace()
	if tr and IsValid(tr.Entity) and tr.Entity == ent then return true end

	local cx, cy = getAimPanelCoords(ent)
	return cx ~= nil and cy ~= nil
end

hook.Add("Think", "ATM.UI.TraceClose", function()
	if not ATM.UI.Active then return end
	local ent = ATM.UI.Entity
	if not IsValid(ent) then return end

	if atmUiShouldStayOpen(ent) then
		ATM.UI.LastLookAt = CurTime()
		return
	end

	local grace = 0.6
	if (ATM.UI.LastLookAt or 0) > 0 and CurTime() - (ATM.UI.LastLookAt or 0) >= grace then
		clearActive()
	end
end)

local SEND_ROW_H = 36

-- Forward declarations (panel rect handlers are defined earlier in the file).
local atmKeypadTryUse
local atmKeypadDraw

local function atmSendPickPlayerList()
	local me = LocalPlayer()
	local pls = {}
	for _, p in ipairs(player.GetAll()) do
		if IsValid(p) and p ~= me then
			table.insert(pls, p)
		end
	end
	table.sort(pls, function(a, b)
		return string.lower(a:Nick()) < string.lower(b:Nick())
	end)
	return pls
end

local function atmSendPickListLayout(w, h)
	-- Keep list below the main header and above footer buttons.
	local listTop = 80
	local listBottom = h - 70
	local listH = math.max(40, listBottom - listTop)
	return listTop, listH, SEND_ROW_H
end

local function atmSendPickMaxScrollPixels(w, h)
	local _, listH, rowH = atmSendPickListLayout(w, h)
	return math.max(0, #atmSendPickPlayerList() * rowH - listH)
end

-- Preset + All buttons (left column, above keypad). Presets add to the current amount; All replaces with max. User still presses Submit.
local function atmPresetButtonDefs(mode)
	local amounts = ATM.PRESET_AMOUNTS or {50000, 100000, 500000, 1000000}
	local defs = {}
	for _, amt in ipairs(amounts) do
		local lbl
		if amt == 1000000 then
			lbl = "1M"
		elseif amt % 1000 == 0 then
			lbl = tostring(amt / 1000) .. "k"
		else
			lbl = DarkRP and DarkRP.formatMoney(amt) or tostring(amt)
		end
		defs[#defs + 1] = {label = lbl, amount = amt}
	end
	if mode == "deposit" or mode == "withdraw" then
		defs[#defs + 1] = {label = "All", fillAll = true}
	end
	return defs
end

local function atmPresetButtonLayout(w, h, mode)
	local defs = atmPresetButtonDefs(mode)
	local leftMax = w - 185
	local gap = 4
	-- Below wallet / bank-after lines (withdraw can show two forecast lines ending ~200).
	local y = 208
	local btnH = 28
	local x0 = 10
	local btnW = math.floor((leftMax - x0 - gap * (#defs - 1)) / #defs)
	local out = {}
	for i, d in ipairs(defs) do
		local x = x0 + (i - 1) * (btnW + gap)
		out[i] = {
			x = x,
			y = y,
			w = btnW,
			h = btnH,
			label = d.label,
			amount = d.amount,
			fillAll = d.fillAll,
		}
	end
	return out
end

local function atmPresetTryUse(cursorX, cursorY, w, h, mode)
	for _, b in ipairs(atmPresetButtonLayout(w, h, mode)) do
		if isInRect(cursorX, cursorY, b.x, b.y, b.w, b.h) then
			if b.fillAll then
				if mode == "deposit" then
					local pl = LocalPlayer()
					local wlt = 0
					if IsValid(pl) and pl.getDarkRPVar then
						wlt = math.floor(tonumber(pl:getDarkRPVar("money")) or 0)
					end
					ATM.UI.InputAmount = tostring(wlt)
				elseif mode == "withdraw" then
					local bal = math.floor(tonumber(ATM.UI.Balance) or 0)
					ATM.UI.InputAmount = tostring(bal)
				end
				return true
			end
			if b.amount then
				local cur = tonumber(ATM.UI.InputAmount) or 0
				local sum = math.floor(cur + b.amount)
				local cap = (mode == "deposit") and (ATM.MAX_DEPOSIT or ATM.MAX_AMOUNT or 1000000000) or (ATM.MAX_AMOUNT or 1000000000)
				sum = math.Clamp(sum, 0, cap)
				ATM.UI.InputAmount = tostring(sum)
				return true
			end
		end
	end
	return false
end

local function atmPresetDraw(cursorX, cursorY, w, h, mode)
	for _, b in ipairs(atmPresetButtonLayout(w, h, mode)) do
		local hov = cursorX and isInRect(cursorX, cursorY, b.x, b.y, b.w, b.h)
		drawButton(b.x, b.y, b.w, b.h, b.label, hov)
	end
end

local function panelUseRects(w, h)
	return {
		menu = function(cursorX, cursorY)
			local btnW, btnH = (w - 30) / 2, 50
			local bx1, bx2 = 10, 20 + btnW
			local by1, by2 = 80, 140
			if isInRect(cursorX, cursorY, bx1, by1, btnW, btnH) then
				ATM.UI.Mode = "deposit"
				ATM.UI.InputAmount = ""
				return true
			end
			if isInRect(cursorX, cursorY, bx2, by1, btnW, btnH) then
				ATM.UI.Mode = "withdraw"
				ATM.UI.InputAmount = ""
				return true
			end
			if isInRect(cursorX, cursorY, bx1, by2, btnW, btnH) then
				ATM.UI.Mode = "send_pick"
				ATM.UI.InputAmount = ""
				ATM.UI.InputTarget = ""
				ATM.UI.SendListScroll = 0
				return true
			end
			if isInRect(cursorX, cursorY, bx2, by2, btnW, btnH) then
				ATM.UI.Mode = "history"
				sendAction(4)
				return true
			end
			return false
		end,
		deposit_withdraw = function(cursorX, cursorY, mode)
			if atmKeypadTryUse(cursorX, cursorY, w, h) then return true end
			if atmPresetTryUse(cursorX, cursorY, w, h, mode) then return true end
			if isInRect(cursorX, cursorY, 10, h - 60, 120, 45) then
				ATM.UI.Mode = "menu"
				return true
			end
			if isInRect(cursorX, cursorY, w - 130, h - 60, 120, 45) then
				local amt = tonumber(ATM.UI.InputAmount) or 0
				sendAction(mode == "deposit" and 1 or 2, amt, "")
				return true
			end
			return false
		end,
		send_pick = function(cursorX, cursorY)
			local listTop, listH, rowH = atmSendPickListLayout(w, h)
			local maxScroll = atmSendPickMaxScrollPixels(w, h)
			ATM.UI.SendListScroll = math.Clamp(ATM.UI.SendListScroll or 0, 0, maxScroll)
			local scroll = ATM.UI.SendListScroll

			if isInRect(cursorX, cursorY, w - 44, listTop, 38, 34) then
				ATM.UI.SendListScroll = math.max(0, scroll - rowH)
				return true
			end
			if isInRect(cursorX, cursorY, w - 44, listTop + listH - 36, 38, 34) then
				ATM.UI.SendListScroll = math.min(maxScroll, scroll + rowH)
				return true
			end
			if isInRect(cursorX, cursorY, 10, h - 60, 120, 45) then
				ATM.UI.Mode = "menu"
				ATM.UI.InputTarget = ""
				ATM.UI.SendListScroll = 0
				return true
			end
			local pls = atmSendPickPlayerList()
			for i, tp in ipairs(pls) do
				local y = listTop + (i - 1) * rowH - scroll
				if y + rowH >= listTop and y <= listTop + listH then
					if isInRect(cursorX, cursorY, 10, y, w - 54, rowH) then
						if IsValid(tp) then
							ATM.UI.InputTarget = tp:SteamID64()
							ATM.UI.Mode = "send_amount"
							ATM.UI.InputAmount = ""
						end
						return true
					end
				end
			end
			return false
		end,
		send_amount = function(cursorX, cursorY)
			if atmKeypadTryUse(cursorX, cursorY, w, h) then return true end
			if isInRect(cursorX, cursorY, 10, h - 60, 120, 45) then
				ATM.UI.Mode = "send_pick"
				ATM.UI.InputAmount = ""
				return true
			end
			if isInRect(cursorX, cursorY, w - 130, h - 60, 120, 45) then
				sendAction(3, tonumber(ATM.UI.InputAmount) or 0, ATM.UI.InputTarget)
				return true
			end
			return false
		end,
		history = function(cursorX, cursorY)
			if isInRect(cursorX, cursorY, 10, h - 60, 120, 45) then
				ATM.UI.Mode = "menu"
				return true
			end
			if isInRect(cursorX, cursorY, w - 130, h - 60, 120, 45) then
				sendAction(4)
				return true
			end
			return false
		end,
	}
end

local function tryPanelUse(ent)
	if not ATM.UI.Active or ATM.UI.Entity ~= ent then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	if not (ply:KeyDown(IN_USE) or ply:KeyDown(IN_ATTACK) or ply:KeyDown(IN_ATTACK2)) then return end
	if CurTime() < atmNextPanelUse then return end

	local cursorX, cursorY = getAimPanelCoords(ent)
	if not cursorX or not cursorY then return end

	local w, h = ATM.SCREEN_W or 420, ATM.SCREEN_H or 280
	local rects = panelUseRects(w, h)
	local used = false

	if ATM.UI.Mode == "menu" then
		used = rects.menu(cursorX, cursorY)
	elseif ATM.UI.Mode == "deposit" or ATM.UI.Mode == "withdraw" then
		used = rects.deposit_withdraw(cursorX, cursorY, ATM.UI.Mode)
	elseif ATM.UI.Mode == "send_pick" then
		used = rects.send_pick(cursorX, cursorY)
	elseif ATM.UI.Mode == "send_amount" then
		used = rects.send_amount(cursorX, cursorY)
	elseif ATM.UI.Mode == "history" then
		used = rects.history(cursorX, cursorY)
	end

	if used then
		atmNextPanelUse = CurTime() + 0.4
	end
end

local function drawHeader(title, balance)
	draw.SimpleText(title, "dank_ui.medium", 10, 10, DankUI and DankUI.TextColor or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText("Bank: " .. DarkRP.formatMoney(balance or 0), "dank_ui.small", 10, 45, DankUI and DankUI.TextColor or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText("Look away to close", "dank_ui.small", (ATM.SCREEN_W or 420) - 10, 15, Color(255, 255, 255, 130), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end

-- Hint under presets: keep within left column (keypad uses the right side).
local function drawAtmHintWrapped(x, y, maxW, text, col)
	col = col or Color(255, 255, 255, 130)
	local font = "dank_ui.small"
	local lineH = 18
	if DankUI and DankUI.WordWrap then
		local lines = DankUI.WordWrap(font, text, maxW)
		for i, line in ipairs(lines) do
			draw.SimpleText(line, font, x, y + (i - 1) * lineH, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	else
		draw.SimpleText(text, font, x, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

local function atmKeypadAppendDigit(d)
	if CurTime() < atmNextKeyAt then return end
	if #ATM.UI.InputAmount >= 10 then return end
	ATM.UI.InputAmount = (ATM.UI.InputAmount or "") .. tostring(d)
	bumpInputCooldown()
end

local function atmKeypadBackspace()
	if CurTime() < atmNextKeyAt then return end
	ATM.UI.InputAmount = string.sub(ATM.UI.InputAmount or "", 1, math.max(#(ATM.UI.InputAmount or "") - 1, 0))
	bumpInputCooldown()
end

local function atmKeypadClear()
	if CurTime() < atmNextKeyAt then return end
	ATM.UI.InputAmount = ""
	bumpInputCooldown()
end

local function atmKeypadLayout(w, h)
	-- Right-side keypad, above footer buttons.
	local padW, padH = 170, 210
	local x = w - padW - 10
	local y = h - padH - 70
	return x, y, padW, padH
end

local function atmKeypadRects(w, h)
	local x, y, padW, padH = atmKeypadLayout(w, h)
	local cellW = math.floor((padW - 10) / 3)
	local cellH = math.floor((padH - 10) / 4)
	local gap = 5

	local function cell(cx, cy)
		local rx = x + (cx - 1) * (cellW + gap)
		local ry = y + (cy - 1) * (cellH + gap)
		return rx, ry, cellW, cellH
	end

	return {
		{label = "7", digit = 7, rect = {cell(1, 1)}},
		{label = "8", digit = 8, rect = {cell(2, 1)}},
		{label = "9", digit = 9, rect = {cell(3, 1)}},
		{label = "4", digit = 4, rect = {cell(1, 2)}},
		{label = "5", digit = 5, rect = {cell(2, 2)}},
		{label = "6", digit = 6, rect = {cell(3, 2)}},
		{label = "1", digit = 1, rect = {cell(1, 3)}},
		{label = "2", digit = 2, rect = {cell(2, 3)}},
		{label = "3", digit = 3, rect = {cell(3, 3)}},
		{label = "C", action = "clear", rect = {cell(1, 4)}},
		{label = "0", digit = 0, rect = {cell(2, 4)}},
		{label = "<", action = "backspace", rect = {cell(3, 4)}},
	}
end

atmKeypadTryUse = function(cursorX, cursorY, w, h)
	local keys = atmKeypadRects(w, h)
	for _, k in ipairs(keys) do
		local rx, ry, rw, rh = k.rect[1], k.rect[2], k.rect[3], k.rect[4]
		if isInRect(cursorX, cursorY, rx, ry, rw, rh) then
			if k.digit ~= nil then
				atmKeypadAppendDigit(k.digit)
				return true
			end
			if k.action == "clear" then
				atmKeypadClear()
				return true
			end
			if k.action == "backspace" then
				atmKeypadBackspace()
				return true
			end
		end
	end
	return false
end

atmKeypadDraw = function(cursorX, cursorY, w, h)
	local x, y, padW, padH = atmKeypadLayout(w, h)
	draw.RoundedBox(0, x, y, padW, padH, Color(35, 35, 35, 210))
	surface.SetDrawColor(DankUI and DankUI.Outline or Color(10, 10, 10, 150))
	surface.DrawOutlinedRect(x, y, padW, padH)

	for _, k in ipairs(atmKeypadRects(w, h)) do
		local rx, ry, rw, rh = k.rect[1], k.rect[2], k.rect[3], k.rect[4]
		local hov = cursorX and isInRect(cursorX, cursorY, rx, ry, rw, rh)
		drawButton(rx, ry, rw, rh, k.label, hov)
	end

	draw.SimpleText("Keypad", "dank_ui.small", x + padW / 2, y - 4, Color(255, 255, 255, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end

local function atmParsedInputAmount()
	local s = ATM.UI.InputAmount
	if not s or s == "" then return nil end
	local n = tonumber(s)
	if n == nil then return nil end
	return math.floor(n)
end

local function atmFormatInputMoneyOrNil()
	local n = atmParsedInputAmount()
	if n == nil then return nil end
	return DarkRP.formatMoney(n)
end

local function atmLooksLikeSteamId64(s)
	if not isstring(s) or #s ~= 17 then return false end
	return tonumber(s) ~= nil and string.sub(s, 1, 7) == "7656119"
end

local function atmFormatSendTargetDisplay()
	local t = ATM.UI.InputTarget or ""
	if t == "" then return "-" end
	if atmLooksLikeSteamId64(t) then
		for _, p in ipairs(player.GetAll()) do
			if IsValid(p) and p:SteamID64() == t then
				return p:Nick()
			end
		end
		return "…" .. string.sub(t, -6)
	end
	return t
end

hook.Add("PlayerBindPress", "ATM.UI.SendPickScroll", function(ply, bind, pressed)
	if ply ~= LocalPlayer() or not pressed then return end
	if not ATM.UI.Active or ATM.UI.Mode ~= "send_pick" then return end
	local w, h = ATM.SCREEN_W or 420, ATM.SCREEN_H or 280
	local _, _, rowH = atmSendPickListLayout(w, h)
	local maxScroll = atmSendPickMaxScrollPixels(w, h)
	local scroll = ATM.UI.SendListScroll or 0
	if bind == "invnext" then
		ATM.UI.SendListScroll = math.min(maxScroll, scroll + rowH)
		return true
	end
	if bind == "invprev" then
		ATM.UI.SendListScroll = math.max(0, scroll - rowH)
		return true
	end
end)

function ATM.Draw3D2D(ent)
	if not IsValid(ent) then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	if not inRange(ent) then return end

	local screenPos, screenAng, scale = getScreenTransform(ent)
	local w, h = ATM.SCREEN_W or 420, ATM.SCREEN_H or 280

	local cursorX, cursorY = nil, nil
	if ATM.UI.Active and ATM.UI.Entity == ent then
		cursorX, cursorY = getAimPanelCoords(ent)
	end

	cam.Start3D2D(screenPos, screenAng, scale)
		draw.RoundedBox(0, 0, 0, w, h, Color(20, 20, 20, 245))
		surface.SetDrawColor(DankUI and DankUI.Outline or Color(10, 10, 10, 150))
		surface.DrawOutlinedRect(0, 0, w, h)

		local title = "ATM"
		if not (ATM.UI.Active and ATM.UI.Entity == ent) then
			drawHeader(title, ATM.UI.Balance)
			draw.SimpleText("Press USE (E) to interact", "dank_ui.20", w / 2, h / 2, Color(255, 255, 255, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
			return
		end

		drawHeader(title, ATM.UI.Balance)

		if ATM.UI.Mode == "menu" then
			local btnW, btnH = (w - 30) / 2, 50
			local bx1, bx2 = 10, 20 + btnW
			local by1, by2 = 80, 140

			local hover1 = cursorX and isInRect(cursorX, cursorY, bx1, by1, btnW, btnH)
			local hover2 = cursorX and isInRect(cursorX, cursorY, bx2, by1, btnW, btnH)
			local hover3 = cursorX and isInRect(cursorX, cursorY, bx1, by2, btnW, btnH)
			local hover4 = cursorX and isInRect(cursorX, cursorY, bx2, by2, btnW, btnH)

			drawButton(bx1, by1, btnW, btnH, "Deposit", hover1)
			drawButton(bx2, by1, btnW, btnH, "Withdraw", hover2)
			drawButton(bx1, by2, btnW, btnH, "Send", hover3)
			drawButton(bx2, by2, btnW, btnH, "History", hover4)

			draw.SimpleText("Aim at a button + USE (E)", "dank_ui.small", w / 2, h - 15, Color(255, 255, 255, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		end

		if ATM.UI.Mode == "deposit" or ATM.UI.Mode == "withdraw" then
			local modeTitle = (ATM.UI.Mode == "deposit") and "Deposit (wallet -> bank)" or "Withdraw (bank -> wallet)"
			draw.SimpleText(modeTitle, "dank_ui.20", 10, 76, DankUI and DankUI.TextColor or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			local fmt = atmFormatInputMoneyOrNil()
			local n = atmParsedInputAmount()
			draw.SimpleText("Amount: " .. (fmt or "-"), "dank_ui.medium", 10, 104, DankUI and DankUI.TextColor or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			if ATM.UI.InputAmount ~= "" and not fmt then
				draw.SimpleText("(invalid number)", "dank_ui.small", 10, 136, Color(255, 120, 120, 220), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end

			local plyMoney = (IsValid(ply) and (ply:getDarkRPVar("money") or 0)) or 0
			local bankBal = ATM.UI.Balance or 0

			if ATM.UI.Mode == "deposit" then
				draw.SimpleText("Your wallet: " .. DarkRP.formatMoney(plyMoney), "dank_ui.small", 10, 142, Color(255, 255, 255, 210), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				if n then
					draw.SimpleText("Bank after: " .. DarkRP.formatMoney(bankBal + n), "dank_ui.small", 10, 162, Color(180, 220, 255, 230), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				end
			else
				draw.SimpleText("ATM balance: " .. DarkRP.formatMoney(bankBal), "dank_ui.small", 10, 142, Color(255, 255, 255, 210), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				if n then
					local bankAfter = math.max(0, bankBal - n)
					draw.SimpleText("Bank after: " .. DarkRP.formatMoney(bankAfter), "dank_ui.small", 10, 162, Color(180, 220, 255, 230), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
					draw.SimpleText("Wallet after: " .. DarkRP.formatMoney(plyMoney + n), "dank_ui.small", 10, 182, Color(200, 255, 200, 230), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				end
			end

			atmPresetDraw(cursorX, cursorY, w, h, ATM.UI.Mode)

			local hintW = math.max(120, w - 195)
			local hintText = (ATM.UI.Mode == "deposit")
				and "Type or keypad. Quick amounts add to the field. All fills your wallet, then Submit."
				or "Type or keypad. Quick amounts add to the field. All fills bank on screen, then Submit."
			-- Preset row uses y=208 and btnH=28; leave gap before hint.
			drawAtmHintWrapped(10, 246, hintW, hintText, Color(255, 255, 255, 130))

			atmKeypadDraw(cursorX, cursorY, w, h)

			local backHover = cursorX and isInRect(cursorX, cursorY, 10, h - 60, 120, 45)
			drawButton(10, h - 60, 120, 45, "Back", backHover)

			local goHover = cursorX and isInRect(cursorX, cursorY, w - 130, h - 60, 120, 45)
			drawButton(w - 130, h - 60, 120, 45, "Submit", goHover)
		end

		if ATM.UI.Mode == "send_pick" then
			local listTop, listH, rowH = atmSendPickListLayout(w, h)
			local maxScroll = atmSendPickMaxScrollPixels(w, h)
			ATM.UI.SendListScroll = math.Clamp(ATM.UI.SendListScroll or 0, 0, maxScroll)
			local scroll = ATM.UI.SendListScroll
			local pls = atmSendPickPlayerList()

			local upHover = cursorX and isInRect(cursorX, cursorY, w - 44, listTop, 38, 34)
			local dnHover = cursorX and isInRect(cursorX, cursorY, w - 44, listTop + listH - 36, 38, 34)
			drawButton(w - 44, listTop, 38, 34, "^", upHover)
			drawButton(w - 44, listTop + listH - 36, 38, 34, "v", dnHover)

			surface.SetDrawColor(DankUI and DankUI.Outline or Color(10, 10, 10, 150))
			surface.DrawOutlinedRect(10, listTop, w - 58, listH)

			if #pls == 0 then
				draw.SimpleText("No other players online.", "dank_ui.small", 20, listTop + 14, Color(255, 200, 120, 230), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end

			local panelCol = DankUI and DankUI.Panel or Color(46, 46, 46, 255)
			local txtCol = DankUI and DankUI.TextColor or color_white
			local outCol = DankUI and DankUI.Outline or Color(10, 10, 10, 150)

			for i, tp in ipairs(pls) do
				local y = listTop + (i - 1) * rowH - scroll
				if y + rowH >= listTop and y <= listTop + listH then
					local rowHover = cursorX and cursorY and isInRect(cursorX, cursorY, 10, y, w - 54, rowH)
					local sel = (ATM.UI.InputTarget ~= "" and IsValid(tp) and tp:SteamID64() == ATM.UI.InputTarget)
					draw.RoundedBox(0, 10, y, w - 58, rowH, rowHover and Color(61, 61, 61, 255) or panelCol)
					if sel then
						draw.RoundedBox(0, 10, y, w - 58, rowH, Color(0, 50, 50, 90))
					end
					draw.SimpleText(tp:Nick(), "dank_ui.small", 16, y + 6, txtCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
					local jobName = (tp.getDarkRPVar and tp:getDarkRPVar("job")) or ""
					-- Some setups store `job` as a number; only render when it's actually text.
					if isstring(jobName) and jobName ~= "" then
						draw.SimpleText(jobName, "dank_ui.small", 16, y + 20, Color(200, 200, 200, 210), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
					end
					surface.SetDrawColor(outCol)
					surface.DrawOutlinedRect(10, y, w - 58, rowH)
				end
			end

			local backHover = cursorX and isInRect(cursorX, cursorY, 10, h - 60, 120, 45)
			drawButton(10, h - 60, 120, 45, "Back", backHover)
		end

		if ATM.UI.Mode == "send_amount" then
			draw.SimpleText("Send bank money", "dank_ui.20", 10, 76, DankUI and DankUI.TextColor or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("To: " .. atmFormatSendTargetDisplay(), "dank_ui.small", 10, 104, DankUI and DankUI.TextColor or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			local fmt = atmFormatInputMoneyOrNil()
			local n = atmParsedInputAmount()
			-- Leave room below dank_ui.medium (~30px+) before the next line.
			draw.SimpleText("Amount: " .. (fmt or "-"), "dank_ui.medium", 10, 122, DankUI and DankUI.TextColor or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			if ATM.UI.InputAmount ~= "" and not fmt then
				draw.SimpleText("(invalid number)", "dank_ui.small", 10, 162, Color(255, 120, 120, 220), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			elseif n then
				local rate = ATM.SEND_TRANSFER_FEE_RATE or 0.03
				local fee = math.floor(n * rate + 0.5)
				local totalOut = n + fee
				local bankAfter = math.max(0, (ATM.UI.Balance or 0) - totalOut)
				draw.SimpleText(
					"Recipient gets " .. DarkRP.formatMoney(n) .. " · fee " .. DarkRP.formatMoney(fee) .. " · you pay " .. DarkRP.formatMoney(totalOut),
					"dank_ui.small", 10, 162, Color(200, 200, 200, 220), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
				)
				draw.SimpleText("Bank after: " .. DarkRP.formatMoney(bankAfter), "dank_ui.small", 10, 184, Color(180, 220, 255, 230), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end

			drawAtmHintWrapped(10, 214, math.max(120, w - 195), "Keypad or keyboard, then Send or ENTER.", Color(255, 255, 255, 130))

			atmKeypadDraw(cursorX, cursorY, w, h)

			local backHover = cursorX and isInRect(cursorX, cursorY, 10, h - 60, 120, 45)
			drawButton(10, h - 60, 120, 45, "Back", backHover)

			local goHover = cursorX and isInRect(cursorX, cursorY, w - 130, h - 60, 120, 45)
			drawButton(w - 130, h - 60, 120, 45, "Send", goHover)
		end

		if ATM.UI.Mode == "history" then
			draw.SimpleText("Recent transactions", "dank_ui.20", 10, 80, DankUI and DankUI.TextColor or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			local y = 110
			local rowW = w - 20
			local cx = 10 + rowW / 2
			for i = 1, math.min(8, #ATM.UI.History) do
				local row = ATM.UI.History[i]
				local kind = row.kind or "?"
				local amt = tonumber(row.amount) or 0
				local when = row.created_at or ""
				local rowH = 24
				local bg = (i % 2 == 0) and (DankUI and DankUI.Panel or Color(46, 46, 46, 255)) or Color(35, 35, 35, 210)
				draw.RoundedBox(0, 10, y, rowW, rowH, bg)
				surface.SetDrawColor(DankUI and DankUI.Outline or Color(10, 10, 10, 150))
				surface.DrawOutlinedRect(10, y, rowW, rowH)
				draw.SimpleText(
					kind .. " " .. DarkRP.formatMoney(amt) .. "  " .. tostring(when),
					"dank_ui.small",
					cx,
					y + rowH / 2,
					Color(255, 255, 255, 220),
					TEXT_ALIGN_CENTER,
					TEXT_ALIGN_CENTER
				)
				y = y + rowH
			end

			local backHover = cursorX and isInRect(cursorX, cursorY, 10, h - 60, 120, 45)
			drawButton(10, h - 60, 120, 45, "Back", backHover)

			local refHover = cursorX and isInRect(cursorX, cursorY, w - 130, h - 60, 120, 45)
			drawButton(w - 130, h - 60, 120, 45, "Refresh", refHover)
		end

		-- Aim reticle on panel (same idea as printr row highlight)
		if cursorX and cursorY then
			surface.SetDrawColor(255, 255, 255, 200)
			surface.DrawOutlinedRect(cursorX - 3, cursorY - 3, 6, 6)
		end

	cam.End3D2D()

	tryPanelUse(ent)
end

-- Entity interaction entrypoint (called from the entity)
function ATM.OnUse(ent)
	if not IsValid(ent) then return end
	if ATM.UI.Active then return end
	-- Open is clientside only; server validates distance on ATM.Action (and Use still checks range before ClientBegin).
	setActive(ent)
end


