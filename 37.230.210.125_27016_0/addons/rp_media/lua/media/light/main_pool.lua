-- oink.industries
-- lua source: addons/rp_media/lua/media/light/main_pool.lua
local L = MEDIA.LightAlgo("main")

local coarse, fine = 6, 24
local pointsAFrame = 24
local restTime = 0.25
local lift = 0.2
local reach, hollow = 40, 40
local step = 4
local bounce, fill = 0.4, 0.6
local strides, snaps = 8, 10
local fadeTime = 0.15
local tint, shine, glow = 1.6, 0.1, 0.8
local daylight = 0.4
local umbra = 0.08
local tracesAFrame = pointsAFrame * 3
local spent = 0

local material = CreateMaterial("media_pool", "UnlitGeneric", {
  ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$additive"] = 1, ["$nocull"] = 1,
})

local pools = {}
local sides = { Vector(0, 0, -1), Vector(0, 0, 1), Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0) }
local trace, traced = { mask = MASK_SOLID_BRUSHONLY }, {}
trace.output = traced

local function ray(from, to)
  trace.start, trace.endpos = from, to
  spent = spent + 1
  util.TraceLine(trace)
  return traced.Hit and traced.HitWorld
end
L.WorldRay, L.WorldHit = ray, traced

local function surfaces(pos, size)
  local found = {}
  for i = 1, #sides do
    if ray(pos, pos + sides[i] * size) then
      local normal = traced.HitNormal
      local far = (pos - traced.HitPos):Dot(normal)
      local known = false
      for j = 1, #found do
        if found[j].normal:Dot(normal) > 0.98 and math.abs(found[j].far - far) < 2 then known = true end
      end
      if not known and far > 0 and far < size * 0.95 then
        found[#found + 1] = { normal = normal, far = far, at = pos - normal * far }
      end
    end
  end
  return found
end

function L.PaintShare(at)
  local shade = render.GetLightColor(at)
  local dark = math.Clamp(1 - math.max(shade.x, shade.y, shade.z) / daylight, 0, 1)
  return (shine + (glow - shine) * dark) / glow * 255
end

local from, to = Vector(), Vector()
local strong = 1
local upright = 3
local aside = 1.5
local function mark(i, cells)
  local t = i / cells * 2 - 1
  return t < 0 and -(-t) ^ 1.5 or t ^ 1.5
end

local layouts = {}

layouts.squares = {
  straight = true,
  line = function(cells) return cells + 1 end,
  at = function(row, column, cells, radius)
    return mark(column, cells) * radius, mark(row, cells) * radius
  end,
}

layouts.rings = {
  closed = true,
  line = function(cells) return cells * 2 end,
  at = function(row, column, cells, radius)
    local out, turn = radius * (row / cells) ^ 1.5, column / cells * math.pi
    return math.cos(turn) * out, math.sin(turn) * out
  end,
}

local function lightOf(em, size, x, y, z, hnx, hny, hnz, probe)
  local count, area, ex, ey, ez, parts = #em.x, em.area, em.x, em.y, em.z, em.parts
  local fx, fy, fz = em.fx, em.fy, em.fz
  local total = 0
  for k = 1, count do
    local dx, dy, dz = x - ex[k], y - ey[k], z - ez[k]
    local d2 = dx * dx + dy * dy + dz * dz
    local d = math.sqrt(d2)
    if d > 0 and d < size then
      local out = (dx * fx + dy * fy + dz * fz) / d
      local into = -(dx * hnx + dy * hny + dz * hnz) / d
      if out > 0 and into > 0 then
        local q = d2 / (size * size)
        q = 1 - q * q
        local e = area * out * into / (math.pi * d2 + area) * q * q
        parts[k], total = e, total + e
      end
    end
  end
  if total <= 0 then return 0 end
  if probe then return 1 - math.exp(-total * em.expose) end
  total = 0
  for k = 1, count do
    if parts[k] > 0 then
      from:SetUnpacked(x + hnx, y + hny, z + hnz)
      to:SetUnpacked(ex[k] + fx, ey[k] + fy, ez[k] + fz)
      if ray(from, to) then parts[k] = parts[k] * umbra end
      total = total + parts[k]
    end
  end
  local lit = 1 - math.exp(-total * em.expose)
  local scale = lit / total
  for k = 1, count do parts[k] = parts[k] * scale end
  return lit
end

local function grid(pos, size, cells, found, index, points, front, layout, set)
  local surface = found[index]
  local normal = surface.normal
  local across = normal:Cross(math.abs(normal.z) < 0.9 and Vector(0, 0, 1) or Vector(1, 0, 0))
  across:Normalize()
  local up = normal:Cross(across)
  local radius = math.sqrt(size * size - surface.far * surface.far)
  local nx, ny, nz = normal:Unpack()
  local ax, ay, az = across:Unpack()
  local ux, uy, uz = up:Unpack()
  local sx, sy, sz = surface.at:Unpack()
  local px, py, pz = pos:Unpack()
  local fx, fy, fz, deep, rise, behind
  local dx0, dy0, dz0, tall
  local bw, bh, sx0, sy0, sz0
  local surfaceShare = 1
  local real
  local em = front and front.emitter
  if em then
    em.fx, em.fy, em.fz = front.forward:Unpack()
  elseif front then
    fx, fy, fz = front.forward:Unpack()
    deep = 1 / front.depth ^ 2 - 1
    real = front.real
    if front.ahead and math.abs(normal:Dot(front.forward)) < 0.7 then surfaceShare = front.ahead end
    rise, behind = front.rise, front.behind
    if front.down then
      dx0, dy0, dz0 = front.down:Unpack()
      tall = front.flat ^ 2 - 1
      if front.box and front.real then
        bw, bh = front.box[1], front.box[2]
        local side = front.forward:Cross(front.down)
        sx0, sy0, sz0 = side:Unpack()
      end
    end
  end
  local xs, ys, zs, lits, adds, backs = points.x, points.y, points.z, points.lit, points.add, points.back
  local first = #lits
  local add = L.PaintShare(surface.at + normal * 4)
  local room = pos + normal * (size * bounce)
  if ray(pos, room) then room = traced.HitPos + traced.HitNormal * 8 end
  local x, y, z
  local function spot(c, r, probe)
    if em then for k = 1, #em.parts do em.parts[k] = 0 end end
    x, y, z = sx + ax * c + ux * r, sy + ay * c + uy * r, sz + az * c + uz * r
    from:SetUnpacked(x + nx * reach, y + ny * reach, z + nz * reach)
    to:SetUnpacked(x - nx * hollow, y - ny * hollow, z - nz * hollow)
    if not ray(from, to) then return end
    local hx, hy, hz = traced.HitPos:Unpack()
    local hnx, hny, hnz = traced.HitNormal:Unpack()
    local own = hnx * nx + hny * ny + hnz * nz
    if own <= 0.5 then return end
    if (math.abs((sx - hx) * nx + (sy - hy) * ny + (sz - hz) * nz) > step) ~= set then return end
    for i = 1, #found do
      if i ~= index then
        local other = found[i].normal
        local its = hnx * other.x + hny * other.y + hnz * other.z
        if its > own or its == own and i < index then return end
      end
    end
    x, y, z = hx + hnx * lift, hy + hny * lift, hz + hnz * lift
    if em then return lightOf(em, size, x, y, z, hnx, hny, hnz, probe) end
    local dx, dy, dz = x - px, y - py, z - pz
    local far = dx * dx + dy * dy + dz * dz
    local over = 0
    if bw then
      local u, v = dx * dx0 + dy * dy0 + dz * dz0, dx * sx0 + dy * sy0 + dz * sz0
      local cu = u > bh and bh or u < -bh and -bh or u
      local cv = v > bw and bw or v < -bw and -bw or v
      dx, dy, dz = dx - dx0 * cu - sx0 * cv, dy - dy0 * cu - sy0 * cv, dz - dz0 * cu - sz0 * cv
      far = dx * dx + dy * dy + dz * dz
      over = u - cu
    end
    local share = 1
    if real then
      local facing = far > 0 and -(dx * hnx + dy * hny + dz * hnz) / math.sqrt(far) or 1
      share = math.max(0, facing)
      if share <= 0 then return 0 end
    end
    if front then
      local ahead = dx * fx + dy * fy + dz * fz
      if behind then
        local off = ahead + rise
        local straight = off > 0 and off / math.sqrt(far + 2 * ahead * rise + rise * rise) or 0
        share = share * (behind + (1 - behind) * straight ^ aside)
      end
      if ahead > 0 then far = far + ahead * ahead * deep end
      if tall and not bw then
        local up = dx * dx0 + dy * dy0 + dz * dz0
        far = far + up * up * tall
      end
    end
    if real then far = far + over * over * (upright * upright - 1) end
    far = math.sqrt(far)
    local size = bw and size - bw or size
    if far >= size then return 0 end
    to:SetUnpacked(x + nx, y + ny, z + nz)
    if ray(pos, to) then
      if ray(room, to) then return end
      share = share * fill
    end
    if not real then return (1 - far / size) ^ 2 * share * surfaceShare end
    local near = far / (size * 0.55)
    return math.min(1, (1 - (far / size) ^ 2) ^ 2 / (1 + near * near) * share * strong * surfaceShare)
  end
  local function bring(c0, r0, c, r)
    if not spot(c0, r0, true) then return end
    local near, past = 0, 1
    for stride = 1, strides - 1 do
      local way = stride / strides
      if not spot(c0 + (c - c0) * way, r0 + (r - r0) * way, true) then past = way break end
      near = way
    end
    for _ = 1, snaps do
      local mid = (near + past) / 2
      if spot(c0 + (c - c0) * mid, r0 + (r - r0) * mid, true) then near = mid else past = mid end
    end
    return spot(c0 + (c - c0) * near, r0 + (r - r0) * near)
  end
  local at, line, straight = layout.at, layout.line(cells), layout.straight
  for row = 0, cells do
    for column = 0, line - 1 do
      local c, r = at(row, column, cells, radius)
      local lit = spot(c, r)
      local back = not lit
      if back then
        lit = straight and (bring(c, 0, c, r) or bring(0, r, c, r)) or bring(0, 0, c, r)
        if not lit and set then
          for side = 1, 4 do
            local nextRow = row + (side == 1 and -1 or side == 2 and 1 or 0)
            local nextColumn = column + (side == 3 and -1 or side == 4 and 1 or 0)
            if layout.closed then nextColumn = nextColumn % line end
            if nextRow >= 0 and nextRow <= cells and nextColumn >= 0 and nextColumn < line then
              local c0, r0 = at(nextRow, nextColumn, cells, radius)
              lit = bring(c0, r0, c, r)
              if lit then break end
            end
          end
        end
        if not lit then
          lit = 0
          x, y, z = sx + ax * c + ux * r, sy + ay * c + uy * r, sz + az * c + uz * r
        end
      end
      local n = #lits + 1
      xs[n], ys[n], zs[n], lits[n], adds[n], backs[n] = x, y, z, lit * 255, add, back
      if em then
        local parts, weights = em.parts, points.w
        for k = 1, #parts do weights[k][n] = lit > 0 and parts[k] * 255 or 0 end
      end
      if n % pointsAFrame == 0 or spent >= tracesAFrame then
        spent = 0
        coroutine.yield()
      end
    end
  end
  return first
end

local function thin(points, a, b, c, d)
  local xs, ys, zs = points.x, points.y, points.z
  local px, py, pz = xs[c] - xs[a], ys[c] - ys[a], zs[c] - zs[a]
  local qx, qy, qz = xs[d] - xs[b], ys[d] - ys[b], zs[d] - zs[b]
  local nx, ny, nz = py * qz - pz * qy, pz * qx - px * qz, px * qy - py * qx
  local long = math.max(px * px + py * py + pz * pz, qx * qx + qy * qy + qz * qz)
  return nx * nx + ny * ny + nz * nz < (long * 0.1) ^ 2
end

local function laid(points, a, b, c, d, surface, set)
  local xs, ys, zs = points.x, points.y, points.z
  local x, y, z = (xs[a] + xs[b] + xs[c] + xs[d]) / 4, (ys[a] + ys[b] + ys[c] + ys[d]) / 4, (zs[a] + zs[b] + zs[c] + zs[d]) / 4
  local normal = surface.normal
  local nx, ny, nz = normal:Unpack()
  from:SetUnpacked(x + nx * reach, y + ny * reach, z + nz * reach)
  to:SetUnpacked(x - nx * hollow, y - ny * hollow, z - nz * hollow)
  if not ray(from, to) or traced.HitNormal:Dot(normal) <= 0.5 then return false end
  local off = math.abs((surface.at - traced.HitPos):Dot(normal))
  if set then return off > step / 2 end
  return off <= step * 2
end

local function build(pos, size, cells, front, layout)
  local points, corners = { x = {}, y = {}, z = {}, lit = {}, add = {}, back = {}, w = {} }, {}
  local em = front and front.emitter
  local count = em and #em.x or 1
  if em then for k = 1, count do points.w[k] = {} end end
  local lits, backs = points.lit, points.back
  local found = surfaces(pos, size)
  for pass = 1, #found * 2 do
    local index, set = math.ceil(pass / 2), pass % 2 == 0
    local surface = found[index]
    local first = grid(pos, size, cells, found, index, points, front, layout, set)
    local line = layout.line(cells)
    for row = 0, cells - 1 do
      for column = 1, layout.closed and line or line - 1 do
        local a = first + row * line + column
        local b = first + row * line + column % line + 1
        local c, d = b + line, a + line
        local edge = backs[a] and backs[b] and backs[c] and backs[d] and thin(points, a, b, c, d)
        if not edge and lits[a] + lits[b] + lits[c] + lits[d] > 0 and laid(points, a, b, c, d, surface, set) then
          if math.abs(lits[a] - lits[c]) > math.abs(lits[b] - lits[d]) then a, b, c, d = b, c, d, a end
          local n = #corners
          corners[n + 1], corners[n + 2], corners[n + 3] = a, b, c
          corners[n + 4], corners[n + 5], corners[n + 6] = a, c, d
        end
      end
    end
    coroutine.yield()
  end
  if #corners == 0 then return end
  local made = {}
  for k = 1, count do
    local lit = em and points.w[k] or lits
    local kept = {}
    for i = 1, #corners, 3 do
      local a, b, c = corners[i], corners[i + 1], corners[i + 2]
      if lit[a] + lit[b] + lit[c] > 0 then
        local n = #kept
        kept[n + 1], kept[n + 2], kept[n + 3] = a, b, c
      end
    end
    if #kept > 0 then
      local one = Mesh(material)
      mesh.Begin(one, MATERIAL_TRIANGLES, #kept / 3)
      for i = 1, #kept do
        local at = kept[i]
        local v = lit[at]
        from:SetUnpacked(points.x[at], points.y[at], points.z[at])
        mesh.Position(from)
        mesh.Color(v, v, v, points.add[at])
        mesh.AdvanceVertex()
      end
      mesh.End()
      made[k] = one
    end
    coroutine.yield()
  end
  return made
end

local function clear(made)
  if not made then return end
  for _, one in pairs(made) do one:Destroy() end
end

local function drop(ent)
  local pool = pools[ent]
  if pool then clear(pool.mesh) end
  pools[ent] = nil
end

local function work(pool, pos, size, front, layout)
  local now = RealTime()
  if not pool.seen or pool.seen:DistToSqr(pos) > 0.25
    or (front and pool.facing and pool.facing:Dot(front.forward) < 0.9999) then
    pool.seen, pool.movedAt = Vector(pos), now
    pool.facing = front and Vector(front.forward)
  end
  local job = pool.job
  if not job then
    local moved = not pool.pos or pool.pos:DistToSqr(pos) > 4 or math.abs(pool.size - size) > size * 0.1
      or pool.real ~= (front and front.real or false)
      or (front and pool.forward and pool.forward:Dot(front.forward) < 0.999)
      or pool.emitter ~= (front and front.emitter and true or false)
      or (front and front.down and pool.down and pool.down:Dot(front.down) < 0.999)
      or (front and front.emitter and (pool.ew ~= front.emitter.width or pool.eh ~= front.emitter.height))
    if not moved and (pool.cells == fine or now - pool.movedAt < restTime) then return end
    job = { pos = Vector(pos), size = size, cells = moved and coarse or fine, run = coroutine.create(build) }
    job.front = front and { forward = Vector(front.forward), depth = front.depth, rise = front.rise,
      behind = front.behind, down = front.down and Vector(front.down), flat = front.flat,
      ahead = front.ahead, real = front.real, box = front.box and { front.box[1], front.box[2] } }
    local em = front and front.emitter
    if em then
      local side = front.forward:Cross(front.down)
      local columns, rows = em.columns, em.rows
      local made = { x = {}, y = {}, z = {}, parts = {}, area = em.width * em.height / (columns * rows) }
      for row = 0, rows - 1 do
        for column = 0, columns - 1 do
          local at = em.center + side * (((column + 0.5) / columns - 0.5) * em.width)
            + front.down * (((row + 0.5) / rows - 0.5) * em.height)
          local k = row * columns + column + 1
          made.x[k], made.y[k], made.z[k], made.parts[k] = at.x, at.y, at.z, 0
        end
      end
      local near = math.min(em.width, size * 0.5)
      local window = 1 - (near / size) ^ 4
      local whole = em.width * em.height
      local bare = whole / (math.pi * near * near + whole) * window * window
      local aim = math.min(0.85, (1 - near / size) ^ 1.5)
      made.expose = bare > 0 and -math.log(1 - aim) / bare or 1
      job.front.emitter = made
    end
    job.layout = layouts[layout] or layouts.squares
    pool.job = job
  end
  spent = 0
  local ok, made = coroutine.resume(job.run, job.pos, job.size, job.cells, job.front, job.layout)
  if not ok then ErrorNoHalt("media pool: " .. tostring(made) .. "\n") end
  if ok and coroutine.status(job.run) ~= "dead" then return end
  pool.job = nil
  clear(pool.mesh)
  pool.mesh, pool.pos, pool.size, pool.cells = ok and made or nil, job.pos, job.size, job.cells
  pool.real = job.front and job.front.real or false
  pool.forward = job.front and job.front.forward
  pool.down = job.front and job.front.down
  pool.emitter = job.front and job.front.emitter and true or false
  local em = front and front.emitter
  pool.ew, pool.eh = em and em.width, em and em.height
end

function L.Pool(ent, pos, r, g, b, brightness, size, front, layout, colours)
  local pool = pools[ent]
  if not pool then
    pool = {}
    pools[ent] = pool
  end
  pool.r, pool.g, pool.b = r / 255 * brightness, g / 255 * brightness, b / 255 * brightness
  pool.till = RealTime() + fadeTime * 2
  pool.bright, pool.colours = brightness / 255, colours
  work(pool, pos, size, front, layout)
end

local color = Vector()
local function paintPass(with, made, r, g, b, glowing)
  local k = glowing and glow or tint
  color:SetUnpacked(r * k, g * k, b * k)
  with:SetVector("$color", color)
  if glowing then
    render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
  else
    render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ONE, BLENDFUNC_ADD)
  end
  made:Draw()
end

function L.PaintLight(with, made, r, g, b)
  render.SetMaterial(with)
  paintPass(with, made, r, g, b, false)
  paintPass(with, made, r, g, b, true)
end

hook.Add("PostDrawOpaqueRenderables", "media.pools.main", function(_, skybox, skybox3d)
  if skybox3d or not next(pools) then return end
  local now = RealTime()
  for ent, pool in pairs(pools) do
    if not IsValid(ent) or now > pool.till then
      drop(ent)
    elseif pool.mesh then
      local share = math.min(1, (pool.till - now) / fadeTime)
      local colours = pool.emitter and pool.colours
      render.SetMaterial(material)
      for pass = 1, 2 do
        for k, one in pairs(pool.mesh) do
          local c = colours and colours[k]
          if c then
            local s = share * pool.bright
            paintPass(material, one, c[1] * s, c[2] * s, c[3] * s, pass == 2)
          else
            paintPass(material, one, pool.r * share, pool.g * share, pool.b * share, pass == 2)
          end
        end
      end
    end
  end
  render.OverrideBlend(false)
end)

