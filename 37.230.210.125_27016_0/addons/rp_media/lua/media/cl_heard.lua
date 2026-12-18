-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_heard.lua
local Heard = {}
Heard.__index = Heard
local drift = 1.5
local keep = 30
local pauseSettle = 0.4

function Heard.new()
  return setmetatable({ segments = {}, pausedAt = -math.huge, unmuteAt = -math.huge }, Heard)
end

function Heard:observe(moment, now, delay)
  local segments = self.segments
  local last = segments[#segments]
  if last and moment.at < last.at then
    if last.at - moment.at < 1 then return end
    segments = {}
    self.segments = segments
    last = nil
  end
  local reconnect = last ~= nil and last.stream ~= moment.stream
  local continues = last ~= nil and not reconnect and last.track == moment.track
    and last.paused == moment.paused and last.rate == moment.rate
    and math.abs(last.position + last.rate * (moment.at - last.at) - moment.position) <= drift
  moment.cut = last ~= nil and not continues
  moment.reconnect = reconnect
  segments[#segments + 1] = moment

  local wasPaused = last ~= nil and last.paused
  if moment.paused and not wasPaused then
    self.pausedAt = now
    self.unmuteAt = math.huge
  elseif not moment.paused and wasPaused then
    self.unmuteAt = reconnect and now or math.max(now, self.pausedAt + delay + pauseSettle)
  end
  while #segments > 1 and segments[2].at <= now - keep do table.remove(segments, 1) end
end

function Heard:muted(now)
  return now < self.unmuteAt
end

function Heard:position(now, delay)
  local segments = self.segments
  local latest = segments[#segments]
  if not latest then return 0 end
  if latest.paused or self:muted(now) then return latest.position end
  local thenAt = now - delay
  for i = #segments, 1, -1 do
    local s = segments[i]
    if s.at <= thenAt or i == 1 or s.reconnect then
      return s.paused and s.position or math.max(0, s.position + s.rate * (thenAt - s.at))
    end
    if s.cut then return s.position end
  end
  return 0
end

function Heard:playing(now, delay)
  local segments = self.segments
  local latest = segments[#segments]
  if not latest then return nil end
  if latest.paused or self:muted(now) then return latest.track, latest.position, 0 end
  local thenAt = now - delay
  for i = #segments, 1, -1 do
    local s = segments[i]
    if s.at <= thenAt or i == 1 or s.reconnect then
      if s.paused then return s.track, s.position, 0 end
      return s.track, math.max(0, s.position + s.rate * (thenAt - s.at)), s.rate
    end
  end
end

MEDIA.Heard = Heard

