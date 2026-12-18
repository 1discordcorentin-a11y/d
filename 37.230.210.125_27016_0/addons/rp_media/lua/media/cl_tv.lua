-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_tv.lua
local kit = MEDIA.ScreenKit
local sound = MEDIA.ScopeSound
local UI = MEDIA.UI
local W, H = kit.pageWidth, kit.pageHeight
local bezel, stripHeight = kit.bezel, kit.stripHeight
local closeRange = 2000
local errorShown = 10

local black, white = Color(0, 0, 0), Color(255, 255, 255)
local background = Color(10, 10, 12)
local scrim = Color(10, 10, 12, 200)
local ink, muted, faint = Color(240, 240, 244), Color(140, 140, 152), Color(46, 46, 54)
local bad = Color(255, 90, 82)
local edge, edgeColor = 0.25, Color(34, 34, 38)
local tint = Color(0, 0, 0)





local unit = 8
local function space(n) return n * unit end
local function snap(value) return math.Round(value / unit) * unit end
local function typeSize(step) return math.Round(64 * 1.25 ^ step) end
local function radiusOf(height) return math.Round(height / 4) end

local caption, body, lead, heading, display = typeSize(-1), typeSize(0), typeSize(1), typeSize(2), typeSize(3)
local bodyLine, leadLine = snap(body * 1.25), snap(lead * 1.2)

local margin = W / 16
local statusY = margin + bodyLine / 2
local titleY = margin + bodyLine
local titleSizes = {
  { font = "media.tv.title", lines = 2, step = snap(display * 1.1) },
  { font = "media.tv.title.small", lines = 3, step = snap(heading * 1.1) },
}
local authorY = titleY + titleSizes[1].step + space(2)
local barsTop, barsBottom = authorY + bodyLine + space(8), H - margin
local barCount, barGap, barLeast = 24, space(3), space(2)
local stripBack, stripRail, stripInk, stripDim = Color(8, 8, 10), Color(40, 40, 46), Color(230, 230, 236),
  Color(130, 130, 140)


local hostInset, hostBack = space(4), Color(8, 8, 10, 240)
local padX, padY = space(3), space(2)
local controlHot = Color(52, 52, 60, 250)
local hintBack, scrubFill, scrubReach = Color(8, 8, 10, 245), Color(255, 255, 255, 70), 12

local scrubControl, speakerControl = { id = "scrub" }, { id = "speaker" }


local seekSize, toggleSize = space(16), space(20)
local function glyphOf(size) return math.Round(size / 2 * 256 / 180) end
local controls = {
  { id = "back", icon = "back", size = seekSize, glyph = glyphOf(seekSize), offset = -1 },
  { id = "toggle", size = toggleSize, glyph = glyphOf(toggleSize), offset = 0 },
  { id = "forward", icon = "forward", size = seekSize, glyph = glyphOf(seekSize), offset = 1 },
}
local controlsGap = seekSize / 2 + toggleSize / 2 + space(6)
local controlsBottom = H - hostInset
local controlsY = controlsBottom - toggleSize / 2

local seekStep, actionGap, seekHold, reach = 10, 0.5, 2, 600

local pressDepth = 0.05
local barsLifted = controlsY - toggleSize / 2 - space(4)

local hostRoom = W / 2 - controlsGap - seekSize / 2 - hostInset - padX * 2 - space(8)



local railTall, railWide, railRound, mouseBox = space(32), space(4), space(1), space(12)
local towerTall, towerGap = space(3) + mouseBox + space(3) + railTall + space(3), space(2)
local volumeRight, volumeBottom, volumeStep = W - hostInset, H - hostInset, 0.05


local wheelWide, wheelTop, wheelTall = 0.13, 0.14, 0.23

surface.CreateFont("media.tv.status", { font = MEDIA.Font, size = body, weight = 700, extended = true })
surface.CreateFont("media.tv.title", { font = MEDIA.Font, size = display, weight = 700, extended = true })
surface.CreateFont("media.tv.title.small", { font = MEDIA.Font, size = heading, weight = 700, extended = true })
surface.CreateFont("media.tv.author", { font = MEDIA.Font, size = body, weight = 500, extended = true })
surface.CreateFont("media.tv.note", { font = MEDIA.Font, size = lead, weight = 600, extended = true })
surface.CreateFont("media.tv.host", { font = MEDIA.Font, size = body, weight = 600, extended = true })
surface.CreateFont("media.tv.hint", { font = MEDIA.Font, size = body, weight = 700, extended = true })
surface.CreateFont("media.strip", { font = MEDIA.Font, size = body, weight = 700, extended = true })
local tvIcons = {}
for _, name in ipairs(MEDIA.TvIcons) do tvIcons[name] = Material("rp_media/tv/" .. name .. ".png", "smooth mips") end

local function faded(color, alpha)
  tint.r, tint.g, tint.b, tint.a = color.r, color.g, color.b, alpha
  return tint
end

local blend = Color(0, 0, 0)
local function mixed(from, to, k)
  blend.r, blend.g, blend.b, blend.a = Lerp(k, from.r, to.r), Lerp(k, from.g, to.g), Lerp(k, from.b, to.b),
    Lerp(k, from.a, to.a)
  return blend
end

local function pulse()
  return 90 + 165 * (0.5 + 0.5 * math.cos(RealTime() * 2 * math.pi))
end


local function ease(k)
  return 1 - (1 - k) ^ 3
end


local function siteOf(host)
  local name = string.lower(host):gsub("^%a+://", ""):match("^[^/?#:]*"):gsub("^www%.", ""):gsub("^m%.", "")
  return name ~= "" and name or host
end

local function clock(seconds)
  return MEDIA.FormatTime(seconds or 0)
end

local states = setmetatable({}, { __mode = "k" })

local function stateOf(ent)
  local state = states[ent]
  if not state then
    state = { strip = 0, plaque = 0, cover = 0, controls = 0, scrub = 0, scrubFrac = 0, scrubX = 0, calm = 0, press = 0, volume = 0,
      kick = 0, lit = {}, swap = 1 }
    states[ent] = state
  end
  return state
end

local function charsOf(text)
  local chars = {}
  local valid = pcall(function()
    for _, code in utf8.codes(text) do chars[#chars + 1] = utf8.char(code) end
  end)
  return valid and chars or string.ToTable(text)
end


local function pieces(text, width)
  local out = {}
  for _, word in ipairs(string.Explode(" ", text)) do
    if surface.GetTextSize(word) <= width then
      out[#out + 1] = word
    else
      local part = ""
      for _, char in ipairs(charsOf(word)) do
        if part ~= "" and surface.GetTextSize(part .. char) > width then
          out[#out + 1], part = part, char
        else
          part = part .. char
        end
      end
      if part ~= "" then out[#out + 1] = part end
    end
  end
  return out
end

local function wrap(text, font, width, most)
  surface.SetFont(font)
  local lines, line = {}, ""
  local words = pieces(MEDIA.Clean(text), width)
  for index, word in ipairs(words) do
    local joined = line == "" and word or line .. " " .. word
    if line ~= "" and surface.GetTextSize(joined) > width then
      lines[#lines + 1] = line
      if #lines == most - 1 then
        local rest = table.concat(words, " ", index)
        lines[#lines + 1] = UI.fit(rest, font, width)
        return lines, surface.GetTextSize(rest) > width
      end
      line = word
    else
      line = joined
    end
  end
  lines[#lines + 1] = UI.fit(line, font, width)
  return lines, surface.GetTextSize(line) > width
end

local function layoutTitle(state, text)
  for _, size in ipairs(titleSizes) do
    local lines, cut = wrap(text, size.font, W - margin * 2, size.lines)
    state.title, state.titleFont, state.titleStep = lines, size.font, size.step
    if not cut then return end
  end
end

local function read(ent, root, state)
  local status = root:GetNW2String("MediaStatus", "idle")
  local err = root:GetNW2String("MediaError", "")
  if err ~= "" and CurTime() - root:GetNW2Float("MediaErrorAt", 0) >= errorShown then err = "" end
  if state.rawError ~= err then
    state.rawError = err
    state.error = err ~= "" and wrap(MEDIA.Translate(err), "media.tv.note", W - margin * 2, 2) or nil
  end
  state.playing = status == "playing" or status == "paused"
  state.paused = status == "paused"
  local loading = root:GetNW2String("MediaLoading", "")
  if state.rawLoading ~= loading then
    state.rawLoading = loading
    state.loading = loading ~= "" and UI.fit(MEDIA.Translate(loading), "media.tv.note", W - margin * 2) or nil
  end
  state.videoLoading = MEDIA.ScreenLoading(ent)
  if state.playing then
    local rawTitle, rawAuthor = root:GetNW2String("MediaTitle", ""), root:GetNW2String("MediaAuthor", "")
    local host = root:GetNW2String("MediaHost", "")
    if state.rawTitle ~= rawTitle or state.rawAuthor ~= rawAuthor or state.rawHost ~= host then
      state.rawTitle, state.rawAuthor, state.rawHost = rawTitle, rawAuthor, host
      local title, author = MEDIA.Clean(rawTitle), MEDIA.Clean(rawAuthor)
      if string.Trim(title) == "" then title = MEDIA.T("Track") end
      author = string.Trim((author:gsub("%s+%-%s+Topic$", "")))
      layoutTitle(state, MEDIA.ShortTitle(title, author))
      state.author = author ~= "" and author ~= host and UI.fit(author, "media.tv.author", W - margin * 2) or nil
      state.host = host ~= "" and UI.fit(siteOf(host), "media.tv.host", hostRoom) or nil
      if state.host then
        surface.SetFont("media.tv.host")
        local wide, tall = surface.GetTextSize(state.host)
        state.hostWide, state.hostTall = wide + padX * 2, tall + padY * 2
      end
      local extra = #state.title * state.titleStep - titleSizes[1].step
      state.authorY, state.barsTop = authorY + extra, barsTop + extra
    end
  end
end

local function centered(text, font, y, color)
  draw.SimpleText(text, font, W / 2, y, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawBars(ent, state, color)
  local scope = sound.scopeOf(ent)
  local now = RealTime()
  local since = now - scope.fullAt
  if since >= sound.analysisStep then
    scope.fullAt = now
    sound.update(scope, ent, false, barCount, false, math.min(since, 0.1))
  end
  local bars = sound.spectrumOf(scope, barCount).bars

  local bottom = barsBottom - ease(state.controls) * (barsBottom - barsLifted)
  local calm = 1 - ease(state.calm)
  local span = W - margin * 2
  local width = (span - barGap * (barCount - 1)) / barCount
  for i = 1, barCount do
    local x = math.Round(margin + (i - 1) * (width + barGap))
    local w = math.Round(margin + i * (width + barGap) - barGap) - x
    local level = bars[i] * calm
    local h = math.max(barLeast, math.Round(level * (bottom - state.barsTop)))
    draw.RoundedBox(math.min(unit, math.floor(h / 2)), x, bottom - h, w, h, level > 0.01 and color or faint)
  end
end

local function drawPlaying(ent, state, accent, overVideo)
  local label, color, alpha = "NOW PLAYING", accent, 255
  if state.error then
    label, color = "ERROR", bad
  elseif state.videoLoading then
    label, alpha = "LOADING VIDEO", pulse()
  elseif state.paused then
    label, color = "PAUSED", muted
  end
  draw.SimpleText(MEDIA.T(label), "media.tv.status", margin, statusY, faded(color, alpha), TEXT_ALIGN_LEFT,
    TEXT_ALIGN_CENTER)
  for index, line in ipairs(state.title) do
    draw.SimpleText(line, state.titleFont, margin, titleY + (index - 1) * state.titleStep, ink)
  end
  if state.author then draw.SimpleText(state.author, "media.tv.author", margin, state.authorY, muted) end

  if not overVideo then drawBars(ent, state, accent) end
end


local spinnerRadius = space(7)
local loadingTop = (H - (spinnerRadius * 2 + space(6) + bodyLine + space(2) + leadLine)) / 2
local loadingSpinnerY = loadingTop + spinnerRadius
local loadingStatusY = loadingTop + spinnerRadius * 2 + space(6) + bodyLine / 2
local loadingNoteY = loadingStatusY + bodyLine / 2 + space(2) + leadLine / 2

local function drawLoading(state, accent)
  UI.spinner(W / 2, loadingSpinnerY, spinnerRadius, accent)
  centered(MEDIA.T("LOADING"), "media.tv.status", loadingStatusY, faded(accent, pulse()))
  centered(state.loading, "media.tv.note", loadingNoteY, ink)
end

local function drawError(state)
  local lines = state.error
  local top = (H - (bodyLine + space(2) + #lines * leadLine)) / 2
  centered(MEDIA.T("ERROR"), "media.tv.status", top + bodyLine / 2, bad)
  for index, line in ipairs(lines) do
    centered(line, "media.tv.note", top + bodyLine + space(2) + (index - 0.5) * leadLine, ink)
  end
end

local function drawIdle()
  centered(MEDIA.T("Nothing playing"), "media.tv.note", H / 2, muted)
end

local function drawInterface(ent, state, accent, back, overVideo)
  surface.SetDrawColor(back)
  surface.DrawRect(0, 0, W, H)
  if state.playing then
    drawPlaying(ent, state, accent, overVideo)
  elseif state.error then
    drawError(state)
  elseif state.loading then
    drawLoading(state, accent)
  else
    drawIdle()
  end
end

local function drawVideo(material, taken)
  surface.SetDrawColor(white)
  surface.SetMaterial(material)
  render.PushFilterMin(TEXFILTER.ANISOTROPIC)
  render.PushFilterMag(TEXFILTER.LINEAR)
  surface.DrawTexturedRectUV(0, 0, W, H, 0, 0,
    math.min(taken * 16 / 9 / material:Width(), 1), math.min(taken / material:Height(), 1))
  render.PopFilterMag()
  render.PopFilterMin()
end

local function pushAt(x, y, k)
  local matrix = Matrix()
  matrix:Translate(Vector(x, y, 0))
  matrix:Scale(Vector(k, k, 1))
  cam.PushModelMatrix(matrix, true)
end

local function drawHost(state)
  local boxWide, boxTall = state.hostWide, state.hostTall
  local shown = ease(state.plaque)
  pushAt(hostInset, H - hostInset, 1)
  surface.SetAlphaMultiplier(shown * (1 - ease(state.scrub)))
  UI.scaledRoundedBox(radiusOf(boxTall), 0, -boxTall, boxWide, boxTall, hostBack)
  draw.SimpleText(state.host, "media.tv.host", padX, padY - boxTall, stripInk)
  cam.PopModelMatrix()
  surface.SetAlphaMultiplier(1)
end


local function drawHint(state)
  local text = clock(state.scrubTime)
  surface.SetFont("media.tv.hint")
  local wide, tall = surface.GetTextSize(text)
  local boxWide, boxTall = wide + padX * 2, tall + padY * 2
  local x = math.Clamp(math.Round(state.scrubX - boxWide / 2), hostInset, W - hostInset - boxWide)
  local shown = ease(state.scrub)
  pushAt(x + boxWide / 2, H - hostInset, 1)
  surface.SetAlphaMultiplier(shown)
  UI.scaledRoundedBox(radiusOf(boxTall), -boxWide / 2, -boxTall, boxWide, boxTall, hintBack)
  draw.SimpleText(text, "media.tv.hint", 0, -boxTall / 2, stripInk, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  cam.PopModelMatrix()
  surface.SetAlphaMultiplier(1)
end

local function drawControl(state, control)
  local sunk = state.pressedId == control.id and state.press or 0
  pushAt(control.offset * controlsGap, controlsY - controlsBottom, 1 - pressDepth * sunk)
  local half = control.size / 2
  UI.scaledRoundedBox(radiusOf(control.size), -half, -half, control.size, control.size,
    mixed(hostBack, controlHot, ease(state.lit[control.id] or 0)))
  local icon = control.icon or (state.toggled and "play" or "pause")

  local swapped = control.icon and 1 or ease(state.swap)
  local glyph = control.glyph * (0.9 + 0.1 * swapped)

  local nudge = not control.icon and state.toggled and math.Round(glyph / 20) or 0
  surface.SetMaterial(tvIcons[icon])
  surface.SetDrawColor(faded(stripInk, 255 * swapped))
  surface.DrawTexturedRect(nudge - glyph / 2, -glyph / 2, glyph, glyph)
  cam.PopModelMatrix()
end

local function drawControls(state)
  local shown = ease(state.controls)
  surface.SetAlphaMultiplier(shown)
  pushAt(W / 2, controlsBottom, 1)
  render.PushFilterMin(TEXFILTER.ANISOTROPIC)
  render.PushFilterMag(TEXFILTER.LINEAR)
  for _, control in ipairs(controls) do
    if state.seekable or not control.icon then drawControl(state, control) end
  end
  render.PopFilterMag()
  render.PopFilterMin()
  cam.PopModelMatrix()
  surface.SetAlphaMultiplier(1)
end

local function drawIcon(name, x, y, size, color)
  surface.SetMaterial(tvIcons[name])
  surface.SetDrawColor(color)
  surface.DrawTexturedRect(math.Round(x), math.Round(y), size, size)
end



local speakerShift = { volume = 12 / 256, ["volume-low"] = -26 / 256, mute = 0 }



local function volumeSize(level)
  local text = math.Round(level * 100) .. "%"
  surface.SetFont("media.tv.host")
  local textWide, tall = surface.GetTextSize(text)
  return text, textWide, tall, tall + padY * 2, toggleSize
end



local function drawVolume(state, accent)
  local level, muted = state.level, state.muted
  local quiet, tuned = muted or level <= 0, state.volume > 0.01
  local text, textWide, tall, boxTall, side = volumeSize(level)
  if not (tuned or state.paused) then text = nil end
  local round, sideRound = radiusOf(boxTall), radiusOf(side)
  pushAt(volumeRight, volumeBottom, 1)
  render.PushFilterMin(TEXFILTER.ANISOTROPIC)
  render.PushFilterMag(TEXFILTER.LINEAR)

  if text then
    UI.scaledRoundedBox(round, -side - towerGap - padX * 2 - textWide, -boxTall, padX * 2 + textWide, boxTall, hostBack)
  end
  if tuned then
    local wide, top = boxTall, -side - towerGap - towerTall
    UI.scaledRoundedBox(round, -wide, top, wide, towerTall, hostBack)
    local middle, y = -wide / 2, top + space(3)
    drawIcon("mouse", middle - mouseBox / 2, y, mouseBox, stripDim)
    local wheel, wheelLong = math.Round(mouseBox * wheelWide), math.Round(mouseBox * wheelTall)

    local wheelY = math.Round(y + mouseBox * wheelTop - state.kick ^ 3 * unit * 1.5)
    UI.scaledRoundedBox(wheel / 2, math.Round(middle - wheel / 2), wheelY, wheel, wheelLong, accent)
    y = y + mouseBox + space(3)
    local railLeft = math.Round(middle - railWide / 2)
    UI.scaledRoundedBox(railRound, railLeft, y, railWide, railTall, stripRail)
    local fill = math.Round(railTall * state.volumeFill / MEDIA.LoudestDevice)
    if fill > 0 then
      UI.scaledRoundedBox(railRound, railLeft, y + railTall - fill, railWide, fill, muted and stripDim or stripInk)
    end
  end
  local speaker = quiet and "mute" or level < 0.5 and "volume-low" or "volume"



  local icon = tall + space(1)
  local inset, half = (side - icon) / 2, side / 2
  local sunk = state.pressedId == speakerControl.id and state.press or 0
  pushAt(-half, -half, 1 - pressDepth * sunk)
  UI.scaledRoundedBox(sideRound, -half, -half, side, side, hostBack)
  drawIcon(speaker, inset - half + speakerShift[speaker] * icon - 2, inset - half, icon, quiet and accent or stripInk)
  cam.PopModelMatrix()
  if text then draw.SimpleText(text, "media.tv.host", -side - towerGap - padX, -boxTall / 2, stripInk, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
  render.PopFilterMag()
  render.PopFilterMin()
  cam.PopModelMatrix()
end

local function drawFace(ent, state, accent, video, taken, origin, angles, scale, marginX, marginTop, marginBottom)
  cam.Start3D2D(origin, angles, scale)
    surface.SetDrawColor(MEDIA.PlateColor)
    surface.DrawRect(-marginX, -marginTop, W + marginX * 2, H + marginTop + marginBottom)
    local line = math.max(1, math.Round(edge / scale))
    surface.SetDrawColor(edgeColor)
    surface.DrawRect(-line, -line, W + line * 2, H + line * 2)
    if video then
      surface.SetDrawColor(black)
      surface.DrawRect(0, 0, W, H)
      drawVideo(video, taken)
      if state.cover > 0.01 then
        surface.SetAlphaMultiplier(ease(state.cover))
        drawInterface(ent, state, accent, scrim, true)
        surface.SetAlphaMultiplier(1)
      end
    else
      drawInterface(ent, state, accent, background)
    end
    if state.playing and state.host and state.plaque > 0.01 then drawHost(state) end
    if state.controls > 0.01 then drawControls(state) end
    if state.volume > 0.01 or state.compact then drawVolume(state, accent) end
    if state.scrub > 0.01 and state.scrubTime then drawHint(state) end
  cam.End3D2D()
end


local stripTall = 100
local stripPad, stripRailThick = space(4), space(4)



local box = { {}, {}, {}, {} }
local function exactRect(x, y, w, h)
  box[1].x, box[1].y = x, y
  box[2].x, box[2].y = x + w, y
  box[3].x, box[3].y = x + w, y + h
  box[4].x, box[4].y = x, y + h
  surface.DrawPoly(box)
end

local function drawStrip(ent, state, accent, origin, angles, width, stripUnit, outline)
  local across = width / stripUnit
  cam.Start3D2D(origin, angles, stripUnit)

    local rim = outline / stripUnit
    draw.NoTexture()
    surface.SetDrawColor(edgeColor)
    exactRect(0, 0, across, stripTall)
    surface.SetDrawColor(stripBack)
    exactRect(rim, rim, across - rim * 2, stripTall - rim * 2)
    local position, duration = MEDIA.Position(ent)
    if position and state.held then
      position = duration and duration > 0 and math.min(state.held, duration) or state.held
    end
    if position and state.strip > 0.01 then
      local shown = ease(state.strip)
      surface.SetAlphaMultiplier(shown)
      local pad, middle = stripPad, stripTall / 2
      local left = pad
      surface.SetFont("media.strip")

      local timed = duration and duration > 0
      local now = clock(position)
      local total = timed and clock(duration) or MEDIA.T("LIVE")

      local nowWide = math.max(surface.GetTextSize(now), timed and surface.GetTextSize(total) or 0)
      local totalWide = surface.GetTextSize(total)
      draw.SimpleText(now, "media.strip", left, middle, stripInk, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
      draw.SimpleText(total, "media.strip", across - pad, middle, timed and stripDim or accent, TEXT_ALIGN_RIGHT,
        TEXT_ALIGN_CENTER)
      local barLeft, barRight = left + nowWide + pad, across - pad * 2 - totalWide
      state.barLeft, state.barRight = barLeft, barRight
      if timed then
        local thick = stripRailThick + unit * state.scrub
        local top = middle - thick / 2
        local span = barRight - barLeft
        surface.SetDrawColor(stripRail)
        surface.DrawRect(barLeft, top, span, thick)
        local scrubX = barLeft + span * state.scrubFrac
        if state.scrub > 0.01 then
          surface.SetDrawColor(scrubFill.r, scrubFill.g, scrubFill.b, scrubFill.a * state.scrub)
          surface.DrawRect(barLeft, top, scrubX - barLeft, thick)
        end
        surface.SetDrawColor(accent)
        surface.DrawRect(barLeft, top, span * math.Clamp(position / duration, 0, 1), thick)
        if state.scrub > 0.01 then
          surface.SetAlphaMultiplier(shown * state.scrub)
          UI.scaledRoundedBox(unit / 2, math.Round(scrubX - unit / 2), rim, unit, stripTall - rim * 2, stripInk)
        end
      end
      surface.SetAlphaMultiplier(1)
    end
  cam.End3D2D()
end

local function drawPlate(ent, state, accent, video, taken, origin, angles, scale, marginX, marginTop, marginBottom,
    stripAt, stripWidth, stripUnit, outline)
  drawFace(ent, state, accent, video, taken, origin, angles, scale, marginX, marginTop, marginBottom)
  drawStrip(ent, state, accent, stripAt, angles, stripWidth, stripUnit, outline)
end

local function controlAt(x, y, seekable)
  for _, control in ipairs(controls) do
    local reachOf = control.size / 2 + unit
    local dx, dy = math.abs(x - (W / 2 + control.offset * controlsGap)), math.abs(y - controlsY)
    if (seekable or not control.icon) and dx <= reachOf and dy <= reachOf then return control end
  end
end



local panelReach = space(5) + 2
local function nearParts(x, y, state)
  local half = (state.seekable and controlsGap + seekSize / 2 or toggleSize / 2) + panelReach
  local bar = y >= H - panelReach
  local buttons = math.abs(x - W / 2) <= half and math.abs(y - controlsY) <= toggleSize / 2 + panelReach
  local host = state.host ~= nil and x <= hostInset + state.hostWide + panelReach
    and y >= H - hostInset - state.hostTall - panelReach
  return bar, buttons, host
end

local intents = setmetatable({}, { __mode = "k" })

local function intentOf(root)
  local intent = intents[root]
  if not intent then
    intent = {}
    intents[root] = intent
  end
  return intent
end

local function heldSeek(root, paused)
  local intent = intents[root]
  if not intent or not intent.seekTo then return end
  local since = RealTime() - intent.seekAt
  if since >= seekHold or intent.seekTrack ~= root:GetNW2String("MediaTrack", "") then
    intent.seekTo = nil
    return
  end
  return intent.seekTo + (paused and 0 or since)
end

local function heldPaused(root, paused)
  local intent = intents[root]
  if not intent or intent.wantPaused == nil then return paused end
  if intent.wantPaused == paused or RealTime() - intent.pauseAt >= seekHold then
    intent.wantPaused = nil
    return paused
  end
  return intent.wantPaused
end

local function sendSeek(root, intent)
  local target = heldSeek(root, root:GetNW2String("MediaStatus", "") == "paused")
  if not target then return end
  intent.seekSentAt = RealTime()
  MEDIA.SendAction(root, "seek", { position = target })
end

local function press(root, state, control)
  if control == speakerControl then
    local level, muted = MEDIA.DeviceLevel(root)
    return MEDIA.SetDeviceLevel(root, level, not muted)
  end
  local now = RealTime()
  local intent = intentOf(root)
  if control.id == "toggle" then
    if now - (intent.pauseSentAt or 0) < actionGap then return end
    intent.wantPaused, intent.pauseAt, intent.pauseSentAt = not state.toggled, now, now
    return MEDIA.SendAction(root, "pause", { paused = intent.wantPaused })
  end
  local position, duration = MEDIA.Position(root)
  if not position or not duration or duration <= 0 then return end
  local to = control == scrubControl and state.scrubFrac * duration
    or (heldSeek(root, state.paused) or position) + control.offset * seekStep
  intent.seekTo = math.Clamp(to, 0, math.max(0, duration - 1))
  intent.seekAt, intent.seekTrack = now, root:GetNW2String("MediaTrack", "")
  local wait = actionGap - (now - (intent.seekSentAt or 0))
  if wait <= 0 then return sendSeek(root, intent) end
  timer.Create("media.tv.seek." .. root:EntIndex(), wait, 1, function()
    if IsValid(root) then sendSeek(root, intent) end
  end)
end

local aimed, held, wheelAimed

local function freshAim()
  return aimed and aimed.frame >= FrameNumber() - 1 and IsValid(aimed.ent) and aimed or nil
end



hook.Add("PlayerBindPress", "media.tv", function(ply, bind, pressed, code)
  if not pressed or bind ~= "+attack" then return end
  local at = freshAim()
  if not at or not ply:Alive() then return end
  held = { ent = at.ent, state = at.state, control = at.control, code = code }
  at.state.pressedId = at.control.id
  return true
end)



local function tuned()
  local at = wheelAimed
  return at and at.frame >= FrameNumber() - 1 and IsValid(at.ent) and LocalPlayer():Alive() and at or nil
end

hook.Add("PlayerBindPress", "media.tv.volume", function(ply, bind, pressed, code)
  if (code == MOUSE_WHEEL_UP or code == MOUSE_WHEEL_DOWN) and tuned() then return true end
end)



hook.Add("CreateMove", "media.tv.volume", function(cmd)
  local turned = cmd:GetMouseWheel()
  local at = turned ~= 0 and tuned()
  if not at then return end
  cmd:SetMouseWheel(0)
  if cmd:CommandNumber() == 0 then return end
  local level, muted = MEDIA.DeviceLevel(at.ent)
  MEDIA.SetDeviceLevel(at.ent, math.Round(level / volumeStep + turned) * volumeStep, muted)
  at.state.kick = turned > 0 and 1 or -1
end)


local function attackDown()
  if held.code and held.code > 0 then return input.IsButtonDown(held.code) end
  local key = input.LookupBinding("+attack")
  local code = key and input.GetKeyCode(key)
  if code and code > 0 then return input.IsButtonDown(code) end
  return input.IsMouseDown(MOUSE_LEFT)
end

hook.Add("Think", "media.tv", function()
  if not held or attackDown() then return end
  local was, at = held, freshAim()
  held = nil
  if at and at.ent == was.ent and at.control == was.control and LocalPlayer():Alive() then
    press(was.ent, was.state, was.control)
  end
end)

function MEDIA.DrawScreen(ent)
  if EyePos():DistToSqr(ent:GetPos()) > closeRange ^ 2 then return end
  local surfaceAt, normal, down, width, height = kit.face(ent)
  if normal:Dot(EyePos() - surfaceAt) <= 0 then return end
  local forward = normal:Cross(down)
  local pictureWidth, pictureHeight = kit.pictureSize(width, height)
  local scale = pictureWidth / W




  local outline = math.max(1, math.Round(edge / scale)) * scale
  local above = bezel
  local gap = bezel - outline
  local stripTallAt = math.max(stripHeight, height - above - pictureHeight - outline - gap * 2)
  local stripUnit = stripTallAt / stripTall
  local origin = surfaceAt - down * (height / 2 - above) - forward * (pictureWidth / 2)
  local marginX = (width - pictureWidth) / 2 / scale
  local marginTop, marginBottom = above / scale, (height - above - pictureHeight) / scale
  local stripWidth = width - gap * 2
  local stripAt = surfaceAt + down * (height / 2 - gap - stripTallAt) - forward * (stripWidth / 2) + normal * 0.05

  local root = MEDIA.Root(ent)
  local state = stateOf(ent)
  read(ent, root, state)
  local video, taken = kit.video(ent)
  local trace = LocalPlayer():GetEyeTrace()
  local onScreen = trace.Entity == ent
  local _, duration = MEDIA.Position(root)
  state.seekable = duration ~= nil and duration > 0
  state.held = heldSeek(root, state.paused)
  state.toggled = heldPaused(root, state.paused)
  local near = EyePos():DistToSqr(surfaceAt) <= reach ^ 2
  local allowed = state.playing and near and MEDIA.CanControl(LocalPlayer(), root)
  local offset = trace.HitPos - origin
  local pageX, pageY = offset:Dot(forward) / scale, offset:Dot(down) / scale
  local pointed = allowed and onScreen and controlAt(pageX, pageY, state.seekable) or nil
  local onBar, onButtons, onHost = false, false, false
  if near and onScreen then onBar, onButtons, onHost = nearParts(pageX, pageY, state) end


  state.level, state.muted = MEDIA.DeviceLevel(root)
  local _, textWide, _, boxTall, side = volumeSize(state.level)
  local function around(left, top, right, bottom)
    return pageX >= left - panelReach and pageX <= right + panelReach and pageY >= top - panelReach and pageY <= bottom + panelReach
  end
  local columnBottom = volumeBottom - side - towerGap
  local tuning = state.playing and near and onScreen
    and (around(volumeRight - side - towerGap - padX * 2 - textWide, volumeBottom - side, volumeRight, volumeBottom)
      or around(volumeRight - boxTall, columnBottom - towerTall, volumeRight, columnBottom))
  if tuning then wheelAimed = { ent = root, state = state, frame = FrameNumber() } end
  state.volumeFill = state.volumeFill and state.volumeFill + (state.level - state.volumeFill) * math.min(1, FrameTime() * 18)
    or state.level
  state.kick = math.Approach(state.kick, 0, FrameTime() * 6)
  local scrubbing = false
  if allowed and onScreen and state.seekable and state.barRight and state.strip > 0.5 then
    local rel = trace.HitPos - stripAt
    local sx, sy = rel:Dot(forward) / stripUnit, rel:Dot(down) / stripUnit
    if sy >= 0 and sy <= stripTall and sx >= state.barLeft - scrubReach and sx <= state.barRight + scrubReach then
      scrubbing = true
      state.scrubFrac = math.Clamp((sx - state.barLeft) / (state.barRight - state.barLeft), 0, 1)
      state.scrubTime = state.scrubFrac * duration
      local barX = state.barLeft + (state.barRight - state.barLeft) * state.scrubFrac
      state.scrubX = ((stripAt - origin):Dot(forward) + barX * stripUnit) / scale
    end
  end
  state.scrub = scrubbing and 1 or 0
  state.hot = state.controls > 0.5 and pointed or nil

  for _, control in ipairs(controls) do
    state.lit[control.id] = math.Approach(state.lit[control.id] or 0, state.hot == control and 1 or 0, FrameTime() * 8)
  end
  if state.toggled ~= state.swapFor then state.swapFor, state.swap = state.toggled, 0 end
  state.swap = math.Approach(state.swap, 1, FrameTime() * 8)
  local onSpeaker = tuning and pageX >= volumeRight - side and pageX <= volumeRight
    and pageY >= volumeBottom - side and pageY <= volumeBottom
  if state.hot or scrubbing or onSpeaker then
    aimed = { ent = root, state = state, control = state.hot or scrubbing and scrubControl or speakerControl, frame = FrameNumber() }
  end

  local whole = not video or state.paused
  state.strip = (whole or onBar or onButtons) and 1 or 0
  state.plaque = (whole or onHost) and 1 or 0
  state.controls = allowed and not scrubbing and (state.paused or onButtons or pointed) and 1 or 0
  state.volume = tuning and 1 or 0
  state.compact = state.playing and (state.paused and state.controls == 1 or state.muted or state.level <= 0)
  state.cover = math.Approach(state.cover, video and state.paused and 1 or 0, FrameTime() * 6)
  state.calm = math.Approach(state.calm, state.paused and 1 or 0, FrameTime() * 5)
  local at = freshAim()
  local holding = held and held.state == state and at and at.control == held.control
  state.press = math.Approach(state.press, holding and 1 or 0, FrameTime() * (holding and 10 or 6))
  local accent = MEDIA.LiveAccent(root)
  MEDIA.Unexposed(drawPlate, ent, state, accent, video, taken, origin, forward:AngleEx(normal), scale, marginX,
    marginTop, marginBottom, stripAt, stripWidth, stripUnit, outline)
end

