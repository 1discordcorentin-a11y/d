-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_show.lua
MEDIA.Shows = MEDIA.Shows or {}
local byId = {}
for _, show in ipairs(MEDIA.Shows) do byId[show.id] = show end

function MEDIA.RegisterShow(show)
  if byId[show.id] then
    for i, old in ipairs(MEDIA.Shows) do
      if old.id == show.id then MEDIA.Shows[i] = show end
    end
  else
    MEDIA.Shows[#MEDIA.Shows + 1] = show
  end
  byId[show.id] = show
end

local choice = CreateClientConVar("media_speaker_show", "classic", true, false,
  "How the speakers follow the music: classic or any other registered show")

function MEDIA.CurrentShow()
  return byId[choice:GetString()] or MEDIA.Shows[1]
end

local kit = {}
MEDIA.ShowKit = kit

kit.bassBand = { name = "bass", from = 3, to = 10, floor = 0.05, scale = 0.77 }
kit.midBand = { name = "mid", from = 11, to = 92, floor = 0.08, scale = 0.81 }
kit.highBand = { name = "high", from = 93, to = 512, floor = 0.04, scale = 0.75 }

function kit.ease(from, to, rate, dt) return Lerp(math.min(1, dt * rate), from, to) end

function kit.bandSum(s, band, spectrum, fresh)
  local sums = s.sums
  if fresh then
    local sum = 0
    if spectrum then
      for i = band.from, band.to do sum = sum + (spectrum[i] or 0) end
      sum = sum * band.scale
    end
    sums[band.name] = sum
  end
  return sums[band.name]
end

function kit.bandOf(s, band, spectrum, fresh, dt)
  local sum = kit.bandSum(s, band, spectrum, fresh)
  local ceiling = s.ceiling
  local top = math.max(sum, ceiling[band.name] * (1 - dt * 0.15), band.floor)
  ceiling[band.name] = top
  return sum / top
end

local hues = setmetatable({}, { __mode = "k" })

function kit.hueOf(color)
  local hue = hues[color]
  if not hue then
    hue = { ColorToHSV(color) }
    hues[color] = hue
  end
  return hue[1], hue[2]
end

function kit.hueColor(hue, saturation)
  local at = hue % 360 / 60
  local low = 255 * (1 - saturation)
  local mid = math.floor(low + (255 - low) * (1 - math.abs(at % 2 - 1)) + 0.5)
  low = math.floor(low + 0.5)
  if at < 1 then return 255, mid, low end
  if at < 2 then return mid, 255, low end
  if at < 3 then return low, 255, mid end
  if at < 4 then return low, mid, 255 end
  if at < 5 then return mid, low, 255 end
  return 255, low, mid
end

local states = setmetatable({}, { __mode = "k" })
local input = {}

function MEDIA.ShowOf(device)
  local show = MEDIA.CurrentShow()
  local s = states[device]
  if not s or s.show ~= show then
    s = show.new()
    s.show, s.frame = show, -1
    s.color = s.color or Color(s.r or 255, s.g or 255, s.b or 255)
    states[device] = s
  end
  local frame = FrameNumber()
  if s.frame == frame then return s end
  s.frame = frame

  local spectrum, taken
  if MEDIA.Spectrum then
    local _
    spectrum, _, taken = MEDIA.Spectrum(device)
  end
  input.fresh = taken ~= s.taken
  s.taken = taken
  input.spectrum = spectrum
  input.dt, input.now = math.min(FrameTime(), 0.1), RealTime()

  local shown = MEDIA.ScreenColour and MEDIA.ScreenColour(device)
  if shown then
    input.hue, input.saturation = ColorToHSV(shown)
  else
    input.hue, input.saturation = kit.hueOf(MEDIA.AccentOf(device).color)
  end
  input.sway = not shown

  show.step(s, input)
  local color = s.color
  color.r, color.g, color.b = s.r, s.g, s.b
  return s
end

