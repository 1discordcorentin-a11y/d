-- oink.industries
-- lua source: addons/rp_media/lua/media/light/main_backlight.lua
local L = MEDIA.LightAlgo("main")
local side = 8
local steps, inner = 16, 12
local wide = 2.5
local lift = 0.35
local reach = 40
local restTime = 0.25
local fadeTime = 0.15
local vivid = 1.15
local power = 1
local follow = 5
local peak = 1.2
local rise, throwShare = 0.18, 8
local tilt, beam, cornerShare = 30, 1, 0.6
local washShare, washSpan, falloff = 0.25, 4, 0.7
local mixReach, litTop = 4, 3
local round = 0.6
local rimSamples = 6
local glowShare = 0.5
local lowLight = 0.35
local ceiling = 0.8
local warm = { 1, 0.95, 0.86 }
local shine, glowTop = 0.1, 0.45

local linear = {}
for v = 0, 255 do linear[v] = (v / 255) ^ 2.2 end

local material = CreateMaterial("media_backlight", "UnlitGeneric", {
  ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$additive"] = 1, ["$nocull"] = 1,
})

local halos = {}
local targets, taken = {}, {}

local function targetFor(halo)
  local slot = 1
  while taken[slot] do slot = slot + 1 end
  taken[slot], halo.slot = true, slot
  targets[slot] = targets[slot] or GetRenderTargetEx("media_backlight_wide_" .. slot, side * 2, side,
    RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, 4 + 8, 0, IMAGE_FORMAT_RGB888)
  return targets[slot]
end

local function drop(ent)
  local halo = halos[ent]
  if not halo then return end
  if halo.mesh then halo.mesh:Destroy() end
  if halo.slot then taken[halo.slot] = nil end
  halos[ent] = nil
end

local ray, traced = L.WorldRay, L.WorldHit

local function marks(length, spread)
  local found = {}
  for i = steps, 1, -1 do found[#found + 1] = -spread * (i / steps) ^ 2 end
  for i = 0, inner do found[#found + 1] = length * i / inner end
  for i = 1, steps do found[#found + 1] = length + spread * (i / steps) ^ 2 end
  return found
end

local function build(center, normal, down, width, height, depth)
  local back = depth / 2 + math.max(24, height * 0.5)
  local wallAt, wall
  for sign = -1, 1, 2 do
    if ray(center, center + normal * (sign * back)) and math.abs(traced.HitNormal:Dot(normal)) > 0.85 then
      local far = (center - traced.HitPos):Dot(traced.HitNormal)
      if not wallAt or far < wallAt then wallAt, wall = far, Vector(traced.HitNormal) end
    end
  end
  if not wall then return end
  local gap = math.max(0, wallAt - depth / 2)
  local throw = height * rise + gap + depth * 0.5
  local spread = throw * throwShare
  local strength = 1 / (1 + gap / (height * 0.4))
  local forward = wall:Cross(down)
  forward:Normalize()
  local along = forward:Cross(wall)
  local corner = center - wall * wallAt - forward * (width / 2) - along * (height / 2)
  local add = L.PaintShare(center - wall * (wallAt - 4))
  local dark = math.Clamp((add / 255 * glowTop - shine) / (glowTop - shine), 0, 1)
  local level = peak * strength * (lowLight + (1 - lowLight) * dark)
  local rimX, rimY, rimS, rimOX, rimOY = {}, {}, {}, {}, {}
  local function emitter(x, y, s, ox, oy)
    local n = #rimX + 1
    rimX[n], rimY[n], rimS[n], rimOX[n], rimOY[n] = x, y, s, ox, oy
  end
  for edge = 0, 3 do
    local long = edge < 2 and width or height
    for i = 0, rimSamples - 1 do
      local t = (i + 0.5) / rimSamples * long
      local s = long / rimSamples
      if edge == 0 then emitter(t, 0, s, 0, -1)
      elseif edge == 1 then emitter(t, height, s, 0, 1)
      elseif edge == 2 then emitter(0, t, s, -1, 0)
      else emitter(width, t, s, 1, 0) end
    end
  end
  local diagonal = math.sqrt(0.5)
  local cornerSize = (width + height) / rimSamples * cornerShare
  emitter(0, 0, cornerSize, -diagonal, -diagonal)
  emitter(width, 0, cornerSize, diagonal, -diagonal)
  emitter(0, height, cornerSize, -diagonal, diagonal)
  emitter(width, height, cornerSize, diagonal, diagonal)
  local h = throw
  local tiltSin, tiltCos = math.sin(math.rad(tilt)), math.cos(math.rad(tilt))
  local function irradiance(x, y)
    local e = 0
    for n = 1, #rimX do
      local dx, dy = x - rimX[n], y - rimY[n]
      local d2 = dx * dx + dy * dy + h * h
      local d = math.sqrt(d2)
      local aim = ((dx * rimOX[n] + dy * rimOY[n]) * tiltSin + h * tiltCos) / d
      if aim > 0 then
        e = e + rimS[n] * aim ^ beam * (h / d) / d2
      end
    end
    return e
  end
  local columns, rows = marks(width, spread), marks(height, spread)
  local points = {}
  local top = 0
  for row = 1, #rows do
    for column = 1, #columns do
      local x, y = columns[column], rows[row]
      local at = corner + forward * x + along * y
      local point = { lit = 0, at = at }
      if ray(at + wall * reach, at - wall * reach) and traced.HitNormal:Dot(wall) > 0.5 then
        point.at = traced.HitPos + traced.HitNormal * lift
        local nearX, nearY = math.Clamp(x, 0, width), math.Clamp(y, 0, height)
        local outX, outY = x - nearX, y - nearY
        local far = math.sqrt(outX * outX + outY * outY)
        local t = outY ~= 0 and math.min(1, math.abs(x - width / 2) / (width / 2))
          or math.min(1, math.abs(y - height / 2) / (height / 2))
        local shaped = far * (1 + round * t * t * far / (far + height))
        if shaped < spread then
          local window = 1 - (shaped / spread) ^ 2
          point.e = irradiance(x, y)
          point.far, point.window = shaped, window * window
          top = math.max(top, point.e)
        end
        point.mixed = math.min(1, far / (throw * mixReach))
        point.u = (0.5 + nearX / width * (side - 1)) / side
        point.v = (0.5 + nearY / height * (side - 1)) / side
      end
      points[#points + 1] = point
    end
  end
  if top <= 0 then return end
  local washReach = throw * washSpan
  for _, point in ipairs(points) do
    if point.e then
      local e = point.e / top + washShare / (1 + point.far / washReach)
      local lit = math.min(1, (e / (1 + washShare)) ^ falloff) * point.window * level * litTop * 255
      point.lit = 255 * (1 - math.exp(-lit / 255))
    end
  end
  local corners = {}
  for row = 0, #rows - 2 do
    for column = 1, #columns - 1 do
      local a = points[row * #columns + column]
      local b = points[row * #columns + column + 1]
      local c = points[(row + 1) * #columns + column + 1]
      local d = points[(row + 1) * #columns + column]
      if a.lit + b.lit + c.lit + d.lit > 0 then
        local n = #corners
        corners[n + 1], corners[n + 2], corners[n + 3], corners[n + 4] = a, b, c, d
      end
    end
  end
  if #corners == 0 then return end
  local made = Mesh(material)
  mesh.Begin(made, MATERIAL_QUADS, #corners / 2)
  for layer = 0, 1 do
    for i = 1, #corners do
      local point = corners[i]
      local mixed = point.mixed or 0
      local lit = point.lit * (layer == 0 and 1 - mixed or mixed)
      mesh.Position(point.at)
      mesh.TexCoord(0, ((point.u or 0) + layer) / 2, point.v or 0)
      mesh.Color(lit, lit, lit, add * glowShare)
      mesh.AdvanceVertex()
    end
  end
  mesh.End()
  return made
end

function L.Backlight(ent, cells, center, normal, down, width, height, depth, bright)
  local halo = halos[ent]
  local now = RealTime()
  if not halo then
    halo = { shown = {} }
    halos[ent] = halo
  end
  halo.cells, halo.till, halo.bright = cells, now + fadeTime * 2, bright or 1
  local moved = not halo.center or halo.center:DistToSqr(center) > 0.25
    or halo.normal:Dot(normal) < 0.999 or halo.down:Dot(down) < 0.999
  if moved then
    halo.center, halo.normal, halo.down, halo.movedAt = Vector(center), Vector(normal), Vector(down), now
    if halo.mesh then halo.mesh:Destroy() end
    halo.mesh, halo.laid = nil, false
  elseif not halo.laid and now - halo.movedAt > restTime then
    halo.mesh, halo.laid = build(center, normal, down, width, height, depth), true
  end
end

local function soft(shown, column, row)
  local r, g, b, weight = 0, 0, 0, 0
  for y = math.max(0, row - 1), math.min(side - 1, row + 1) do
    for x = math.max(0, column - 1), math.min(side - 1, column + 1) do
      local at = (y * side + x) * 3
      local share = (x == column and y == row) and 2 or 1
      r, g, b = r + shown[at + 1] * share, g + shown[at + 2] * share, b + shown[at + 3] * share
      weight = weight + share
    end
  end
  return r / weight, g / weight, b / weight
end

local rim, shares = {}, {}
for cell = 0, side * side - 1 do
  local x, y = cell % side, math.floor(cell / side)
  if x == 0 or y == 0 or x == side - 1 or y == side - 1 then rim[#rim + 1] = cell end
end
for cell = 0, side * side - 1 do
  local x, y = cell % side, math.floor(cell / side)
  local found, sum = {}, 0
  for n = 1, #rim do
    local far = (rim[n] % side - x) ^ 2 + (math.floor(rim[n] / side) - y) ^ 2
    found[n] = math.exp(-far / (2 * wide * wide))
    sum = sum + found[n]
  end
  for n = 1, #rim do found[n] = found[n] / sum end
  shares[cell] = found
end

local function run(shown, cell)
  local found = shares[cell]
  local r, g, b = 0, 0, 0
  for n = 1, #rim do
    local at, share = rim[n] * 3, found[n]
    r, g, b = r + shown[at + 1] * share, g + shown[at + 2] * share, b + shown[at + 3] * share
  end
  return r, g, b
end

local function rich(r, g, b)
  local grey = 0.2126 * r + 0.7152 * g + 0.0722 * b
  r = math.max(0, grey + (r - grey) * vivid) * warm[1]
  g = math.max(0, grey + (g - grey) * vivid) * warm[2]
  b = math.max(0, grey + (b - grey) * vivid) * warm[3]
  local scale = 2 * ceiling / (1 + 0.2126 * r + 0.7152 * g + 0.0722 * b) * 255
  return math.min(255, r * scale), math.min(255, g * scale), math.min(255, b * scale)
end

hook.Add("PreRender", "media.backlight.main", function()
  if not next(halos) then return end
  local now = RealTime()
  local share = math.min(1, math.min(FrameTime(), 0.1) * follow)
  for ent, halo in pairs(halos) do
    if not IsValid(ent) or now > halo.till then
      drop(ent)
    elseif halo.mesh then
      local cells, shown = halo.cells, halo.shown
      local fresh = #shown ~= #cells
      for i = 1, #cells do
        local want = linear[math.Clamp(math.floor(cells[i] or 0), 0, 255)]
        shown[i] = fresh and want or shown[i] + (want - shown[i]) * share
      end
      halo.target = halo.target or targetFor(halo)
      render.PushRenderTarget(halo.target)
      cam.Start2D()
      for cell = 0, side * side - 1 do
        local x, y = cell % side, math.floor(cell / side)
        local r, g, b = rich(soft(shown, x, y))
        surface.SetDrawColor(r, g, b, 255)
        surface.DrawRect(x, y, 1, 1)
        r, g, b = rich(run(shown, cell))
        surface.SetDrawColor(r, g, b, 255)
        surface.DrawRect(side + x, y, 1, 1)
      end
      cam.End2D()
      render.PopRenderTarget()
    end
  end
end)

hook.Add("PostDrawOpaqueRenderables", "media.backlight.main", function(_, skybox, skybox3d)
  if skybox3d or not next(halos) then return end
  local now = RealTime()
  for _, halo in pairs(halos) do
    if halo.mesh and halo.target and now <= halo.till then
      local share = math.min(1, (halo.till - now) / fadeTime) * power * halo.bright
      material:SetTexture("$basetexture", halo.target)
      L.PaintLight(material, halo.mesh, share, share, share)
    end
  end
  render.OverrideBlend(false)
end)

