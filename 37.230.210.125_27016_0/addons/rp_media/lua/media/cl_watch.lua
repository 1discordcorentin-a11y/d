-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_watch.lua




local IDLE = 5
local RANGE = 2500
local HIDE_FOR, SHOW_FOR = 0.3, 0.2

local watch = { hidden = 0 }
MEDIA.Watch = watch

local lastActive = 0
local fadeFrom, fadeAt, hiding = 0, 0, false

local function watching()
  local ply = LocalPlayer()
  if not IsValid(ply) or not ply:Alive() or vgui.CursorVisible() then return false end
  local trace = ply:GetEyeTrace()
  local ent = trace.Entity
  if not IsValid(ent) or not MEDIA.IsScreen(ent) then return false end
  return trace.HitPos:DistToSqr(EyePos()) <= RANGE ^ 2
end



hook.Add("Think", "MediaWatch", function()
  local now = RealTime()
  if not hiding and watch.hidden <= 0 and now - lastActive < IDLE then return end


  local want = now - lastActive >= IDLE and watching()
  if want ~= hiding then hiding, fadeFrom, fadeAt = want, watch.hidden, now end
  local t = math.Clamp((now - fadeAt) / (hiding and HIDE_FOR or SHOW_FOR), 0, 1)
  t = 1 - (1 - t) ^ 3
  watch.hidden = Lerp(t, fadeFrom, hiding and 1 or 0)
end)


hook.Add("CreateMove", "MediaWatch", function(cmd)
  if cmd:GetButtons() == 0 and cmd:GetMouseX() == 0 and cmd:GetMouseY() == 0 and cmd:GetMouseWheel() == 0 then return end
  lastActive = RealTime()
  if hiding then hiding, fadeFrom, fadeAt = false, watch.hidden, lastActive end
end)


hook.Add("HUDShouldDraw", "MediaWatch", function(name)
  if name == "CHudCrosshair" and watch.hidden >= 0.5 then return false end
end)

