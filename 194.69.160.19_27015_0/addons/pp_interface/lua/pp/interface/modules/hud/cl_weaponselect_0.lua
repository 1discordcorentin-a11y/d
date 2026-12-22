-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_weaponselect.lua
local H = PP.HUD
local UI = PP.UI.Modern or PP.UI
local HUD = UI.HUD
local S = UI.Scale
local fastSwitch = GetConVar("hud_fastswitch")
local quickDuration = 1.15
local refreshInterval = .17
local enterDuration, exitDuration = .14, .22

H.WeaponSelect = H.WeaponSelect or {order = {}, nextOrder = 1, weapons = {}, alpha = 0, openUntil = 0}
local ws = H.WeaponSelect

local function selectorConfig()
    return H.Config.WeaponSelector or {}
end

local function duration()
    return math.max(.15, tonumber(selectorConfig().OpenDuration) or 2.8)
end

local function canSelect(ply)
    local screen = PPAirSupport and PPAirSupport.TabletScreen
    if screen and screen.IsOpen and screen.IsOpen() then return false end

    return H.IsCustomEnabled("WeaponSelector") and IsValid(ply) and ply:Alive() and not ply:InVehicle()
        and not vgui.CursorVisible() and H.IsGameplayHUDVisible(ply)
end

local function playerSlot(weapon)
    return isfunction(weapon.GetSlot) and weapon:GetSlot() or tonumber(weapon.Slot) or 0
end

local function sortValue(weapon)
    local pos = isfunction(weapon.GetSlotPos) and weapon:GetSlotPos() or tonumber(weapon.SlotPos) or 0
    return playerSlot(weapon) * 100 + pos
end

local function displayName(weapon)
    local name = weapon:GetPrintName()
    if not name or name == "" or name == "#HL2_" then name = weapon:GetClass() end
    return string.Trim((language.GetPhrase(name):gsub("%s+", " ")))
end

local function buildList(ply)
    local current = {}
    for _, weapon in ipairs(ply:GetWeapons()) do
        if IsValid(weapon) then current[#current + 1] = weapon end
    end
    if not ws.orderInitialized then
        table.sort(current, function(a, b)
            local av, bv = sortValue(a), sortValue(b)
            return av == bv and a:GetClass() < b:GetClass() or av < bv
        end)
        ws.orderInitialized = true
    end
    for _, weapon in ipairs(current) do
        local key = weapon:GetClass()
        if not ws.order[key] then ws.order[key], ws.nextOrder = ws.nextOrder, ws.nextOrder + 1 end
    end
    table.sort(current, function(a, b) return ws.order[a:GetClass()] < ws.order[b:GetClass()] end)
    return current
end

local function findWeapon(list, weapon)
    for i, candidate in ipairs(list) do
        if candidate == weapon then return i end
    end
end

local function storeSelection(list, index)
    local selection = list[index]
    ws.weapons, ws.selected, ws.selectedWeapon = list, index, selection
    ws.selectedClass = selection:GetClass()
    ws.nextRefresh = SysTime() + refreshInterval
    ws.layout = nil
end

local function slotSelection(list, slot, previous)
    local first
    for i, weapon in ipairs(list) do
        if playerSlot(weapon) == slot then
            first = first or i
            if i > previous then return i end
        end
    end
    if not first then return end
    if list[previous] and playerSlot(list[previous]) == slot then return previous end
    return first
end

local function setVisible(now, untilTime, confirmable)
    ws.openUntil = untilTime
    ws.confirmable = confirmable
    if not ws.motion or ws.motion.target == 0 then
        ws.motion = {time = now, start = ws.alpha or 0, target = 1}
    end
end

local function closeSelector()
    ws.openUntil = 0
    ws.confirmable = false
    ws.pending = nil
end

local function samVoteBind()
    local binds = hook.GetTable().PlayerBindPress
    return binds and binds["SAM.Voting"]
end

local votePanel
local voteSource = "sam/modules/vote.lua"
local voteLayoutHook = "PP.HUD.SAMVoteLayout"

local function findVotePanel()
    local world = vgui.GetWorldPanel()
    if not IsValid(world) then return end
    for _, panel in ipairs(world:GetChildren()) do
        if IsValid(panel) and isfunction(panel.Think) then
            local info = debug.getinfo(panel.Think, "S")
            local source = info and info.source:lower():gsub("\\", "/")
            if source and source:sub(-#voteSource) == voteSource then return panel end
        end
    end
end

local function placeVotePanel()
    if not isfunction(samVoteBind()) then
        votePanel = nil
        hook.Remove("Think", voteLayoutHook)
        return
    end
    if not IsValid(votePanel) then votePanel = findVotePanel() end
    if not IsValid(votePanel) then return end

    local x, y = 5, math.floor(ScrH() * .25)
    local relay = HUD.GetRect("squadRelay")
    local margin = S(8)
    local maxY = math.max(0, ScrH() - votePanel:GetTall() - margin)
    if relay and x < relay.x + relay.w and x + votePanel:GetWide() > relay.x then
        local below = math.ceil(relay.y + relay.h + margin)
        if below > maxY and relay.x + relay.w + margin + votePanel:GetWide() < ScrW() then
            x = math.ceil(relay.x + relay.w + margin)
        else
            y = math.max(y, below)
        end
    end
    y = math.min(y, maxY)
    local currentX, currentY = votePanel:GetPos()
    if x ~= currentX or y ~= currentY then votePanel:SetPos(x, y) end
end

local function onVoteChanged(key, value)
    if key ~= "Vote" then return end
    votePanel = nil
    if value then
        closeSelector()
        ws.alpha, ws.motion = 0, nil
        hook.Add("Think", voteLayoutHook, placeVotePanel)
    else hook.Remove("Think", voteLayoutHook) end
end

hook.Add("SAM.ChangedGlobalVar", voteLayoutHook, onVoteChanged)
if sam and sam.get_global and sam.get_global("Vote") then onVoteChanged("Vote", true) end

local function requestSwitch(ply, weapon)
    if not IsValid(weapon) or not weapon:IsWeapon() or weapon:GetOwner() ~= ply or weapon == ply:GetActiveWeapon() then return end
    input.SelectWeapon(weapon)
    ws.openUntil, ws.confirmable = 0, false
    ws.pending = {weapon = weapon, untilTime = SysTime() + duration()}
    return true
end

function H.OpenWeaponSelector(delta, slot)
    local ply = LocalPlayer()
    if not canSelect(ply) then return end
    local now = SysTime()
    local list = buildList(ply)
    local active = ply:GetActiveWeapon()
    if #list == 0 then return end

    local choosing = ws.confirmable and ws.openUntil > now
    local pending = ws.pending and ws.pending.untilTime > now and ws.pending.weapon
    local from = choosing and ws.selectedWeapon or pending or active
    local previous = findWeapon(list, from) or findWeapon(list, active) or 0
    local index
    if slot ~= nil then
        index = slotSelection(list, slot, previous)
    elseif delta and delta ~= 0 then
        index = math.Clamp(previous + delta, 1, #list)
    end
    if not index or index == previous then return end

    if fastSwitch and fastSwitch:GetBool() then return requestSwitch(ply, list[index]) end
    if not choosing and list[index] == active then return end
    ws.pending = nil
    storeSelection(list, index)
    setVisible(now, now + duration(), true)
    H.Theme.PlaySound("Tick", tonumber(selectorConfig().ScrollSoundVolume) or .16, 100)
    return true
end

function H.ConfirmWeaponSelection()
    local ply = LocalPlayer()
    if not ws.confirmable or ws.openUntil <= SysTime() or not canSelect(ply) then return end
    local weapon = ws.selectedWeapon
    closeSelector()
    if not IsValid(weapon) or weapon:GetOwner() ~= ply or weapon == ply:GetActiveWeapon() then return end
    input.SelectWeapon(weapon)
    H.Theme.PlaySound("Open", .28, 100)
    return true
end

function H.CancelWeaponSelection()
    if not ws.confirmable or ws.openUntil <= SysTime() then return end
    closeSelector()
    H.Theme.PlaySound("Close", .14, 100)
    return true
end

local function isScroll(bind)
    if bind:find("invnext", 1, true) then return 1 end
    if bind:find("invprev", 1, true) then return -1 end
end

hook.Add("PlayerBindPress", "PP.HUD.WeaponSelectorBinds", function(ply, bind, pressed)
    if not pressed or not canSelect(ply) then return end
    bind = string.lower(bind or "")
    if bind:match("^slot%d$") then
        local nativeVote = samVoteBind()
        if isfunction(nativeVote) and nativeVote(ply, bind, pressed) == true then
            closeSelector()
            return true
        end
    end
    local scroll = isScroll(bind)
    local weapon = ply:GetActiveWeapon()
    if scroll and IsValid(weapon) then
        if weapon:GetClass() == "weapon_physgun" and ply:KeyDown(IN_ATTACK) then
            closeSelector()
            return
        end
		local safe = weapon.ARC9 and weapon.GetSafe and weapon:GetSafe()
		if not safe and weapon.ARC9 and weapon.GetInSights and weapon:GetInSights() and weapon.Scroll then
            closeSelector()
            weapon:Scroll(scroll)
            weapon.Peeking = false
            return true
        end
    end
    if zld and zld.f and zld.f.HandlePortBind and zld.f.HandlePortBind(ply, bind, pressed) then
        closeSelector()
        return true
    end
    if scroll then
        local direction = selectorConfig().InvertScroll == true and -scroll or scroll
        H.OpenWeaponSelector(direction)
        return true
    end
    if bind == "lastinv" then
        requestSwitch(ply, ply:GetPreviousWeapon())
        return true
    end
    if ws.confirmable and ws.openUntil > SysTime() then
        if bind:find("+attack2", 1, true) then H.CancelWeaponSelection() return true end
        if bind:find("+attack", 1, true) then H.ConfirmWeaponSelection() return true end
    end
    local slot = tonumber(bind:match("^slot([1-6])$"))
    if slot then H.OpenWeaponSelector(nil, slot - 1) return true end
end)

local function motionAlpha(now)
    local target = ws.openUntil > now and 1 or 0
    local motion = ws.motion
    if not motion or motion.target ~= target then
        motion = {time = now, start = ws.alpha or 0, target = target}
        ws.motion = motion
    end
    local fraction = math.Clamp((now - motion.time) / (target == 1 and enterDuration or exitDuration), 0, 1)
    ws.alpha = Lerp(UI.Ease(fraction), motion.start, target)
    return ws.alpha
end

local function acknowledgeSwitch(ply, now)
    local pending = ws.pending
    if not pending then return end
    if not IsValid(pending.weapon) or pending.untilTime <= now then
        ws.pending = nil
        return
    end
    if ply:GetActiveWeapon() ~= pending.weapon then return end

    ws.pending = nil
    local list = buildList(ply)
    local selected = findWeapon(list, pending.weapon)
    if not selected then return end
    storeSelection(list, selected)
    setVisible(now, now + math.min(duration(), quickDuration), false)
    H.Theme.PlaySound("Open", .22, 100)
end

function ws.NameLines(text, width) return UI.Wrap(text, "weaponSelected", width) end

local function calculateLayout(list, cfg, w, h, pad)
    local width = math.floor(math.min(S(tonumber(cfg.ItemWidth) or 246), w * .32))
    local height = math.Clamp(S(tonumber(cfg.ItemHeight) or 42), S(30), S(56))
    local textX = S(13)
    local lines, lineH = {}, S(18)
    local maxLines = 1
    for _, weapon in ipairs(list) do
        if IsValid(weapon) then
            local rows, rowHeight = ws.NameLines(displayName(weapon), math.max(S(30), width - 2 * textX))
            lines[weapon] = rows
            lineH = rowHeight
            maxLines = math.max(maxLines, math.min(2, #rows))
        end
    end
    height = math.max(height, maxLines * lineH + S(8))
    local stride = math.max(height + S(3), math.min(S(tonumber(cfg.VerticalSpacing) or 48), S(68)))
    local radius = math.Clamp(math.floor(tonumber(cfg.VisibleRadius) or 4), 1, 5)
    radius = math.max(0, math.min(radius, math.floor((h * .54 - height) / (2 * stride))))
    return {w = width, h = height, stride = stride, radius = radius, lines = lines,
        lineH = lineH, textX = textX, screenW = w, screenH = h, pad = pad, font = UI.Font("weaponSelected")}
end

function ws.MeasureLayout(list, cfg, w, h, pad)
    local out = calculateLayout(list, cfg, w, h, pad)
    return out.w, out.h, out.stride, 0, out.radius, out.lines, out.lineH, out.textX
end

local function overlaps(rect, x, width)
    return rect and rect.x < x + width and rect.x + rect.w > x
end

local function weaponSpace(x, width, pad, screenH, notices, instrument, ammo)
    local margin = S(10)
    local top = overlaps(notices, x, width) and notices.y + notices.h + margin or pad
    local bottom = screenH - pad
    if overlaps(instrument, x, width) then bottom = math.min(bottom, instrument.y - margin) end
    if overlaps(ammo, x, width) then bottom = math.min(bottom, ammo.y - margin) end

    return top, bottom
end

local function paintList(layout, alpha)
    local screenW, screenH = layout.screenW, layout.screenH
    local x = screenW - layout.pad - layout.w
    local notices = HUD.GetRect("notifications")
    local instrument = HUD.GetRect("instrument")
    local ammo = HUD.GetRect("tacticalAmmo")
    local top, bottom = weaponSpace(x, layout.w, layout.pad, screenH, notices, instrument, ammo)
    if bottom - top < layout.h and overlaps(notices, x, layout.w) then
        local beside = math.max(layout.pad, notices.x - layout.w - S(10))
        local besideTop, besideBottom = weaponSpace(beside, layout.w, layout.pad, screenH, notices, instrument, ammo)
        if besideBottom - besideTop > bottom - top then x, top, bottom = beside, besideTop, besideBottom end
    end

    local half = layout.h * .5
    local center = math.Clamp(screenH * .475, top + half, math.max(top + half, bottom - half))
    local up = math.max(0, math.floor((center - half - top) / layout.stride))
    local down = math.max(0, math.floor((bottom - center - half) / layout.stride))
    local selected = ws.selected or 1
    local first = math.max(1, selected - math.min(layout.radius, down))
    local last = math.min(#ws.weapons, selected + math.min(layout.radius, up))

    local far = math.Clamp(tonumber(selectorConfig().FarFade) or .68, .68, .84)
    for i = last, first, -1 do
        local offset = selected - i
        local y = center + offset * layout.stride
        local bright = i == selected
        local lines = layout.lines[ws.weapons[i]] or {}
        local count = math.min(2, #lines)
        local opacity = alpha * (bright and 1 or math.max(far, .92 - math.abs(offset) * .065))
        if bright then
            HUD.Fill(x + S(4), y - S(8), math.max(1, S(2)), S(16), "cyan", 255 * opacity)
        end
        for line = 1, count do
            local lineY = y + (line - (count + 1) / 2) * layout.lineH
            HUD.Text(lines[line], bright and "weaponSelected" or "weaponContext", x + layout.textX, lineY,
                UI.Color("text", 255 * opacity), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, true)
        end
    end
    HUD.rects.weaponSelector = {x = x, y = center + (selected - last) * layout.stride - half,
        w = layout.w, h = (last - first) * layout.stride + layout.h, frame = FrameNumber()}
end

function H.DrawWeaponSelector()
    if not ws.pending and (ws.alpha or 0) <= 0 and ws.openUntil <= 0 then return end
    local ply = LocalPlayer()
    if not canSelect(ply) then
        closeSelector()
        ws.alpha, ws.motion = 0, nil
        return
    end
    local now = SysTime()
    acknowledgeSwitch(ply, now)
    if ws.openUntil > now and (ws.nextRefresh or 0) <= now then
        local current = buildList(ply)
        local index = findWeapon(current, ws.selectedWeapon)
        if not index then
            closeSelector()
        elseif #current ~= #ws.weapons then
            storeSelection(current, index)
        else
            for i, weapon in ipairs(current) do
                if weapon ~= ws.weapons[i] then storeSelection(current, index) break end
            end
        end
        ws.nextRefresh = now + refreshInterval
    end
    local alpha = motionAlpha(now)
    if alpha <= .001 then
        if ws.openUntil <= now then ws.openUntil = 0 end
        return
    end
    if #ws.weapons == 0 then return end
    local w, h = ScrW(), ScrH()
    local pad = select(1, UI.SafeArea())
    local layout = ws.layout
    if not layout or layout.screenW ~= w or layout.screenH ~= h or layout.pad ~= pad or layout.font ~= UI.Font("weaponSelected") then
        layout = calculateLayout(ws.weapons, selectorConfig(), w, h, pad)
        ws.layout = layout
    end
    paintList(layout, alpha)
end

return true

