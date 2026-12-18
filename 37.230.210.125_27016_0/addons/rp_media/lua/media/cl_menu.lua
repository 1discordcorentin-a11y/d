-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_menu.lua
local UI = MEDIA.UI
local S, rescale, alpha, mix =
  UI.S, UI.rescale, UI.alpha, UI.mix
local C, font, roundedBox, box =
  UI.C, UI.font, UI.roundedBox, UI.box
local circle, spinner, eqBars, drawIcon =
  UI.circle, UI.spinner, UI.eqBars, UI.drawIcon
local fit, textWidth, approach, entrance =
  UI.fit, UI.textWidth, UI.approach, UI.entrance
local plain, Button, popup, Dropdown =
  UI.plain, UI.Button, UI.popup, UI.Dropdown
local Slider, Switch, styleScroll, Pane =
  UI.Slider, UI.Switch, UI.styleScroll, UI.Pane
local Row, Placeholder, Section, Skeleton =
  UI.Row, UI.Placeholder, UI.Section, UI.Skeleton
local waitingOn, busyAmount =
  UI.waitingOn, UI.busyAmount
local Frame, drawToast, Field, Nav, drawPips, RoleCard = UI.Frame, UI.drawToast, UI.Field, UI.Nav, UI.drawPips, UI.RoleCard

local menu

function UI.pendingOf(id) return menu and menu.pending[id] end

local function say(text)
  if not menu or not IsValid(menu.frame) or text == "" then return end
  if menu.status == text and RealTime() - (menu.statusAt or 0) < 1 then return end
  menu.status, menu.statusAt = text, RealTime()
end

local ACK_TIMEOUT = 25
local lastId = 0

local function send(target, action, args, id)
  net.Start(MEDIA.Net.action)
  net.WriteEntity(target)
  net.WriteString(action)
  net.WriteString(util.TableToJSON(args or {}))
  net.WriteUInt(id or 0, 16)
  net.SendToServer()
end
MEDIA.SendAction = send

local function act(action, args, source, onDone, target)
  if not menu or not IsValid(menu.ent) then return end
  local id = 0
  if (source or onDone) and MEDIA.Net.done then
    lastId = lastId % 65535 + 1
    id = lastId
    menu.pending[id] = { source = source, at = RealTime(), onDone = onDone }
    if source then source.pendingId = id end
  end
  send(target or menu.ent, action, args, id)
end

local function settle(id, ok, err)
  local waiting = menu and menu.pending[id]
  if not waiting then return end
  menu.pending[id] = nil
  local source = waiting.source
  if IsValid(source) and source.pendingId == id then
    source.pendingId = nil
    if ok then source.confirmedAt = RealTime() end
  end
  if not ok then say(err ~= "" and MEDIA.Translate(err) or MEDIA.T("Something went wrong, try again")) end
  if waiting.onDone then waiting.onDone(ok, err) end
end

local function expire()
  local late = {}
  for id, waiting in pairs(menu.pending) do
    if RealTime() - waiting.at > ACK_TIMEOUT then late[#late + 1] = id end
  end
  for _, id in ipairs(late) do settle(id, false, MEDIA.T("The server didn't answer, try again")) end
end


local function sourceName(id)
  if not id then return nil end
  local names = MEDIA.Sources.names or {}
  if names[id] then return names[id] end
  for _, src in ipairs(MEDIA.Sources.search or {}) do
    if src.id == id then return src.name end
  end
end


local function linkSites()
  local list = {}
  for _, name in ipairs(MEDIA.Sources.links or {}) do list[#list + 1] = name end
  for _, format in ipairs(MEDIA.Sources.formats or {}) do list[#list + 1] = format end
  return #list > 0 and table.concat(list, ", ") or nil
end

local function notice(text)
  if menu and IsValid(menu.frame) then
    menu.status, menu.statusAt = text, RealTime()
  end
  notification.AddLegacy(text, NOTIFY_GENERIC, 4)
end

local function nowPlaying(ent)
  local status = ent:GetNW2String("MediaStatus", "idle")
  local loading = ent:GetNW2String("MediaLoading", "")
  if status == "playing" or status == "paused" then
    return ent:GetNW2String("MediaTitle", ""), ent:GetNW2String("MediaAuthor", ""), status
  elseif loading ~= "" then
    return MEDIA.T("Loading…"), loading, "loading"
  end
  return MEDIA.T("Nothing playing"), MEDIA.T("Search for a track or paste a link"), "idle"
end

local function loadingEntry(details)
  local uid = details and details.loading
  if not uid then return nil end
  if details.current and details.current.uid == uid then return details.current end
  for _, entry in ipairs(details.queue or {}) do
    if entry.uid == uid then return entry end
  end
  return {}
end

local function badgeOf(ent, details, state)
  local loading = loadingEntry(details)
  local current = details and details.current
  if state == "loading" or loading and (state == "idle" or current and current.uid == details.loading) then
    local from = loading and sourceName(loading.source)
    return MEDIA.T("LOADING"), C.accent, true, from and MEDIA.T("Getting the track from %s…", from) or MEDIA.T("Getting the track…")
  end
  local stream = MEDIA.StreamState and MEDIA.StreamState(ent)
  if stream then
    local progress = stream.progress and string.format(" %d%%", math.floor(stream.progress * 100)) or ""
    return stream.state == "connecting" and MEDIA.T("CONNECTING…") or (MEDIA.T("BUFFERING…") .. progress), C.accent, true
  end
  if state == "paused" then return MEDIA.T("PAUSED"), C.dim end
  if state == "playing" then return MEDIA.T("NOW PLAYING"), C.accent end
  return MEDIA.T("IDLE"), C.dim
end

local function buildSeek(parent)
  local bar = vgui.Create("DPanel", parent)
  bar:SetTall(S(24))
  bar.Paint = function(self, w, h)
    local ent = menu.ent
    local position, duration = MEDIA.Position(ent)
    local canSeek = menu.canControl and MEDIA.Root(ent) == ent and position and duration > 0
    self:SetCursor(canSeek and "hand" or "arrow")
    local hover = approach(self, "hoverT", canSeek and (self:IsHovered() or self.dragging) and 1 or 0)
    local th = math.Round(S(4) * (1 + 0.5 * hover))
    local cy = h / 2
    box(math.floor(th / 2), 0, cy - th / 2, w, th, C.s3)
    if not position or duration <= 0 then
      menu.seekHint = nil
      return
    end
    local pending = self.pendingSeek
    if pending then
      if waitingOn(self) then pending.at = RealTime() end
      if RealTime() - pending.at < 2 and math.abs(position - pending.position) > 1.5 then
        position = pending.position
      else
        self.pendingSeek = nil
      end
    end
    local fillW = w * math.Clamp(position / duration, 0, 1)
    if fillW > 0 then box(math.floor(th / 2), 0, cy - th / 2, math.max(th, fillW), th, C.accent) end
    if hover > 0 then
      local x = math.Clamp(self:CursorPos(), 0, w)
      circle(fillW, cy, S(6) * hover, alpha(C.bright, 255 * hover))
      menu.seekHint = { x = x, text = MEDIA.FormatTime(x / w * duration), alpha = hover }
    else
      menu.seekHint = nil
    end
    local busy = busyAmount(self)
    if busy > 0 then
      circle(fillW, cy, S(7), alpha(C.bright, 255 * busy))
      spinner(fillW, cy, S(5), alpha(C.accent, 255 * busy))
    end
  end
  local SEEK_GAP = 0.35
  local seekLastSent, seekPending = -math.huge, nil
  local function sendSeek(position)
    seekLastSent = RealTime()
    act("seek", { position = position }, bar)
  end
  local function cursorPosition(self, duration)
    return math.Clamp(self:CursorPos() / self:GetWide(), 0, 1) * duration
  end
  local function seekTo(position)
    local since = RealTime() - seekLastSent
    if since >= SEEK_GAP then return sendSeek(position) end
    seekPending = position
    local ent = menu.ent
    timer.Create("media.menu.seek", SEEK_GAP - since, 1, function()
      if menu and menu.ent == ent and IsValid(bar) then sendSeek(seekPending) end
    end)
  end
  local function allowed()
    return menu.canControl and MEDIA.Root(menu.ent) == menu.ent
  end
  bar.OnMousePressed = function(self)
    local _, duration = MEDIA.Position(menu.ent)
    if not allowed() or not duration or duration <= 0 then return end
    self.dragging = true
    self:MouseCapture(true)
    self.pendingSeek = { position = cursorPosition(self, duration), at = RealTime() }
  end
  local function release(self)
    if not self.dragging then return end
    self.dragging = false
    self:MouseCapture(false)
    local _, duration = MEDIA.Position(menu.ent)
    if not allowed() or not duration or duration <= 0 then return end
    local position = cursorPosition(self, duration)
    self.pendingSeek = { position = position, at = RealTime() }
    seekTo(position)
  end
  bar.OnMouseReleased = release
  bar.Think = function(self)
    if not self.dragging then return end
    if not input.IsMouseDown(MOUSE_LEFT) then return release(self) end
    local _, duration = MEDIA.Position(menu.ent)
    if duration and duration > 0 then
      local pending = self.pendingSeek
      if pending then
        pending.position, pending.at = cursorPosition(self, duration), RealTime()
      else
        self.pendingSeek = { position = cursorPosition(self, duration), at = RealTime() }
      end
    end
  end
  return bar
end

MEDIA.ScreenLightings = {
  { id = 0, label = "Off", tip = "Screens light nothing around them" },
  { id = 1, label = "On", tip = "The wall behind the screen takes the colours of the picture's edges, side by side" },
}

local function meters(units) return MEDIA.T("%d m", math.Round(units * 0.01905)) end

local function kindOf(ent)
  local class = ent:GetClass()
  if MEDIA.Screens[class] then return MEDIA.Screens[class].name end
  if MEDIA.Speakers[class] then return MEDIA.Speakers[class].name end
  return "Boombox"
end

local function peerName(ent)
  if not IsValid(ent) then return "" end
  local kind = MEDIA.T(kindOf(ent)):lower()
  local owner = MEDIA.Owner(ent)
  if owner == LocalPlayer() then return MEDIA.T("Your %s", kind) end
  if IsValid(owner) then return MEDIA.T("%s's %s", owner:Nick(), kind) end
  return MEDIA.T(kindOf(ent))
end

local function peerIcon(ent)
  if MEDIA.IsScreen(ent) then return "tv" end
  if MEDIA.IsSpeaker(ent) then return "volume" end
  return "music"
end

local function favOf(track)
  local id = track and track.id
  if not isstring(id) or id == "" then return nil end
  return { on = function() return MEDIA.IsFavourite(id) end, onToggle = function() MEDIA.ToggleFavourite(track) end }
end


local function buildPlayerBar(parent)
  local bar = vgui.Create("DPanel", parent)
  bar:Dock(BOTTOM)
  bar:SetTall(S(104))
  bar:DockMargin(0, S(12), 0, 0)

  local seek = buildSeek(bar)
  local controls, tips = {}, {}
  local function control(b, tip)
    controls[#controls + 1] = b
    tips[b] = tip
    if tip then b:SetTooltip(tip) end
    return b
  end
  local function transport(icon, tooltip, action, extra)
    return control(Button(bar, table.Merge({ icon = icon, variant = "ghost", radius = 10, width = 38, height = 38, size = 15,
      onClick = function(self) act(action, nil, self) end }, extra or {})), MEDIA.T(tooltip))
  end
  local stop = transport("stop", "Stop and clear the current track", "stop")
  local shuffle = transport("shuffle", "Shuffle the queue", "shuffle", { confirm = true })
  local previous = transport("previous", "Previous track", "previous")
  local play = control(Button(bar, {
    icon = "pause", variant = "primary", radius = 12, width = 46, height = 46, size = 18,
    onClick = function(self) act("pause", { paused = not (menu.details and menu.details.paused) }, self) end,
  }), MEDIA.T("Pause or resume"))

  local voting = false
  local skip = transport("skip", "Next track", "skip", { onClick = function(self) act(voting and "vote" or "skip", nil, self) end })
  local loop = control(Button(bar, { icon = "loop", variant = "ghost", radius = 10, width = 38, height = 38, size = 15,
    onClick = function(self)
      act("loop", { loop = MEDIA.LoopNext[menu.details and menu.details.loop or "off"] or "off" }, self)
    end }))
  local autoplay = control(Button(bar, { icon = "infinity", variant = "ghost", radius = 10, width = 38, height = 38, size = 15,
    onClick = function(self) act("autoplay", { on = not (menu.details and menu.details.autoplay) }, self) end }))
  local transportRow = { stop, shuffle, previous, play, skip, loop, autoplay }

  local star = Button(bar, { icon = "star", variant = "icon", width = 32, height = 32, size = 13,
    lit = function() local c = menu.details and menu.details.current return c and MEDIA.IsFavourite(c.id) end,
    onClick = function(self)
      local c = menu.details and menu.details.current
      if not c then return end
      local on = MEDIA.ToggleFavourite(c)
      self:SetTooltip(on and MEDIA.T("Remove from favourites") or MEDIA.T("Add to favourites"))
    end })
  star:SetTooltip(MEDIA.T("Add to favourites"))

  local effect
  effect = control(Button(bar, { icon = "effects", variant = "soft", radius = 10, width = 32, height = 32, size = 12,
    lit = function() return menu.details and (menu.details.preset or "original") ~= "original" end,
    onClick = function(self)
      local current, options = menu.details and menu.details.preset or "original", {}
      for _, p in ipairs(MEDIA.Presets) do
        options[#options + 1] = { id = p.id, label = MEDIA.T(p.name), sub = MEDIA.T(p.desc), icon = p.icon, onClick = function()
          if p.id ~= current then act("preset", { preset = p.id }, effect) end
        end }
      end
      popup(options, current, self, 2)
    end }))

  local styles = {}
  for _, s in ipairs(MEDIA.ScreenStyles) do styles[#styles + 1] = { id = s.id, label = MEDIA.T(s.name) } end
  local screen
  screen = control(Dropdown(bar, { options = styles, prefix = MEDIA.T("Screen: "), width = 224, height = 32, size = 12,
    onChange = function(id)
      act("screen", { screen = id }, screen, function(ok)
        if not ok and IsValid(screen) and menu and menu.details then screen:Select(MEDIA.ScreenStyle(menu.details.screen).id) end
      end)
    end }), MEDIA.T("How the radio's screen shows the music to everyone"))

  local lighting = GetConVar("media_screen_lighting")
  local lightings = {}
  for _, o in ipairs(MEDIA.ScreenLightings) do lightings[#lightings + 1] = { id = o.id, label = MEDIA.T(o.label), tip = MEDIA.T(o.tip) } end
  local light = Dropdown(bar, { options = lightings, prefix = MEDIA.T("Light: "), width = 224, height = 32, size = 12,
    selected = lighting:GetBool() and 1 or 0,
    onChange = function(id) RunConsoleCommand("media_screen_lighting", tostring(id)) end })
  light:SetVisible(false)
  light:SetTooltip(MEDIA.T("How screens light the room, for you only"))

  local accent
  accent = control(Button(bar, { label = "", variant = "soft", width = 32, height = 32, radius = 10,
    onClick = function(self)
      local current, options = IsValid(menu.ent) and MEDIA.AccentOf(menu.ent).id, {}
      for _, a in ipairs(MEDIA.Accents) do
        options[#options + 1] = { id = a.id, label = MEDIA.T(a.name), swatch = a.color, onClick = function()
          if a.id ~= current then act("accent", { accent = a.id }, accent) end
        end }
      end
      popup(options, current, self)
    end }), MEDIA.T("The colour of the radio's screen and its speakers' lights"))
  local paintAccent = accent.Paint
  accent.Paint = function(self, w, h)
    paintAccent(self, w, h)
    if IsValid(menu.ent) then roundedBox(S(4), math.floor(w / 2 - S(6)), math.floor(h / 2 - S(6)), S(12), S(12), alpha(MEDIA.AccentOf(menu.ent).color, self:IsEnabled() and 255 or 100)) end
  end

  local volume = Slider(bar, { label = MEDIA.T("My volume"), inline = true, valueWidth = 32, icon = "volume", min = 0, max = 100, step = 1,
    format = function(v) return v .. "%" end,
    onInput = function(value) RunConsoleCommand("media_volume", tostring(value / 100)) end })
  volume:SetTooltip(MEDIA.T("How loud players sound to you only"))

  local device
  device = Slider(bar, { label = MEDIA.T("Device volume"), inline = true, valueWidth = 32, icon = "users", min = 0, max = 100, step = 1,
    format = function(v) return v .. "%" end,
    onCommit = function(value) act("volume", { value = value / 100 }, device) end })
  device:SetTooltip(MEDIA.T("Device volume") .. "\n" .. MEDIA.T("How loud this player is for everyone"))
  device:SetVisible(false)

  local metaW
  bar.PerformLayout = function(_, w, h)
    local pad = S(20)
    local midW, sideW = S(400), S(304)
    local midX = math.floor((w - midW) / 2)
    metaW = midX - pad - S(24)

    local function gapAfter(i)
      local b, nextB = transportRow[i], transportRow[i + 1]
      if not nextB then return 0 end
      return S(4) + ((b == play or nextB == play) and S(6) or 0)
    end
    local tw = 0
    for i, b in ipairs(transportRow) do tw = tw + b:GetWide() + gapAfter(i) end
    local x = midX + math.floor((midW - tw) / 2)
    for i, b in ipairs(transportRow) do
      b:SetPos(x, S(16) + math.floor((S(46) - b:GetTall()) / 2))
      x = x + b:GetWide() + gapAfter(i)
    end

    local timeW = S(46)
    seek:SetPos(midX + timeW, S(64))
    seek:SetWide(midW - timeW * 2)
    star:SetY(math.floor((h - star:GetTall()) / 2))


    local sx, ly = w - pad - sideW, S(16) + math.floor((S(46) - S(32)) / 2)
    effect:SetPos(sx, ly)
    local style = light:IsVisible() and light or screen
    style:SetPos(sx + S(32) + S(8), ly)
    accent:SetPos(w - pad - accent:GetWide(), ly)
    volume:SetPos(sx, S(64))
    if device:IsVisible() then
      local half = math.floor((sideW - S(16)) / 2)
      volume:SetWide(half)
      device:SetPos(sx + half + S(16), S(64))
      device:SetWide(sideW - half - S(16))
    else
      volume:SetWide(sideW)
    end
  end

  bar.Paint = function(self, w, h)
    box(S(14), 0, 0, w, h, C.s1)
    local ent = menu.ent
    if not IsValid(ent) or not metaW then return end
    local title, author, state = nowPlaying(ent)
    local details = menu.details
    local pad = S(20)
    local room = metaW - S(32) - S(12)

    local badge, badgeColor, waiting = badgeOf(ent, details, state)
    local x, y = pad, S(27)
    if waiting then
      spinner(x + S(5), y, S(5), badgeColor)
      x = x + S(16)
    elseif state == "playing" or state == "paused" then
      eqBars(x + S(13) / 2, y, nil, state == "playing" and not (details and details.paused), C.accent, self)
      x = x + S(21)
    end
    local bf = font(11, 700)
    x = x + UI.trackedText(badge, bf, x, y, badgeColor, 0.08, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local badgeW = x - pad
    x = x + S(10)
    local root = MEDIA.Root(ent)
    if root ~= ent and IsValid(root) then
      drawIcon("link", x + S(6), y, S(11), C.accentText)
      x = x + S(18)
      draw.SimpleText(fit(peerName(root), font(11, 600), pad + room - x), font(11, 600), x, y, C.accentText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local key = title .. "\0" .. author .. "\0" .. room
    if self.fitKey ~= key then
      self.fitKey = key
      local fitted = fit(title, font(18, 700), room)
      self.title = fitted ~= "" and fitted or MEDIA.T("Untitled")
      self.author = fit(author, font(13, 500), room)
    end

    local textW = math.min(room, math.max(badgeW, textWidth(self.title, font(18, 700)), textWidth(self.author, font(13, 500))))
    local sx = pad + textW + S(10)
    if star:GetX() ~= sx then star:SetX(sx) end
    draw.SimpleText(self.title, font(18, 700), pad, S(52), state == "idle" and C.text2 or C.bright, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(self.author, font(13, 500), pad, S(75), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local position, duration = MEDIA.Position(ent)
    local live = position and duration <= 0
    local tf = font(12, 600)
    local cy = seek:GetY() + seek:GetTall() / 2
    draw.SimpleText(position and MEDIA.FormatTime(position) or "0:00", tf, seek:GetX() - S(46), cy, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local endText = not position and "0:00" or live and MEDIA.T("LIVE") or MEDIA.FormatTime(duration)
    draw.SimpleText(endText, tf, seek:GetX() + seek:GetWide() + S(46), cy, live and C.accentText or C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
  end
  bar.PaintOver = function(_, w)
    local hint = menu.seekHint
    if not hint or not IsValid(seek) then return end
    local x = seek:GetX() + hint.x
    local tw = textWidth(hint.text, font(12, 700)) + S(14)
    local bx = math.Clamp(x - tw / 2, S(8), w - S(8) - tw)
    local baseAlpha = surface.GetAlphaMultiplier()
    surface.SetAlphaMultiplier(baseAlpha * hint.alpha)
    box(S(6), bx, seek:GetY() - S(24), tw, S(22), C.s3, C.lineStrong)
    draw.SimpleText(hint.text, font(12, 700), bx + tw / 2, seek:GetY() - S(13), C.bright, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    surface.SetAlphaMultiplier(baseAlpha)
  end

  local convar = GetConVar("media_volume")
  bar.Think = function()
    if not volume:IsDragging() then volume:SetValue(math.Round(convar:GetFloat() * 100)) end
    local lightOn = lighting:GetBool() and 1 or 0
    if not IsValid(light.menu) and light.selected ~= lightOn then light:Select(lightOn) end
    local ent = menu.ent
    if not IsValid(ent) then return end
    if device:IsVisible() and not waitingOn(device) then
      device:SetValue(math.Round(ent:GetNW2Float("MediaVolume", 1) * 100))
    end
    local onScreen = MEDIA.IsScreen(ent)
    if light:IsVisible() ~= onScreen then
      light:SetVisible(onScreen)
      screen:SetVisible(not onScreen)
      bar:InvalidateLayout()
    end
    local _, _, state = nowPlaying(ent)
    local paused = menu.details and menu.details.paused
    play.icon = (paused or state ~= "playing") and "play" or "pause"
    local current = menu.details and menu.details.current
    star:SetVisible(current ~= nil and favOf(current) ~= nil)
  end

  return function(details, canControl)
    local mode = MEDIA.LoopNames[details.loop] and details.loop or "off"
    loop.active = mode ~= "off"
    loop.badge = mode == "track" and "1" or nil
    local root = MEDIA.Root(menu.ent)
    local free = canControl and root == menu.ent
    local reason = not canControl and MEDIA.T("Only the owner can control this player")
      or root ~= menu.ent and MEDIA.T("Connected to %s", peerName(root)) or nil
    autoplay.active = details.autoplay == true
    tips[autoplay] = MEDIA.T(details.autoplay and "Autoplay: on" or "Autoplay: off") .. "\n"
      .. MEDIA.T("When the queue ends, keep playing similar tracks")
    tips[loop] = MEDIA.T(MEDIA.LoopNames[mode]) .. "\n" .. MEDIA.T("Click for %s", MEDIA.T(MEDIA.LoopNames[MEDIA.LoopNext[mode] or "off"]))
    local preset = MEDIA.Preset(details.preset) or MEDIA.Presets[1]
    tips[effect] = MEDIA.T("Sound effect for everyone listening: %s", MEDIA.T(preset.name))
    if not IsValid(screen.menu) and not waitingOn(screen) then screen:Select(MEDIA.ScreenStyle(details.screen).id) end
    local idle = details.current == nil
    voting = not canControl and details.shared == true and root == menu.ent
    local votes, need = tonumber(details.votes) or 0, tonumber(details.need) or 1
    skip.icon = voting and "vote" or "skip"
    skip.badge = voting and (votes .. "/" .. need) or nil
    skip.active = voting and details.voted == true
    tips[skip] = not voting and MEDIA.T("Next track")
      or details.voted and MEDIA.T("You voted to skip this track") or MEDIA.T("Vote to skip: %d of %d", votes, need)
    local needs = { [stop] = not idle, [play] = not idle, [skip] = not idle, [shuffle] = #(details.queue or {}) > 0 }
    for _, c in ipairs(controls) do
      c:SetEnabled(free and needs[c] ~= false)
      local tip = (voting and c == skip) and tips[c] or reason or tips[c]
      if c.shownTip ~= tip then
        c.shownTip = tip
        c:SetTooltip(tip or false)
      end
    end
    if free then shuffle:SetEnabled(#(details.queue or {}) >= 2) end
    if voting then skip:SetEnabled(not idle) end
    if device:IsVisible() ~= free then device:SetVisible(free) end
    bar:InvalidateLayout()
  end
end


local function toPlaylist(anchor, track)
  local source = IsValid(anchor) and anchor or nil
  local function show()
    if not menu or not menu.playlists then return end
    local options = {}
    local function add(lists, sub)
      for _, list in ipairs(lists or {}) do
        options[#options + 1] = { id = list.id, label = tostring(list.name or ""), sub = sub, icon = "playlist", onClick = function()
          act("playlist.add", { id = list.id, track = { id = track.id, title = track.title or "" } }, IsValid(source) and source or nil)
        end }
      end
    end
    add(menu.playlists.personal, MEDIA.T("Mine"))
    if menu.canControl then add(menu.playlists.device, MEDIA.T("This device")) end
    if #options == 0 then
      options[1] = { label = MEDIA.T("No playlists yet"), sub = MEDIA.T("Save the queue to start one"), icon = "playlist" }
    end
    popup(options, nil, IsValid(source) and source or nil, 1)
  end
  if menu.playlists then return show() end
  act("playlist.list", nil, source, function(ok) if ok then show() end end)
end

local function trackRow(scroll, track, i, canControl, playFn, selected, onSelect)
  local actions = {}
  if canControl then
    actions[#actions + 1] = { icon = "next", tooltip = MEDIA.T("Play next"), confirm = true, onClick = function(b) playFn("next", b) end }
  end
  actions[#actions + 1] = { icon = "plus", tooltip = MEDIA.T("Add to queue"), confirm = true, onClick = function(b) playFn("queue", b) end }
  local plusAt = #actions
  local listable = isstring(track.id) and track.id ~= ""
  if listable then
    actions[#actions + 1] = { icon = "playlist", tooltip = MEDIA.T("Add to playlist"), onClick = function(b) toPlaylist(b, track) end }
  end
  local fav = favOf(track)
  local row = Row(scroll, {
    title = track.title or "", subtitle = track.author or "",
    value = (tonumber(track.duration) or 0) > 0 and MEDIA.FormatTime(track.duration) or "",
    number = tostring(i), actions = actions, fav = fav, onClick = true, selected = selected,
    play = canControl and { tooltip = MEDIA.T("Play now"), onClick = function(b) playFn("now", b) end } or nil,
    menu = function()
      if onSelect then onSelect() end
      local options = {}
      if canControl then
        options[#options + 1] = { label = MEDIA.T("Play now"), onClick = function() playFn("now") end }
        options[#options + 1] = { label = MEDIA.T("Play next"), onClick = function() playFn("next") end }
      end
      options[#options + 1] = { label = MEDIA.T("Add to queue"), onClick = function() playFn("queue") end }
      if fav then
        options[#options + 1] = { label = fav.on() and MEDIA.T("Remove from favourites") or MEDIA.T("Add to favourites"),
          onClick = function() fav.onToggle(not fav.on()) end }
      end
      if listable then

        options[#options + 1] = { label = MEDIA.T("Add to playlist"), onClick = function()
          timer.Simple(0, function() if menu then toPlaylist(nil, track) end end)
        end }
      end
      return options
    end,
  })
  local plus = row.actions[plusAt]
  row.DoClick = function() if onSelect then onSelect() end end
  row.DoDoubleClick = function() if IsValid(plus) then plus:DoClick() end end
  return row
end

local function buildSearch(parent)
  local pane = Pane(parent, MEDIA.T("SEARCH"))

  local top = plain(pane)
  top:Dock(TOP)
  top:SetTall(S(40))
  top:DockMargin(0, 0, 0, S(10))

  local entry, submit, field

  local sources = { { id = "", label = "" } }
  local source = Dropdown(top, { options = sources, width = 160, height = 40, size = 14,
    onChange = function(id)
      MEDIA.MenuSource = id
      submit(false)
    end })
  source:SetTooltip(MEDIA.T("Where to search"))
  source:Dock(RIGHT)
  source:DockMargin(S(8), 0, 0, 0)

  field = Field(top, { placeholder = MEDIA.T("Track name or link"),
    busy = function() return waitingOn(field) end,
    onEnter = function() submit(true) end })
  field:Dock(FILL)
  entry = field.entry
  entry:SetUpdateOnType(false)

  local function syncBusy()
    local free = not waitingOn(field)
    if source:IsEnabled() ~= free then source:SetEnabled(free) end
    return free
  end
  local fieldThink = field.Think
  field.Think = function(self)
    fieldThink(self)
    syncBusy()
  end

  local scroll = vgui.Create("DScrollPanel", pane)
  scroll:Dock(FILL)
  styleScroll(scroll)

  local canvas = scroll:GetCanvas()
  canvas.Think = function(self)
    if not self.shownAt then return end
    local eased, done = entrance(self.shownAt, 0.15)
    self:SetAlpha(255 * eased)
    if done then self.shownAt = nil end
  end

  local selectedId, searching

  local function placeholder(text, hint, icon, err)
    scroll:Clear()
    if searching then
      canvas.shownAt = RealTime()
      canvas:SetAlpha(0)
    end
    searching = false
    Placeholder(scroll, text, hint, icon, err)
  end
  local function hint()
    local sites = linkSites()
    return sites and MEDIA.T("Type a name and press Enter, or paste a link: %s or a radio stream", sites)
      or MEDIA.T("Type a name and press Enter, or paste a link")
  end
  local idle = true
  placeholder(MEDIA.T("Find something to play"), hint(), "search")


  local function syncSources()
    table.Empty(sources)
    local default
    for _, src in ipairs(MEDIA.Sources.search or {}) do
      sources[#sources + 1] = { id = src.id, label = src.name }
      if src.id == MEDIA.MenuSource then default = src.id end
    end
    local shown = #sources > 1
    if source:IsVisible() ~= shown then
      source:SetVisible(shown)
      top:InvalidateLayout()
    end
    if #sources == 0 then
      sources[1] = { id = "", label = "" }
      source.selected = nil
      return
    end
    default = default or MEDIA.Sources.default
    if not default or not sourceName(default) then default = sources[1].id end
    source:Select(default)
    if idle and IsValid(scroll) then placeholder(MEDIA.T("Find something to play"), hint(), "search") end
  end
  syncSources()
  menu.syncSources = syncSources

  local function showSkeleton()
    idle = false
    scroll:Clear()
    selectedId, searching = nil, true
    canvas.shownAt = nil
    canvas:SetAlpha(255)
    local from = sourceName(source.selected)
    Skeleton(scroll, from and MEDIA.T("Searching %s…", from) or MEDIA.T("Searching…"))
  end

  submit = function(fromKeyboard)
    if waitingOn(field) then return end
    local text = string.Trim(entry:GetValue())
    if text == "" then return end
    local function settled(ok, err)
      if not IsValid(field) then return end
      syncBusy()
      if ok and string.match(text, "^https?://") and string.Trim(entry:GetValue()) == text then entry:SetValue("") end
      if searching then
        if ok then placeholder(MEDIA.T("Nothing found"), MEDIA.T("Try other words or another source"), "search")
        else placeholder(MEDIA.T("Search failed"), err ~= "" and MEDIA.Translate(err) or MEDIA.T("Try again in a moment"), "warn", true) end
      end
      if fromKeyboard then entry:RequestFocus() end
    end

    if string.match(text, "^https?://") then
      act("play", { query = text, mode = "queue" }, field, settled)
    else
      showSkeleton()
      act("search", { query = text, source = source.selected }, field, settled)
    end
  end

  menu.showResults = function(tracks)
    idle = false
    scroll:Clear()
    selectedId, searching = nil, false
    canvas.shownAt = RealTime()
    canvas:SetAlpha(0)
    if #tracks == 0 then return placeholder(MEDIA.T("Nothing found"), MEDIA.T("Try other words or another source"), "search") end
    for i, track in ipairs(tracks) do
      local id = track.id
      trackRow(scroll, track, i, menu.canControl,
        function(mode, b) act("play", { trackId = id, mode = mode }, b) end,
        function() return selectedId == id end,
        function() selectedId = id end)
    end
  end

  return pane
end

local function buildTracks(parent, heading, listFn, emptyText, hint, icon)
  local pane = Pane(parent, heading)
  local scroll = vgui.Create("DScrollPanel", pane)
  scroll:Dock(FILL)
  styleScroll(scroll)
  local shown, selectedId
  return pane, function(canControl)
    local key = MEDIA.MineRevision() .. (canControl and "c" or "v")
    if key == shown then return end
    shown = key
    local tracks = listFn()
    local keepScroll = scroll:GetVBar():GetScroll()
    scroll:Clear()
    pane.count = #tracks > 0 and #tracks or nil
    if #tracks == 0 then return Placeholder(scroll, emptyText, hint, icon) end
    for i, track in ipairs(tracks) do
      local id = track.id
      trackRow(scroll, track, i, canControl,
        function(mode, b) act("play", { trackId = id, mode = mode }, b) end,
        function() return selectedId == id end,
        function() selectedId = id end)
    end
    scroll:GetCanvas():InvalidateLayout(true)
    scroll:InvalidateLayout(true)
    scroll:GetVBar():SetScroll(keepScroll)
  end
end



local function buildRadio(parent)
  local pane = Pane(parent, MEDIA.T("RADIO"))

  local top = plain(pane)
  top:Dock(TOP)
  top:SetTall(S(40))
  top:DockMargin(0, 0, 0, S(10))

  local scroll = vgui.Create("DScrollPanel", pane)
  scroll:Dock(FILL)
  styleScroll(scroll)

  local field, genre, load
  local genres = { { id = "", label = "All genres" } }
  genre = Dropdown(top, { options = genres, selected = "", width = 160, height = 40, size = 14,
    onChange = function() load() end })
  genre:Dock(RIGHT)
  genre:DockMargin(S(8), 0, 0, 0)
  field = Field(top, { placeholder = MEDIA.T("Station name"),
    busy = function() return waitingOn(field) end,
    onEnter = function() load() end })
  field:Dock(FILL)

  load = function()
    if waitingOn(field) then return end
    scroll:Clear()
    pane.count = nil
    Skeleton(scroll, MEDIA.T("Looking for stations…"))
    act("stations", { q = string.Trim(field:GetValue()), genre = genre.selected or "" }, field, function(ok, err)
      if ok or not IsValid(scroll) then return end
      scroll:Clear()
      Placeholder(scroll, MEDIA.T("The station list didn't load"), err ~= "" and MEDIA.Translate(err) or nil, "warn", true)
    end)
  end
  local loaded = false
  pane.onShow = function()
    if loaded then return end
    loaded = true
    load()
  end

  menu.showStations = function(data)
    if istable(data.genres) and #data.genres > 0 then
      for i = #genres, 2, -1 do genres[i] = nil end
      for _, name in ipairs(data.genres) do genres[#genres + 1] = { id = name, label = name } end
    end
    local stations = istable(data.stations) and data.stations or {}
    scroll:Clear()
    pane.count = #stations > 0 and #stations or nil
    if #stations == 0 then return Placeholder(scroll, MEDIA.T("No stations found"), MEDIA.T("Try another name or genre"), "radio") end
    local now = menu.canControl
    for _, station in ipairs(stations) do
      local url = station.url
      local function play(b) act("play", { query = url, mode = now and "now" or "queue" }, b) end
      local subtitle = tostring(station.genre or "")
      if (tonumber(station.bitrate) or 0) > 0 then
        subtitle = (subtitle ~= "" and subtitle .. "  ·  " or "") .. station.bitrate .. " kbps"
      end
      local row = Row(scroll, { title = tostring(station.name or ""), subtitle = subtitle, value = tostring(station.country or ""),
        icon = "radio", onClick = true,
        actions = { { icon = now and "play" or "plus", tooltip = MEDIA.T(now and "Play now" or "Add to queue"), confirm = true,
          onClick = play } } })
      row.DoClick = function(self) play(self) end
    end
  end

  return pane
end



local function buildPlaylists(parent)
  local pane = Pane(parent, MEDIA.T("PLAYLISTS"))
  local back = Button(pane, { icon = "back", variant = "icon", width = 28, height = 28, size = 11, onClick = function()
    menu.openPlaylist = nil
    menu.showPlaylists()
  end })
  back:SetTooltip(MEDIA.T("All playlists"))
  back:SetPos(S(10), S(9))
  back:SetVisible(false)

  local scroll = vgui.Create("DScrollPanel", pane)
  scroll:Dock(FILL)
  styleScroll(scroll)

  local shown
  menu.showPlaylists = function()
    local details = menu.details or {}
    local open, lists = menu.openPlaylist, menu.playlists
    local canControl = menu.canControl == true
    local key = (menu.playlistsRev or 0) .. (canControl and "c" or "v") .. (details.shared and "s" or "") .. (open and "o" or "")
    if key == shown then return end
    shown = key

    local keepScroll = open and scroll:GetVBar():GetScroll() or 0
    scroll:Clear()
    back:SetVisible(open ~= nil)
    pane.headX = open and S(46) or nil

    if open then
      local tracks = istable(open.tracks) and open.tracks or {}
      pane.heading = tostring(open.name or "")
      pane.count = #tracks > 0 and #tracks or nil
      local editable = not open.device or canControl
      if #tracks == 0 then
        Placeholder(scroll, MEDIA.T("This playlist is empty"), MEDIA.T("Add tracks from any list with their playlist button"), "playlist")
      end
      for i, track in ipairs(tracks) do
        Row(scroll, { title = tostring(track.title or ""), subtitle = tostring(track.author or ""), number = tostring(i),
          value = (tonumber(track.duration) or 0) > 0 and MEDIA.FormatTime(track.duration) or "",
          actions = editable and { { icon = "close", tooltip = MEDIA.T("Remove from the playlist"),
            onClick = function(b) act("playlist.remove", { id = open.id, index = i }, b) end } } or nil })
      end
    else
      pane.heading = MEDIA.T("PLAYLISTS")
      if not lists then
        pane.count = nil
        Skeleton(scroll, MEDIA.T("Loading…"))
        return
      end
      local total = #lists.personal + #lists.device
      pane.count = total > 0 and total or nil
      if total == 0 then
        Placeholder(scroll, MEDIA.T("No playlists yet"), MEDIA.T("Save the queue, or add a track from its playlist button"), "playlist")
      end
      local plays = canControl or details.shared == true
      local function part(items, title, device)
        if #items == 0 then return end
        Section(scroll, title)
        local editable = not device or canControl
        for _, list in ipairs(items) do
          local id, count = list.id, tonumber(list.count) or 0
          local actions = {}
          if plays and count > 0 then
            actions[#actions + 1] = { icon = "plus", tooltip = MEDIA.T("Add to queue"), confirm = true,
              onClick = function(b) act("playlist.play", { id = id, mode = "queue" }, b) end }
          end
          if editable then
            actions[#actions + 1] = { icon = "trash", tooltip = MEDIA.T("Delete the playlist"),
              onClick = function(b) act("playlist.delete", { id = id }, b) end }
          end
          local row = Row(scroll, { title = tostring(list.name or ""), subtitle = MEDIA.T("%d tracks", count), icon = "playlist",
            onClick = true, actions = actions,
            play = canControl and count > 0 and { tooltip = MEDIA.T("Play now"),
              onClick = function(b) act("playlist.play", { id = id, mode = "now" }, b) end } or nil })
          row.DoClick = function(self) act("playlist.open", { id = id }, self) end
        end
      end
      part(lists.personal, MEDIA.T("MINE"), false)
      part(lists.device, MEDIA.T("THIS DEVICE"), true)
    end
    scroll:GetCanvas():InvalidateLayout(true)
    scroll:InvalidateLayout(true)
    scroll:GetVBar():SetScroll(keepScroll)
  end

  pane.onShow = function()
    act("playlist.list")
    menu.showPlaylists()
  end
  return pane
end

local function buildQueue(parent)
  local pane = Pane(parent, MEDIA.T("QUEUE"))

  local foot = plain(pane)
  foot:Dock(BOTTOM)


  foot:SetTall(S(77))
  foot:DockPadding(0, S(11), 0, 0)

  local fades = plain(foot)
  fades:Dock(TOP)
  fades:SetTall(S(24))
  fades:DockMargin(0, 0, 0, S(10))
  local crossfade, loops
  crossfade = Slider(fades, { label = MEDIA.T("Crossfade"), inline = true, labelled = true, min = 0, max = 12, step = 1,
    format = function(v) return v == 0 and MEDIA.T("Off") or MEDIA.T("%d s", v) end,
    onCommit = function(value) act("crossfade", { seconds = value }, crossfade) end })
  crossfade:SetTooltip(MEDIA.T("Fade the end of each track into the next one"))
  loops = Slider(fades, { label = MEDIA.T("Repeat"), inline = true, labelled = true, min = 0, max = 20, step = 1,
    format = function(v) return v == 0 and "∞" or tostring(v) end,
    onCommit = function(value) act("repeat", { count = value }, loops) end })
  loops:SetTooltip(MEDIA.T("How many more times the loop plays. ∞: until it is turned off"))
  loops:SetVisible(false)
  fades.PerformLayout = function(_, w, h)
    if not loops:IsVisible() then return crossfade:SetSize(w, h) end
    local half = math.floor((w - S(16)) / 2)
    crossfade:SetPos(0, 0)
    crossfade:SetSize(half, h)
    loops:SetPos(half + S(16), 0)
    loops:SetSize(w - half - S(16), h)
  end

  local btns = plain(foot)
  btns:Dock(FILL)
  local save

  local function saveTo(scope)
    local function named()
      local lists = menu and menu.playlists and menu.playlists[scope] or {}
      act("playlist.save", { name = MEDIA.T("Queue %d", #lists + 1), scope = scope }, save)
    end
    if menu and menu.playlists then return named() end
    act("playlist.list", nil, save, function(ok) if ok and menu then named() end end)
  end
  save = Button(btns, { label = MEDIA.T("Save queue"), icon = "save", variant = "ghost", height = 32, size = 13,
    onClick = function(self)
      if waitingOn(self) then return end
      local options = { { label = MEDIA.T("To my playlists"), onClick = function() saveTo("personal") end } }
      if menu and menu.canControl then
        options[2] = { label = MEDIA.T("To this device's playlists"), onClick = function() saveTo("device") end }
      end
      popup(options, nil, self)
    end })
  save:SetTooltip(MEDIA.T("Save the current track and the queue as a playlist"))
  save:Dock(LEFT)
  local clear = Button(btns, { label = MEDIA.T("Clear"), icon = "trash", variant = "danger", height = 32, size = 13,
    onClick = function(self) act("clear", nil, self) end })
  clear:Dock(RIGHT)

  local scroll = vgui.Create("DScrollPanel", pane)
  scroll:Dock(FILL)
  styleScroll(scroll)
  foot.Paint = function(_, w)
    local bar = scroll:GetVBar()
    if bar.Enabled and bar:GetScroll() < (bar.CanvasSize or 0) - 1 then
      surface.SetDrawColor(C.line)
      surface.DrawRect(0, 0, w, S(1))
    end
  end

  scroll.Think = function(self)
    local target = self.target
    if not target then return end
    if not IsValid(target.panel) then self.target = nil return end
    if self:GetTall() <= 0 then return end
    self.target = nil
    self:GetCanvas():InvalidateLayout(true)
    self:InvalidateLayout(true)
    local y = math.max(0, target.panel:GetY() - S(56))
    if target.animate then self:GetVBar():AnimateTo(y, 0.2, 0, 0.35) else self:GetVBar():SetScroll(y) end
  end

  local function subtitleOf(entry)
    local subtitle = entry.author or ""
    local by = entry.mine == "autoplay" and MEDIA.T("Autoplay") or entry.requester or ""
    if by ~= "" then
      subtitle = subtitle ~= "" and MEDIA.T("%s  ·  added by %s", subtitle, by) or MEDIA.T("Added by %s", by)
    end
    return subtitle
  end
  local function lengthOf(entry)
    return (tonumber(entry.duration) or 0) > 0 and MEDIA.FormatTime(entry.duration) or ""
  end
  local function isLoading(uid)
    return menu and menu.details and menu.details.loading ~= nil and menu.details.loading == uid
  end

  local selectedUid, signature, scrolledFor
  return pane, function(details, canControl)
    local history, current, queue = details.history or {}, details.current, details.queue
    pane.count = #queue > 0 and #queue or nil
    clear:SetEnabled(canControl and #queue > 0)
    save:SetEnabled(current ~= nil or #queue > 0)
    local looping = (details.loop or "off") ~= "off"
    if loops:IsVisible() ~= looping then loops:SetVisible(looping) fades:InvalidateLayout() end
    for _, slider in ipairs({ crossfade, loops }) do
      slider:SetLit(canControl)
      slider:SetMouseInputEnabled(canControl)
    end
    if not waitingOn(crossfade) then crossfade:SetValue(math.Clamp(math.Round(tonumber(details.crossfade) or 0), 0, 12)) end
    if not waitingOn(loops) then loops:SetValue(math.Clamp(math.floor(tonumber(details["repeat"]) or 0), 0, 20)) end

    local me = LocalPlayer():SteamID64()
    local parts = { canControl and "1" or "0", details.autoplay and "1" or "0" }
    local function sign(tag, entry)
      parts[#parts + 1] = table.concat({ tag, tostring(entry.uid), entry.title or "", entry.author or "",
        entry.requester or "", tostring(entry.duration or ""), entry.mine == me and "1" or "0", entry.id or "" }, "\1")
    end
    for _, entry in ipairs(history) do sign("h", entry) end
    if current then sign("c", current) end
    for _, entry in ipairs(queue) do sign("q", entry) end
    local nextSignature = table.concat(parts, "\2")
    if nextSignature == signature then return end
    signature = nextSignature

    local keepScroll = scroll:GetVBar():GetScroll()
    scroll:Clear()
    if not current and #queue == 0 then
      Placeholder(scroll, MEDIA.T("Queue is empty"), MEDIA.T("Tracks you add will play in order"), "list")
      return
    end

    if #history > 0 then Section(scroll, MEDIA.T("PLAYED")) end
    for i = #history, 1, -1 do
      local entry = history[i]
      local uid = entry.uid
      Row(scroll, { title = entry.title or "", subtitle = subtitleOf(entry), value = lengthOf(entry),
        fav = favOf(entry), dim = true,
        play = canControl and { icon = "replay", tooltip = MEDIA.T("Play again"),
          onClick = function(b) act("replay", { uid = uid }, b) end } or nil })
    end

    local anchor
    if current then
      local uid = current.uid
      anchor = Section(scroll, MEDIA.T("NOW PLAYING"))
      Row(scroll, {
        title = current.title or "", subtitle = subtitleOf(current), value = lengthOf(current),
        current = true, fav = favOf(current),
        lead = function(self, cx, cy)
          if isLoading(uid) then return spinner(cx, cy, S(7), C.accent) end
          local ent = menu and menu.ent
          local moving = IsValid(ent) and ent:GetNW2String("MediaStatus", "idle") == "playing"
            and not (menu.details and menu.details.paused)
          eqBars(cx, cy, S(14), moving, C.accent, self)
        end,
      })
    end

    if #queue > 0 then
      local section = Section(scroll, MEDIA.T("UP NEXT"))
      anchor = anchor or section
    end
    for i, entry in ipairs(queue) do
      local uid = entry.uid
      local actions = {}
      if canControl then
        if i > 1 then
          actions[#actions + 1] = { icon = "up", tooltip = MEDIA.T("Move up"), onClick = function(b)
            selectedUid = uid
            act("move", { uid = uid, index = i - 2 }, b)
          end }
        end
        if i < #queue then
          actions[#actions + 1] = { icon = "down", tooltip = MEDIA.T("Move down"), onClick = function(b)
            selectedUid = uid
            act("move", { uid = uid, index = i }, b)
          end }
        end
      end
      if canControl or entry.mine == me then
        actions[#actions + 1] = { icon = "close", tooltip = MEDIA.T("Remove from the queue"),
          onClick = function(b) act("remove", { uid = uid }, b) end }
      end
      local number = tostring(i)
      local row = Row(scroll, {
        title = entry.title or "", subtitle = subtitleOf(entry), value = lengthOf(entry),
        actions = actions, fav = favOf(entry),
        selected = function() return selectedUid == uid end,
        lead = function(_, cx, cy)
          if isLoading(uid) then return spinner(cx, cy, S(7), C.accent) end
          draw.SimpleText(number, font(12, 600), cx, cy, C.faint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end,
      })
      row.DoClick = function() selectedUid = selectedUid ~= uid and uid or nil end
    end


    local on = details.autoplay == true
    local auto = Section(scroll, "")
    auto.Paint = function(_, w, h)
      drawIcon("infinity", S(12) + S(7), h / 2, S(11), on and C.accent or C.faint)
      UI.trackedText(MEDIA.T("AUTOPLAY"), font(11, 700), S(12) + S(14) + S(8), h / 2, C.faint, 0.08,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local switch = Switch(auto, { label = "",
      onChange = function(value, sw)
        act("autoplay", { on = value }, sw, function(ok)
          if not ok and IsValid(sw) and menu and menu.details then sw:SetOn(menu.details.autoplay == true) end
        end)
      end })
    switch:SetWide(S(36))
    switch:SetTall(S(30))
    switch:Dock(RIGHT)
    switch:DockMargin(0, 0, S(8), 0)
    switch:SetOn(on)
    switch:SetEnabled(canControl)
    switch:SetTooltip(MEDIA.T("When the queue ends, keep playing similar tracks"))
    local note = plain(scroll)
    note:Dock(TOP)
    note:SetTall(S(26))
    local noteText = on and MEDIA.T("Looking for similar tracks…") or MEDIA.T("Off  ·  playback stops when the queue ends")
    note.Paint = function(_, w, h)
      draw.SimpleText(noteText, font(12, 500), S(12), S(2) + S(8), C.faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    scroll:GetCanvas():InvalidateLayout(true)
    scroll:InvalidateLayout(true)
    scroll:GetVBar():SetScroll(keepScroll)

    local currentUid = current and current.uid or false
    if anchor and scrolledFor ~= currentUid then
      scroll.target = { panel = anchor, animate = scrolledFor ~= nil }
      scrolledFor = currentUid
    end
  end
end


local function refusal(follower, source)
  local me = LocalPlayer()
  if not IsValid(source) or source == follower then return "invalid" end
  if not MEDIA.CanControl(me, follower) then return "This player isn't yours" end
  if not MEDIA.CanControl(me, source) then return "Only the owner of that player can connect others to it" end
  if MEDIA.Root(source) ~= source then return "That player is itself connected to another one" end
  if #MEDIA.FollowersOf(follower) > 0 then return "Other players are connected to this one; disconnect them first" end
  if source:GetPos():Distance(follower:GetPos()) > MEDIA.SpeakerRange() then return "The players are too far from each other" end
  if MEDIA.Root(follower) ~= source and #MEDIA.SpeakersOf(source) + #MEDIA.FollowersOf(source) >= MEDIA.SpeakersPerDevice() then
    return string.format("A player can drive up to %d speakers", MEDIA.SpeakersPerDevice())
  end
end

local function linkedCount(device)
  return #MEDIA.SpeakersOf(device) + #MEDIA.FollowersOf(device)
end

local function playingText(ent)
  local status = ent:GetNW2String("MediaStatus", "idle")
  local title = ent:GetNW2String("MediaTitle", "")
  if (status == "playing" or status == "paused") and title ~= "" then return MEDIA.T("Playing %s", title) end
  return MEDIA.T("Not playing")
end

local function buildConnection(parent)
  local pane = Pane(parent, MEDIA.T("CONNECTION"))
  local role = {}
  RoleCard(pane, function() return role end)
  local scroll = vgui.Create("DScrollPanel", pane)
  scroll:Dock(FILL)
  styleScroll(scroll)

  local function connectButton(peer)
    return function(row)
      return Button(row, { icon = "link", label = MEDIA.T("Connect"), height = 32, size = 12,
        onClick = function(btn)
          act("follow", { device = peer:EntIndex() }, btn, function(ok)
            if ok then say(MEDIA.T("Connected to %s", peerName(peer))) end
          end)
        end })
    end
  end
  local function peerInfo(peer, dim)
    return function(_, x, cy)
      local f = font(12, 600)
      local text = meters(peer:GetPos():Distance(menu.ent:GetPos()))
      local tw = math.max(S(36), textWidth(text, f))
      draw.SimpleText(text, f, x, cy, dim and C.faint or C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
      local width = tw
      if MEDIA.Root(peer) == peer and not MEDIA.IsSpeaker(peer) then
        width = width + S(12) + drawPips(x - tw - S(12), cy, linkedCount(peer), MEDIA.SpeakersPerDevice())
      end
      return width
    end
  end

  local signature
  return function(canControl)
    local device = menu.ent
    if not IsValid(device) then return end
    local root = MEDIA.Root(device)
    local limit = MEDIA.SpeakersPerDevice()
    local followers, speakers = MEDIA.FollowersOf(device), MEDIA.SpeakersOf(device)
    local used = #followers + #speakers
    local peers = {}
    for _, other in ipairs(MEDIA.AllOf(MEDIA.Classes)) do
      if other ~= device and IsValid(other) then
        peers[#peers + 1] = { ent = other, distance = other:GetPos():Distance(device:GetPos()) }
      end
    end
    table.sort(peers, function(a, b) return a.distance < b.distance end)

    local mode = root ~= device and "linked" or used > 0 and "host" or "solo"
    if mode == "host" then
      role = { icon = "tower", k = MEDIA.T("HOST"), a = MEDIA.T("%d of %d connected to this player", used, limit),
        b = MEDIA.T("While others are connected to it, this player can't connect to another one."),
        lit = true, used = used, limit = limit }
    elseif mode == "linked" then
      role = { icon = "link", k = MEDIA.T("CONNECTED TO"), a = peerName(root),
        b = MEDIA.T("It plays what its host plays. The queue and playback are controlled on the host."),
        linked = canControl,
        onDisconnect = function(btn)
          act("unfollow", nil, btn, function(ok) if ok then say(MEDIA.T("Disconnected")) end end)
        end }
    else
      role = { icon = MEDIA.IsScreen(device) and "tv" or "music", k = MEDIA.T("ON ITS OWN"),
        a = MEDIA.T("Nothing is connected to this player"),
        b = MEDIA.T("Connect it to a player or screen nearby to play the same thing in sync. Speakers and other players join it from their own menus.") }
    end

    local parts = { mode, canControl and "1" or "0", IsValid(root) and root:EntIndex() or 0 }
    for _, p in ipairs(peers) do
      local r = MEDIA.Root(p.ent)
      parts[#parts + 1] = table.concat({ p.ent:EntIndex(), IsValid(r) and r:EntIndex() or 0, linkedCount(p.ent),
        math.Round(p.distance * 0.01905), playingText(p.ent), refusal(device, p.ent) or "" }, ":")
    end
    for _, s in ipairs(speakers) do parts[#parts + 1] = "s" .. s:EntIndex() end
    local nextSignature = table.concat(parts, "\1")
    if nextSignature == signature then return end
    signature = nextSignature

    local keepScroll = scroll:GetVBar():GetScroll()
    scroll:Clear()

    if mode == "host" then
      Section(scroll, MEDIA.T("CONNECTED TO THIS PLAYER") .. "  ·  " .. used .. "/" .. limit)
      for _, follower in ipairs(followers) do
        Row(scroll, { title = peerName(follower), subtitle = MEDIA.T("Plays what this player plays"), icon = peerIcon(follower),
          info = peerInfo(follower),
          actions = (canControl or MEDIA.CanControl(LocalPlayer(), follower)) and { { icon = "unlink", tooltip = MEDIA.T("Disconnect"),
            onClick = function(b) act("unfollow", nil, b, nil, follower) end } } or nil })
      end
      for _, speaker in ipairs(speakers) do
        local owner = MEDIA.Owner(speaker)
        Row(scroll, { title = MEDIA.T(kindOf(speaker)), icon = "volume", info = peerInfo(speaker),
          subtitle = IsValid(owner) and MEDIA.T("Placed by %s", owner:Nick()) or MEDIA.T("Plays what this player plays"),
          actions = (canControl or MEDIA.CanControl(LocalPlayer(), speaker)) and { { icon = "unlink", tooltip = MEDIA.T("Disconnect"),
            onClick = function(b) act("unlink", nil, b, nil, speaker) end } } or nil })
      end
      local nearby = {}
      for _, p in ipairs(peers) do
        if MEDIA.Root(p.ent) ~= device and MEDIA.SpeakerSource(p.ent) ~= device and not MEDIA.IsSpeaker(p.ent) then nearby[#nearby + 1] = p end
      end
      if #nearby > 0 then Section(scroll, MEDIA.T("NEARBY")) end
      for _, p in ipairs(nearby) do
        Row(scroll, { title = peerName(p.ent), subtitle = playingText(p.ent), icon = peerIcon(p.ent), dim = true, info = peerInfo(p.ent, true) })
      end
    elseif mode == "linked" then
      local members = MEDIA.FollowersOf(root)
      local rootSpeakers = MEDIA.SpeakersOf(root)
      Section(scroll, MEDIA.T("GROUP") .. "  ·  " .. (#members + #rootSpeakers) .. "/" .. limit)
      Row(scroll, { title = peerName(root), subtitle = playingText(root), icon = "tower", chip = MEDIA.T("HOST"), plainChip = true,
        info = peerInfo(root) })
      Row(scroll, { title = MEDIA.T("This player"), subtitle = MEDIA.T("Connected"), icon = peerIcon(device), chip = MEDIA.T("YOU"),
        current = true, noHover = true, indent = 28 })
      for _, m in ipairs(members) do
        if m ~= device then
          Row(scroll, { title = peerName(m), subtitle = MEDIA.T("Connected"), icon = peerIcon(m), indent = 28, info = peerInfo(m) })
        end
      end
      for _, s in ipairs(rootSpeakers) do
        local owner = MEDIA.Owner(s)
        Row(scroll, { title = MEDIA.T(kindOf(s)), icon = "volume", indent = 28, info = peerInfo(s),
          subtitle = IsValid(owner) and MEDIA.T("Placed by %s", owner:Nick()) or MEDIA.T("Connected") })
      end
    else
      local can, cannot = {}, {}
      for _, p in ipairs(peers) do
        if not MEDIA.IsSpeaker(p.ent) and p.distance <= MEDIA.SpeakerRange() * 2 then
          local why = refusal(device, p.ent)
          if why then
            if why ~= "invalid" then cannot[#cannot + 1] = { ent = p.ent, why = why } end
          else
            can[#can + 1] = p
          end
        end
      end
      if #can == 0 and #cannot == 0 then
        Placeholder(scroll, MEDIA.T("No other player to connect to in range"),
          MEDIA.T("Players and screens within %s are listed here", meters(MEDIA.SpeakerRange())), "link")
      end
      if #can > 0 then Section(scroll, MEDIA.T("CAN CONNECT TO")) end
      for _, p in ipairs(can) do
        local peer = p.ent
        local chip = MEDIA.Root(peer) == peer and linkedCount(peer) > 0 and MEDIA.T("HOST") or nil
        Row(scroll, { title = peerName(peer), subtitle = playingText(peer), icon = peerIcon(peer), chip = chip, plainChip = true,
          info = peerInfo(peer), button = canControl and connectButton(peer) or nil })
      end
      if #cannot > 0 then Section(scroll, MEDIA.T("CAN'T CONNECT TO")) end
      for _, p in ipairs(cannot) do
        local peer = p.ent
        local r = MEDIA.Root(peer)
        local chip = r ~= peer and MEDIA.T("CONNECTED") or linkedCount(peer) > 0 and MEDIA.T("HOST") or nil
        Row(scroll, { title = peerName(peer), subtitle = MEDIA.Translate(p.why), icon = peerIcon(peer), chip = chip, plainChip = true,
          dim = true, info = peerInfo(peer, true) })
      end
    end
    scroll:GetCanvas():InvalidateLayout(true)
    scroll:InvalidateLayout(true)
    scroll:GetVBar():SetScroll(keepScroll)
  end
end



local function sharedSwitch(pane)
  local switch = Switch(pane, { label = MEDIA.T("Shared mode"), spread = true, onChange = function(on, self)
    act("shared", { on = on }, self, function(ok)
      if ok then return say(MEDIA.T(on and "Shared mode on" or "Shared mode off")) end
      if IsValid(self) then self:SetOn(menu and menu.details and menu.details.shared == true or false) end
    end)
  end })
  switch:SetTooltip(MEDIA.T("Anyone nearby may add tracks and vote to skip. Playback, effects and volume stay with the owner and those with access"))
  switch:Dock(TOP)
  switch:DockMargin(0, 0, 0, S(10))
  return function()
    switch:SetOn(menu.details and menu.details.shared == true or false)
    if switch:IsEnabled() ~= (menu.canControl == true) then switch:SetEnabled(menu.canControl == true) end
  end
end



local function buildAccess(parent)
  local access = MEDIA.Access
  local pane = Pane(parent, MEDIA.T("ACCESS"))
  local mine = false
  local refreshShared
  RoleCard(pane, function()
    local n = access.count(menu.ent)
    return { icon = "users", k = MEDIA.T("WHO CAN CONTROL IT"), lit = n > 0,
      a = n > 0 and MEDIA.T("%d with access", n) or MEDIA.T("Only the owner"),
      b = mine and MEDIA.T("The owner always controls the player and isn't listed here.")
        or MEDIA.T("Only the owner can change who has access") }
  end)
  refreshShared = sharedSwitch(pane)

  local top = plain(pane)
  top:Dock(TOP)
  top:SetTall(S(40))
  top:DockMargin(0, 0, 0, S(10))
  local scroll = vgui.Create("DScrollPanel", pane)
  scroll:Dock(FILL)
  styleScroll(scroll)

  local kind, query, signature = "jobs", "", nil
  local field = Field(top, { placeholder = MEDIA.T("Search…"), onChange = function(v) query = v signature = nil end })
  field:Dock(FILL)
  field:DockMargin(S(12), 0, 0, 0)
  local tabs = {}
  local function tab(id, label)
    local b = Button(top, { label = label, labels = { label .. "  99" }, variant = "ghost", height = 40, size = 13,
      onClick = function()
        kind, query, signature = id, "", nil
        field:SetValue("")
      end })
    b:Dock(LEFT)
    b:DockMargin(0, 0, S(4), 0)
    b.base = label
    tabs[id] = b
  end
  tab("jobs", MEDIA.T("Jobs"))
  tab("players", MEDIA.T("Players"))
  tab("org", MEDIA.T("Organisation"))

  local switches = {}
  local function toggle(key, name)
    return function(row)
      local s = Switch(row, { label = "", row = true, onChange = function(allow)
        access.set(menu.ent, kind, key, allow)
        say(MEDIA.T(allow and "Access given: %s" or "Access taken: %s", name))
      end })
      s:SetEnabled(mine)
      switches[key] = s
      if mine then
        row.clickable = true
        row.DoClick = function() s:DoClick() end
      else
        s:SetTooltip(MEDIA.T("Only the owner can change who has access"))
      end
      return s
    end
  end

  return function()
    local ent = menu.ent
    if not IsValid(ent) then return end
    refreshShared()
    local state = access.state(ent)
    mine = MEDIA.Owner(ent) == LocalPlayer()
    local q = string.lower(string.Trim(query))
    local function hit(...)
      if q == "" then return true end
      for _, s in ipairs({ ... }) do
        if string.find(string.lower(s), q, 1, true) then return true end
      end
    end

    local items = {}
    if kind == "jobs" then
      for id, t in pairs(access.jobs()) do
        if hit(t.name, t.category or "") then
          items[#items + 1] = { key = id, title = t.name, subtitle = t.category, color = t.color, on = state.jobs[id] == true,
            value = team.NumPlayers(id) .. "/" .. ((t.max or 0) > 0 and t.max or "∞") }
        end
      end
    elseif kind == "players" then
      for _, ply in ipairs(player.GetAll()) do
        local sid = ply:SteamID64()
        if ply ~= MEDIA.Owner(ent) and sid and hit(ply:Nick(), team.GetName(ply:Team())) then
          items[#items + 1] = { key = sid, title = ply:Nick(), subtitle = team.GetName(ply:Team()), on = state.players[sid] ~= nil }
        end
      end
    end
    table.sort(items, function(a, b) return a.title < b.title end)
    local org = access.org()

    local counts = { jobs = table.Count(state.jobs), players = table.Count(state.players), org = state.org ~= 0 and 1 or 0 }
    for id, b in pairs(tabs) do
      b.active = id == kind
      local label = counts[id] > 0 and b.base .. "  " .. counts[id] or b.base
      if b.label ~= label then b:SetLabel(label) end
    end
    if field:IsVisible() ~= (kind ~= "org") then field:SetVisible(kind ~= "org") top:InvalidateLayout() end

    local parts = { kind, q, mine and 1 or 0, state.org, org and org.name or "" }
    for _, it in ipairs(items) do parts[#parts + 1] = table.concat({ it.key, it.title, it.subtitle or "", it.value or "" }, ":") end
    local nextSignature = table.concat(parts, "\1")

    local function sync()
      for _, it in ipairs(items) do if IsValid(switches[it.key]) then switches[it.key]:SetOn(it.on) end end
      if org and IsValid(switches[org.id]) then switches[org.id]:SetOn(state.org ~= 0) end
    end
    if nextSignature == signature then return sync() end
    signature = nextSignature
    switches = {}

    local keepScroll = scroll:GetVBar():GetScroll()
    scroll:Clear()
    if kind == "org" then
      if not org then
        Placeholder(scroll, MEDIA.T("You aren't in an organisation"), MEDIA.T("Join one to open the player to all its members"), "building")
      else
        Row(scroll, { title = org.name, subtitle = MEDIA.T("Every member can control the player"), icon = "building",
          button = toggle(org.id, org.name) })
      end
    elseif #items == 0 then
      if q ~= "" then
        Placeholder(scroll, MEDIA.T("Nothing matches “%s”", string.Trim(query)), nil, "search")
      elseif kind == "players" then
        Placeholder(scroll, MEDIA.T("No other players on the server"), MEDIA.T("Players who join show up here"), "user")
      end
    end
    for _, it in ipairs(items) do
      Row(scroll, { title = it.title, subtitle = it.subtitle, value = it.value, icon = not it.color and "user" or nil,
        lead = it.color and function(_, cx, cy) circle(cx, cy, S(6), it.color) end or nil,
        button = toggle(it.key, it.title) })
    end
    sync()
    scroll:GetCanvas():InvalidateLayout(true)
    scroll:InvalidateLayout(true)
    scroll:GetVBar():SetScroll(keepScroll)
  end
end

local function open(ent, tab)
  if menu and IsValid(menu.frame) then
    if menu.ent == ent then
      if tab and menu.setTab then menu.setTab(tab) end
      return menu.frame:MakePopup()
    end
    menu.frame:Close()
  end
  rescale()

  local frame = vgui.Create("DFrame")
  frame:SetSize(math.min(ScrW() - S(40), S(1240)), math.min(ScrH() - S(40), S(800)))
  frame:Center()

  menu = { frame = frame, ent = ent, canControl = false, pending = {} }

  local baseThink = vgui.GetControlTable("DFrame").Think
  local updateLibraries, refreshConnection, refreshAccess
  frame.Think = function(self)
    if not IsValid(ent) then return self:Close() end
    baseThink(self)
    expire()
    if updateLibraries then updateLibraries(menu.canControl) end
    if refreshConnection and RealTime() >= (self.connectionAt or 0) then
      self.connectionAt = RealTime() + 0.25
      refreshConnection(menu.canControl)
      if refreshAccess then refreshAccess() end
    end
  end

  Frame(frame, {
    title = function() return MEDIA.IsScreen(ent) and MEDIA.T("SCREEN") or MEDIA.T("PLAYER") end,
    sub = function()
      local owner = MEDIA.Owner(ent)
      local sub = IsValid(owner) and MEDIA.T("Owned by %s", owner:Nick()) or MEDIA.T("No owner")
      if menu and menu.details and not menu.canControl then sub = sub .. MEDIA.T("  ·  view only") end
      return sub
    end,
  })
  frame:MakePopup()
  frame.PaintOver = function(_, w, h) drawToast(menu and menu.status, menu and menu.statusAt, w, h) end

  hook.Add("OnPauseMenuShow", "media.menu", function()
    if IsValid(frame) then
      frame:Close()
      return false
    end
  end)

  frame.OnClose = function()
    hook.Remove("OnPauseMenuShow", "media.menu")
    CloseDermaMenus()
    RemoveTooltip()
    act("unwatch")
    menu = nil
  end

  local updateBar = buildPlayerBar(frame)

  local views = {}
  local setTab
  local nav = Nav(frame, {
    { id = "search", label = MEDIA.T("Search"), icon = "search" },
    { id = "radio", label = MEDIA.T("Radio"), icon = "radio" },
    { cap = MEDIA.T("LIBRARY") },
    { id = "favourites", label = MEDIA.T("Favourites"), icon = "star", count = function() return #MEDIA.Favourites() end },
    { id = "playlists", label = MEDIA.T("Playlists"), icon = "playlist", count = function()
      local lists = menu and menu.playlists
      return lists and #lists.personal + #lists.device or 0
    end },
    { id = "history", label = MEDIA.T("History"), icon = "history" },
    { cap = MEDIA.T("DEVICE") },
    { id = "connection", label = MEDIA.T("Connection"), icon = "link", sub = function()
      if not menu or not IsValid(menu.ent) then return "" end
      local device = menu.ent
      local root = MEDIA.Root(device)
      local used = linkedCount(device)
      if root == device and used > 0 then return MEDIA.T("Host  ·  %d/%d", used, MEDIA.SpeakersPerDevice()), true end
      if root ~= device and IsValid(root) then return peerName(root), true end
      return MEDIA.T("Not connected")
    end },
    { id = "access", label = MEDIA.T("Access"), icon = "users", sub = function()
      local n = MEDIA.Access and menu and IsValid(menu.ent) and MEDIA.Access.count(menu.ent) or 0
      if n > 0 then return MEDIA.T("%d with access", n), true end
      if menu and menu.details and menu.details.shared then return MEDIA.T("Shared mode"), true end
      return MEDIA.T("Only the owner")
    end },
  }, function(id) setTab(id) end)
  nav:Dock(LEFT)
  nav:DockMargin(0, 0, S(12), 0)

  local queue, updateQueue = buildQueue(frame)
  queue:SetWide(S(340))
  queue:Dock(RIGHT)
  queue:DockMargin(S(12), 0, 0, 0)

  local body = plain(frame)
  body:Dock(FILL)
  views.search = buildSearch(body)
  views.radio = buildRadio(body)
  views.playlists = buildPlaylists(body)
  local updateFavourites, updateHistory
  views.favourites, updateFavourites = buildTracks(body, MEDIA.T("FAVOURITES"), MEDIA.Favourites,
    MEDIA.T("No favourites yet"), MEDIA.T("Press the star on any track to keep it here"), "star")
  views.history, updateHistory = buildTracks(body, MEDIA.T("RECENTLY PLAYED"), MEDIA.History,
    MEDIA.T("Nothing played yet"), MEDIA.T("The last 20 tracks you add will be listed here"), "history")
  views.connection = plain(body)
  local updateConnection = buildConnection(views.connection)
  views.access = plain(body)
  if MEDIA.Access then
    refreshAccess = buildAccess(views.access)
    MEDIA.Access.request(ent)
  else
    refreshAccess = sharedSwitch(Pane(views.access, MEDIA.T("ACCESS")))
  end
  for _, view in pairs(views) do view:Dock(FILL) end
  for _, view in pairs(views) do
    local pane = view:GetChildren()[1]
    if IsValid(pane) and (view == views.connection or view == views.access) then pane:Dock(FILL) end
  end

  local function fadeOnShow(pane)
    local think = pane.Think
    pane.Think = function(self, ...)
      if self.shownAt then
        local eased, done = entrance(self.shownAt, 0.15)
        self:SetAlpha(255 * eased)
        if done then self.shownAt = nil end
      end
      if think then return think(self, ...) end
    end
  end
  for _, view in pairs(views) do fadeOnShow(view) end

  setTab = function(name)
    if name == "speakers" then name = "connection" end
    if not views[name] then name = "search" end
    local previous = menu.tab
    menu.tab = name
    nav:Select(name)
    for id, view in pairs(views) do view:SetVisible(id == name) end
    if previous and previous ~= name then
      views[name].shownAt = RealTime()
      views[name]:SetAlpha(0)
    end
    body:InvalidateLayout()
    if views[name].onShow then views[name].onShow() end
  end
  menu.setTab = setTab
  setTab(tab or "search")

  updateLibraries = function(canControl)
    updateFavourites(canControl)
    updateHistory(canControl)
  end
  refreshConnection = updateConnection
  updateLibraries(false)
  refreshConnection(false)
  if refreshAccess then refreshAccess() end

  menu.update = function(details, canControl)
    menu.details, menu.canControl = details, canControl
    menu.updating = true
    updateBar(details, canControl)
    updateQueue(details, canControl)
    menu.showPlaylists()
    menu.updating = false
    if not canControl and not menu.toldReadOnly then
      menu.toldReadOnly = true
      menu.status, menu.statusAt = MEDIA.T("This player isn't yours: you can view the queue and suggest tracks if the owner allows it"), RealTime()
    end
  end
end

local function readPacked()
  local size = net.ReadUInt(16)
  return util.JSONToTable(util.Decompress(net.ReadData(size)) or "") or {}
end

UI.send, UI.meters, UI.readPacked = send, meters, readPacked
function UI.closeMenu()
  if menu and IsValid(menu.frame) then menu.frame:Close() end
end



local wantTab
function UI.openMenu(ent, tab)
  if menu and IsValid(menu.frame) and menu.ent == ent then return open(ent, tab) end
  wantTab = { ent = ent, tab = tab }
  send(ent, "watch")
end

net.Receive(MEDIA.Net.open, function()
  local ent = net.ReadEntity()
  local tab = net.ReadString()
  if tab == "" and wantTab and wantTab.ent == ent then tab = wantTab.tab end
  wantTab = nil
  if IsValid(ent) then open(ent, tab ~= "" and tab or nil) end
end)

local noted = {}
local function remember(details)
  local me = LocalPlayer():SteamID64()
  local function note(entry)
    if not entry or entry.mine ~= me or not entry.uid or noted[entry.uid] then return end
    noted[entry.uid] = true
    MEDIA.Remember(entry)
  end
  for i = #details.history, 1, -1 do note(details.history[i]) end
  note(details.current)
  for _, entry in ipairs(details.queue) do note(entry) end
end

net.Receive(MEDIA.Net.view, function()
  local ent = net.ReadEntity()
  local canControl = net.ReadBool()
  local details = readPacked()
  details.queue = details.queue or {}
  details.history = details.history or {}
  remember(details)
  if menu and menu.ent == ent and menu.update then menu.update(details, canControl) end
end)

if MEDIA.Net.done then
  net.Receive(MEDIA.Net.done, function()
    local id, ok, err = net.ReadUInt(16), net.ReadBool(), net.ReadString()
    settle(id, ok, err)
  end)
end

net.Receive(MEDIA.Net.search, function()
  local ent = net.ReadEntity()
  local tracks = readPacked()
  if menu and menu.ent == ent and menu.showResults then menu.showResults(tracks) end
end)

net.Receive(MEDIA.Net.sources, function()
  local data = readPacked()
  if not istable(data.search) then return end
  MEDIA.Sources = data
  if menu and menu.syncSources then menu.syncSources() end
end)

net.Receive(MEDIA.Net.stations, function()
  local ent = net.ReadEntity()
  local data = readPacked()
  if menu and menu.ent == ent and menu.showStations then menu.showStations(data) end
end)



net.Receive(MEDIA.Net.playlists, function()
  local ent = net.ReadEntity()
  local kind = net.ReadString()
  local data = readPacked()
  if not menu or menu.ent ~= ent then return end
  if kind == "list" then
    menu.playlists = { personal = istable(data.personal) and data.personal or {}, device = istable(data.device) and data.device or {} }
  elseif kind == "open" then
    local open = menu.openPlaylist
    if menu.tab ~= "playlists" and not (open and open.id == data.id) then return end
    menu.openPlaylist = data
  else
    return
  end
  menu.playlistsRev = (menu.playlistsRev or 0) + 1
  if menu.showPlaylists then menu.showPlaylists() end
end)

net.Receive(MEDIA.Net.notice, function()
  notice(MEDIA.Translate(net.ReadString()))
end)

