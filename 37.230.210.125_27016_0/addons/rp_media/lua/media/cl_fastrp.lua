-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_fastrp.lua





local UI = MEDIA.UI
local S = UI.S

local MARGIN = 24
local GAP = 16
local VITALS = 24
local FADE_IN, FADE_OUT = 0.16, 0.1

-- [fastrp] Своего HUD-меню (rp.HudMenuLua) тут нет: C-меню — стоковый g_ContextMenu,
-- слева список действий, по центру инвентарь, поэтому микшер ставим к правому краю.
local stockMenu = {
  right = true,
  IsCMenuOpen = function() return IsValid(g_ContextMenu) and g_ContextMenu:IsVisible() end,
  -- Низ блока «Законы» справа сверху (геометрия как в DrawLaws, core/hud/hud_base_cl.lua)
  top = function()
    local laws = (nw and nw.GetGlobal and nw.GetGlobal('TheLaws')) or (rp and rp.cfg and rp.cfg.DefaultLaws)
    if not isstring(laws) or not isfunction(string.Wrap) then return 0 end
    local ok, lines = pcall(string.Wrap, 'HudFontLaws', laws, ScrW() * .175 - 6)
    return ok and istable(lines) and 5 + #lines * 15 + 33 or 0
  end,
}

-- [fastrp] Скин badmin (SUP), как у инвентаря в C-меню: квадратные углы, синий акцент,
-- размытый полупрозрачный фон, чёрная шапка с синей полосой. Только там, где нет rp.HudMenuLua.
local function col(name, r, g, b, a)
  local c = ui and ui.col and ui.col[name]
  return IsColor(c) and c or Color(r, g, b, a or 255)
end

local themed
local function supTheme()
  if istable(rp and rp.HudMenuLua) then return false end
  if themed then return true end
  themed = true
  UI.radiusScale = 0
  UI.setAccent(col("SUP", 51, 128, 255))
  local C = UI.C
  local function set(t, c) t.r, t.g, t.b, t.a = c.r, c.g, c.b, c.a end
  set(C.bg, Color(12, 12, 12, 240))
  set(C.s1, Color(0, 0, 0, 110))
  set(C.line, Color(60, 60, 60, 160))
  set(C.lineStrong, col("Outline", 75, 75, 75))
  return true
end

local HEAD = 30
local function outlined(x, y, w, h, fill, line)
  surface.SetDrawColor(fill) surface.DrawRect(x, y, w, h)
  surface.SetDrawColor(line) surface.DrawOutlinedRect(x, y, w, h)
end

-- «ЭКРАН» → «Экран»: string.lower кириллицу не понижает
local function capitalize(text)
  local out, first = {}, true
  for _, code in utf8.codes(text) do
    if not first then
      if code >= 0x410 and code <= 0x42F then code = code + 0x20
      elseif code == 0x401 then code = 0x451
      elseif code >= 65 and code <= 90 then code = code + 32 end
    end
    first = false
    out[#out + 1] = utf8.char(code)
  end
  return table.concat(out)
end

local function value(v) if isfunction(v) then return v() end return v end

-- Рамка окна медиа как ui_frame badmin: шапка 30 px с синей полосой, «FastRP | …»,
-- розовая кнопка закрытия, тело — размытие под полупрозрачным фоном.
local function supFrame(frame, opts)
  if not supTheme() then return end
  local compact = opts.compact
  local extra = (opts.bodyTop or (compact and 62 or 68)) - (compact and 62 or 68)
  local pad = compact and 12 or 16
  frame:DockPadding(S(pad), HEAD + S(pad + extra), S(pad), S(pad))

  frame.Paint = function(self, w, h)
    if isfunction(draw.Blur) then draw.Blur(self) end
    local outline = col("Outline", 75, 75, 75)
    outlined(0, 0, w, HEAD, col("Header", 15, 15, 15), outline)
    surface.SetDrawColor(col("SUP", 51, 128, 255)) surface.DrawRect(1, 1, 3, HEAD - 2)
    outlined(0, HEAD - 1, w, h - HEAD + 1, col("Background", 10, 10, 10, 180), outline)
    local title = "FastRP | " .. capitalize(tostring(value(opts.title) or ""))
    local tw = draw.SimpleText(title, "ui.22", 8, HEAD / 2, col("White", 255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local sub = value(opts.sub)
    if sub and sub ~= "" then
      local room = w - (8 + tw + 10) - 48
      draw.SimpleText(UI.fit(sub, "ui.18", room), "ui.18", 8 + tw + 10, HEAD / 2 + 1,
        col("OffWhite", 200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
  end

  local close = frame.closeButton
  if IsValid(close) then
    close:SetSize(HEAD, HEAD)
    close.Paint = function(self, w, h)
      surface.SetDrawColor(self:IsHovered() and col("CloseHovered", 235, 25, 70) or col("CloseBackground", 215, 45, 90))
      surface.DrawRect(1, 1, w - 2, h - 2)
      surface.SetDrawColor(col("Close", 235, 235, 235))
      local x, y = math.floor(w / 2 - 5), math.floor(h / 2 - 5)
      surface.DrawLine(x, y, x + 10, y + 10)
      surface.DrawLine(x, y + 10, x + 10, y)
    end
    close.PaintOver = nil
  end
  local layout = frame.PerformLayout
  frame.PerformLayout = function(self, w, h)
    if layout then layout(self, w, h) end
    if IsValid(close) then close:SetSize(HEAD, HEAD) close:SetPos(w - HEAD - 10, 0) end
  end

  frame.OnMousePressed = function(self)
    local _, y = self:CursorPos()
    if y >= HEAD then return end
    self.Dragging = { gui.MouseX() - self.x, gui.MouseY() - self.y }
    self:MouseCapture(true)
  end
  local think = frame.Think
  frame.Think = function(self)
    if think then think(self) end
    if self.Dragging then return end
    local _, y = self:CursorPos()
    self:SetCursor(self:IsHovered() and y < HEAD and self:GetDraggable() and "sizeall" or "arrow")
  end
end
UI.styleFrame = supFrame

local function menu()
  local hud = rp and rp.HudMenuLua
  if istable(hud) and isfunction(hud.IsCMenuOpen) then return hud end
  return stockMenu
end

local function zone(hud, fn, name)
  if not isfunction(hud[fn]) then return 0 end
  local ok, value = pcall(hud[fn], name)
  return ok and tonumber(value) or 0
end

local panel, builtFor
local closeMenus

-- [fastrp] 11.12.2026: микшер можно свернуть до шапки (клик по шапке или по стрелке),
-- состояние хранится в cookie между заходами.
local COLLAPSE_COOKIE = "fastrp_mixer_collapsed"

local function applyCollapsed()
  if not IsValid(panel) then return end
  for _, child in ipairs(panel.body or {}) do
    if IsValid(child) then child:SetVisible(not panel.collapsed) end
  end
end

local function place(hud)
  UI.rescale()
  local top = MARGIN + zone(hud, "ZoneOffset", "leftTop") + zone(hud, "ZoneHeight", "leftTop")
  if top > MARGIN then top = top + GAP end
  if isfunction(hud.top) then top = math.max(top, hud.top() + GAP) end

  local bottom = ScrH() - zone(hud, "Reserved", "leftBottom") - VITALS - GAP
  local h = math.max(S(320), math.min(panel.fullTall or panel:GetTall(), bottom - top))
  if panel.collapsed then h = HEAD end
  applyCollapsed()
  panel:SetSize(panel:GetWide(), h)
  panel:SetPos(hud.right and ScrW() - MARGIN - panel:GetWide() or MARGIN, math.floor(top))
end

local function build()
  if IsValid(panel) then panel:Remove() end
  panel = vgui.Create("DFrame")
  supTheme()
  MEDIA.BuildMixer(panel)

  for _, child in ipairs(panel:GetChildren()) do
    if child == panel.closeButton or child.icon == "close" then child:SetVisible(false) end
  end
  panel.Close = function() end
  panel:SetDraggable(false)

  panel.fullTall = panel:GetTall()
  panel.body = {}
  for _, child in ipairs(panel:GetChildren()) do
    if child:IsVisible() then panel.body[#panel.body + 1] = child end
  end
  panel.collapsed = cookie.GetString(COLLAPSE_COOKIE, "0") == "1"

  local function toggle()
    panel.collapsed = not panel.collapsed
    cookie.Set(COLLAPSE_COOKIE, panel.collapsed and "1" or "0")
    if panel.collapsed then closeMenus(panel) end
    place(menu())
  end

  local arrow = vgui.Create("DButton", panel)
  arrow:SetText("")
  arrow:SetSize(HEAD, HEAD)
  arrow:SetTooltip("Свернуть / развернуть")
  arrow.DoClick = toggle
  arrow.Paint = function(self, w, h)
    if self:IsHovered() then surface.SetDrawColor(255, 255, 255, 18) surface.DrawRect(1, 1, w - 2, h - 2) end
    surface.SetDrawColor(col("White", 255, 255, 255))
    local cx, cy = math.floor(w / 2), math.floor(h / 2)
    local d = panel.collapsed and 1 or -1
    for i = 0, 1 do
      surface.DrawLine(cx - 5, cy - 2 * d + i, cx, cy + 3 * d + i)
      surface.DrawLine(cx, cy + 3 * d + i, cx + 5, cy - 2 * d + i)
    end
  end
  local layout = panel.PerformLayout
  panel.PerformLayout = function(self, w, h)
    if layout then layout(self, w, h) end
    if IsValid(arrow) then arrow:SetPos(w - HEAD - 4, 0) end
  end

  panel.OnMousePressed = function(self)
    local _, y = self:CursorPos()
    if y < HEAD then toggle() end
  end
  local think = panel.Think
  panel.Think = function(self)
    if think then think(self) end
    local _, y = self:CursorPos()
    if self:IsHovered() and y < HEAD then self:SetCursor("hand") end
  end


  panel:MakePopup()
  panel:SetKeyboardInputEnabled(false)
  panel:SetVisible(false)
  panel:SetAlpha(0)
  panel.shown = 0
  builtFor = ScrW() .. "x" .. ScrH()
end


function closeMenus(parent)
  for _, child in ipairs(parent:GetChildren()) do
    if IsValid(child.menu) then child.menu:Remove() end
    closeMenus(child)
  end
end

local function menuOpen(parent)
  for _, child in ipairs(parent:GetChildren()) do
    if IsValid(child.menu) or menuOpen(child) then return true end
  end
  return false
end

hook.Add("Think", "MediaFastRP", function()
  local hud = menu()
  if not hud then
    if IsValid(panel) then panel:Remove() end
    return
  end
  local ok, open = pcall(hud.IsCMenuOpen)
  open = ok and open == true

  if open and (not IsValid(panel) or builtFor ~= ScrW() .. "x" .. ScrH()) then build() end
  if not IsValid(panel) then return end

  local now = RealTime()
  if open ~= panel.open then
    panel.open = open
    panel.from, panel.at = panel.shown, now
    if open then
      place(hud)
      panel:SetVisible(true)
      panel:MoveToFront()
    else
      closeMenus(panel)
    end
  end

  local duration = open and FADE_IN or FADE_OUT
  local t = math.Clamp((now - (panel.at or 0)) / duration, 0, 1)
  t = 1 - (1 - t) ^ 3
  panel.shown = Lerp(t, panel.from or 0, open and 1 or 0)
  panel:SetAlpha(255 * panel.shown)
  panel:SetMouseInputEnabled(open)

  if open and FrameNumber() % 10 == 0 and not menuOpen(panel) then panel:MoveToFront() end
  if not open and panel.shown <= 0 then panel:SetVisible(false) end
end)

hook.Add("OnScreenSizeChanged", "MediaFastRP", function()
  if IsValid(panel) then panel:Remove() end
end)


local function followAccent()
  if supTheme() then return end
  local c = rp and rp.f4ui and rp.f4ui.colors and rp.f4ui.colors.accent
  if c then UI.setAccent(c) end
end

hook.Add("InitPostEntity", "MediaFastRP", followAccent)
hook.Add("rp.f4ui.AccentChanged", "MediaFastRP", function() timer.Simple(0, followAccent) end)




local HIDDEN = { "topRight", "voice", "laws", "rewards", "dailyEvent", "events", "propOwner", "vitals", "lbRow" }
local MINIMAP = "RP_Minimap_Draw"
local watch = MEDIA.Watch
local wrappers = {}

local function finish(prev, ok, ...)
  surface.SetAlphaMultiplier(prev)
  if not ok then error(..., 0) end
  return ...
end

local function faded(fn)
  return function(...)
    local hidden = watch.hidden
    if hidden <= 0 then return fn(...) end
    if hidden >= 1 then return end
    local prev = surface.GetAlphaMultiplier()
    surface.SetAlphaMultiplier(prev * (1 - hidden))
    return finish(prev, pcall(fn, ...))
  end
end


local function wrap()
  local hud = rp and rp.HudLua
  local blocks = istable(hud) and hud.blocks
  if istable(blocks) then
    for _, id in ipairs(HIDDEN) do
      local block = blocks[id]
      if istable(block) and isfunction(block.paint) and block.paint ~= wrappers[id] then
        wrappers[id] = faded(block.paint)
        block.paint = wrappers[id]
      end
    end
  end
  local paint = hook.GetTable().HUDPaint
  local fn = paint and paint[MINIMAP]
  if isfunction(fn) and fn ~= wrappers[MINIMAP] then
    wrappers[MINIMAP] = faded(fn)
    hook.Add("HUDPaint", MINIMAP, wrappers[MINIMAP])
  end
end


local fading = false
hook.Add("Think", "MediaFastRPWatch", function()
  local now = watch.hidden > 0
  if now and (not fading or FrameNumber() % 30 == 0) then wrap() end
  fading = now
end)




local NET, SCREEN = "rp.media.access", "media_access"

local function upvalue(fn, name)
  for i = 1, 30 do
    local n, v = debug.getupvalue(fn, i)
    if n == nil then return end
    if n == name then return v end
  end
end

local function hookAccess()
  local fastrp = rp and rp.MediaAccess
  local handlers = fastrp and rp.Shell and rp.Shell._handlers
  local receive = net.Receivers[NET]
  if not (fastrp and isfunction(fastrp.Open) and handlers and receive) or MEDIA.Access then return end
  local request = fastrp.Open
  local setters = { jobs = handlers["mediaAccess.setJob"], players = handlers["mediaAccess.setPlayer"],
    org = handlers["mediaAccess.setOrg"] }
  local empty = { teams = {}, players = {}, org = 0 }

  local function mirror(ent)
    if ent ~= upvalue(request, "devEnt") then return empty end
    return upvalue(receive, "mirror") or empty
  end

  MEDIA.Access = {
    request = request,
    jobs = function() return rp.teams or {} end,
    org = function()
      local id = LocalPlayer():GetOrgID()
      if id and id ~= 0 then return { id = id, name = LocalPlayer():GetOrg() } end
    end,
    state = function(ent)
      local m = mirror(ent)
      return { jobs = m.teams, players = m.players, org = m.org or 0 }
    end,
    count = function(ent)
      local m = mirror(ent)
      return table.Count(m.teams) + table.Count(m.players) + ((m.org or 0) ~= 0 and 1 or 0)
    end,
    set = function(ent, kind, key, allow)
      local m, fn = mirror(ent), setters[kind]
      if m == empty or not fn then return end
      local send, op = upvalue(fn, "send"), upvalue(fn, kind == "jobs" and "OP_TEAM" or kind == "players" and "OP_PLAYER" or "OP_ORG")
      if kind == "jobs" then
        m.teams[key] = allow or nil
        send(op, function() net.WriteUInt(key, 10) net.WriteBool(allow) end)
      elseif kind == "players" then
        local ply = player.GetBySteamID64(key)
        m.players[key] = allow and (IsValid(ply) and ply:Nick() or key) or nil
        send(op, function() net.WriteString(key) net.WriteBool(allow) end)
      else
        m.org, m.orgName = allow and LocalPlayer():GetOrgID() or 0, allow and LocalPlayer():GetOrg() or ""
        send(op, function() net.WriteBool(allow) end)
      end
    end,
  }


  fastrp.Open = function(ent) if IsValid(ent) then UI.openMenu(ent, "access") end end
  net.Receive(NET, function(...)
    local open = rp.Shell.Open
    rp.Shell.Open = function(screen, ...) if screen ~= SCREEN then return open(screen, ...) end end
    local ok, err = pcall(receive, ...)
    rp.Shell.Open = open
    if not ok then ErrorNoHalt(err, "\n") end
  end)
end

hook.Add("InitPostEntity", "MediaFastRPAccess", hookAccess)
if IsValid(LocalPlayer()) then hookAccess() end

