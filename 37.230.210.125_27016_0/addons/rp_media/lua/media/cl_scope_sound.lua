-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_scope_sound.lua
local fftBins = 96
local points = 200
local window = 2048 / 44100

local frequency, phase, cosines, sines = {}, {}, {}, {}

for k = 1, fftBins do
  frequency[k] = k * 44100 / 2048
  phase[k] = (k * 2.399963) % (2 * math.pi)
  for i = 0, points - 1 do
    local angle = 2 * math.pi * frequency[k] * window * i / (points - 1)
    cosines[k * points + i] = math.cos(angle)
    sines[k * points + i] = math.sin(angle)
  end
end

local bandSets = {}

local function bandsOf(count)
  local bands = bandSets[count]
  if bands then return bands end
  bands = { from = {}, to = {}, lift = {} }
  local hz = 44100 / 2048
  for i = 1, count do
    local low = 30 * (16000 / 30) ^ ((i - 1) / count)
    local high = 30 * (16000 / 30) ^ (i / count)
    bands.from[i] = math.floor(low / hz) + 1
    bands.to[i] = math.max(bands.from[i], math.floor(high / hz))
    bands.lift[i] = 3 * math.log(math.sqrt(low * high) / 60) / math.log(2)
  end
  bandSets[count] = bands
  return bands
end

local scopes = setmetatable({}, { __mode = "k" })

local function scopeOf(ent)
  local scope = scopes[ent]
  if not scope then
    scope = { fft = {}, bins = {}, wave = {}, spectra = {},
      level = 0, peak = 0, runs = {}, view = {}, fullAt = -1, glanceAt = -1, readAt = -1, waveTop = 0, waveTopAt = 0 }
    for k = 1, fftBins do scope.bins[k] = 0 end
    for i = 0, points - 1 do scope.wave[i] = 0 end
    scopes[ent] = scope
  end
  return scope
end

local function spectrumOf(scope, count)
  local spectrum = scope.spectra[count]
  if not spectrum then
    spectrum = { bars = {}, caps = {} }
    for i = 1, count do spectrum.bars[i], spectrum.caps[i] = 0, 0 end
    scope.spectra[count] = spectrum
  end
  return spectrum
end

local function meterLevel(amplitude)
  if amplitude <= 0.001 then return 0 end
  return math.Clamp((20 * math.log10(amplitude) + 60) / 60, 0, 1)
end

local function eased(share, dt)
  return 1 - (1 - share) ^ (dt * 60)
end

local function updateBars(scope, channel, count, dt, ease)
  local fft, bands, spectrum = scope.fft, bandsOf(count), spectrumOf(scope, count)
  local bars, caps = spectrum.bars, spectrum.caps
  local from, to, lift = bands.from, bands.to, bands.lift
  for i = 1, count do
    local value = 0
    if channel then
      for j = from[i], to[i] do
        local bin = fft[j]
        if bin and bin > value then value = bin end
      end
    end
    local height = value > 0 and math.Clamp((20 * math.log10(value) + lift[i] + 54) / 50, 0, 1) or 0
    local bar = bars[i]
    bar = height > bar and height or bar + (height - bar) * ease
    bars[i] = bar
    local cap = caps[i] - dt * 0.5
    caps[i] = bar > cap and bar or cap
  end
end

local analysisStep = 1 / 144

local function update(scope, ent, wantWave, barCount, again, dt)
  local bins, out = scope.bins, scope.wave
  local amplitude = 0
  local binEase, barEase, levelEase = eased(0.6, dt), eased(0.2, dt), eased(0.5, dt)
  local channel
  if wantWave or barCount then
    local spectrum
    spectrum, channel = MEDIA.Spectrum(ent)
    scope.fft = spectrum or scope.fft
  else
    channel = MEDIA.AudioChannel(ent)
  end
  if channel then
    local left, right = channel:GetLevel()
    amplitude = math.max(left or 0, right or 0)
  end
  if channel and wantWave then
    local fft = scope.fft
    local strongest, strongestK = 0, 1
    for k = 1, fftBins do
      local value = fft[k + 1] or 0
      bins[k] = bins[k] + (value - bins[k]) * binEase
      if bins[k] > strongest then strongest, strongestK = bins[k], k end
    end
    local now = RealTime()
    local cycle = 1 / frequency[strongestK]
    local start = now - ((now + phase[strongestK] / (2 * math.pi) * cycle) % cycle)
    for i = 0, points - 1 do out[i] = 0 end
    for k = 1, fftBins do
      local m = bins[k]
      if m > strongest * 0.02 then
        local a = 2 * math.pi * frequency[k] * start + phase[k]
        local sa, ca = math.sin(a) * m, math.cos(a) * m
        local base = k * points
        for i = 0, points - 1 do
          out[i] = out[i] + sa * cosines[base + i] + ca * sines[base + i]
        end
      end
    end
    local top = 0
    for i = 0, points - 1 do top = math.max(top, math.abs(out[i])) end
    local gain = top > 0 and math.min(amplitude, 1) / top or 0
    for i = 0, points - 1 do out[i] = out[i] * gain end
  elseif wantWave then
    for k = 1, fftBins do bins[k] = 0 end
    for i = 0, points - 1 do out[i] = out[i] * (1 - barEase) end
  end

  if barCount then updateBars(scope, channel, barCount, dt, barEase) end
  if again then return end

  local level = meterLevel(amplitude)
  scope.level = scope.level + (level - scope.level) * levelEase
  scope.peak = math.max(scope.level, scope.peak - dt * 0.36)
end

MEDIA.ScopeSound = {
  points = points,
  analysisStep = analysisStep,
  scopeOf = scopeOf,
  spectrumOf = spectrumOf,
  update = update,
}

