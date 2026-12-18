-- oink.industries
-- lua source: addons/rp_media/lua/media/sh_config.lua
MEDIA = MEDIA or {}

MEDIA.Class = "ent_boombox"
MEDIA.Model = "models/props_lab/citizenradio.mdl"
MEDIA.ScreenModel = "models/hunter/plates/plate3x5.mdl"
MEDIA.Screens = {
  ent_media_screen = { name = "Screen", model = MEDIA.ScreenModel },
  ent_media_screen_small = { name = "Small screen", model = "models/hunter/plates/plate2x3.mdl" },
}
MEDIA.Classes = { [MEDIA.Class] = true }
for class in pairs(MEDIA.Screens) do MEDIA.Classes[class] = true end

function MEDIA.IsScreen(ent)
  return IsValid(ent) and MEDIA.Screens[ent:GetClass()] ~= nil
end
MEDIA.BodyMaterial = "models/debug/debugwhite"
MEDIA.BodyColor = Color(28, 28, 31)
MEDIA.EdgeColor = Color(52, 52, 58)
MEDIA.PlateColor = Color(17, 17, 20)

function MEDIA.AllOf(classes)
  local out = {}
  for class in pairs(classes) do
    for _, ent in ipairs(ents.FindByClass(class)) do out[#out + 1] = ent end
  end
  return out
end

local function byIndex(a, b) return a:EntIndex() < b:EntIndex() end

local function byId(list, id)
  for _, item in ipairs(list) do
    if item.id == id then return item end
  end
end

function MEDIA.IsDevice(ent)
  return IsValid(ent) and MEDIA.Classes[ent:GetClass()] == true
end

MEDIA.SpeakerClass = "ent_media_speaker"
MEDIA.Speakers = {
  ent_media_speaker = {
    name = "Speaker", model = "models/hunter/blocks/cube05x1x05.mdl", full = 250, silent = 1300,
    width = 24, height = 48, depth = 24,
    drivers = { { y = 19.4, r = 2.6, tweeter = true }, { y = 6.9, r = 8 }, { y = -11.3, r = 8 } },
  },
  ent_media_speaker_small = {
    name = "Small speaker", model = "models/hunter/blocks/cube025x05x025.mdl", full = 150, silent = 800,
    width = 12.4, height = 24.2, depth = 12.4,
    drivers = { { y = 7, r = 1.5, tweeter = true }, { y = -3, r = 5 } },
  },
}

function MEDIA.SpeakerRange() return GetGlobal2Int("MediaSpeakerRange", 3000) end
function MEDIA.SpeakersPerDevice() return GetGlobal2Int("MediaSpeakersPerDevice", 4) end

function MEDIA.IsSpeaker(ent)
  return IsValid(ent) and MEDIA.Speakers[ent:GetClass()] ~= nil
end

function MEDIA.SpeakerSource(speaker)
  local device = speaker:GetNW2Entity("MediaSource")
  if MEDIA.IsDevice(device) then return device end
end

function MEDIA.SpeakersOf(device)
  local out = {}
  for _, speaker in ipairs(MEDIA.AllOf(MEDIA.Speakers)) do
    if speaker:GetNW2Entity("MediaSource") == device then out[#out + 1] = speaker end
  end
  table.sort(out, byIndex)
  return out
end

function MEDIA.Root(ent)
  local source = ent:GetNW2Entity("MediaSource")
  if source ~= ent and MEDIA.IsDevice(source) and MEDIA.IsDevice(ent) then return source end
  return ent
end

function MEDIA.FollowersOf(device)
  local out = {}
  for _, other in ipairs(MEDIA.AllOf(MEDIA.Classes)) do
    if other ~= device and other:GetNW2Entity("MediaSource") == device then out[#out + 1] = other end
  end
  table.sort(out, byIndex)
  return out
end

MEDIA.HearFull = 100
MEDIA.HearSilent = 600
MEDIA.ScreenHearFull = 300
MEDIA.ScreenHearSilent = 1500
function MEDIA.HearRange(ent)
  if MEDIA.IsScreen(ent) then return MEDIA.ScreenHearFull, MEDIA.ScreenHearSilent end
  return MEDIA.HearFull, MEDIA.HearSilent
end
MEDIA.StreamOpen = 900
MEDIA.StreamClose = 1300
MEDIA.ObstructedThin = 0.5
MEDIA.ObstructedThick = 0.12
MEDIA.WallThin = 12
MEDIA.WallThick = 220


MEDIA.StreamStartBehind = 48 * 1024 / 12000

MEDIA.Font = "Roboto"

MEDIA.Icons = {
  "play", "pause", "skip", "next", "previous", "stop", "close", "plus", "up", "down", "loop", "shuffle",
  "search", "effects", "replay", "check", "trash", "star", "volume", "mute", "back", "forward",
  "warn", "music", "history", "list", "link", "unlink", "tower", "tv", "infinity",
  "users", "user", "building",
  "drum", "bolt", "moon", "water", "cloud", "door", "chip", "rotate", "headphones", "radio", "vote", "playlist", "save",
}
MEDIA.IconSizes = { 12, 14, 16, 18, 20, 22, 24, 26, 28, 32, 36, 40, 48, 56, 64 }

MEDIA.TvIcons = { "play", "pause", "back", "forward", "mouse", "volume", "volume-low", "mute" }

MEDIA.Net = {
  action = "media.action",
  view = "media.view",
  search = "media.search",
  notice = "media.notice",
  open = "media.open",
  done = "media.done",
  speaker = "media.speaker",
  stations = "media.stations",
  playlists = "media.playlists",
  sources = "media.sources",
}




MEDIA.Sources = MEDIA.Sources or { search = {}, links = {}, formats = {}, names = {} }

local function bands(from, gains)
  local out = {}
  for i, gain in ipairs(gains) do out[i] = { band = from + i - 1, gain = gain } end
  return out
end

MEDIA.Presets = {
  { id = "original", name = "Original", desc = "No effect", icon = "music", filters = { volume = 1 } },
  { id = "bassboost", name = "Bassboost", desc = "More bass", icon = "drum", filters = {
    volume = 0.75, equalizer = bands(0, { 0.25, 0.3, 0.25, 0.12, 0, 0, -0.05, -0.05, -0.05 }),
  } },
  { id = "nightcore", name = "Nightcore", desc = "Faster, higher", icon = "bolt", filters = {
    timescale = { rate = 1.25 },
  } },
  { id = "slowed", name = "Slowed + reverb", desc = "Slower, roomier", icon = "moon", filters = {
    volume = 0.9, timescale = { rate = 0.8 }, reverb = { mix = 0.35, room = 0.85, damp = 0.4, predelay = 20 },
  } },
  { id = "vaporwave", name = "Vaporwave", desc = "Slower, lower, wider", icon = "water", filters = {
    volume = 0.9, timescale = { rate = 0.72 }, lowPass = { smoothing = 2 },
    chorus = { mix = 0.4, rateHz = 0.4, depthMs = 4 }, reverb = { mix = 0.2, room = 0.6, damp = 0.5, predelay = 10 },
  } },
  { id = "dreamscape", name = "Dreamscape", desc = "Soft and dreamy", icon = "cloud", filters = {
    volume = 0.85, lowPass = { smoothing = 4 }, chorus = { mix = 0.3, rateHz = 0.25, depthMs = 5 },
    reverb = { mix = 0.45, room = 0.9, damp = 0.7, predelay = 30 },
  } },
  { id = "clubroom", name = "Club bathroom", desc = "From the next room", icon = "door", filters = {
    volume = 1.2, muffle = { frequency = 400 }, equalizer = bands(0, { 0.2, 0.2, 0.15, 0.05 }),
    reverb = { mix = 0.25, room = 0.3, damp = 0.8, predelay = 5 },
  } },
  { id = "bitcrush", name = "Bitcrush", desc = "Crunchy and worn out", icon = "chip", filters = {
    volume = 0.8, bitcrush = { bits = 6, downsample = 4 },
  } },
  { id = "orbit", name = "Orbit", desc = "Circles your head", icon = "rotate", filters = {
    rotation = { rotationHz = 0.2 },
  } },
  { id = "spatialize", name = "Spatialize", desc = "Wider, in place", icon = "headphones", filters = {
    reverb = { mix = 0.22, room = 0.25, damp = 0.5, predelay = 8 },
  } },
}

function MEDIA.Preset(id) return byId(MEDIA.Presets, id) or MEDIA.Presets[1] end

MEDIA.ScreenStyles = {
  { id = "wave", name = "Wave" },
  { id = "spectrum", name = "Spectrum" },
  { id = "mirror", name = "Mirror" },
  { id = "centered", name = "Centered" },
  { id = "classic", name = "Classic" },
  { id = "headunit", name = "Head unit" },
  { id = "lcd", name = "LCD" },
}

function MEDIA.ScreenStyle(id) return byId(MEDIA.ScreenStyles, id) or MEDIA.ScreenStyles[1] end

MEDIA.Accents = {
  { id = "orange", name = "Orange", color = Color(255, 138, 31) },
  { id = "red", name = "Red", color = Color(255, 82, 82) },
  { id = "pink", name = "Pink", color = Color(255, 92, 170) },
  { id = "purple", name = "Purple", color = Color(168, 110, 255) },
  { id = "blue", name = "Blue", color = Color(70, 140, 255) },
  { id = "cyan", name = "Cyan", color = Color(40, 205, 225) },
  { id = "green", name = "Green", color = Color(70, 210, 120) },
  { id = "yellow", name = "Yellow", color = Color(250, 205, 50) },
}

function MEDIA.Accent(id) return byId(MEDIA.Accents, id) or MEDIA.Accents[1] end

function MEDIA.AccentOf(ent)
  return MEDIA.Accent(ent:GetNW2String("MediaAccent", ""))
end

if CLIENT then
  local neutral = Vector(1, 1, 1)
  function MEDIA.Unexposed(draw, ...)
    local exposure = render.GetToneMappingScaleLinear()
    render.SetToneMappingScaleLinear(neutral)
    draw(...)
    render.SetToneMappingScaleLinear(exposure)
  end

  local view, viewSeen = Vector(), false
  hook.Add("RenderScene", "media.view", function(origin)
    view:Set(origin)
    viewSeen = true
  end)
  function MEDIA.ViewPos()
    return viewSeen and view or EyePos()
  end
end

MEDIA.LoopNames = { off = "Repeat: off", track = "Repeat: track", queue = "Repeat: queue" }
MEDIA.LoopNext = { off = "track", track = "queue", queue = "off" }

function MEDIA.Owner(ent)
  if ent.Getowning_ent then
    local owner = ent:Getowning_ent()
    if IsValid(owner) then return owner end
  end
  if ent.CPPIGetOwner then
    local owner = ent:CPPIGetOwner()
    if IsValid(owner) then return owner end
  end
end

function MEDIA.CanControl(ply, ent)
  if not IsValid(ply) or not IsValid(ent) then return false end
  return ply:IsAdmin() or MEDIA.Owner(ent) == ply
end

function MEDIA.FormatTime(seconds)
  seconds = math.max(0, math.floor(seconds or 0))
  if seconds >= 3600 then
    return string.format("%d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
  end
  return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function plainLetter(char)
  local a, b, c, d = string.byte(char, 1, 4)
  local code = (a - 240) * 262144 + (b - 128) * 4096 + (c - 128) * 64 + d - 128
  if code >= 0x1D400 and code <= 0x1D6A3 then
    local at = (code - 0x1D400) % 52
    return string.char(at < 26 and 65 + at or 71 + at)
  end
  if code >= 0x1D7CE and code <= 0x1D7FF then return string.char(48 + (code - 0x1D7CE) % 10) end
  return ""
end

function MEDIA.Clean(text)
  text = tostring(text or "")
  text = string.gsub(text, "%c", " ")
  text = string.gsub(text, "\226\128[\139-\143]", "")
  text = string.gsub(text, "\226\128[\170-\174]", "")
  text = string.gsub(text, "\239\184[\128-\143]", "")


  text = string.gsub(text, "\226[\140-\143\152-\158\172-\175][\128-\191]", "")
  text = string.gsub(text, "\226\131\163", "")
  text = string.gsub(text, "[\240-\244][\128-\191][\128-\191][\128-\191]", plainLetter)
  text = string.gsub(text, "%s%s+", " ")
  return (string.gsub(text, "^%s*(.-)%s*$", "%1"))
end

