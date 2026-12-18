-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_store.lua
local path = "media_mine.json"
local historySize = 20
local favouritesSize = 200

local store = { history = {}, favourites = {}, levels = {} }
local revision = 0

local function trackOf(raw)
  if not istable(raw) or not isstring(raw.id) or raw.id == "" then return nil end
  return {
    id = string.sub(raw.id, 1, 300),
    title = string.sub(tostring(raw.title or ""), 1, 300),
    author = string.sub(tostring(raw.author or ""), 1, 200),
    duration = tonumber(raw.duration) or 0,
  }
end

local function load()
  local saved = util.JSONToTable(file.Read(path, "DATA") or "") or {}
  for _, name in ipairs({ "history", "favourites" }) do
    local list = {}
    for _, raw in ipairs(istable(saved[name]) and saved[name] or {}) do list[#list + 1] = trackOf(raw) end
    store[name] = list
  end
  store.levels = {}
  for key, level in pairs(istable(saved.levels) and saved.levels or {}) do
    if isstring(key) and istable(level) then
      store.levels[key] = { volume = math.Clamp(tonumber(level.volume) or 1, 0, 2), muted = level.muted == true }
    end
  end
end
load()

local function changed()
  revision = revision + 1
  timer.Create("media.store", 1, 1, function()
    file.Write(path, util.TableToJSON({ history = store.history, favourites = store.favourites, levels = store.levels }))
  end)
end

function MEDIA.MineRevision() return revision end

local function indexOf(list, id)
  for i, track in ipairs(list) do
    if track.id == id then return i end
  end
end

function MEDIA.History() return store.history end
function MEDIA.Favourites() return store.favourites end
function MEDIA.IsFavourite(id) return indexOf(store.favourites, id) ~= nil end

function MEDIA.Remember(raw)
  local track = trackOf(raw)
  if not track then return end
  local history = store.history
  local at = indexOf(history, track.id)
  if at == 1 then return end
  if at then table.remove(history, at) end
  table.insert(history, 1, track)
  while #history > historySize do table.remove(history) end
  changed()
end

function MEDIA.ToggleFavourite(raw)
  local track = trackOf(raw)
  if not track then return false end
  local favourites = store.favourites
  local at = indexOf(favourites, track.id)
  if at then
    table.remove(favourites, at)
  else
    table.insert(favourites, 1, track)
    while #favourites > favouritesSize do table.remove(favourites) end
  end
  changed()
  return not at
end

local loudest = 2

local function keyOf(ent)
  local owner = MEDIA.Owner(ent)
  if IsValid(owner) and owner:IsPlayer() then
    local id = owner:SteamID64()
    if id then return id .. ":" .. ent:GetClass() end
  end
  return "#" .. ent:EntIndex()
end



local own = setmetatable({}, { __mode = "k" })

local function levelOf(ent)
  local level = own[ent]
  if level ~= nil then return level or nil end
  local key = keyOf(ent)
  if string.sub(key, 1, 1) == "#" then return nil end
  own[ent] = store.levels[key] or false
  return own[ent] or nil
end

function MEDIA.DeviceGain(ent)
  local level = levelOf(ent)
  if not level then return 1 end
  return level.muted and 0 or level.volume
end

function MEDIA.DeviceLevel(ent)
  local level = levelOf(ent)
  if not level then return 1, false end
  return level.volume, level.muted
end

function MEDIA.SetDeviceLevel(ent, volume, muted)
  volume = math.Clamp(tonumber(volume) or 1, 0, loudest)
  local level = (volume ~= 1 or muted) and { volume = volume, muted = muted == true } or false
  own[ent] = level
  local key = keyOf(ent)
  if string.sub(key, 1, 1) == "#" or (not level and not store.levels[key]) then return end
  store.levels[key] = level or nil
  changed()
end

MEDIA.LoudestDevice = loudest

