-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_light.lua
MEDIA.Lights = MEDIA.Lights or {}

function MEDIA.LightAlgo(id)
  local algo = MEDIA.Lights[id]
  if not algo then
    algo = { id = id }
    MEDIA.Lights[id] = algo
  end
  return algo
end

local function current()
  return MEDIA.Lights.main
end

function MEDIA.Pool(...) return current().Pool(...) end
function MEDIA.PaintLight(...) return current().PaintLight(...) end
function MEDIA.PaintShare(...) return current().PaintShare(...) end

function MEDIA.HaloCalm()
  local convar = MEDIA.HaloSoft
  return convar and convar:GetInt() or 0
end

function MEDIA.Backlight(...)
  local calm = MEDIA.HaloCalm()
  local algo = calm == 1 and MEDIA.Lights.elite or calm == 2 and MEDIA.Lights.soft or calm == 3 and MEDIA.Lights.live or current()
  return algo.Backlight(...)
end

