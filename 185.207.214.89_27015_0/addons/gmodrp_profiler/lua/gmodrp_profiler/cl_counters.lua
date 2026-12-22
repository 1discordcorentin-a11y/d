-- oink.industries
-- lua source: addons/gmodrp_profiler/lua/gmodrp_profiler/cl_counters.lua
local MP = GmodRPProfiler

local isfunction = isfunction
local istable = istable
local C = MP.C

local patched = {}
local installed = false

---@param tbl table
---@param field string
---@param counterKey string|nil
---@param unitName string|nil
local function Patch(tbl, field, counterKey, unitName)
	if not istable(tbl) then return end

	local orig = rawget(tbl, field)
	if not isfunction(orig) then return end

	local wrapper

	if unitName then
		local inner = MP.Wrap(MP.GetUnit(unitName, 'api', orig), orig)

		if counterKey then
			wrapper = function(...)
				C[counterKey] = C[counterKey] + 1
				return inner(...)
			end
		else
			wrapper = inner
		end
	else
		wrapper = function(...)
			C[counterKey] = C[counterKey] + 1
			return orig(...)
		end
	end

	tbl[field] = wrapper
	patched[#patched + 1] = { tbl = tbl, key = field, orig = orig, wrapper = wrapper }
end

function MP.InstallCounters()
	if installed then return end
	installed = true

	patched = {}

	Patch(_G, 'Material', 'material', 'Material()')
	Patch(_G, 'DynamicLight', 'dlight', nil)
	Patch(_G, 'ClientsideModel', 'csmodel', 'ClientsideModel()')
	Patch(_G, 'RunString', 'runstring', nil)
	Patch(_G, 'RunStringEx', 'runstring', nil)
	Patch(_G, 'CompileString', 'runstring', nil)

	Patch(surface, 'CreateFont', 'createfont', 'surface.CreateFont()')
	Patch(cam, 'Start3D2D', 'start3d2d', nil)
	Patch(halo, 'Add', 'halo', nil)
	Patch(vgui, 'Create', 'vguicreate', 'vgui.Create()')
	Patch(net, 'Start', 'netstart', nil)

	Patch(draw, 'RoundedBox', 'roundedbox', nil)
	Patch(draw, 'RoundedBoxEx', 'roundedbox', nil)

	Patch(util, 'TraceLine', 'trace', 'util.TraceLine()')
	Patch(util, 'TraceHull', 'trace', 'util.TraceHull()')

	Patch(render, 'UpdateScreenEffectTexture', 'rtcopy', 'render.UpdateScreenEffectTexture()')
	Patch(render, 'UpdateRefractTexture', 'rtcopy', 'render.UpdateRefractTexture()')
	Patch(render, 'CopyRenderTargetToTexture', 'rtcopy', 'render.CopyRenderTargetToTexture()')
	Patch(render, 'RenderView', 'renderview', 'render.RenderView()')

	Patch(file, 'Read', 'fileio', 'file.Read()')
	Patch(file, 'Find', 'fileio', 'file.Find()')
	Patch(file, 'Write', 'fileio', 'file.Write()')
	Patch(file, 'Append', 'fileio', 'file.Append()')

	Patch(ents, 'CreateClientProp', 'csmodel', nil)

	if istable(RNDX) then
		Patch(RNDX, 'DrawBlur', nil, 'RNDX.DrawBlur()')
		Patch(RNDX, 'DrawShadowsEx', nil, 'RNDX.DrawShadowsEx()')
		Patch(RNDX, 'DrawGradient', nil, 'RNDX.DrawGradient()')
	end

	if istable(_G.paint) then
		Patch(_G.paint, 'BlurRect', nil, 'paint.BlurRect()')
	end
end

function MP.RemoveCounters()
	if not installed then return end
	installed = false

	for i = #patched, 1, -1 do
		local p = patched[i]
		if rawget(p.tbl, p.key) == p.wrapper then
			p.tbl[p.key] = p.orig
		end
		patched[i] = nil
	end
end

