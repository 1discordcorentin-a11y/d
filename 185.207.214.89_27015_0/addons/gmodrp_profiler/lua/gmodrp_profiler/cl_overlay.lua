-- oink.industries
-- lua source: addons/gmodrp_profiler/lua/gmodrp_profiler/cl_overlay.lua
local MP = GmodRPProfiler

MP.OverlayOn = false

local col = MP.Col
local F = MP.F

---@param v number
---@return table
local function FpsColor(v)
	if v <= 0 then return col.dim end
	if v < 40 then return col.bad end
	if v < 70 then return col.warn end
	return col.good
end

local function Draw()
	if not MP.OverlayOn then return end

	local x, y = 14, 120
	local w, h = 330, 128

	local b = MP.BucketAt(MP.BucketFill)
	local nTop = b and b.nTop or 0
	h = h + math.min(nTop, 4) * 16

	surface.SetDrawColor(10, 10, 12, 225)
	surface.DrawRect(x, y, w, h)
	surface.SetDrawColor(col.line)
	surface.DrawOutlinedRect(x, y, w, h, 1)

	local fps = MP.LastFT > 0 and (1 / MP.LastFT) or 0

	draw.SimpleText(F(fps, 0), 'mprof.big', x + 10, y + 8, FpsColor(fps), 0, 0)
	draw.SimpleText('fps', 'mprof.small', x + 62, y + 20, col.dim2, 0, 0)

	draw.SimpleText('кадр ' .. F(MP.LastFT * 1000, 1) .. ' мс', 'mprof.mono', x + 96, y + 10, col.text, 0, 0)
	draw.SimpleText('Lua ' .. F(MP.LastLuaMs, 2) .. ' мс', 'mprof.mono', x + 96, y + 26, col.text, 0, 0)
	draw.SimpleText('мусор ' .. F(MP.LastAlloc, 0) .. ' КБ', 'mprof.mono', x + 210, y + 26, col.dim, 0, 0)

	if not MP.Recording then
		draw.SimpleText('запись не идёт', 'mprof.mono', x + 210, y + 10, col.warn, 0, 0)
	end

	local gy, gh = y + 44, 40
	local fill = MP.BucketFill
	local gw = w - 20

	surface.SetDrawColor(col.bg)
	surface.DrawRect(x + 10, gy, gw, gh)

	if fill > 1 then
		local shown = math.min(fill, 120)
		local from = fill - shown + 1
		local maxF = 60

		for i = from, fill do
			local bb = MP.BucketAt(i)
			if bb and bb.fps > maxF then maxF = bb.fps end
		end

		local bw = gw / shown
		for i = from, fill do
			local bb = MP.BucketAt(i)
			if bb then
				local vh = math.Clamp(bb.fpsMin / maxF, 0, 1) * gh
				surface.SetDrawColor(FpsColor(bb.fpsMin))
				surface.DrawRect(x + 10 + (i - from) * bw, gy + gh - vh, math.max(1, bw - 0.5), vh)
			end
		end
	end

	local ly = gy + gh + 6
	if nTop > 0 then
		local frames = math.max(b.frames, 1)
		for i = 1, math.min(nTop, 4) do
			local e = b.top[i]
			draw.SimpleText(F(e.ms / frames, 2) .. ' мс', 'mprof.small', x + 10, ly, col.warn, 0, 0)
			draw.SimpleText(string.sub(tostring(e.key), 1, 40), 'mprof.small', x + 66, ly, col.dim, 0, 0)
			ly = ly + 16
		end
	else
		draw.SimpleText('нет данных — запустите запись', 'mprof.small', x + 10, ly, col.dim2, 0, 0)
	end
end

hook.Add('HUDPaint', 'GmodRPProfiler.Overlay', Draw)

function MP.ToggleOverlay()
	if not MP.CanUse(LocalPlayer()) then return end
	MP.OverlayOn = not MP.OverlayOn
end

concommand.Add('gmodrp_profiler_overlay', function()
	if not MP.CanUse(LocalPlayer()) then return end
	MP.ToggleOverlay()
end)

