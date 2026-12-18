-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_ui.lua
local UI = {}
MEDIA.UI = UI

local scale = 1
local function S(px) return math.Round(px * scale) end

local function rescale()
  scale = math.Clamp(math.min(ScrW() / 1920, ScrH() / 1080), 0.7, 3)
end

local function alpha(color, a) return Color(color.r, color.g, color.b, a) end
local function mix(a, b, t)
  return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a, b.a))
end




local function decode(v)
  v = v / 255
  return v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
end
local function lift(lin) return math.Clamp(255 * lin ^ (1 / 2.2), 0, 255) end
local function screen(c) return Color(lift(decode(c.r)), lift(decode(c.g)), lift(decode(c.b)), c.a) end



local function wash(color, a, under)
  local t = a / 255
  local want, base, need = {}, {}, 0
  for i, k in ipairs({ "r", "g", "b" }) do
    want[i] = decode(Lerp(t, under[k], color[k]))
    base[i] = decode(under[k])
    if want[i] > base[i] then need = math.max(need, (want[i] - base[i]) / (1 - base[i]))
    elseif want[i] < base[i] then need = math.max(need, (base[i] - want[i]) / base[i]) end
  end
  if need <= 0 then return Color(0, 0, 0, 0) end
  local out = {}
  for i = 1, 3 do out[i] = lift((want[i] - (1 - need) * base[i]) / need) end
  return Color(out[1], out[2], out[3], math.Round(255 * need))
end


local C = {
  bg = Color(14, 14, 15, 251),
  s1 = Color(23, 23, 25),
  s2 = Color(32, 32, 35),
  s3 = Color(43, 43, 47),
  s4 = Color(56, 56, 61),
  line = Color(36, 36, 39),
  lineStrong = Color(60, 60, 66),
  bright = Color(255, 255, 255),
  text = Color(236, 236, 238),
  text2 = Color(198, 199, 204),
  muted = Color(146, 148, 155),
  faint = Color(106, 108, 115),
  red = Color(255, 99, 99),
}

local pane = C.s1
C.redBg = wash(C.red, 33, pane)
for k, c in pairs(C) do
  if not k:find("Bg") then C[k] = screen(c) end
end



local function setAccent(color)
  local base = Color(color.r, color.g, color.b)
  local function put(key, c)
    local t = C[key]
    if t then t.r, t.g, t.b, t.a = c.r, c.g, c.b, c.a else C[key] = c end
  end
  local light = 0.2126 * decode(base.r) + 0.7152 * decode(base.g) + 0.0722 * decode(base.b) > 0.179
  put("accent", screen(base))
  put("onAccent", screen(light and Color(20, 15, 10) or Color(255, 255, 255)))
  put("accentBg", wash(base, 33, pane))
  put("accentBgHover", wash(base, 43, pane))
  put("accentBorder", wash(base, 115, pane))
  put("accentText", screen(mix(base, Color(255, 255, 255), 0.22)))
  put("accentHover", screen(mix(base, Color(255, 255, 255), 0.12)))
  put("accentPress", screen(mix(base, Color(0, 0, 0), 0.14)))
end
setAccent(Color(255, 143, 31))

C.card, C.well, C.slot, C.field, C.btnSoft = C.s1, C.s2, C.s2, C.s2, C.s2
C.hover, C.selected, C.ghostLine = C.s3, C.s3, C.s4
C.border, C.borderStrong, C.fieldLine, C.btnLine = C.line, C.lineStrong, C.line, C.line
C.ghostHover, C.dim, C.accentFill = C.s2, C.muted, C.accentBg




local FONT_SCALE = system.IsLinux() and 1.29 or 1.2








local LIGHTEN = system.IsLinux() and 100 or 0
local WEIGHTS = {}
for w = 400, 800, 50 do WEIGHTS[#WEIGHTS + 1] = w end
local families = {}
local function probeWidth(family)
  local name = "media.ui.probe." .. family
  surface.CreateFont(name, { font = family, size = 40, weight = 400, extended = true })
  surface.SetFont(name)
  return (surface.GetTextSize("Hamburgefonstiv 0123"))
end
local missingWidth = probeWidth("media.no.such.font")
local function family(weight)
  local best = WEIGHTS[1]
  for _, w in ipairs(WEIGHTS) do if math.abs(w - weight) < math.abs(best - weight) then best = w end end
  if families[best] == nil then
    local name = "MediaRoboto" .. best .. (system.IsLinux() and ".ttf" or "")
    families[best] = probeWidth(name) ~= missingWidth and name or false
  end
  return families[best] or MEDIA.Font
end



local PROBE = "Hamburgefonstiv 0123:45"
local stepWidths = {}
local function stepWidth(fam, weight, px)
  local key = fam .. "." .. weight .. "." .. px
  if not stepWidths[key] then
    local name = "media.ui.step." .. key
    surface.CreateFont(name, { font = fam, size = px, weight = weight, extended = true })
    surface.SetFont(name)
    stepWidths[key] = surface.GetTextSize(PROBE)
  end
  return stepWidths[key]
end

local fonts, fontPx = {}, {}
local function font(size, weight)
  weight = weight or 500
  local px = S(size * FONT_SCALE)
  local key = size .. "." .. weight .. "." .. px
  if not fonts[key] then
    local name = "media.ui." .. key

    local fam = family(weight - LIGHTEN)
    local faceWeight = fam == MEDIA.Font and weight or 400
    local exact = size * FONT_SCALE * scale
    if px > 1 and stepWidth(fam, faceWeight, px) <= stepWidth(fam, faceWeight, px - 1)
      and px + 1 - exact < exact - (px - 1) then px = px + 1 end
    surface.CreateFont(name, { font = fam, size = px, weight = faceWeight, extended = true })
    fonts[key] = name
    fontPx[name] = px
  end
  return fonts[key]
end

local SHAPE_FLAGS = "smooth mips"
local discMaterial = Material("rp_media/shapes/disc.png", SHAPE_FLAGS)
local ringMaterial = Material("rp_media/shapes/ring.png", SHAPE_FLAGS)
local arcMaterial = Material("rp_media/shapes/arc.png", SHAPE_FLAGS)




local DISC_MAX, DISCS_WIDE = 96, 1024
local discCells = {}
do
  local x, y, row = 0, 0, 0
  for d = 1, DISC_MAX do
    local cell = d + 2
    if x + cell > DISCS_WIDE then x, y, row = 0, y + row, 0 end
    discCells[d] = { x + 1, y + 1 }
    x, row = x + cell, math.max(row, cell)
  end
end
local discsMaterial = Material("rp_media/shapes/discs.png")
local discsW, discsH = discsMaterial:Width(), discsMaterial:Height()


local function discPart(d, x, y, u, v, w, h)
  local cell = discCells[d]
  local u0, v0 = cell[1] + u, cell[2] + v
  surface.SetMaterial(discsMaterial)
  surface.DrawTexturedRectUV(x, y, w, h, u0 / discsW, v0 / discsH, (u0 + w) / discsW, (v0 + h) / discsH)
end



local function corner(round, x, y, r, u, v, scaled)
  if round == false then
    draw.NoTexture()
    surface.DrawRect(x, y, r, r)
  elseif not scaled and r * 2 <= DISC_MAX and r % 1 == 0 then
    discPart(r * 2, x, y, u * r * 2, v * r * 2, r, r)
  else
    surface.SetMaterial(discMaterial)
    surface.DrawTexturedRectUV(x, y, r, r, u, v, u + 0.5, v + 0.5)
  end
end

local function drawRoundedBox(scaled, r, x, y, w, h, color, tl, tr, bl, br)
  if w <= 0 or h <= 0 then return end
  -- [fastrp] UI.radiusScale = 0 — квадратные углы под скин badmin (cl_fastrp.lua)
  r = math.min(math.floor(r * (UI.radiusScale or 1)), math.floor(math.min(w, h) / 2))
  draw.NoTexture()
  surface.SetDrawColor(color)
  if r <= 0 then
    surface.DrawRect(x, y, w, h)
    return
  end
  surface.DrawRect(x + r, y, w - r * 2, h)
  surface.DrawRect(x, y + r, r, h - r * 2)
  surface.DrawRect(x + w - r, y + r, r, h - r * 2)
  corner(tl, x, y, r, 0, 0, scaled)
  corner(tr, x + w - r, y, r, 0.5, 0, scaled)
  corner(bl, x, y + h - r, r, 0, 0.5, scaled)
  corner(br, x + w - r, y + h - r, r, 0.5, 0.5, scaled)
end

local function roundedBox(...) drawRoundedBox(false, ...) end
local function scaledRoundedBox(...) drawRoundedBox(true, ...) end

local function box(r, x, y, w, h, fill, line)
  if line then
    roundedBox(r, x, y, w, h, line)
    roundedBox(math.max(r - 1, 0), x + 1, y + 1, w - 2, h - 2, fill)
  elseif fill then
    roundedBox(r, x, y, w, h, fill)
  end
end

local function circle(x, y, r, color)
  local d = math.Round(r * 2)
  if d <= 0 then return end
  surface.SetDrawColor(color)
  local left, top = math.Round(x - d / 2), math.Round(y - d / 2)
  if d <= DISC_MAX then
    discPart(d, left, top, 0, 0, d, d)
  else
    surface.SetMaterial(discMaterial)
    surface.DrawTexturedRect(left, top, d, d)
  end
end

local function spinner(x, y, r, color)
  if r <= 0 then return end
  surface.SetMaterial(ringMaterial)
  surface.SetDrawColor(color.r, color.g, color.b, color.a * 0.2)
  surface.DrawTexturedRect(x - r, y - r, r * 2, r * 2)
  local head = RealTime() * 360 * 1.5 % 360
  surface.SetMaterial(arcMaterial)
  surface.SetDrawColor(color)
  surface.DrawTexturedRectRotated(x, y, r * 2, r * 2, -head)
end

local function approach(panel, key, target, seconds)
  local value = panel[key] or 0
  value = value + (target - value) * (1 - math.exp(-RealFrameTime() * 4.6 / (seconds or 0.12)))
  if math.abs(target - value) < 0.005 then value = target end
  panel[key] = value
  return value
end



local eqPeriod, eqDelay, eqRest = { 0.87, 0.67, 1.08 }, { 0, 0.2, 0.5 }, { 0.35, 0.6, 0.45 }
local function eqBars(x, y, _, moving, color, panel)
  local bw, gap, full = S(3), S(2), S(12)
  local left = math.Round(x - (bw * 3 + gap * 2) / 2)
  local bottom = math.Round(y + full / 2)
  local m = panel and approach(panel, "eqMoveT", moving and 1 or 0, 0.2)
  for i = 1, 3 do
    local swing = 0.25 + 0.75 * (0.5 - 0.5 * math.cos(math.pi * (RealTime() + eqDelay[i]) / eqPeriod[i]))
    local k
    if m then k = Lerp(m, eqRest[i], swing) else k = moving and swing or eqRest[i] end
    local bh = math.max(bw, math.Round(full * k))
    box(math.floor(bw / 2), left + (i - 1) * (bw + gap), bottom - bh, bw, bh, color)
  end
end

local ICON_COLUMNS, ICON_GUTTER = 8, 2
local iconIndex, iconAtlases = {}, {}
for i, name in ipairs(MEDIA.Icons) do iconIndex[name] = i - 1 end

local function iconAtlas(size)
  local atlas = iconAtlases[size]
  if not atlas then
    local material = Material("rp_media/icons/" .. size .. ".png")
    atlas = { material = material, w = material:Width(), h = material:Height() }
    iconAtlases[size] = atlas
  end
  return atlas
end

local function nearestIconSize(s)
  local best = MEDIA.IconSizes[1]
  for _, size in ipairs(MEDIA.IconSizes) do
    if math.abs(size - s) < math.abs(best - s) then best = size end
  end
  return best
end


local function drawIcon(name, x, y, s, color)
  local size = nearestIconSize(s / 0.8)
  local atlas = iconAtlas(size)
  local index, cell = iconIndex[name], size + ICON_GUTTER * 2
  local u = (index % ICON_COLUMNS) * cell + ICON_GUTTER
  local v = math.floor(index / ICON_COLUMNS) * cell + ICON_GUTTER
  surface.SetMaterial(atlas.material)
  surface.SetDrawColor(color)
  surface.DrawTexturedRectUV(math.Round(x - size / 2), math.Round(y - size / 2), size, size,
    u / atlas.w, v / atlas.h, (u + size) / atlas.w, (v + size) / atlas.h)
end

local clean = MEDIA.Clean

local function fit(text, fontName, w)
  text = clean(text)
  if text == "" then return "" end
  surface.SetFont(fontName)
  if surface.GetTextSize(text) <= w then return text end
  local chars = {}
  local valid = pcall(function()
    for _, code in utf8.codes(text) do chars[#chars + 1] = utf8.char(code) end
  end)
  if not valid then chars = string.ToTable(text) end
  local lo, hi = 0, #chars
  while lo < hi do
    local mid = math.ceil((lo + hi) / 2)
    if surface.GetTextSize(table.concat(chars, "", 1, mid) .. "…") <= w then lo = mid else hi = mid - 1 end
  end
  return string.TrimRight(table.concat(chars, "", 1, lo)) .. "…"
end

local function textWidth(text, fontName)
  surface.SetFont(fontName)
  return (surface.GetTextSize(text))
end


local function chars(text)
  local list = {}
  local valid = pcall(function()
    for _, code in utf8.codes(text) do list[#list + 1] = utf8.char(code) end
  end)
  if not valid then list = string.ToTable(text) end
  return list
end

local function trackedWidth(text, fontName, em)
  text = tostring(text or "")
  if text == "" then return 0 end
  local list = chars(text)
  return textWidth(text, fontName) + (#list - 1) * (fontPx[fontName] or 0) * em
end

local function trackedText(text, fontName, x, y, color, em, alignX, alignY)
  text = tostring(text or "")
  if text == "" then return 0 end
  local w = trackedWidth(text, fontName, em)
  if alignX == TEXT_ALIGN_CENTER then x = x - w / 2 elseif alignX == TEXT_ALIGN_RIGHT then x = x - w end
  local gap = (fontPx[fontName] or 0) * em
  surface.SetFont(fontName)
  for _, ch in ipairs(chars(text)) do
    draw.SimpleText(ch, fontName, math.Round(x), y, color, TEXT_ALIGN_LEFT, alignY or TEXT_ALIGN_TOP)
    x = x + surface.GetTextSize(ch) + gap
  end
  return w
end

local function entrance(since, seconds)
  local t = math.Clamp((RealTime() - since) / seconds, 0, 1)
  return 1 - (1 - t) ^ 4, t >= 1
end

local SPIN_AFTER = 0.12

local function waitingOn(panel)
  local id = panel.pendingId
  return id and UI.pendingOf and UI.pendingOf(id) or nil
end

local function busyAmount(panel)
  local waiting = waitingOn(panel)
  return approach(panel, "busyT", waiting and RealTime() - waiting.at > SPIN_AFTER and 1 or 0, 0.1)
end

local function plain(parent, class)
  local p = vgui.Create(class or "DPanel", parent)
  p.Paint = nil
  return p
end

local Tip = {}
function Tip:Init() self:SetFont(font(12, 500)) end
function Tip:UpdateColours() return self:SetTextStyleColor(C.text) end
function Tip:PerformLayout()
  local w, h = self:GetContentSize()
  self:SetSize(w + S(20), h + S(12))
  self:SetContentAlignment(5)
end
function Tip:Paint(w, h)
  local target = self.TargetPanel

  if not IsValid(target) or not target:IsVisible() or self:GetText() == "" then return self:Close() end
  self:PositionTooltip()
  box(S(8), 0, 0, w, h, C.s4)
end
vgui.Register("media.Tooltip", Tip, "DTooltip")

local function styledTips(panel)
  panel:SetTooltipPanelOverride("media.Tooltip")
  return panel
end

local function Button(parent, opts)
  local b = styledTips(vgui.Create("DButton", parent))
  b:SetText("")
  b.label, b.icon, b.variant = opts.label, opts.icon, opts.variant or "soft"
  b.size = opts.size or 14
  b.DoClick = function(self)
    if not self:IsEnabled() or waitingOn(self) or RealTime() - (self.clickedAt or 0) < 0.3 then return end
    self.clickedAt = RealTime()
    opts.onClick(self)
  end
  b:SetTall(S(opts.height or 40))

  b.Fit = function(self)
    local labelW = 0
    for _, label in ipairs(opts.labels or { self.label }) do
      labelW = math.max(labelW, textWidth(label, font(self.size, 600)))
    end
    local w = labelW
    if self.icon then w = w + S(self.size + 1) + (self.label and S(8) or 0) end
    if opts.chevron then w = w + S(18) end
    self:SetWide(opts.width and S(opts.width) or w + S(self.label and 28 or 20))
  end
  b.SetLabel = function(self, text) self.label = text self:Fit() end
  b:Fit()

  b.Paint = function(self, w, h)
    local waiting = waitingOn(self)
    local enabled = self:IsEnabled()
    local live = enabled and not waiting
    self:SetCursor(live and "hand" or "arrow")
    local busy = busyAmount(self)
    local hover = approach(self, "hoverT", live and (self:IsHovered() or self.active or IsValid(self.menu)) and 1 or 0)
    local down = live and self:IsDown()
    local press = approach(self, "pressT", down and 1 or 0, down and 0.05 or 0.14)
    local confirm = approach(self, "confirmT",
      opts.confirm and self.confirmedAt and RealTime() - self.confirmedAt < 1.2 and 1 or 0, 0.12)
    local i = math.Round(S(1.5) * press)
    local fw, fh = w - i * 2, h - i * 2
    local radius = opts.radius and S(opts.radius) or opts.round and math.floor(fh / 2) or S(self.variant == "icon" and 8 or 10)
    local function face(fill, line) box(radius, i, i, fw, fh, fill, line) end
    local fg = C.text
    local baseAlpha = surface.GetAlphaMultiplier()
    surface.SetAlphaMultiplier(baseAlpha * (enabled and 1 - 0.35 * busy or 0.4))

    if self.variant == "primary" then
      face(press > 0 and mix(mix(C.accent, C.accentHover, hover), C.accentPress, press) or mix(C.accent, C.accentHover, hover))
      fg = C.onAccent
    elseif self.variant == "soft" then
      face(mix(mix(C.s2, C.s3, hover), C.s4, press))
      fg = self.active and C.accentText or opts.lit and opts.lit(self) and C.accent
        or opts.quiet and mix(C.muted, C.text, hover) or C.text
    elseif self.variant == "ghost" then
      if self.active then
        face(C.accentBg)
        fg = C.accentText
      else
        local lit = math.max(hover, press)
        if lit > 0 then face(alpha(mix(C.s2, C.s3, press), 255 * lit)) end
        fg = mix(C.muted, C.text, lit)
      end
    elseif self.variant == "danger" then
      local lit = math.max(hover, press)
      if lit > 0 then face(alpha(C.redBg, C.redBg.a * lit)) end
      fg = mix(C.muted, C.red, lit)
    elseif self.variant == "icon" then
      local lit = math.max(hover, press)
      if lit > 0 then face(alpha(mix(C.s3, C.s4, press), 255 * lit)) end
      fg = opts.lit and opts.lit(self) and C.accent or mix(C.muted, C.text, lit)
    end

    local iconSize = S(self.size + 1)
    local labelW = self.label and textWidth(self.label, font(self.size, 600)) or 0
    local contentW = labelW + (self.icon and iconSize + (self.label and S(8) or 0) or 0)
    local x = opts.chevron and S(12) or math.floor((w - contentW) / 2)
    if opts.chevron then
      local t = approach(self, "openT", IsValid(self.menu) and 1 or 0, 0.14)
      local cx, cy, color = w - S(17), h / 2, mix(C.faint, C.muted, hover)
      local shown = surface.GetAlphaMultiplier()
      surface.SetAlphaMultiplier(shown * (1 - t))
      drawIcon("down", cx, cy, S(10), color)
      surface.SetAlphaMultiplier(shown * t)
      drawIcon("up", cx, cy, S(10), color)
      surface.SetAlphaMultiplier(shown)
    end
    if self.icon then
      local cx, cy = x + iconSize / 2, h / 2
      local shown = surface.GetAlphaMultiplier()
      if busy < 1 and confirm < 1 then
        surface.SetAlphaMultiplier(shown * (1 - busy) * (1 - confirm))
        drawIcon(self.icon, cx, cy, iconSize, fg)
      end
      if confirm > 0 then
        surface.SetAlphaMultiplier(shown * (1 - busy) * confirm)
        drawIcon("check", cx, cy, iconSize, self.variant == "primary" and C.onAccent or C.accent)
      end
      if busy > 0 then
        surface.SetAlphaMultiplier(shown * busy)
        spinner(cx, cy, iconSize * 0.36, fg)
      end
      surface.SetAlphaMultiplier(shown)
      if self.badge then


        local size, ring = S(15), S(2)
        local wide = #self.badge > 1
        local bw = wide and math.max(size, textWidth(self.badge, font(9, 800)) + S(8) + ring * 2) or size
        local bx = wide and math.max(0, w - bw) or w - S(1) - size
        roundedBox(S(6), bx, 0, bw, size, C.s1)
        roundedBox(S(4), bx + ring, ring, bw - ring * 2, size - ring * 2, C.accent)
        draw.SimpleText(self.badge, font(9, 800), bx + bw / 2, size / 2, C.onAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      end
      x = x + iconSize + (self.label and S(8) or 0)
    end
    if self.label then
      local f = font(self.size, 600)
      if opts.chevron and self.prefix then
        local pf = font(self.size, 500)
        draw.SimpleText(self.prefix, pf, x, h / 2, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + textWidth(self.prefix, pf)
      end
      local text = opts.chevron and fit(self.label, f, w - x - S(30)) or self.label
      draw.SimpleText(text, f, x, h / 2, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    surface.SetAlphaMultiplier(baseAlpha)
  end
  return b
end


local function gridCells(m, options, selected, columns)
  local cellW, cellH, gap = S(200), S(56), S(4)
  local rows = math.ceil(#options / columns)
  local panel = vgui.Create("DPanel")
  panel:SetSize(columns * cellW + (columns - 1) * gap, rows * cellH + (rows - 1) * gap + S(4))
  panel.Paint = nil
  for i, option in ipairs(options) do
    local cell = styledTips(vgui.Create("DButton", panel))
    cell:SetText("")
    cell:SetSize(cellW, cellH)
    cell:SetPos(S(4) + ((i - 1) % columns) * (cellW + gap), S(4) + math.floor((i - 1) / columns) * (cellH + gap))
    if option.tip then cell:SetTooltip(option.tip) end
    local isSelected = option.id ~= nil and option.id == selected
    cell.DoClick = function()
      CloseDermaMenus()
      if option.onClick then option.onClick() end
    end
    cell.Paint = function(self, w, h)
      self:SetCursor("hand")
      local hover = approach(self, "hoverT", self:IsHovered() and 1 or 0, 0.08)
      if isSelected then
        box(S(8), 0, 0, w, h, C.accentBg)
      elseif hover > 0 then
        box(S(8), 0, 0, w, h, alpha(self:IsDown() and C.s4 or C.s3, 255 * hover))
      end
      if option.icon then drawIcon(option.icon, S(24), h / 2, S(15), isSelected and C.accent or mix(C.muted, C.text, hover)) end
      local x = S(46)
      local room = w - x - S(10)
      local lf, sf = font(13, 600), font(12, 500)
      draw.SimpleText(fit(option.label, lf, room), lf, x, h / 2 - S(8), isSelected and C.accentText or mix(C.text, C.bright, hover),
        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
      draw.SimpleText(fit(option.sub or "", sf, room), sf, x, h / 2 + S(9), isSelected and C.accentText or C.muted,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
  end
  panel:SetWide(panel:GetWide() + S(8))
  m:AddPanel(panel)
  m:SetMinimumWidth(panel:GetWide())
end

local function popup(options, selected, anchor, grid)
  local m = DermaMenu()
  m:SetMinimumWidth(anchor and math.max(anchor:GetWide(), S(180)) or S(200))
  m.Paint = function(_, w, h) box(S(12), 0, 0, w, h, C.s2, C.lineStrong) end
  m:DockPadding(S(4), S(4), S(4), S(4))
  if grid then gridCells(m, options, selected, grid) end
  for _, option in ipairs(grid and {} or options) do
    local o = m:AddOption(option.label, option.onClick)
    local isSelected = option.id ~= nil and option.id == selected
    o:SetFont(font(13, isSelected and 600 or 500))
    o:SetTextInset(option.swatch and S(36) or S(14), 0)
    if option.tip then styledTips(o):SetTooltip(option.tip) end
    o.PerformLayout = function(self)
      self:SizeToContents()
      self:SetSize(math.max(self:GetParent():GetWide(), self:GetWide() + S(48)), S(34))
    end
    o.Paint = function(self, w, h)
      local hover = approach(self, "hoverT", self:IsHovered() and 1 or 0, 0.08)
      local fill = self:IsDown() and C.s4 or C.s3
      if hover > 0 then box(S(8), S(4), 0, w - S(8), h, alpha(fill, 255 * hover)) end
      self:SetTextColor((isSelected or self:IsHovered()) and C.bright or C.text2)
      if option.swatch then roundedBox(S(4), S(14), math.floor((h - S(12)) / 2), S(12), S(12), option.swatch) end
      if isSelected then
        drawIcon("check", w - S(21), h / 2, S(12), C.accent)
      end
    end
  end
  m:SetMaxHeight(grid and ScrH() - S(16) or math.min(S(34) * 8 + S(8), ScrH() - S(16)))
  local bar = m:GetVBar()
  bar:SetWide(S(8))
  bar:SetHideButtons(true)
  bar.Paint = nil
  bar.btnGrip.Paint = function(_, w, h) box(S(3), S(2), S(4), w - S(4), h - S(8), C.ghostLine) end
  m:Open()

  local dir = 1
  if anchor then
    local ax, ay = anchor:LocalToScreen(0, 0)
    local x = math.Clamp(ax, S(8), ScrW() - m:GetWide() - S(8))
    local y = ay + anchor:GetTall() + S(6)
    if y + m:GetTall() > ScrH() - S(8) then y, dir = math.max(S(8), ay - m:GetTall() - S(6)), -1 end
    m:SetPos(x, y)
    anchor.menu = m
    anchor.menuFrame = FrameNumber()
    local basePaint = m.Paint
    m.Paint = function(self, w, h)
      if IsValid(anchor) then anchor.menuFrame = FrameNumber() end
      return basePaint(self, w, h)
    end
  end

  local openedAt, finalY, baseThink = RealTime(), m:GetY(), m.Think
  m:SetAlpha(0)
  m.Think = function(self)
    if baseThink then baseThink(self) end
    local eased, done = entrance(openedAt, 0.16)
    self:SetAlpha(255 * eased)
    self:SetY(finalY - dir * math.Round(S(6) * (1 - eased)))
    if done then self.Think = baseThink end
  end
  return m
end

local function Dropdown(parent, opts)
  local d
  d = Button(parent, {
    label = "", icon = opts.icon, chevron = true, width = opts.width, height = opts.height or 36, size = opts.size or 13,
    onClick = function(self)
      if self.wasOpen then self.wasOpen = false return end
      local options = {}
      for _, option in ipairs(opts.options) do
        options[#options + 1] = { id = option.id, label = MEDIA.T(option.label), tip = option.tip and MEDIA.T(option.tip), onClick = function()
          if option.id == d.selected then return end
          d:Select(option.id)
          opts.onChange(option.id)
        end }
      end
      popup(options, d.selected, self)
    end,
  })
  local basePressed = d.OnMousePressed
  d.OnMousePressed = function(self, code)
    self.wasOpen = IsValid(self.menu) or FrameNumber() - (self.menuFrame or -10) <= 1
    basePressed(self, code)
  end
  d.Select = function(self, id)
    for _, option in ipairs(opts.options) do
      if option.id == id then
        self.selected = id
        self.prefix = opts.prefix
        self:SetLabel(MEDIA.T(option.label))
      end
    end
  end
  d:Select(opts.selected or opts.options[1].id)
  return d
end




local function Slider(parent, opts)
  local p = styledTips(plain(parent))
  local inline = opts.inline
  p:SetTall(S(inline and 24 or 46))
  p.value, p.lit = opts.min, true

  local track = vgui.Create("DPanel", p)
  track:NoClipping(true)
  local rail = S(8)

  local function valueAt(x)
    local t = math.Clamp((x - rail) / math.max(1, track:GetWide() - rail * 2), 0, 1)
    local value = opts.min + t * (opts.max - opts.min)
    return math.Round(value / opts.step) * opts.step
  end
  local function set(value)
    if value == p.value then return end
    p.value = value
    if opts.onInput then opts.onInput(value) end
  end

  track.OnMousePressed = function(self, code)
    if code ~= MOUSE_LEFT then return end
    self.dragging = true
    self:MouseCapture(true)
    local cx = self:CursorPos()
    local t = (p.value - opts.min) / (opts.max - opts.min)
    local knobX = rail + (self:GetWide() - rail * 2) * t
    if math.abs(cx - knobX) <= S(9) then
      self.grabOffset = cx - knobX
    else
      self.grabOffset = 0
      set(valueAt(cx))
    end
  end
  local function release(self)
    if not self.dragging then return end
    self.dragging = false
    self:MouseCapture(false)
    if opts.onCommit then opts.onCommit(p.value) end
  end
  track.OnMouseReleased = release
  track.Think = function(self)
    if not self.dragging then return end
    if not input.IsMouseDown(MOUSE_LEFT) then return release(self) end
    set(valueAt(self:CursorPos() - (self.grabOffset or 0)))
  end
  track.Paint = function(self, w, h)
    self:SetCursor("hand")
    local grow = approach(self, "growT", self.dragging and 1.15 or self:IsHovered() and 1.08 or 1, 0.12)
    local on = approach(self, "onT", p.lit and 1 or 0, 0.15)
    local t = math.Clamp((p.value - opts.min) / (opts.max - opts.min), 0, 1)
    local x0, x1 = rail, w - rail
    local by, bh = math.Round(h / 2 - S(2)), S(4)
    local knobX = x0 + (x1 - x0) * t
    box(S(2), x0 - rail, by, w, bh, C.s3)
    box(S(2), x0 - rail, by, math.Round(knobX - x0 + rail), bh, mix(C.faint, C.accent, on))
    circle(knobX, h / 2, S(8) * grow, mix(C.muted, C.bright, on))
  end

  p.Paint = function(_, w, h)
    if inline then
      if opts.labelled then
        draw.SimpleText(opts.label, font(13, 500), 0, h / 2, C.text2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
      elseif opts.icon then
        drawIcon(opts.icon, S(8), h / 2, S(13), C.muted)
      end
      draw.SimpleText(opts.format(p.value), font(12, 600), w, h / 2, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
      return
    end
    draw.SimpleText(opts.label, font(13, 500), 0, S(9), C.text2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(opts.format(p.value), font(12, 600), w, S(9), C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
  end
  p.PerformLayout = function(_, w, h)
    if inline then
      local left = opts.labelled and textWidth(opts.label, font(13, 500)) + S(10) or opts.icon and S(22) or 0
      local valueW = math.max(S(opts.valueWidth or 36), textWidth(opts.format(opts.max), font(12, 600)))
      track:SetPos(left, 0)
      track:SetSize(w - left - valueW - S(6), h)
    else
      track:SetPos(0, h - S(24))
      track:SetSize(w, S(24))
    end
  end

  p.SetValue = function(_, value) if not track.dragging then p.value = value end end
  p.SetLit = function(_, lit) p.lit = lit end
  p.IsDragging = function() return track.dragging end
  return p
end


local function Switch(parent, opts)
  local s = styledTips(vgui.Create("DButton", parent))
  s:SetText("")
  s:SetTall(S(opts.spread and 44 or 36))
  local trackW, trackH = S(36), S(20)
  s:SetWide(trackW + S(10) + textWidth(opts.label, font(13, 500)) + S(4))
  s.on = false
  s.DoClick = function(self)
    if not self:IsEnabled() or waitingOn(self) then return end
    self.on = not self.on
    opts.onChange(self.on, self)
  end
  s.SetOn = function(self, on)
    if self.onT == nil then self.onT = on and 1 or 0 end
    if not waitingOn(self) then self.on = on end
  end
  s.Paint = function(self, w, h)
    local enabled = self:IsEnabled()
    self:SetCursor(enabled and not waitingOn(self) and "hand" or "arrow")

    local hit = opts.row and self:GetParent() or self
    local hover = approach(self, "hoverT", enabled and (self:IsHovered() or hit:IsHovered()) and 1 or 0)
    local press = approach(self, "pressT", enabled and (self:IsDown() or hit:IsDown()) and 1 or 0, 0.06)
    local t = approach(self, "onT", self.on and 1 or 0, 0.16)
    local busy = busyAmount(self)
    local baseAlpha = surface.GetAlphaMultiplier()
    if not enabled then surface.SetAlphaMultiplier(baseAlpha * 0.4) end
    local tx = opts.spread and w - trackW or 0
    local ty = math.Round((h - trackH) / 2)
    local off = mix(C.s4, Color(255, 255, 255), 0.15 * hover)
    local onFill = press > 0 and mix(C.accentHover, C.accentPress, press) or mix(C.accent, C.accentHover, hover)
    box(math.floor(trackH / 2), tx, ty, trackW, trackH, mix(off, onFill, t))
    local r = Lerp(press, S(8), S(6.5))
    local kx = tx + S(10) + S(16) * t
    circle(kx, h / 2, r, C.bright)
    if busy > 0 then spinner(kx, h / 2, r - S(2), alpha(C.accent, 255 * busy)) end
    draw.SimpleText(opts.label, font(13, 500), opts.spread and 0 or trackW + S(10), h / 2, C.text2,
      TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    surface.SetAlphaMultiplier(baseAlpha)
  end
  return s
end



local function styleScroll(scroll)
  local bar = scroll:GetVBar()
  bar:SetWide(S(8))
  bar:SetHideButtons(true)
  bar.Paint = nil
  bar.btnGrip.Paint = function(self, w, h)
    local hover = approach(self, "hoverT", (self:IsHovered() or self.Depressed) and 1 or 0)
    box(S(2), S(2), S(2), w - S(4), h - S(4), mix(C.s3, C.s4, hover))
  end
  scroll:DockMargin(0, 0, -S(8), 0)

  scroll.PerformLayoutInternal = function(self)
    local canvas = self:GetCanvas()
    local tall = canvas:GetTall()
    self:Rebuild()
    bar:SetUp(self:GetTall(), canvas:GetTall())
    canvas:SetPos(0, bar:GetOffset())
    canvas:SetWide(self:GetWide() - bar:GetWide())
    self:Rebuild()
    if tall ~= canvas:GetTall() then bar:SetScroll(bar:GetScroll()) end
  end
  scroll.Paint = nil
end



local function Pane(parent, heading)
  local p = vgui.Create("DPanel", parent)
  p:DockPadding(S(14), S(42), S(14), S(14))
  p.heading, p.count = heading, nil
  p.Paint = function(self, w, h)
    box(S(14), 0, 0, w, h, C.s1)
    local fontName = font(11, 700)
    local headX = self.headX or S(18)
    local headW = trackedText(self.heading, fontName, headX, S(23), C.muted, 0.08, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if self.count then
      draw.SimpleText(tostring(self.count), font(11, 600), headX + headW + S(8), S(23), C.faint,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
  end
  return p
end




local function Row(parent, opts)
  local row = styledTips(vgui.Create("DButton", parent))
  row:SetText("")
  row:SetTall(S(opts.height or 52))
  row:Dock(TOP)
  row:DockMargin(S(opts.indent or 0), 0, 0, S(2))
  row.isRow = true
  row.actions = {}
  local leadW = S(opts.leadWidth or 32)

  local function small(icon, tip, onClick, extra)
    local b = Button(row, table.Merge({ icon = icon, variant = "icon", width = 32, height = 32, size = 12, onClick = onClick }, extra or {}))
    if tip then b:SetTooltip(tip) end
    return b
  end
  for _, action in ipairs(opts.actions or {}) do
    local b = small(action.icon, action.tooltip, action.onClick, { confirm = action.confirm, lit = action.lit })
    b:SetVisible(false)
    row.actions[#row.actions + 1] = b
  end
  if opts.play then
    row.go = small(opts.play.icon or "play", opts.play.tooltip, opts.play.onClick)
    row.go:SetVisible(false)
  end
  if opts.fav then
    row.fav = small("star", nil, function() opts.fav.onToggle(not opts.fav.on()) end,
      { lit = function() return opts.fav.on() end })
  end
  if opts.button then row.side = opts.button(row) end

  local function valueText()
    local v = opts.value
    if isfunction(v) then v = v() end
    return v or ""
  end

  row.PerformLayout = function(self, w, h)
    local x = w - S(8)
    if IsValid(self.side) then
      x = x - self.side:GetWide()
      self.side:SetPos(x, math.floor((h - self.side:GetTall()) / 2))
      x = x - S(14)
    end
    self.valueRight = x
    local value = valueText()
    self.valueFor = value

    if value ~= "" then x = x - math.max(S(52), textWidth(value, font(12, 600)) + S(10)) end
    if self.fav then
      x = x - self.fav:GetWide()
      self.fav:SetPos(x, math.floor((h - S(32)) / 2))
    end
    self.rightEdge = x
    local ax = x - S(2)
    for i = #self.actions, 1, -1 do
      local b = self.actions[i]
      ax = ax - b:GetWide()
      b:SetPos(ax, math.floor((h - b:GetTall()) / 2))
      ax = ax - S(2)
    end
    self.actsLeft = ax - S(10)
    if self.go then self.go:SetPos(S(4) + math.floor((leadW - S(32)) / 2), math.floor((h - S(32)) / 2)) end
  end

  row.Think = function(self)
    if valueText() ~= self.valueFor then self:InvalidateLayout() end
    local hovered = self:IsHovered() or self:IsChildHovered()
    local keep = false
    for _, b in ipairs(self.actions) do
      if waitingOn(b) or b.confirmedAt and RealTime() - b.confirmedAt < 1.2 then keep = true end
    end
    local show = hovered or keep
    self.showingActions = show and #self.actions > 0
    for _, b in ipairs(self.actions) do
      if b:IsVisible() ~= show then b:SetVisible(show) end
    end
    if self.go and self.go:IsVisible() ~= hovered then self.go:SetVisible(hovered) end
    if self.fav then
      local on = opts.fav.on()
      local shown = on or hovered
      if self.fav:IsVisible() ~= shown then self.fav:SetVisible(shown) end
      self.fav:SetTooltip(MEDIA.T(on and "Remove from favourites" or "Add to favourites"))
    end
  end

  if opts.menu then
    row.DoRightClick = function(self)
      local options = opts.menu(self)
      if options and #options > 0 then popup(options) end
    end
  end

  row.fillColor = function(self, hover)
    local isSelected = opts.selected and opts.selected(self)
    if opts.current then return opts.noHover and C.accentBg or mix(C.accentBg, C.accentBgHover, hover) end
    if isSelected then return C.s3 end
    if opts.noHover or hover <= 0 then return nil end
    return alpha(C.s2, 255 * hover)
  end

  row.Paint = function(self, w, h)
    local hovered = self:IsHovered() or self:IsChildHovered()
    if opts.onClick or opts.menu or self.clickable then self:SetCursor("hand") else self:SetCursor("arrow") end
    local hover = approach(self, "hoverT", hovered and 1 or 0, 0.06)
    local isSelected = opts.selected and opts.selected(self)
    local fill = self:fillColor(hover)
    if fill then box(S(10), 0, 0, w, h, fill) end

    local x = S(4)
    local cx, cy = x + leadW / 2, h / 2
    local leadShown = not (self.go and hovered)
    if leadShown then
      if opts.lead then
        opts.lead(self, cx, cy)
      elseif opts.number then
        draw.SimpleText(opts.number, font(12, 600), cx, cy, C.faint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      elseif opts.icon then
        local color = opts.current and C.accent or opts.dim and C.faint or C.muted
        drawIcon(opts.icon, cx, cy, S(14), color)
      end
    end
    local hasLead = opts.lead or opts.number or opts.icon or self.go
    x = x + (hasLead and leadW or S(8))

    local value = self.valueFor or ""
    if value ~= "" then
      draw.SimpleText(value, font(12, 600), (self.valueRight or w - S(8)) - S(4), cy,
        opts.dim and C.faint or C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    local right = (self.rightEdge or w - S(8)) - S(12)
    if opts.info then right = right - opts.info(self, right + S(12) - S(14), cy) - S(14) end

    local space = right - x
    local chipW = opts.chip and textWidth(opts.chip, font(10, 700)) + S(12) or 0
    local titleSpace = space - (chipW > 0 and chipW + S(8) or 0)
    if self.fitFor ~= space then
      self.fitFor = space
      local title = fit(opts.title, font(14, 600), titleSpace)
      self.title = title ~= "" and title or MEDIA.T("Untitled")
      self.subtitle = fit(opts.subtitle, font(12, 500), space)
      local cut = string.EndsWith(self.title, "…") or string.EndsWith(self.subtitle, "…")
      local full = clean(opts.title) .. (clean(opts.subtitle) ~= "" and "\n" .. clean(opts.subtitle) or "")
      self:SetTooltip(cut and full or false)
    end
    local titleColor = opts.current and C.accentText or isSelected and C.bright
      or opts.dim and mix(C.muted, C.text2, hover) or opts.titleColor or C.text
    local twoLines = self.subtitle ~= ""
    local ty = twoLines and h / 2 - S(9) or h / 2
    draw.SimpleText(self.title, font(14, 600), x, ty, titleColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if chipW > 0 then
      local chipX = x + textWidth(self.title, font(14, 600)) + S(8)
      box(S(5), chipX, ty - S(8), chipW, S(16), opts.plainChip and C.s3 or C.accentBg)
      draw.SimpleText(opts.chip, font(10, 700), chipX + chipW / 2, ty, opts.plainChip and C.text2 or C.accentText,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    if twoLines then
      draw.SimpleText(self.subtitle, font(12, 500), x, h / 2 + S(9), opts.dim and C.faint or C.muted, TEXT_ALIGN_LEFT,
        TEXT_ALIGN_CENTER)
    end

    if self.showingActions then
      local left = self.actsLeft or 0
      surface.SetDrawColor(fill or C.s2)
      surface.DrawRect(left, S(4), (self.rightEdge or w) - left, h - S(8))
    end
  end

  return row
end



local function Frame(frame, opts)
  local compact = opts.compact
  frame:SetTitle("")
  frame:ShowCloseButton(false)
  frame:SetSizable(false)
  frame:SetDraggable(true)
  frame:SetScreenLock(true)
  local top = opts.bodyTop or (compact and 62 or 68)
  local pad = compact and 16 or 20

  frame:DockPadding(S(pad + 1), S(top + 1), S(pad + 1), S(pad + 1))
  local headH = S(compact and 56 or 68)
  frame.OnMousePressed = function(self)
    local _, y = self:CursorPos()
    if y >= headH then return end
    self.Dragging = { gui.MouseX() - self.x, gui.MouseY() - self.y }
    self:MouseCapture(true)
  end
  frame.Paint = function(self, w, h)
    box(S(18), 0, 0, w, h, C.bg, C.line)
    local title = isfunction(opts.title) and opts.title() or opts.title
    local titleFont = font(compact and 16 or 18, 800)
    local tx, ty = S(compact and 23 or 25), S(compact and 20 or 22) + S(compact and 12 or 13)
    local titleW = trackedText(title, titleFont, tx, ty, C.accent, 0.045, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local sub = isfunction(opts.sub) and opts.sub() or opts.sub
    if sub and sub ~= "" then
      local sx = tx + titleW + S(12)
      local sf = font(13, 500)
      draw.SimpleText(fit(sub, sf, w - sx - S(68)), sf, sx, ty + S(1), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
  end
  local close = Button(frame, { icon = "close", variant = "ghost", radius = 10, width = 32, height = 32, size = 13,
    onClick = function() frame:Close() end })
  close:SetTooltip(MEDIA.T("Close (Esc)"))
  frame.closeButton = close
  local baseLayout = frame.PerformLayout
  frame.PerformLayout = function(self, w, h)
    if baseLayout then baseLayout(self, w, h) end
    close:SetPos(w - close:GetWide() - S(compact and 15 or 19), S(compact and 15 or 19))
  end
  local baseThink = frame.Think
  frame.Think = function(self)
    if baseThink then baseThink(self) end
    local _, y = self:CursorPos()
    if not self.Dragging and self:IsHovered() and y < headH then self:SetCursor("sizeall") end
  end
  -- [fastrp] Перерисовка рамки под скин сервера (cl_fastrp.lua)
  if UI.styleFrame then UI.styleFrame(frame, opts) end
  return frame
end



local TOAST_HOLD = 4
local function drawToast(text, at, w, h)
  if not text or text == "" or not at then return end
  local age = RealTime() - at
  local shown, drop
  if age < 0.22 then
    local t = entrance(at, 0.22)
    shown, drop = t, (1 - t) * S(8)
  elseif age < TOAST_HOLD then
    shown, drop = 1, 0
  else
    local t = math.Clamp((age - TOAST_HOLD) / 0.15, 0, 1)
    if t >= 1 then return end
    shown, drop = 1 - t, t * S(8)
  end
  local f = font(13, 500)
  local textW = math.min(textWidth(text, f), w - S(96) - S(40))
  local tw = S(14) + S(6) + S(10) + textW + S(16)
  local th = S(36)
  local x, y = math.Round((w - tw) / 2), math.Round(S(35) - th / 2 - drop)
  local base = surface.GetAlphaMultiplier()
  surface.SetAlphaMultiplier(base * shown)
  box(S(10), x, y, tw, th, C.s3, C.lineStrong)
  circle(x + S(14) + S(3), y + th / 2, S(3), C.accent)
  draw.SimpleText(fit(text, f, textW + 1), f, x + S(30), y + th / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
  surface.SetAlphaMultiplier(base)
end


local function Field(parent, opts)
  local p = plain(parent)
  p:SetTall(S(opts.height or 40))
  local entry = vgui.Create("DTextEntry", p)
  entry:SetFont(font(14, 500))
  entry:SetPaintBackground(false)
  entry:SetUpdateOnType(true)
  entry:DockMargin(S(38), 0, S(4), 0)
  entry:Dock(FILL)
  entry.Paint = function(self, w, h)
    if self:GetValue() == "" and opts.placeholder then
      draw.SimpleText(opts.placeholder, font(14, 500), S(3), h / 2, C.faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    self:DrawTextEntryText(C.text, C.accentBorder, C.accent)
  end
  entry.OnEnter = function(self) if opts.onEnter then opts.onEnter(self:GetValue()) end end
  entry.OnValueChange = function(self, value) if opts.onChange then opts.onChange(value) end end
  local clear = Button(p, { icon = "close", variant = "ghost", width = 28, height = 28, size = 11, onClick = function()
    entry:SetValue("")
    entry:RequestFocus()
    if opts.onChange then opts.onChange("") end
  end })
  clear:SetTooltip(MEDIA.T("Clear"))
  clear:DockMargin(0, S(6), S(6), S(6))
  clear:Dock(RIGHT)
  p.entry = entry
  p.Think = function()
    local shown = entry:GetValue() ~= ""
    if clear:IsVisible() ~= shown then clear:SetVisible(shown) p:InvalidateLayout() end
  end
  p.Paint = function(self, w, h)
    local busy = opts.busy and opts.busy()
    local lit = approach(self, "focusT", (entry:HasFocus() or busy) and 1 or 0, 0.15)
    box(S(10), 0, 0, w, h, C.s2, lit > 0 and alpha(C.accentBorder, C.accentBorder.a * lit) or nil)
    if busy then
      spinner(S(20), h / 2, S(6), C.accent)
    else
      drawIcon(opts.icon or "search", S(20), h / 2, S(13), C.faint)
    end
  end
  p.GetValue = function() return entry:GetValue() end
  p.SetValue = function(_, v) entry:SetValue(v) end
  return p
end


local function drawPips(x, cy, used, limit)
  local f = font(12, 600)
  local label = used .. "/" .. limit
  local textW = math.max(S(22), textWidth(label, f))
  draw.SimpleText(label, f, x - textW, cy, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
  local left = x - textW - S(4)
  local full = used >= limit
  for i = limit, 1, -1 do
    left = left - S(8)
    circle(left + S(4), cy, S(4), i <= used and (full and C.muted or C.accent) or C.s4)
    left = left - S(4)
  end
  return x - left - S(4)
end



local function Nav(parent, items, onSelect)
  local nav = vgui.Create("DPanel", parent)
  nav:SetWide(S(196))
  nav:DockPadding(S(8), S(8), S(8), S(8))
  nav.items = {}
  nav.Paint = function(self, w, h)
    box(S(14), 0, 0, w, h, C.s1)
    local active = self.items[self.active]
    if not IsValid(active) then return end
    local y = approach(self, "pillY", active:GetY(), 0.2)
    local ph = approach(self, "pillH", active:GetTall(), 0.2)
    if not self.placed then self.pillY, self.pillH, y, ph, self.placed = active:GetY(), active:GetTall(), active:GetY(), active:GetTall(), true end
    box(S(10), S(8), math.Round(y), w - S(16), math.Round(ph), C.s3)
  end
  for _, item in ipairs(items) do
    if item.cap then
      local cap = plain(nav)
      cap:Dock(TOP)
      cap:SetTall(S(34))
      cap:DockMargin(0, 0, 0, S(2))
      cap.Paint = function(_, _, h)
        trackedText(item.cap, font(11, 700), S(12), h - S(6), C.faint, 0.08, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
      end
    else
      local b = styledTips(vgui.Create("DButton", nav))
      b:SetText("")
      b:Dock(TOP)
      b:DockMargin(0, 0, 0, S(2))
      b:SetTall(S(item.sub and 54 or 40))
      b.DoClick = function() nav:Select(item.id) onSelect(item.id) end
      b.Paint = function(self, w, h)
        local on = nav.active == item.id
        local hover = approach(self, "hoverT", self:IsHovered() and not on and 1 or 0, 0.06)
        local press = approach(self, "pressT", self:IsDown() and 1 or 0, self:IsDown() and 0.05 or 0.14)
        if hover > 0 then box(S(10), 0, 0, w, h, alpha(C.s2, 255 * hover)) end
        local i = math.Round(S(1) * press)
        local color = on and C.bright or mix(C.muted, C.text, hover)
        drawIcon(item.icon, S(12) + S(8), h / 2, S(14), on and C.accent or color)
        local x = S(12) + S(16) + S(12)
        local right = w - S(12)
        local count = item.count and item.count()
        if count and count ~= "" and count ~= 0 then
          draw.SimpleText(tostring(count), font(12, 600), right, h / 2, C.faint, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
          right = right - textWidth(tostring(count), font(12, 600)) - S(8)
        end
        local f = font(14, 600)
        if item.sub then
          local sub, lit = item.sub()
          draw.SimpleText(fit(item.label, f, right - x), f, x + i, h / 2 - S(8), color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
          draw.SimpleText(fit(sub, font(12, 500), right - x), font(12, 500), x + i, h / 2 + S(9),
            lit and C.accentText or C.faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
          draw.SimpleText(fit(item.label, f, right - x), f, x + i, h / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
      end
      nav.items[item.id] = b
    end
  end
  nav.Select = function(self, id) self.active = id end
  return nav
end

local function wrapLines(text, f, limit, most)
  local lines, line = {}, ""
  for word in string.gmatch(text or "", "%S+") do
    local try = line == "" and word or line .. " " .. word
    if line ~= "" and textWidth(try, f) > limit then lines[#lines + 1] = line line = word else line = try end
  end
  if line ~= "" then lines[#lines + 1] = line end
  if most and #lines > most then
    lines[most] = fit(table.concat(lines, " ", most), f, limit)
    for i = #lines, most + 1, -1 do lines[i] = nil end
  end
  return lines
end



local function RoleCard(parent, state)
  local p = plain(parent)
  p:Dock(TOP)
  p:DockMargin(0, 0, 0, S(10))
  p:SetTall(S(98))
  local disconnect = Button(p, { icon = "unlink", label = MEDIA.T("Disconnect"), height = 36, size = 13,
    onClick = function(self) local s = state() if s.onDisconnect then s.onDisconnect(self) end end })
  disconnect:SetVisible(false)
  p.PerformLayout = function(_, w, h)
    disconnect:SetPos(w - S(16) - disconnect:GetWide(), math.floor((h - disconnect:GetTall()) / 2))
  end
  p.Think = function()
    local s = state()
    if disconnect:IsVisible() ~= (s.linked == true) then disconnect:SetVisible(s.linked == true) end
  end
  p.Paint = function(_, w, h)
    local s = state()
    box(S(12), 0, 0, w, h, s.lit and C.accentBg or C.s2)
    local x = S(14) + S(44) + S(14)
    local right = w - S(16)
    if s.linked then
      right = right - disconnect:GetWide() - S(14)
    elseif s.limit then
      right = right - drawPips(right, h / 2, s.used or 0, s.limit) - S(14)
    end
    local room = right - x
    local bf = font(12, 500)
    local lines = wrapLines(s.b, bf, math.min(room, S(520)), 2)
    local total = S(14) + S(3) + S(22) + (#lines > 0 and S(3) + #lines * S(17) or 0)
    local y = math.Round((h - total) / 2)
    local top = math.Round(h / 2) - S(22)
    roundedBox(S(12), S(14), top, S(44), S(44), s.lit and C.accent or C.s3)
    drawIcon(s.icon, S(14) + S(22), h / 2, S(16), s.lit and C.onAccent or C.text2)
    trackedText(s.k, font(11, 700), x, y + S(7), s.lit and C.accentText or C.muted, 0.08, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    y = y + S(14) + S(3)
    draw.SimpleText(fit(s.a, font(16, 700), room), font(16, 700), x, y + S(11), C.bright, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    y = y + S(22) + S(3)
    for _, line in ipairs(lines) do
      draw.SimpleText(line, bf, x, y + S(8), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
      y = y + S(17)
    end
  end
  return p
end



local function balancedLines(text, f, limit)
  local lines = wrapLines(text, f, limit)
  if #lines < 2 then return lines end
  local lo, hi = S(40), limit
  while hi - lo > 2 do
    local mid = math.floor((lo + hi) / 2)
    if #wrapLines(text, f, mid) > #lines then lo = mid else hi = mid end
  end
  return wrapLines(text, f, hi)
end

local function Placeholder(parent, text, hint, icon, err)
  local p = plain(parent)
  p:Dock(TOP)
  local f = font(13, 500)
  local function layout(w)
    if p.linesFor ~= w then
      p.linesFor = w
      p.lines = hint and balancedLines(hint, f, math.min(S(320), w - S(40))) or {}
    end
    return S(24) + (icon and S(44) + S(12) or 0) + S(18) + (#p.lines > 0 and S(4) + #p.lines * S(18) or 0) + S(24)
  end
  p:SetTall(layout(S(400)))
  p.Think = function(self)
    local content = layout(self:GetWide())
    local view = self:GetParent()
    view = IsValid(view) and view:GetParent() or nil
    local room = IsValid(view) and view:GetTall() - self:GetY() or 0
    local tall = math.max(content, room)
    if self:GetTall() ~= tall then self:SetTall(tall) end
  end
  p.Paint = function(self, w, h)
    local content = layout(w)
    local y = math.Round((h - content) / 2) + S(24)
    if icon then
      roundedBox(S(12), math.Round(w / 2) - S(22), y, S(44), S(44), err and C.redBg or C.s2)
      drawIcon(icon, w / 2, y + S(22), S(15), err and C.red or C.muted)
      y = y + S(44) + S(12)
    end
    draw.SimpleText(text, font(14, 600), w / 2, y + S(9), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    y = y + S(18) + S(4)
    for _, l in ipairs(self.lines) do
      draw.SimpleText(l, f, w / 2, y + S(9), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      y = y + S(18)
    end
  end
  return p
end


local function Section(parent, text)
  local canvas = parent.GetCanvas and parent:GetCanvas() or parent
  local siblings = canvas:GetChildren()
  local previous = siblings[#siblings]
  local p = plain(parent)
  p:Dock(TOP)
  p:SetTall(S(30))
  if IsValid(previous) and previous.isRow then p:DockMargin(0, S(6), 0, 0) end
  p.Paint = function(_, w, h)
    trackedText(text, font(11, 700), S(12), h / 2, C.faint, 0.08, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
  end
  return p
end


local function Skeleton(parent, text, rows)
  local header = plain(parent)
  header:Dock(TOP)
  header:SetTall(S(30))
  header.Paint = function(_, w, h)
    spinner(S(18), h / 2, S(6), C.accent)
    draw.SimpleText(text, font(12, 500), S(32), h / 2, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
  end
  for i = 1, rows or 6 do
    local row = plain(parent)
    row:Dock(TOP)
    row:SetTall(S(52))
    row:DockMargin(0, 0, 0, S(2))
    local share = 0.42 + (i * 0.37) % 0.33
    row.Paint = function(_, w, h)
      local breath = 0.725 + 0.275 * math.cos((RealTime() / 0.9 - i * 0.08) * math.pi * 2)
      local shown = surface.GetAlphaMultiplier()
      surface.SetAlphaMultiplier(shown * breath)
      local x = S(12)
      box(S(5), x, h / 2 - S(9), math.floor((w - S(100)) * share), S(10), C.s3)
      box(S(4), x, h / 2 + S(5), math.floor((w - S(100)) * share * 0.55), S(8), C.s2)
      box(S(5), w - S(12) - S(36), h / 2 - S(5), S(36), S(10), C.s3)
      surface.SetAlphaMultiplier(shown)
    end
  end
end

for name, part in pairs({
  S = S, rescale = rescale, C = C, setAccent = setAccent, font = font, mix = mix, alpha = alpha, box = box, roundedBox = roundedBox, scaledRoundedBox = scaledRoundedBox,
  circle = circle, spinner = spinner, drawIcon = drawIcon, eqBars = eqBars, fit = fit, textWidth = textWidth,
  trackedText = trackedText, trackedWidth = trackedWidth,
  approach = approach, entrance = entrance, plain = plain, waitingOn = waitingOn, busyAmount = busyAmount,
  Button = Button, popup = popup, Dropdown = Dropdown, Slider = Slider, Switch = Switch,
  styleScroll = styleScroll, Pane = Pane, Row = Row, Placeholder = Placeholder, Section = Section,
  Skeleton = Skeleton, Frame = Frame, drawToast = drawToast, Field = Field, drawPips = drawPips, Nav = Nav,
    RoleCard = RoleCard, wrapLines = wrapLines,
}) do UI[name] = part end

