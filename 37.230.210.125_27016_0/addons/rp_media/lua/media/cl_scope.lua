-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_scope.lua
local sound = MEDIA.ScopeSound
local points, analysisStep = sound.points, sound.analysisStep
local scopeOf, spectrumOf, update = sound.scopeOf, sound.spectrumOf, sound.update
local drawRange = 1000
local errorShown = 10

local rimDepth = 8.465
local origin = Vector(8.47, -13.12, 16.69)
local width, height = 26.24, 15.13
local scale = 0.02
local W, H = math.floor(width / scale), math.floor(height / scale)
local facing = Angle(0, 90, 90)
local cornerRadius = 121

local pad = 80

local glanceFrom, glanceTo = 10, 9
local titleSize = 170
local glanceBars, glanceGap = 6, 56
local glanceTop, glanceBottom, glanceProgressY, glanceProgressHeight = 90, 510, 566, 100
local titleY = 150
local musicTop, musicBottom = 256, 470
local progressY, progressHeight, timeY = 500, 40, 634

local layouts = {
  wave = { wave = true, points = 40, thickness = 20, gain = 24, meterWidth = 56, meterGap = 48, segments = 8, segmentGap = 10 },
  spectrum = { bars = 14, barGap = 20, capGap = 8, capHeight = 12 },
  mirror = { bars = 18, barGap = 16, middle = 364, reflection = 0.8 },
  centered = { bars = 9, barGap = 24, centered = true },
  classic = { background = Color(5, 8, 5), bars = 12, barGap = 16, segments = 6, segmentGap = 10, musicBottom = 450, cells = 24, cellGap = 8 },
  headunit = { background = Color(12, 8, 3), bars = 10, barGap = 20, segments = 5, segmentGap = 12, musicBottom = 450, cells = 32, cellGap = 6 },
  lcd = { background = Color(222, 226, 214), cell = 10, columns = 115, bars = 7, dot = 48, gap = 10, rows = 4,
    musicBottom = 482, cells = 20, cellGap = 10, progressY = 512 },
}

surface.CreateFont("media.dial.title", { font = MEDIA.Font, size = titleSize, weight = 700, extended = true })
surface.CreateFont("media.dial.time", { font = MEDIA.Font, size = 140, weight = 700, extended = true })

local background = Color(11, 11, 13)
local line = Color(43, 43, 51)
local track = Color(30, 30, 36)
local text = Color(236, 236, 241)
local muted = Color(146, 146, 158)
local faint = Color(120, 120, 134)
local accent = Color(255, 138, 31)
local warn = Color(242, 184, 75)
local bad = Color(255, 90, 82)
local green = Color(76, 195, 138)
local tint = Color(0, 0, 0)

local classicInk, classicDim, classicOff = Color(59, 255, 106), Color(38, 150, 66), Color(59, 255, 106, 13)
local classicCap, classicRail = Color(154, 154, 164), Color(59, 255, 106, 36)
local classicSegments = {}
for i = 1, layouts.classic.segments do classicSegments[i] = Color(59, 255, 106) end

local amberInk, amberDim, amberOff = Color(255, 179, 64), Color(150, 104, 36), Color(255, 179, 64, 18)
local amberRail = Color(255, 179, 64, 36)

local gradientLeft, gradientRight = Material("vgui/gradient-l"), Material("vgui/gradient-r")

local lcdInk, lcdDim = Color(255, 143, 31), Color(153, 86, 19)
local lcdOff, lcdRail = Color(255, 143, 31, 22), Color(255, 143, 31, 48)

local lineHold, lineSpeed, lineGap, lineFade = 3, 2.4, 1.25, 48
local clipFrom, clipAcross, clipScale = 0, nil, scale

local function pulse()
  return 90 + 165 * (0.5 + 0.5 * math.cos(RealTime() * 2 * math.pi))
end

local function faded(color, alpha)
  tint.r, tint.g, tint.b, tint.a = color.r, color.g, color.b, alpha
  return tint
end

local titleNoise = {
  "%f[%w]official", "%f[%w]lyric", "%f[%w]visuali", "%f[%w]remaster", "%f[%w]video%f[%W]", "%f[%w]audio%f[%W]",
  "%f[%w]hd%f[%W]", "%f[%w]hq%f[%W]", "%f[%w]4k%f[%W]", "%f[%w]mv%f[%W]",
  "ремьер", "РЕМЬЕР", "клип", "Клип", "КЛИП",
}

local function withoutNoise(group)
  local lower = string.lower(group)
  for _, word in ipairs(titleNoise) do
    if string.find(lower, word) then return "" end
  end
end

local function shortTitle(title, author)
  local short = title:gsub("%s*(%b())", withoutNoise):gsub("%s*(%b[])", withoutNoise)
  author = author:gsub("%s+%-%s+Topic$", "")
  if author ~= "" and string.lower(short:sub(1, #author)) == string.lower(author) then
    local rest = short:sub(#author + 1)
    short = rest:match("^%s*[%-:|]%s*(.+)$") or rest:match("^%s*\226\128[\147\148]%s*(.+)$") or short
  end
  short = string.Trim(short)
  return short ~= "" and short or title
end
MEDIA.ShortTitle = shortTitle

local readStep = 1 / 20
local function readout(ent, scope)
  local view = scope.view
  local now = RealTime()
  if now >= scope.readAt or scope.readOf ~= ent then
    scope.readAt, scope.readOf = now + readStep, ent
    local status = ent:GetNW2String("MediaStatus", "idle")
    local playing = status == "playing" or status == "paused"
    local loading = ent:GetNW2String("MediaLoading", "")
    local err = ent:GetNW2String("MediaError", "")
    if err ~= "" and CurTime() - ent:GetNW2Float("MediaErrorAt", 0) >= errorShown then err = "" end

    view.playing, view.paused, view.pulse = playing, status == "paused", nil
    if playing then
      view.status = view.paused and "PAUSED" or "NOW PLAYING"
      if MEDIA.ScreenLoading and MEDIA.ScreenLoading(ent) then view.status, view.pulse = "LOADING VIDEO", true end
      local title, author = ent:GetNW2String("MediaTitle", ""), ent:GetNW2String("MediaAuthor", "")
      if scope.rawTitle ~= title or scope.rawAuthor ~= author then
        scope.rawTitle, scope.rawAuthor = title, author

        local clean = MEDIA.Clean(title)
        if clean == "" then clean = MEDIA.T("Track") end
        scope.shortTitle = shortTitle(clean, MEDIA.Clean(author))
      end
      view.title = scope.shortTitle
    elseif loading ~= "" then
      view.status, view.pulse = "LOADING", true
      local title = MEDIA.Clean(MEDIA.Translate(loading))
      view.title = title ~= "" and title or MEDIA.T("LOADING")
    else
      view.status = "STANDBY"
      view.title = MEDIA.T("Nothing playing")
    end
    if err ~= "" then view.status, view.pulse = "ERROR", false end
  end
  if view.playing then
    local position, duration = MEDIA.Position(ent)
    view.position, view.duration = position or 0, duration or 0
  else
    view.position, view.duration = nil, nil
  end
  return view
end

local function measure(run, str, font)
  local starts, lefts, count = {}, {}, 0
  for at in string.gmatch(str, "()[%z\1-\127\194-\244][\128-\191]*") do
    count = count + 1
    starts[count] = at
    lefts[count] = at == 1 and 0 or surface.GetTextSize(string.sub(str, 1, at - 1))
  end
  local width, tall = surface.GetTextSize(str)
  starts[count + 1], lefts[count + 1] = #str + 1, width
  run.str, run.font, run.width, run.tall = str, font, width, tall
  run.starts, run.lefts, run.count, run.at = starts, lefts, count, RealTime()
end

local function drawPart(run, x, y, from, to)
  local lefts, count = run.lefts, run.count
  if count == 0 or to <= 0 or from >= run.width then return end
  local first, last = 1, count
  while first < count and lefts[first + 1] <= from do first = first + 1 end
  while last > first and lefts[last] >= to do last = last - 1 end
  if first > 1 then first = first - 1 end
  if last < count then last = last + 1 end
  surface.SetTextPos(x + lefts[first], y)
  surface.DrawText(string.sub(run.str, run.starts[first], run.starts[last + 1] - 1))
end

local function drawLine(view, str, font, left, right, y, color, centered, step)
  local run = view.runs[y]
  if not run then
    run = {}
    view.runs[y] = run
  end
  surface.SetFont(font)

  if run.str ~= str or run.font ~= font or run.screen ~= view.screen then
    measure(run, str, font)
    run.screen = view.screen
  end
  local width, tall = run.width, run.tall
  surface.SetTextColor(color.r, color.g, color.b, color.a)
  local top = math.ceil(y - tall / 2)
  if width <= right - left then
    surface.SetTextPos(math.ceil(centered and (left + right - width) / 2 or left), top)
    surface.DrawText(str)
    return
  end
  local lap, speed = width + tall * lineGap, tall * lineSpeed
  if step then lap = math.ceil(lap / step) * step end
  local at = (RealTime() - run.at) % (lineHold + lap / speed)
  local offset = math.floor(math.max(0, at - lineHold) * speed)
  if step then offset = offset - offset % step end

  local wasClipping = render.EnableClipping(true)
  render.PushCustomClipPlane(clipAcross, clipFrom + left * clipScale)
  render.PushCustomClipPlane(-clipAcross, -clipFrom - right * clipScale)
  local span = right - left
  drawPart(run, left - offset, top, offset, offset + span)
  if offset > 0 then drawPart(run, left - offset + lap, top, offset - lap, offset - lap + span) end
  if not step then
    local fadeTop = math.floor(y - tall / 2)
    surface.SetDrawColor(view.back)
    local fade = math.min(lineFade, offset, lap - offset)
    if fade > 0 then
      surface.SetMaterial(gradientLeft)
      surface.DrawTexturedRect(left, fadeTop, fade, tall)
    end
    surface.SetMaterial(gradientRight)
    surface.DrawTexturedRect(right - lineFade, fadeTop, lineFade, tall)
  end
  render.PopCustomClipPlane()
  render.PopCustomClipPlane()
  render.EnableClipping(wasClipping)
end

local function segmentColor(i, segments, lit, held)
  if i == held and held > lit then return text end
  if i > lit then return track end
  local at = i / segments
  return at > 0.9 and bad or at > 0.7 and warn or green
end

local function drawMeterUp(level, peak, x, width, top, bottom, segments, gap)
  local step = (bottom - top + gap) / segments
  local lit, held = math.floor(level * segments + 0.5), math.ceil(peak * segments)
  for i = 1, segments do
    local from = math.floor(bottom - i * step + gap)
    surface.SetDrawColor(segmentColor(i, segments, lit, held))
    surface.DrawRect(x, from, width, math.floor(bottom - (i - 1) * step) - from)
  end
end

local function drawSegments(bars, caps, top, bottom, segments, gap, barGap, lit, unlit, cap)
  local step = (W - pad * 2 + barGap) / #bars
  local rise = (bottom - top + gap) / segments
  for i = 1, #bars do
    local x = math.floor(pad + (i - 1) * step)
    local width = math.floor(pad + i * step - barGap) - x
    local on = math.floor(bars[i] * segments + 0.5)
    local held = cap and caps[i] > 0.02 and math.ceil(caps[i] * segments) or 0
    for s = 1, segments do
      local y = math.floor(bottom - s * rise + gap)
      local color = unlit
      if s <= on then color = lit[s] or lit elseif s == held then color = cap end
      surface.SetDrawColor(color)
      surface.DrawRect(x, y, width, math.floor(bottom - (s - 1) * rise) - y)
    end
  end
end

local corners = {}
for _, size in ipairs({ 8, 16, 32, 64, 512 }) do corners[#corners + 1] = { size, surface.GetTextureID("gui/corner" .. size) } end
local function cornerOf(radius)
  for i = 1, #corners - 1 do
    if radius <= corners[i][1] then return corners[i][2] end
  end
  return corners[#corners][2]
end
local function rounded(radius, x, y, w, h, color)
  surface.SetDrawColor(color.r, color.g, color.b, color.a)
  x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
  radius = math.min(math.Round(radius), math.floor(w / 2), math.floor(h / 2))
  if radius <= 0 then return surface.DrawRect(x, y, w, h) end
  local inner, side = w - radius * 2, h - radius * 2
  if inner > 0 then surface.DrawRect(x + radius, y, inner, h) end
  if side > 0 then
    surface.DrawRect(x, y + radius, radius, side)
    surface.DrawRect(x + w - radius, y + radius, radius, side)
  end
  surface.SetTexture(cornerOf(radius))
  surface.DrawTexturedRectUV(x, y, radius, radius, 0, 0, 1, 1)
  surface.DrawTexturedRectUV(x + w - radius, y, radius, radius, 1, 0, 0, 1)
  surface.DrawTexturedRectUV(x, y + h - radius, radius, radius, 0, 1, 1, 0)
  surface.DrawTexturedRectUV(x + w - radius, y + h - radius, radius, radius, 1, 1, 0, 0)
end

local joint = Material("rp_media/shapes/disc.png", "smooth mips")
local function disc(x, y, radius, color)
  radius = math.floor(radius)
  surface.SetMaterial(joint)
  surface.SetDrawColor(color.r, color.g, color.b, color.a)
  surface.DrawTexturedRect(math.floor(x) - radius, math.floor(y) - radius, radius * 2, radius * 2)
end

local inks = {
  classic = { ink = classicInk, dim = classicDim, rail = classicRail },
  headunit = { ink = amberInk, dim = amberDim, rail = amberRail },
  lcd = { ink = lcdInk, dim = lcdDim, rail = lcdRail, alarm = lcdInk, dots = true },
}
local plain = {}

local dyes = {
  classic = function(a)
    local r, g, b = a.r, a.g, a.b
    classicInk.r, classicInk.g, classicInk.b = r, g, b
    classicDim.r, classicDim.g, classicDim.b = r * 0.6, g * 0.6, b * 0.6
    classicOff.r, classicOff.g, classicOff.b = r, g, b
    classicRail.r, classicRail.g, classicRail.b = r, g, b
    local count = #classicSegments
    for i = 1, count do
      local light, c = 0.7 * ((i - 1) / (count - 1)) ^ 1.4, classicSegments[i]
      c.r, c.g, c.b = r + (255 - r) * light, g + (255 - g) * light, b + (255 - b) * light
    end
    local back = layouts.classic.background
    back.r, back.g, back.b = 4 + r * 0.02, 4 + g * 0.02, 4 + b * 0.02
  end,
  lcd = function(a)
    local r, g, b = a.r, a.g, a.b
    lcdInk.r, lcdInk.g, lcdInk.b = r, g, b
    lcdDim.r, lcdDim.g, lcdDim.b = r * 0.6, g * 0.6, b * 0.6
    lcdOff.r, lcdOff.g, lcdOff.b = r, g, b
    lcdRail.r, lcdRail.g, lcdRail.b = r, g, b
    local back = layouts.lcd.background
    back.r, back.g, back.b = 4 + r * 0.02, 4 + g * 0.02, 4 + b * 0.02
  end,
}

local function dress(root)
  local name = MEDIA.ScreenStyle(root:GetNW2String("MediaScreen", "")).id
  local chosen = MEDIA.LiveAccent(root)
  accent.r, accent.g, accent.b = chosen.r, chosen.g, chosen.b
  local dye = dyes[name]
  if dye then dye(accent) end
  return name, layouts[name]
end

local function barPlace(i, count, left, right, gap)
  local step = (right - left + gap) / count
  local x = math.floor(left + (i - 1) * step)
  return x, math.floor(left + i * step - gap) - x
end

local rows = {}
local function rowOf(count, gap)
  local key = count * 4096 + gap
  local row = rows[key]
  if not row then
    row = {}
    for i = 1, count do row[i], row[count + i] = barPlace(i, count, pad, W - pad, gap) end
    rows[key] = row
  end
  return row
end

local smoothWave = {}
local function drawWave(scope, color, left, right, top, bottom, l)
  local out, thickness, count = scope.wave, l.thickness, l.points
  local middle = (top + bottom) / 2
  local reach = (bottom - top - thickness) / 2
  surface.SetDrawColor(line)
  surface.DrawRect(left, math.floor(middle) - 4, right - left, 8)
  local per = points / count
  local now = RealTime()
  local tallest = scope.waveTop * 0.02 ^ (now - scope.waveTopAt)
  for i = 0, count - 1 do
    local centre = math.floor((i + 0.5) * per)
    local from, to = math.max(0, centre - per), math.min(points - 1, centre + per - 1)
    local sum = 0
    for j = from, to do sum = sum + out[j] end
    smoothWave[i] = sum / (to - from + 1)
    tallest = math.max(tallest, math.abs(smoothWave[i]))
  end
  scope.waveTop, scope.waveTopAt = tallest, now
  local gain = math.Clamp(scope.level / math.max(tallest, 0.001), 1.5, l.gain)
  local step = (right - left - thickness) / (count - 1)
  local first = left + thickness / 2
  surface.SetDrawColor(color)
  draw.NoTexture()
  local lastY
  for i = 0, count - 1 do
    local y = middle - math.Clamp(smoothWave[i] * gain, -1, 1) * reach
    smoothWave[i] = y
    if lastY then
      local dy = y - lastY
      surface.DrawTexturedRectRotated(first + (i - 0.5) * step, (lastY + y) / 2, math.sqrt(step * step + dy * dy) + 1,
        thickness, -math.deg(math.atan2(dy, step)))
    end
    lastY = y
  end
  local radius = math.floor(thickness / 2)
  surface.SetMaterial(joint)
  for i = 0, count - 1 do
    surface.DrawTexturedRect(math.floor(first + i * step) - radius, math.floor(smoothWave[i]) - radius, radius * 2,
      radius * 2)
  end
end

local function topLevel(level)
  return math.max(0, level * 2 - 1)
end

local heights = {}
local music = {
  wave = function(_, scope, color, l)
    local meterX = W - pad - l.meterWidth
    drawWave(scope, color, pad, meterX - l.meterGap, musicTop, musicBottom, l)
    drawMeterUp(topLevel(scope.level), topLevel(scope.peak), meterX, l.meterWidth, musicTop, musicBottom,
      l.segments, l.segmentGap)
  end,
  spectrum = function(_, scope, color, l)
    local spectrum = spectrumOf(scope, l.bars)
    local bars, caps = spectrum.bars, spectrum.caps
    local span = musicBottom - musicTop - l.capGap - l.capHeight
    local count = l.bars
    local row = rowOf(count, l.barGap)
    surface.SetDrawColor(color)
    for i = 1, count do
      local height = math.max(8, math.floor(bars[i] * span))
      surface.DrawRect(row[i], musicBottom - height, row[count + i], height)
    end
    surface.SetDrawColor(text)
    local capTop = musicBottom - l.capGap - l.capHeight
    for i = 1, count do
      if caps[i] > 0.02 then
        surface.DrawRect(row[i], capTop - math.floor(caps[i] * span), row[count + i], l.capHeight)
      end
    end
  end,
  mirror = function(_, scope, color, l)
    local bars = spectrumOf(scope, l.bars).bars
    local reach = l.middle - musicTop
    local count, middle, reflection = l.bars, l.middle, l.reflection
    local row = rowOf(count, l.barGap)
    surface.SetDrawColor(color.r, color.g, color.b, 255)
    for i = 1, count do
      local height = math.max(8, math.floor(bars[i] * reach))
      heights[i] = height
      surface.DrawRect(row[i], middle - height, row[count + i], height)
    end
    surface.SetDrawColor(color.r, color.g, color.b, 0.28 * 255)
    for i = 1, count do
      surface.DrawRect(row[i], middle + 8, row[count + i], math.max(4, math.floor(heights[i] * reflection)))
    end
  end,
  centered = function(_, scope, color, l)
    local bars = spectrumOf(scope, l.bars).bars
    local count, middle = l.bars * 2 - 1, (musicTop + musicBottom) / 2
    local row = rowOf(count, l.barGap)
    for i = 1, count do
      local x, width = row[i], row[count + i]
      local height = math.max(width, math.floor(bars[math.abs(i - l.bars) + 1] * (musicBottom - musicTop)))
      rounded(math.floor(width / 2), x, math.floor(middle - height / 2), width, height, color)
    end
  end,
  classic = function(_, scope, _, l)
    local spectrum = spectrumOf(scope, l.bars)
    drawSegments(spectrum.bars, spectrum.caps, musicTop, l.musicBottom, l.segments, l.segmentGap,
      l.barGap, classicSegments, classicOff, classicCap)
  end,
  headunit = function(_, scope, color, l)
    local spectrum = spectrumOf(scope, l.bars)
    drawSegments(spectrum.bars, spectrum.caps, musicTop, l.musicBottom, l.segments, l.segmentGap,
      l.barGap, color, amberOff)
  end,
  lcd = function(_, scope, color, l)
    local bars = spectrumOf(scope, l.bars).bars
    local dot, pitch = l.dot, l.dot + l.gap
    for i = 1, l.bars do
      local x = pad + (i - 1) * 3 * pitch
      local lit = math.floor(bars[i] * l.rows + 0.5)
      for row = 1, l.rows do
        local y = l.musicBottom - row * pitch + l.gap
        surface.SetDrawColor(row <= lit and color or lcdOff)
        surface.DrawRect(x, y, dot, dot)
        surface.DrawRect(x + pitch, y, dot, dot)
      end
    end
  end,
}

local knob = 30
local function placeRound(left, right, y, done, fill, rail, ink)
  local radius = progressHeight / 2
  if not done then return rounded(radius, left, y, right - left, progressHeight, rail) end
  local filled = math.max(progressHeight, math.floor((right - left) * done))
  local at = math.Clamp(left + filled - radius, left + knob, right - knob)
  surface.SetMaterial(joint)
  surface.SetDrawColor(fill.r, fill.g, fill.b, fill.a)
  surface.DrawRect(left + radius, y, at - left - radius, progressHeight)
  surface.DrawTexturedRectUV(left, y, radius, progressHeight, 0, 0, 0.5, 1)
  surface.SetDrawColor(rail.r, rail.g, rail.b, rail.a)
  surface.DrawTexturedRectUV(right - radius, y, radius, progressHeight, 0.5, 0, 1, 1)
  surface.DrawRect(at, y, right - radius - at, progressHeight)
  disc(at, y + radius, knob, ink)
end

local function placeCells(left, right, y, done, fill, rail, count, gap)
  local lit = done and math.max(1, math.floor(done * count + 0.5)) or 0
  surface.SetDrawColor(fill)
  for i = 1, count do
    if i == lit + 1 then surface.SetDrawColor(rail) end
    local x, width = barPlace(i, count, left, right, gap)
    surface.DrawRect(x, y, width, progressHeight)
  end
end

local timeTexts, timeTextCount = {}, 0
local function timeText(seconds)
  seconds = math.max(0, math.floor(seconds))
  local str = timeTexts[seconds]
  if not str then
    if timeTextCount >= 512 then timeTexts, timeTextCount = {}, 0 end
    str = MEDIA.FormatTime(seconds)
    timeTexts[seconds], timeTextCount = str, timeTextCount + 1
  end
  return str
end

local timeTall, lengthText, lengthWide
local function drawTimes(view, left, right, ink, dim, fill)
  surface.SetFont("media.dial.time")
  if not timeTall then _, timeTall = surface.GetTextSize("0:00") end
  local top = math.ceil(timeY - timeTall / 2)
  surface.SetTextColor(ink.r, ink.g, ink.b, ink.a)
  surface.SetTextPos(left, top)
  surface.DrawText(timeText(view.position))

  local timed = view.duration > 0
  local str = timed and timeText(view.duration) or MEDIA.T("LIVE")
  if str ~= lengthText then lengthText, lengthWide = str, surface.GetTextSize(str) end
  local color = timed and dim or fill
  surface.SetTextColor(color.r, color.g, color.b, color.a)
  surface.SetTextPos(math.ceil(right - lengthWide), top)
  surface.DrawText(str)
end

local function drawFull(view, scope, name)
  local l, palette = layouts[name], inks[name] or plain
  local ink, dim, rail = palette.ink or text, palette.dim or muted, palette.rail or track
  local live = view.playing and not view.paused or view.pulse
  local fill = live and (palette.ink or accent) or dim
  local left, right, step = pad, W - pad
  if palette.dots then right, step = pad + l.columns * l.cell, l.cell end

  local words, color = view.title, ink
  if view.status == "ERROR" then
    words, color = MEDIA.T(view.status), palette.alarm or bad
  elseif not view.playing and not view.pulse then
    words, color = MEDIA.T(view.status), dim
  end
  local alpha = view.pulse and pulse() or 255
  drawLine(view, words, "media.dial.title", left, right, titleY, faded(color, alpha), l.centered, step)

  music[name](view, scope, fill, l)

  local y = l.progressY or progressY
  local done = view.playing and view.duration > 0 and math.Clamp(view.position / view.duration, 0, 1)
  if l.cells then
    placeCells(left, right, y, done, fill, rail, l.cells, l.cellGap)
  else
    placeRound(left, right, y, done, fill, rail, ink)
  end
  if view.playing then drawTimes(view, left, right, ink, dim, fill) end
end

local function drawGlance(view, scope, name)
  local palette = inks[name] or plain
  local live = view.playing and not view.paused or view.pulse
  local fill = live and (palette.ink or accent) or palette.dim or muted

  local alarm = view.status == "ERROR" and (palette.alarm or bad) or nil
  local bars = spectrumOf(scope, glanceBars).bars
  local color = alarm or fill
  surface.SetDrawColor(color.r, color.g, color.b, view.pulse and not alarm and color.a * pulse() / 255 or color.a)
  for i = 1, glanceBars do
    local x, width = barPlace(i, glanceBars, pad, W - pad, glanceGap)
    local height = math.max(40, math.floor(bars[i] * (glanceBottom - glanceTop)))
    surface.DrawRect(x, glanceBottom - height, width, height)
  end
  surface.SetDrawColor(alarm or palette.rail or track)
  surface.DrawRect(pad, glanceProgressY, W - pad * 2, glanceProgressHeight)
  if view.playing and view.duration > 0 then
    local done = math.Clamp(view.position / view.duration, 0, 1)
    surface.SetDrawColor(fill)
    surface.DrawRect(pad, glanceProgressY, math.max(glanceProgressHeight, math.floor((W - pad * 2) * done)),
      glanceProgressHeight)
  end
end

local titleFoot = Vector(origin.x, origin.y, origin.z - titleSize * scale)
local function askPixels(ent)
  local top, foot = ent:LocalToWorld(origin):ToScreen(), ent:LocalToWorld(titleFoot):ToScreen()
  return math.sqrt((top.x - foot.x) ^ 2 + (top.y - foot.y) ^ 2)
end

local sizeStep = 0.05
local function titlePixels(ent, scope, eye, range)
  local now = RealTime()
  local at = scope.sizeEye
  if not at or now >= scope.sizeTill or at:DistToSqr(eye) > range * range * 0.01 then
    if at then at:Set(eye) else scope.sizeEye = Vector(eye) end
    scope.sizeTill = now + sizeStep
    scope.sizeBy = askPixels(ent) * range
  end
  return scope.sizeBy / math.max(range, 1)
end

local pullDepth, nearPlane = 0.1, 3
local function pullScreen(range)
  render.DepthRange(0, 1 - nearPlane * pullDepth / math.max(range * range, 64))
end

local edgeWidth = math.Round(0.15 / scale)
local cornerTexture = surface.GetTextureID("gui/corner512")

local function topRounded(radius, x, y, w, h, color)
  surface.SetDrawColor(color.r, color.g, color.b, color.a)
  surface.DrawRect(x + radius, y, w - radius * 2, radius)
  surface.DrawRect(x, y + radius, w, h - radius)
  surface.SetTexture(cornerTexture)
  surface.DrawTexturedRectUV(x, y, radius, radius, 0, 0, 1, 1)
  surface.DrawTexturedRectUV(x + w - radius, y, radius, radius, 1, 0, 0, 1)
end

local function drawPanel(back)
  topRounded(cornerRadius, 0, 0, W, H, MEDIA.EdgeColor)
  topRounded(cornerRadius - edgeWidth, edgeWidth, edgeWidth, W - edgeWidth * 2, H - edgeWidth * 2, back)
end

local function drawBlank(ent, back, range)
  pullScreen(range)
  cam.Start3D2D(ent:LocalToWorld(origin), ent:LocalToWorldAngles(facing), scale)
    drawPanel(back)
  cam.End3D2D()
  render.DepthRange(0, 1)
end

local function drawNear(ent, view, scope, name, glance, range)
  local back = view.back
  local corner, angles = ent:LocalToWorld(origin), ent:LocalToWorldAngles(facing)
  clipAcross = angles:Forward()
  clipFrom, clipScale = clipAcross:Dot(corner), scale
  pullScreen(range)
  cam.Start3D2D(corner, angles, scale)
    drawPanel(back)
    if glance < 0.5 then
      drawFull(view, scope, name)
    else
      drawGlance(view, scope, name)
    end
    local cover = 1 - math.abs(glance * 2 - 1)
    if cover > 0 then
      surface.SetAlphaMultiplier(cover)
      drawPanel(back)
      surface.SetAlphaMultiplier(1)
    end
  cam.End3D2D()
  render.DepthRange(0, 1)
end

local rimAt = Vector(rimDepth, 0, 0)

function MEDIA.DrawRadio(ent)
  local forward = ent:GetForward()
  local behind = -forward
  local wasClipping = render.EnableClipping(true)
  render.PushCustomClipPlane(behind, behind:Dot(ent:LocalToWorld(rimAt)))
  render.CullMode(MATERIAL_CULLMODE_CW)
  ent:DrawModel()
  render.CullMode(MATERIAL_CULLMODE_CCW)
  ent:DrawModel()
  render.PopCustomClipPlane()
  render.EnableClipping(wasClipping)

  local eye = EyePos()
  local pos = ent:GetPos()
  local distance = eye:DistToSqr(pos)
  local near = distance <= drawRange ^ 2 and (eye - pos):Dot(forward) > 0
  local root = MEDIA.Root(ent)
  local name, layout = dress(root)
  local back = layout.background or background
  local range = math.sqrt(distance)
  if not near then
    MEDIA.Unexposed(drawBlank, ent, back, range)
    return
  end

  local scope = scopeOf(ent)
  local view = readout(root, scope)
  local glance = math.Clamp((glanceFrom - titlePixels(ent, scope, eye, range)) / (glanceFrom - glanceTo), 0, 1)
  view.back, view.screen = back, name
  view.runs = scope.runs
  local now = RealTime()
  local full = glance < 0.5
  local since = now - (full and scope.fullAt or scope.glanceAt)
  if since >= analysisStep then
    local again = scope.fullAt == now or scope.glanceAt == now
    if full then scope.fullAt = now else scope.glanceAt = now end
    update(scope, ent, layout.wave and full, full and layout.bars or glanceBars, again, math.min(since, 0.1))
  end

  MEDIA.Unexposed(drawNear, ent, view, scope, name, glance, range)
end

