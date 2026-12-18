-- oink.industries
-- lua source: addons/rp_media/lua/media/shows/classic.lua
local kit = MEDIA.ShowKit
local ease, bandOf, hueColor = kit.ease, kit.bandOf, kit.hueColor
local bassBand, midBand, highBand = kit.bassBand, kit.midBand, kit.highBand
local beatGap = 0.2
local hueSway = 25

local function new()
  return { bass = 0, mid = 0, high = 0, level = 0, pulse = 0, peak = 0, peakAt = 0,
    average = 0, beatAt = 0, sway = 0, shown = 0, air = 0, r = 255, g = 138, b = 31, hue = 28,
    color = Color(255, 138, 31), sums = { bass = 0, mid = 0, high = 0 },
    ceiling = { bass = 0.05, mid = 0.08, high = 0.04 } }
end

local function step(s, input)
  local spectrum, fresh, dt, now = input.spectrum, input.fresh, input.dt, input.now
  local rawBass, rawMid, rawHigh = bandOf(s, bassBand, spectrum, fresh, dt), bandOf(s, midBand, spectrum, fresh, dt),
    bandOf(s, highBand, spectrum, fresh, dt)

  s.bass = rawBass > s.bass and Lerp(0.7, s.bass, rawBass) or math.Approach(s.bass, rawBass, dt * 4)
  s.mid = ease(s.mid, rawMid, 12, dt)
  s.high = ease(s.high, rawHigh, 15, dt)
  local loud = rawBass * 0.5 + rawMid * 0.35 + rawHigh * 0.15
  s.level = ease(s.level, loud, loud > s.level and 20 or 3, dt)

  local beat = rawBass > 0.55 and rawBass > s.average * 1.35 and now - s.beatAt > beatGap
  s.average = ease(s.average, rawBass, 2, dt)
  s.pulse = beat and 1 or s.pulse * math.exp(-dt * 5)
  if beat then s.beatAt = now end

  if s.level >= s.peak then
    s.peak, s.peakAt = s.level, now
  elseif now - s.peakAt > 0.35 then
    s.peak = math.max(s.level, s.peak - dt * 0.5)
  end

  s.sway = s.sway + dt * 0.5 + (beat and 0.35 or 0)
  s.shown = ease(s.shown, s.sway, 1.5, dt)
  s.air = ease(s.air, rawHigh, 0.5, dt)
  local saturation = input.saturation
  s.hue = (input.hue + (input.sway and hueSway or 0) * math.sin(s.shown)) % 360
  s.saturation = saturation
  s.r, s.g, s.b = hueColor(s.hue, saturation * (1 - 0.3 * s.air))
end

MEDIA.RegisterShow({ id = "classic", label = "Classic", new = new, step = step })

