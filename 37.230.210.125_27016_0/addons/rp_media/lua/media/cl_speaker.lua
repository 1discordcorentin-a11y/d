-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_speaker.lua
local disc = Material("rp_media/shapes/disc.png", "smooth mips")
local ring = Material("rp_media/shapes/ring.png", "smooth mips")
local plate = Material("rp_media/shapes/plate.png", "smooth mips")

local drawRange = 1500
local scale = 0.05

local showOf = MEDIA.ShowOf
local hueColor = MEDIA.ShowKit.hueColor

local idle = { bass = 0, mid = 0, high = 0, level = 0, pulse = 0, peak = 0, hue = 28,
  r = 255, g = 138, b = 31 }

function MEDIA.LiveAccent(device)
  if device:GetNW2String("MediaStatus", "idle") ~= "playing" then return MEDIA.AccentOf(device).color end
  return showOf(device).color
end

local baffle, baffleEdge, screw = MEDIA.PlateColor, MEDIA.EdgeColor, Color(74, 74, 82)
local surround, cone, edge, cap, dome = Color(8, 8, 10), Color(42, 42, 48), Color(66, 66, 74), Color(18, 18, 22),
  Color(150, 150, 160)
local pingColor = Color(255, 200, 120)

local tint = Color(0, 0, 0)
local function musicColor(l, alpha)
  tint.r, tint.g, tint.b, tint.a = l.r, l.g, l.b, alpha or 255
  return tint
end

local fronts = setmetatable({}, { __mode = "k" })
local point = Vector()
local function onFace(ent, out, y)
  local front = fronts[ent]
  if not front then
    local c = ent:OBBCenter()
    front = { ent:OBBMaxs().x, c.y, c.z }
    fronts[ent] = front
  end
  point:SetUnpacked(front[1] + out, front[2] + y, front[3])
  return ent:LocalToWorld(point)
end

local function screwsOf(kind)
  local w, h = kind.width / scale, kind.height / scale
  local inset = w * 0.045
  return w / 2 - inset * 2.4, h / 2 - inset * 2.4, w * 0.014
end

local function drawBaffle(kind)
  local w, h = kind.width / scale, kind.height / scale
  local inset = w * 0.045
  surface.SetMaterial(plate)
  surface.SetDrawColor(baffleEdge)
  surface.DrawTexturedRect(-w / 2 + inset, -h / 2 + inset, w - inset * 2, h - inset * 2)
  surface.SetDrawColor(baffle)
  surface.DrawTexturedRect(-w / 2 + inset + 3, -h / 2 + inset + 3, w - inset * 2 - 6, h - inset * 2 - 6)
  local sx, sy, r = screwsOf(kind)
  surface.SetMaterial(disc)
  surface.SetDrawColor(screw)
  surface.DrawTexturedRect(-sx - r, -sy - r, r * 2, r * 2)
  surface.DrawTexturedRect(sx - r, -sy - r, r * 2, r * 2)
  surface.DrawTexturedRect(-sx - r, sy - r, r * 2, r * 2)
  surface.DrawTexturedRect(sx - r, sy - r, r * 2, r * 2)
end

local driverOut = 0.15
local placed = {}
local function drawDrivers(drivers, l, playing, out, up, side)
  local count = #drivers
  for i = 1, count do
    local driver = drivers[i]
    local tweeter = driver.tweeter
    local swell = tweeter and l.high * 0.03 or l.bass * 0.07
    local push = driverOut + (tweeter and 0 or l.bass * 0.5)
    local shift = push / math.max(out - push, 1)
    local at = placed[i]
    if not at then
      at = {}
      placed[i] = at
    end
    at.x, at.y = side * shift / scale, (-driver.y + (up - driver.y) * shift) / scale
    at.r, at.k, at.swell, at.tweeter = driver.r / scale, 1 + swell, swell, tweeter
  end
  surface.SetMaterial(disc)
  surface.SetDrawColor(surround)
  for i = 1, count do
    local at = placed[i]
    local r = at.r * 1.1
    surface.DrawTexturedRect(at.x - r, at.y - r, r * 2, r * 2)
  end
  surface.SetMaterial(ring)
  if playing then
    surface.SetDrawColor(musicColor(l, math.min(255, 30 + 110 * l.level + 115 * l.pulse)))
    for i = 1, count do
      local at = placed[i]
      if not at.tweeter then
        local r = at.r * 1.1
        surface.DrawTexturedRect(at.x - r, at.y - r, r * 2, r * 2)
      end
    end
  end
  surface.SetMaterial(disc)
  surface.SetDrawColor(cone)
  for i = 1, count do
    local at = placed[i]
    local r = at.r * at.k
    surface.DrawTexturedRect(at.x - r, at.y - r, r * 2, r * 2)
  end
  surface.SetMaterial(ring)
  surface.SetDrawColor(edge)
  for i = 1, count do
    local at = placed[i]
    local r = at.r * at.k
    surface.DrawTexturedRect(at.x - r, at.y - r, r * 2, r * 2)
  end
  surface.SetDrawColor(surround)
  for i = 1, count do
    local at = placed[i]
    local r = at.r * at.k * 0.68
    surface.DrawTexturedRect(at.x - r, at.y - r, r * 2, r * 2)
  end
  surface.SetMaterial(disc)
  for i = 1, count do
    local at = placed[i]
    local r = at.r * (at.tweeter and 0.6 or 0.36) * (1 + at.swell * 2)
    surface.SetDrawColor(at.tweeter and dome or cap)
    surface.DrawTexturedRect(at.x - r, at.y - r, r * 2, r * 2)
  end
end

local function pingAge(ent)
  local since = CurTime() - ent:GetNW2Float("MediaPingAt", -10)
  if since >= 0 and since < 2 then return since end
end

local function drawLight(ent, kind, device, l, playing)
  local sx, sy, r = screwsOf(kind)
  local w = (sx - r * 2) * 2
  local since = pingAge(ent)
  local top = sy - 6
  surface.SetDrawColor(8, 8, 10)
  surface.DrawRect(-w / 2, top, w, 12)
  if since then
    if math.floor(since * 5) % 2 == 0 then
      surface.SetDrawColor(pingColor)
      surface.DrawRect(-w / 2, top, w, 12)
    end
  elseif device then
    local share = playing and math.max(0.1, l.level) or 0.1
    surface.SetDrawColor(l.r, l.g, l.b, playing and 255 or 120)
    surface.DrawRect(-w * share / 2, top, w * share, 12)
    if playing and l.peak > share + 0.03 then
      local at = w * math.min(1, l.peak) / 2
      surface.SetDrawColor(l.r, l.g, l.b, 170)
      surface.DrawRect(-at, top, 4, 12)
      surface.DrawRect(at - 4, top, 4, 12)
    end
  end
end

local glow = CreateClientConVar("media_speaker_light", "1", true, false,
  "Speakers light up their surroundings with the music")
local glowRange = 900
local glowFront = { depth = 1, behind = 0.2, rise = 14 }

local function drawGlow(ent, kind, l, distance)
  local power = math.min(1, l.level * 0.6 + l.pulse * 0.4)
  if power < 0.03 or distance > glowRange or not glow:GetBool() then return end
  local light = DynamicLight(ent:EntIndex())
  if not light then return end
  local pos = onFace(ent, 14, -kind.height * 0.2)
  local r, g, b = hueColor(l.hue, l.saturation or 1)
  local brightness = 0.3 + power * 1.2
  light.pos = pos
  light.r, light.g, light.b = r, g, b
  light.brightness = brightness
  light.size = (kind.width * 4 + 140 * power) * (1 - distance / glowRange * 0.5)
  light.decay = 800
  light.dietime = CurTime() + 0.15
  glowFront.forward = ent:GetForward()
  light.noworld = true
  MEDIA.Pool(ent, pos, r, g, b, brightness, kind.width * 4 + 140, glowFront, "rings")
end

local faceOut, pullDepth, nearPlane = -0.25, 0.15, 3
local function drawFace(ent, kind, device, l, facing, playing, eye)
  cam.Start3D2D(onFace(ent, faceOut, 0), facing, scale)
    drawBaffle(kind)
    local at, front = ent:WorldToLocal(eye), fronts[ent]
    local out, up, side = at.x - front[1] - faceOut, at.y - front[2], at.z - front[3]
    drawDrivers(kind.drivers, l, playing, out, up, side)
    drawLight(ent, kind, device, l, playing)
  cam.End3D2D()
end

local sources = setmetatable({}, { __mode = "k" })
local function sourceOf(ent)
  local known = sources[ent]
  local now = RealTime()
  if not known then
    known = { nil, 0 }
    sources[ent] = known
  end
  if now >= known[2] or (known[1] and not IsValid(known[1])) then
    local device = MEDIA.SpeakerSource(ent)
    known[1], known[2] = device and MEDIA.Root(device) or nil, now + 0.25
  end
  return known[1]
end

local fadeFrom = drawRange * 0.8

function MEDIA.DrawSpeaker(ent)
  ent:DrawModel()
  local kind = MEDIA.Speakers[ent:GetClass()]
  if not kind then return end
  local eye, pos = EyePos(), ent:WorldSpaceCenter()
  local distance = eye:Distance(pos)
  if distance > drawRange then return end

  local device = sourceOf(ent)
  local playing = device ~= nil and device:GetNW2String("MediaStatus", "idle") == "playing"
  local l = idle
  if playing then
    l = showOf(device)
  elseif device then
    local accent = MEDIA.AccentOf(device).color
    idle.r, idle.g, idle.b = accent.r, accent.g, accent.b
  end
  local normal = ent:GetForward()
  if (eye - pos):Dot(normal) <= 0 then return end
  local up = -ent:GetRight()
  local facing = up:Cross(normal):AngleEx(normal)
  local fade = 1 - math.Clamp((distance - fadeFrom) / (drawRange - fadeFrom), 0, 1)
  surface.SetAlphaMultiplier(fade)
  render.DepthRange(0, 1 - nearPlane * pullDepth / math.max(distance * distance, 64))
  MEDIA.Unexposed(drawFace, ent, kind, device, l, facing, playing, eye)
  render.DepthRange(0, 1)
  surface.SetAlphaMultiplier(1)
end

local glowing, glowingAt = {}, 0

hook.Add("Think", "media.speaker.glow", function()
  if not glow:GetBool() then return end
  local now = RealTime()
  if now >= glowingAt then
    glowingAt = now + 0.25
    for i = #glowing, 1, -1 do glowing[i] = nil end
    for class in pairs(MEDIA.Speakers) do
      for _, speaker in ipairs(ents.FindByClass(class)) do glowing[#glowing + 1] = speaker end
    end
  end
  local eye = MEDIA.ViewPos()
  for i = 1, #glowing do
    local ent = glowing[i]
    if IsValid(ent) and not ent:IsDormant() then
      local distance = eye:Distance(ent:WorldSpaceCenter())
      local device = distance <= glowRange and sourceOf(ent)
      if device and device:GetNW2String("MediaStatus", "idle") == "playing" then
        drawGlow(ent, MEDIA.Speakers[ent:GetClass()], showOf(device), distance)
      end
    end
  end
end)

local beam = Material("trails/laser")
local spark = Material("sprites/light_glow02_add")

local pinged, pingedAt = {}, 0

local function findPinged(now)
  pingedAt = now + 0.1
  for i = #pinged, 1, -1 do pinged[i] = nil end
  for class in pairs(MEDIA.Speakers) do
    for _, speaker in ipairs(ents.FindByClass(class)) do
      if pingAge(speaker) then pinged[#pinged + 1] = speaker end
    end
  end
end

hook.Add("PostDrawTranslucentRenderables", "media.speaker.ping", function(_, _, skybox3d)
  if skybox3d then return end
  local now = RealTime()
  if now >= pingedAt then findPinged(now) end
  for i = 1, #pinged do
    local speaker = pinged[i]
    local since = IsValid(speaker) and pingAge(speaker)
    local device = since and MEDIA.SpeakerSource(speaker)
    if device then
      local from, to = speaker:WorldSpaceCenter(), device:WorldSpaceCenter()
      local alpha = 255 * (1 - since / 2) ^ 0.5
      local color = ColorAlpha(pingColor, alpha)
      local length = from:Distance(to)
      render.SetMaterial(beam)
      render.DrawBeam(from, to, 5, -since * 2, length / 64 - since * 2, color)
      render.SetMaterial(spark)
      render.DrawSprite(to, 28, 28, color)
      render.DrawSprite(from, 16, 16, color)
      render.DrawSprite(LerpVector((since * 1.5) % 1, from, to), 14, 14, color)
    end
  end
end)

