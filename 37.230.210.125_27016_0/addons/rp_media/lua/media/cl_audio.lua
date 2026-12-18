-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_audio.lua
local volume = CreateClientConVar("media_volume", "1", true, false, "Media player volume (0-1)", 0, 1)

local soundQuality = CreateClientConVar("media_sound_quality", "192", true, false,
  "The sound's bitrate, kbps: 192 or 96", 96, 320)
local soundMode = CreateClientConVar("media_sound_mode", "3d", true, false,
  "How the sound plays: 3d (from the speakers, positional) or stereo (like headphones)")


function MEDIA.SoundTier()
  return soundQuality:GetInt() == 96 and 96 or 192
end


function MEDIA.SoundMode()
  return soundMode:GetString() == "stereo" and "stereo" or "3d"
end


local function tiered(url)
  if url == "" then return url end
  return url .. "?q=" .. MEDIA.SoundTier()
end

if cvar and cvar.Register and cvar.GetValue then
  cvar.Register("boombox_volume")
    :SetDefault(1)
    :AddMetadata("State", "RPMenu")
    :AddMetadata("Menu", "Boombox volume")
    :AddMetadata("Catagory", "Sound")
    :AddMetadata("Type", "number")
end

function MEDIA.Volume()
  if cvar and cvar.GetValue then
    local value = tonumber(cvar.GetValue("boombox_volume"))
    if value then return math.Clamp(value, 0, 1) * volume:GetFloat() end
  end
  return volume:GetFloat()
end

local Heard = MEDIA.Heard

local clock = { seen = nil, samples = {}, offset = nil }
local clockSamples = 20

local function sampleClock()
  local value = GetGlobal2Float("MediaClock", -1)
  if value < 0 or value == clock.seen then return end
  clock.seen = value
  local sample = value - RealTime()
  if clock.offset and sample < clock.offset - 1 then clock.samples = {} end
  local samples = clock.samples
  samples[#samples + 1] = sample
  if #samples > clockSamples then table.remove(samples, 1) end
  clock.offset = math.max(unpack(samples))
end

hook.Add("Think", "media.clock", sampleClock)

function MEDIA.ServerNow()
  if not clock.offset then sampleClock() end
  return RealTime() + (clock.offset or 0)
end

local heard = MEDIA.Live.heard
local channels = MEDIA.Live.channels


local function heardState(state)
  local old = state.handover
  if old and (state.fade or 0) < 0.5 then return old end
  return state
end

local function delayOf(ent)
  local state = channels[ent:EntIndex()]
  return state and heardState(state).delay or MEDIA.StreamStartBehind
end

local function heardOf(ent)
  local h = heard[ent]
  if not h then
    h = Heard.new()
    heard[ent] = h
  end
  local frame = FrameNumber()
  if h.frame == frame then return h end
  h.frame = frame
  local track, position = ent:GetNW2String("MediaTrack", ""), ent:GetNW2Float("MediaPos", 0)
  local at, rate = ent:GetNW2Float("MediaPosAt", 0), ent:GetNW2Float("MediaRate", 0)
  local paused = ent:GetNW2String("MediaStatus", "idle") == "paused"
  local stream = ent:GetNW2String("MediaStream", "")
  local seen = h.seen
  if not seen or seen.at ~= at or seen.track ~= track or seen.position ~= position
    or seen.rate ~= rate or seen.paused ~= paused or seen.stream ~= stream then
    seen = { track = track, position = position, at = at, rate = rate, paused = paused, stream = stream }
    h.seen = seen
    h:observe(seen, MEDIA.ServerNow(), delayOf(ent))
  end
  return h
end

function MEDIA.Position(ent)
  ent = MEDIA.Root(ent)
  local status = ent:GetNW2String("MediaStatus", "idle")
  if status ~= "playing" and status ~= "paused" then return nil end
  local duration = ent:GetNW2Float("MediaDuration", 0)
  local position = heardOf(ent):position(MEDIA.ServerNow(), delayOf(ent))
  if duration > 0 then position = math.min(position, duration) end
  return math.max(0, position), duration
end

function MEDIA.Playing(ent)
  ent = MEDIA.Root(ent)
  local status = ent:GetNW2String("MediaStatus", "idle")
  if status ~= "playing" and status ~= "paused" then return nil end
  local track, position, rate = heardOf(ent):playing(MEDIA.ServerNow(), delayOf(ent))
  if not track or track == "" then return nil end
  return track, position, rate
end

local function mediaLevel(ent)
  return heardOf(ent):muted(MEDIA.ServerNow()) and 0 or 1
end

local function retire(state)
  if state and IsValid(state.channel) then state.channel:Stop() end
end

local function close(index)
  local state = channels[index]
  if state then
    retire(state.handover)
    retire(state)
  end
  channels[index] = nil
end


local function keepHeard(state)
  local kept = heardState(state)
  if kept == state then retire(state.handover) else retire(state) end
  kept.handover, kept.fade = nil, nil
  if IsValid(kept.channel) and kept.channel:GetState() ~= GMOD_CHANNEL_STOPPED then return kept end
  retire(kept)
end

local emitterStep = 0.25
local emitterSets, emittersAt = {}, -1

local function ownEmitters(device, linked)
  local full, silent = MEDIA.HearRange(device)
  local out = { { ent = device, full = full, silent = silent } }
  local speakers = linked[device]
  if speakers then
    for i = 1, #speakers do out[#out + 1] = speakers[i] end
  end
  return out
end

local function refreshEmitters()
  local linked, sets = {}, {}
  for class, kind in pairs(MEDIA.Speakers) do
    for _, speaker in ipairs(ents.FindByClass(class)) do
      local device = speaker:GetNW2Entity("MediaSource")
      if IsValid(device) then
        local list = linked[device] or {}
        list[#list + 1] = { ent = speaker, full = kind.full, silent = kind.silent }
        linked[device] = list
      end
    end
  end
  local following = {}
  for class in pairs(MEDIA.Classes) do
    for _, device in ipairs(ents.FindByClass(class)) do
      sets[device] = ownEmitters(device, linked)
      if MEDIA.Root(device) ~= device then following[#following + 1] = device end
    end
  end
  for _, device in ipairs(following) do
    local set, own = sets[MEDIA.Root(device)], sets[device]
    if set then
      for i = 1, #own do set[#set + 1] = own[i] end
    end
  end
  emitterSets, emittersAt = sets, RealTime() + emitterStep
end

local function emittersOf(ent)
  if RealTime() >= emittersAt then refreshEmitters() end
  local set = emitterSets[ent]
  if not set then
    refreshEmitters()
    set = emitterSets[ent] or ownEmitters(ent, {})
  end
  return set
end
MEDIA.Emitters = emittersOf

hook.Add("EntityRemoved", "media.emitters", function() emittersAt = -1 end)

local sideStep = 24
local ray = { mask = MASK_SOLID }
local rayOut, rayBack = {}, {}

local function throughWall(eye, source, ignored)
  ray.start, ray.endpos, ray.filter, ray.output = eye, source, ignored, rayOut
  util.TraceLine(ray)
  if not rayOut.Hit then return 1 end
  ray.start, ray.endpos, ray.output = source, eye, rayBack
  util.TraceLine(ray)
  local cover = rayBack.Hit and rayOut.HitPos:Distance(rayBack.HitPos) or rayOut.HitPos:Distance(source)
  local share = math.Clamp((cover - MEDIA.WallThin) / (MEDIA.WallThick - MEDIA.WallThin), 0, 1)
  return Lerp(share, MEDIA.ObstructedThin, MEDIA.ObstructedThick)
end

local function obstructionVolume(emitter, eye, source, emitters)
  local ignored = player.GetAll()
  for _, other in ipairs(emitters) do ignored[#ignored + 1] = other.ent end
  local straight = throughWall(eye, source, ignored)
  local across = (source - eye):Cross(vector_up)
  if across:LengthSqr() < 1 then return straight end
  across:Normalize()
  across:Mul(sideStep)
  return (straight + throughWall(eye, source + across, ignored) + throughWall(eye, source - across, ignored)) / 3
end

local function obstructionOf(state, emitter, eye, source, now, emitters)
  local index = emitter.ent:EntIndex()
  local o = state.obstructions[index]
  if not o then
    local value = obstructionVolume(emitter, eye, source, emitters)
    o = { value = value, target = value, nextCheck = now + 0.25 }
    state.obstructions[index] = o
  elseif now >= o.nextCheck then
    o.target = obstructionVolume(emitter, eye, source, emitters)
    o.nextCheck = now + 0.25
  end
  if o.value ~= o.target then o.value = math.Approach(o.value, o.target, FrameTime() * 2.5) end
  o.seen = now
  return o.value
end

local listenDistance = 64

local sqrt = math.sqrt
local atan2, cos, sin = math.atan2, math.cos, math.sin
local orbitSpeed = 0.2 * 2 * math.pi

local function mix(state, ent)
  local eye, now = MEDIA.ViewPos(), RealTime()
  local ex, ey, ez = eye:Unpack()
  local emitters = emittersOf(ent)
  local power, sx, sy, sz = 0, 0, 0, 0
  local nearestDistance, nx, ny, nz
  local reach = 0
  for i = 1, #emitters do
    local emitter = emitters[i]
    if IsValid(emitter.ent) then
      local pos = emitter.ent:WorldSpaceCenter()
      local dx, dy, dz = pos:Unpack()
      dx, dy, dz = dx - ex, dy - ey, dz - ez
      local distance = dx * dx + dy * dy + dz * dz
      if not nearestDistance or distance < nearestDistance then nearestDistance, nx, ny, nz = distance, dx, dy, dz end
      local silent = emitter.silent
      if silent > reach then reach = silent end
      local length = sqrt(distance)
      local t = (silent - length) / (silent - emitter.full)
      if t > 0 then
        if t > 1 then t = 1 end
        local gain = t * t * (3 - 2 * t) * obstructionOf(state, emitter, eye, pos, now, emitters)
        local weight = gain * gain
        power = power + weight
        if weight > 0 and length > 1 then
          local share = weight / length
          sx, sy, sz = sx + dx * share, sy + dy * share, sz + dz * share
        end
      end
    end
  end
  for index, o in pairs(state.obstructions) do
    if o.seen ~= now then state.obstructions[index] = nil end
  end

  if state.flat then return math.min(1, sqrt(power)) end

  local tx, ty, tz = 0, 0, 1
  if power > 0 then
    local length = sqrt(sx * sx + sy * sy + sz * sz)
    local side = length / power
    if side > 0.001 then
      tx, ty, tz = sx / length * side, sy / length * side, 1 + (sz / length - 1) * side
    end
  elseif nearestDistance and nearestDistance >= 1 then
    tx, ty, tz = nx, ny, nz
  end
  local length = sqrt(tx * tx + ty * ty + tz * tz)
  if length < 0.01 then tx, ty, tz = 0, 0, 1 else tx, ty, tz = tx / length, ty / length, tz / length end

  local direction = state.direction
  if direction then
    local share = math.min(1, FrameTime() * 6)
    local x = direction[1] + (tx - direction[1]) * share
    local y = direction[2] + (ty - direction[2]) * share
    local z = direction[3] + (tz - direction[3]) * share
    length = sqrt(x * x + y * y + z * z)
    if length >= 0.01 then tx, ty, tz = x / length, y / length, z / length end
    direction[1], direction[2], direction[3] = tx, ty, tz
  else
    state.direction = { tx, ty, tz }
  end
  if ent:GetNW2String("MediaPreset", "") == "orbit" then

    local turn = (tx * tx + ty * ty > 0.0001 and atan2(ty, tx) or 0) + now * orbitSpeed
    tx, ty, tz = cos(turn), sin(turn), 0
  end
  local at = state.at
  if not at then
    at = Vector()
    state.at = at
  end
  at:SetUnpacked(ex + tx * listenDistance, ey + ty * listenDistance, ez + tz * listenDistance)
  return math.min(1, sqrt(power)), at, reach
end

local sfx = GetConVar("volume_sfx")

local function loudness(state, ent, channel)
  local volume = MEDIA.Volume() * MEDIA.DeviceGain(ent) * mediaLevel(ent) * state.level
    * math.min(ent:GetNW2Float("MediaVolume", 1), 1) / math.max(sfx:GetFloat(), 0.05)
  if state.volume ~= volume then
    state.volume = volume
    channel:SetVolume(volume)
  end
end


local function place(state, ent, channel, share)
  local level, pos, reach = mix(state, ent)
  if share then level = level * share end
  if not state.flat then
    channel:SetPos(pos)
    if state.reach ~= reach then
      state.reach = reach
      channel:Set3DFadeDistance(reach, reach * 2)
    end
  end
  state.level = level
  loudness(state, ent, channel)
end

local function inRange(ent, open)
  local margin = (open and MEDIA.StreamOpen or MEDIA.StreamClose) - MEDIA.HearSilent
  local eye = MEDIA.ViewPos()
  for _, emitter in ipairs(emittersOf(ent)) do
    if IsValid(emitter.ent) and eye:DistToSqr(emitter.ent:WorldSpaceCenter()) <= (emitter.silent + margin) ^ 2 then
      return true
    end
  end
  return false
end


function MEDIA.Streaming(ent)
  local state = channels[MEDIA.Root(ent):EntIndex()]
  local channel = state and heardState(state).channel
  return IsValid(channel) and channel:GetState() ~= GMOD_CHANNEL_STOPPED
end

local function failed(state, reason)
  state.failures = state.failures + 1
  state.retryAt = RealTime() + math.min(30, 2 ^ state.failures)
  if state.failures <= 2 then
    MsgC(Color(255, 140, 0), "[media] Stream failed to open: ", tostring(reason), "\n")
  end
end

local function open(index, ent, url)
  local state = channels[index]
  local flat = MEDIA.SoundMode() == "stereo"
  if not state or state.url ~= url or state.flat ~= flat then



    local base = ent:GetNW2String("MediaStream", "")
    local kept = state and state.base == base and keepHeard(state)
    if not kept then close(index) end
    state = { ent = ent, url = url, base = base, failures = 0, retryAt = 0, obstructions = {}, flat = flat }
    if kept then state.handover, state.fade = kept, 0 end
    channels[index] = state
  end
  if state.opening or IsValid(state.channel) or RealTime() < state.retryAt then return end

  state.opening = true
  state.openedAt = RealTime()
  state.delay, state.streamAt = nil, nil
  sound.PlayURL(url, state.flat and "noblock noplay" or "3d mono noblock noplay", function(channel, errorId, errorName)
    if channels[index] ~= state then
      if IsValid(channel) then channel:Stop() end
      return
    end
    state.opening = false
    if not IsValid(channel) then return failed(state, errorName or errorId) end
    if not IsValid(ent) then
      channel:Stop()
      return
    end
    state.channel = channel
    state.reach, state.volume = nil, nil

    for _, tag in ipairs(channel:GetTagsHTTP() or {}) do
      local at = tag:match("^[Xx]%-[Mm]edia%-[Aa]t:%s*([%d%.%-]+)")
      if at then state.streamAt = tonumber(at) end
    end
    place(state, ent, channel, state.fade)

    if not state.handover then channel:Play() end
  end)
end

local function wanted(ent, index)
  if MEDIA.Root(ent) ~= ent then return nil end
  local url = tiered(ent:GetNW2String("MediaStream", ""))
  local status = ent:GetNW2String("MediaStatus", "idle")
  if url == "" or status == "idle" then return nil end
  if not inRange(ent, not channels[index]) then return nil end
  return url
end

local function keepOpen(ent, seen)
  if seen[ent:EntIndex()] then return end
  local index = ent:EntIndex()
  local url = wanted(ent, index)
  if not url then return end
  seen[index] = true
  local state = channels[index]

  local waiting = state and state.handover and not state.startedAt
  if state and not waiting and IsValid(state.channel) and state.channel:GetState() == GMOD_CHANNEL_STOPPED then
    state.channel = nil
    failed(state, "connection lost")
  end
  open(index, ent, url)
end

timer.Create("media.channels", 0.5, 0, function()
  local seen = {}
  for class in pairs(MEDIA.Classes) do
    for _, ent in ipairs(ents.FindByClass(class)) do ProtectedCall(keepOpen, ent, seen) end
  end
  for index in pairs(channels) do
    if not seen[index] then close(index) end
  end
end)

local function measure(state, channel)
  if channel:GetState() ~= GMOD_CHANNEL_PLAYING then return end
  local played = channel:GetTime()
  if played <= 0 then return end

  state.delay = math.max(0, MEDIA.StreamStartBehind + (RealTime() - state.openedAt) - played)
end


local fadeTime, waitLimit, startLead = 0.15, 5, 0.08

local nudge, stepTolerance = 0.1, 0.002



local function inStep(state, old, now)
  local channel = state.channel
  local lag = state.streamAt and old.streamAt
    and (old.streamAt + old.channel:GetTime()) - (state.streamAt + channel:GetTime())
  if lag and math.abs(lag) > stepTolerance and now - state.startedAt < waitLimit then
    channel:SetPlaybackRate(lag > 0 and 1 + nudge or 1 - nudge)
    return false
  end
  channel:SetPlaybackRate(1)
  return true
end






local function handOver(state, ent)
  local old, channel = state.handover, state.channel
  local oldChannel = old.channel
  local ready = IsValid(channel)
  if not IsValid(oldChannel) or oldChannel:GetState() == GMOD_CHANNEL_STOPPED then
    retire(old)
    state.handover, state.fade = nil, nil
    if ready then channel:Play() end
    return
  end
  local now = RealTime()
  local target = (state.streamAt and old.streamAt) and state.streamAt - old.streamAt or state.openedAt - old.openedAt

  if ready and not state.startedAt and (channel:GetBufferedTime() >= 0.5
    and oldChannel:GetTime() + startLead >= target or now - state.openedAt > waitLimit) then
    state.startedAt = now
    channel:Play()
  end
  if state.startedAt and not state.inStep and channel:GetTime() > 0 then state.inStep = inStep(state, old, now) end
  if state.inStep then
    state.fade = math.min(1, state.fade + FrameTime() / fadeTime)
    if state.fade >= 1 then
      retire(old)
      state.handover, state.fade = nil, nil
      return
    end
  end
  place(old, ent, oldChannel, 1 - state.fade)
end

local cuts = {}

hook.Add("Think", "media.channels", function()
  for index, state in pairs(channels) do
    local ent, channel = state.ent, state.channel
    if not IsValid(ent) then
      close(index)
    else
      if tiered(ent:GetNW2String("MediaStream", "")) ~= state.url then
        local url = wanted(ent, index)
        if url then cuts[index] = url end
      end
      if state.handover then handOver(state, ent) end
      if IsValid(channel) then
        measure(state, channel)
        place(state, ent, channel, state.fade)
      end
    end
  end
  for index, url in pairs(cuts) do
    cuts[index] = nil
    open(index, channels[index].ent, url)
  end
end)

local heardSfx = sfx:GetFloat()

local function followSfx()
  local now = sfx:GetFloat()
  if now == heardSfx then return end
  heardSfx = now
  for _, state in pairs(channels) do
    for _, s in ipairs({ state, state.handover }) do
      if s.level and IsValid(s.ent) and IsValid(s.channel) then loudness(s, s.ent, s.channel) end
    end
  end
end

hook.Add("PreRender", "media.sfx", followSfx)
hook.Add("DrawOverlay", "media.sfx", followSfx)

function MEDIA.AudioChannel(ent)
  ent = MEDIA.Root(ent)
  local state = channels[ent:EntIndex()]
  local channel = state and heardState(state).channel
  if not IsValid(channel) or channel:GetState() ~= GMOD_CHANNEL_PLAYING then return nil end
  if mediaLevel(ent) == 0 then return nil end
  return channel
end

local spectrumStep = 1 / 100

function MEDIA.Spectrum(ent)
  local channel = MEDIA.AudioChannel(ent)
  if not channel then return nil end
  local state = channels[MEDIA.Root(ent):EntIndex()]
  local now = RealTime()
  if not state.spectrum then
    state.spectrum, state.spectrumAt = {}, -1
  end
  if now >= state.spectrumAt then
    state.spectrumAt = now + spectrumStep
    channel:FFT(state.spectrum, FFT_2048)
  end
  return state.spectrum, channel, state.spectrumAt
end

function MEDIA.StreamState(ent)
  if IsValid(ent) then ent = MEDIA.Root(ent) end
  if not IsValid(ent) or ent:GetNW2String("MediaStatus", "idle") ~= "playing" then return nil end
  local index = ent:EntIndex()
  local url = wanted(ent, index)
  if not url then return nil end
  local state = channels[index]
  local channel = state and (state.handover or state.url == url) and heardState(state).channel
  if not IsValid(channel) or channel:GetState() == GMOD_CHANNEL_STOPPED then return { state = "connecting" } end
  local played = channel:GetTime()
  if channel:GetState() == GMOD_CHANNEL_PLAYING and played > 0 then return nil end
  local ahead = channel:GetBufferedTime() - played
  return { state = "buffering", progress = math.Clamp(ahead / MEDIA.StreamStartBehind, 0, 1) }
end

local debugFile = "media_debug.txt"

local function debugReport()
  local lines = { os.date("%H:%M:%S") .. string.format(" RealTime %.2f CurTime %.2f, server clock %.2f (offset %.2f, samples %d)",
    RealTime(), CurTime(), MEDIA.ServerNow(), clock.offset or 0, #clock.samples) }
  local function say(text) lines[#lines + 1] = text end
  for index, state in pairs(channels) do
    local ent, channel = state.ent, state.channel
    if IsValid(ent) then
      say(string.format("[media] %s #%d", ent:GetClass(), index))
      if IsValid(channel) then
        local played = channel:GetTime()
        say(string.format("  audio: behind %.2f s (intended %.2f), opened %.1f s ago, played %.2f s, buffered ahead %.2f s",
          state.delay or -1, MEDIA.StreamStartBehind, RealTime() - (state.openedAt or RealTime()), played,
          channel:GetBufferedTime() - played))
      else
        say("  audio: channel not open")
      end
      for _, emitter in ipairs(emittersOf(ent)) do
        if IsValid(emitter.ent) then
          say(string.format("  emitter %s #%d: %.0f units away, range %d-%d", emitter.ent:GetClass(), emitter.ent:EntIndex(),
            MEDIA.ViewPos():Distance(emitter.ent:WorldSpaceCenter()), emitter.full, emitter.silent))
        end
      end
      local track, position = MEDIA.Playing(ent)
      say(string.format("  heard: track %s, %.2f s; server: %.2f s", tostring(track), position or -1,
        ent:GetNW2Float("MediaPos", 0) + (MEDIA.ServerNow() - ent:GetNW2Float("MediaPosAt", 0)) * ent:GetNW2Float("MediaRate", 0)))
      local screen = MEDIA.ScreenDebug and MEDIA.ScreenDebug(ent)
      if screen then say("  screen: " .. screen) end
    end
  end
  local text = table.concat(lines, "\n") .. "\n"
  Msg(text)
  file.Append(debugFile, text)
end

concommand.Add("media_debug", function()
  debugReport()
  timer.Simple(10, debugReport)
  print("[media] second sample in 10 s; both are written to garrysmod/data/" .. debugFile)
end)

hook.Add("EntityRemoved", "media.channels", function(ent, fullUpdate)
  if fullUpdate then return end
  if MEDIA.Classes[ent:GetClass()] then close(ent:EntIndex()) end
end)

local fitted, fittedCount = {}, 0

local function cutTo(text, chars)
  local stop = utf8.offset(text, chars + 1)
  return stop and string.sub(text, 1, stop - 1) or text
end

local function measureFit(text, font, width)
  surface.SetFont(font)
  local full = surface.GetTextSize(text)
  if full <= width then return text, full end
  local low, high = 0, (utf8.len(text) or #text) - 1
  while low < high do
    local mid = math.ceil((low + high) / 2)
    if surface.GetTextSize(cutTo(text, mid) .. "…") <= width then low = mid else high = mid - 1 end
  end
  local result = cutTo(text, low) .. "…"
  return result, surface.GetTextSize(result)
end

local function fit(text, font, width)
  local key = font .. "\0" .. width .. "\0" .. text
  local hit = fitted[key]
  if hit then return hit[1], hit[2] end
  if fittedCount >= 256 then fitted, fittedCount = {}, 0 end
  local result, size = measureFit(text, font, width)
  fitted[key] = { result, size }
  fittedCount = fittedCount + 1
  return result, size
end

MEDIA.Fit = fit

