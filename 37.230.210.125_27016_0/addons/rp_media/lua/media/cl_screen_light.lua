-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_screen_light.lua
local kit = MEDIA.ScreenKit
local screens, face, shapeOf = kit.screens, kit.face, kit.shapeOf
local enabled, roomLight = kit.enabled, kit.lighting

local lightRange = 1200










local tune = { richer = 1.3, floor = 0.25, gain = 0.85, reach = 2.2, extra = 100, daylight = 0.5, halo = 0.4,
  rimLevel = 0.3, rimBoost = 5, rimFollow = 3, softRimFollow = 12, softRimBoost = 2.5 }
local patchColumns, patchRows, gridSide = 3, 2, 8
local lightPanel = { emitter = { columns = patchColumns, rows = patchRows } }
local function patchColours(screen, r, g, b, share)
  local into = screen.patches or {}
  screen.patches = into
  local cells = screen.cells
  local fresh = not into[1]
  local lin = screen.patchLin or {}
  screen.patchLin = lin
  local top = 0
  for row = 0, patchRows - 1 do
    for column = 0, patchColumns - 1 do
      local k = row * patchColumns + column + 1
      local lr, lg, lb, n = 0, 0, 0, 0
      if cells then
        for y = math.floor(row * gridSide / patchRows), math.floor((row + 1) * gridSide / patchRows) - 1 do
          for x = math.floor(column * gridSide / patchColumns), math.floor((column + 1) * gridSide / patchColumns) - 1 do
            local at = (y * gridSide + x) * 3
            lr, lg, lb = lr + (cells[at + 1] / 255) ^ 2.2, lg + (cells[at + 2] / 255) ^ 2.2, lb + (cells[at + 3] / 255) ^ 2.2
            n = n + 1
          end
        end
      end
      if n > 0 then
        lr, lg, lb = lr / n, lg / n, lb / n
        local grey = 0.2126 * lr + 0.7152 * lg + 0.0722 * lb
        lr = math.max(0, grey + (lr - grey) * tune.richer)
        lg = math.max(0, grey + (lg - grey) * tune.richer)
        lb = math.max(0, grey + (lb - grey) * tune.richer)
      else
        lr, lg, lb = (r / 255) ^ 2.2, (g / 255) ^ 2.2, (b / 255) ^ 2.2
      end
      local c = lin[k] or {}
      lin[k] = c
      c[1], c[2], c[3] = lr, lg, lb
      top = math.max(top, lr, lg, lb)
    end
  end
  for k = 1, #lin do
    local c = lin[k]
    for i = 1, 3 do
      local v = top > 0 and (c[i] / top) ^ (1 / 2.2) * 255 or 0
      if not cells then v = i == 1 and r or i == 2 and g or b end
      c[i] = v
    end
    local was = into[k]
    if fresh or not was then
      into[k] = { c[1], c[2], c[3] }
    else
      for i = 1, 3 do was[i] = was[i] + (c[i] - was[i]) * share end
    end
  end
  return into
end
MEDIA.ScreenLightTune = tune
local function oneColour(r, g, b)
  r, g, b = (r / 255) ^ 2.2, (g / 255) ^ 2.2, (b / 255) ^ 2.2
  local grey = 0.2126 * r + 0.7152 * g + 0.0722 * b
  r = math.max(0, grey + (r - grey) * tune.richer)
  g = math.max(0, grey + (g - grey) * tune.richer)
  b = math.max(0, grey + (b - grey) * tune.richer)
  local top = math.max(r, g, b)
  if top <= 0 then return 0, 0, 0 end
  local function full(c) return (c / top) ^ (1 / 2.2) * 255 end
  return full(r), full(g), full(b)
end

function MEDIA.ScreenColour(ent)
  local screen = screens[ent]
  if screen and screen.colour and RealTime() - screen.colourAt < 0.5 then return screen.colour end
end

local function rimLift(screen, dt)
  local cells, sum, n = screen.cells, 0, 0
  for y = 0, gridSide - 1 do
    for x = 0, gridSide - 1 do
      if x == 0 or y == 0 or x == gridSide - 1 or y == gridSide - 1 then
        local at = (y * gridSide + x) * 3
        sum = sum + 0.2126 * (cells[at + 1] / 255) ^ 2.2 + 0.7152 * (cells[at + 2] / 255) ^ 2.2
          + 0.0722 * (cells[at + 3] / 255) ^ 2.2
        n = n + 1
      end
    end
  end
  local own = MEDIA.HaloCalm() == 2
  local want = math.Clamp(tune.rimLevel / math.max(sum / n, 1e-3), 1, own and tune.softRimBoost or tune.rimBoost)
  local lift = screen.rimLift or want
  local follow = own and tune.softRimFollow or tune.rimFollow
  lift = lift + (want - lift) * math.min(1, dt * follow)
  screen.rimLift = lift
  return lift
end

local function lightRoom(ent, screen, dt)
  local lit = screen.lit
  if not lit or RealTime() - screen.litAt > 1 or not screen.shown then return end
  local shown = screen.glow
  if not shown then
    shown = { lit[1], lit[2], lit[3] }
    screen.glow = shown
  end
  local share = math.min(1, dt * 25)
  lit[4] = lit[4] or math.max(lit[1], lit[2], lit[3])
  shown[4] = shown[4] or lit[4]
  for i = 1, 4 do shown[i] = shown[i] + (lit[i] - shown[i]) * share end
  local r, g, b = shown[1], shown[2], shown[3]
  r, g, b = oneColour(r, g, b)
  screen.colour, screen.colourAt = screen.colour or Color(0, 0, 0), RealTime()
  screen.colour.r, screen.colour.g, screen.colour.b = r, g, b
  local bright = shown[4] / 255
  if bright < 0.02 then return end
  local surfaceAt, normal, down, width, height = face(ent)
  local distance = MEDIA.ViewPos():Distance(surfaceAt)
  if distance > lightRange then return end
  if screen.cells then
    local shape = shapeOf(ent)


    local lift = rimLift(screen, dt)
    local calm = MEDIA.HaloCalm()
    local glow = (calm > 0 and calm ~= 3) and bright ^ tune.halo * lift or bright
    MEDIA.Backlight(ent, screen.cells, ent:LocalToWorld(shape.center), normal, down, width, height, shape.depth, glow)
  end
  local light = DynamicLight(ent:EntIndex())
  if not light then return end
  local brightness = tune.floor + bright * tune.gain

  local shade = render.GetLightColor(surfaceAt + normal * 4)
  light.pos = surfaceAt + normal * math.max(24, width * 0.3)
  light.r, light.g, light.b = r, g, b
  light.brightness = brightness * math.Clamp(1 - math.max(shade.x, shade.y, shade.z) / tune.daylight, 0.1, 1)
  light.size = width * tune.reach + tune.extra
  light.decay = 800
  light.dietime = CurTime() + 0.15
  local em = lightPanel.emitter
  lightPanel.forward, lightPanel.down = normal, down
  em.center, em.width, em.height = surfaceAt, width, height
  light.noworld = true
  MEDIA.Pool(ent, surfaceAt + normal * math.max(8, height * 0.25), r, g, b, brightness,
    width * tune.reach + tune.extra, lightPanel, nil, patchColours(screen, r, g, b, share))
end

hook.Add("Think", "media.screens.light", function()
  if not roomLight:GetBool() or not enabled:GetBool() then return end
  local dt = math.min(FrameTime(), 0.1)
  for ent, screen in pairs(screens) do
    if IsValid(ent) then lightRoom(ent, screen, dt) end
  end
end)

