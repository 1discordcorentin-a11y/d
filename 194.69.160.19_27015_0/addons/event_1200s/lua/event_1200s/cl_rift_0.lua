-- oink.industries
-- lua source: addons/event_1200s/lua/event_1200s/cl_rift.lua
local E = PPEvent1200
local render = render
local flux, target, sky
local title, engraving
local WIDTH, HEIGHT = 1024, 512
local post = GetConVar("mat_postprocess_enable")

local function material(name, shader)
	if render.GetDXLevel() < 90 then return end
	local path = "event_1200s/" .. name
	if not file.Exists("shaders/fxc/pp_" .. shader .. "_ps20b.vcs", "GAME") then return end
	if not file.Exists("materials/" .. path .. ".vmt", "GAME") then return end
	local mat = Material(path)
	if not mat:IsError() then return mat end
end

function E.PrepareRift(s)
	if s.reduced then return end
	if not title then title = material("inscription", "horloge") end
	if s.t >= E.TITLE or target or not E.Images.faille then return end
	flux = material("flux", "breche")
	if not flux then return end
	flux:SetTexture("$basetexture", E.Images.faille:GetTexture("$basetexture"))
	target = GetRenderTargetEx("pp_event1200_flux", WIDTH, HEIGHT, RT_SIZE_NO_CHANGE,
		MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_BGRA8888)
	sky = CreateMaterial("pp_event1200_aurora", "UnlitGeneric", {
		["$basetexture"] = target:GetName(),
		["$translucent"] = 1,
		["$vertexalpha"] = 1,
		["$vertexcolor"] = 1,
		["$ignorez"] = 1,
		["$nofog"] = 1,
	})
end

local function plasma(s)
	local heat = s.warm
	flux:SetFloat("$c0_x", s.flow)
	flux:SetFloat("$c0_y", s.pulse)
	flux:SetFloat("$c0_z", s.window)
	flux:SetFloat("$c1_x", 0.32 + heat * 0.68)
	flux:SetFloat("$c1_y", 0.64)
	flux:SetFloat("$c1_z", 1 - heat * 0.65)
	flux:SetFloat("$c1_w", 0.88 + 0.27 * s.amount)
	render.SetMaterial(flux)
	render.DrawScreenQuad()
end

-- Le ciel et la passe de distorsion lisent la même simulation de plasma.
-- Un seul petit tampon à résolution fixe, jamais de lecture CPU de l'image.
function E.RenderRift()
	local s = E.Session
	if not s or not sky or s.frozen or s.t <= 16 or s.t >= E.TITLE or s.riftError then return end
	if s.reduced or (post and not post:GetBool()) then
		s.plasma = nil

		return
	end
	local frame = FrameNumber()
	if s.riftFrame == frame or render.GetRenderTarget() then return end
	s.riftFrame = frame
	render.PushRenderTarget(target)
	render.Clear(0, 0, 0, 0, false, false)
	render.OverrideAlphaWriteEnable(true, true)
	cam.Start2D()
	local ok, err = xpcall(plasma, debug.traceback, s)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
	if not ok then
		s.plasma, s.riftError = nil, true
		ErrorNoHalt(err .. "\n")

		return
	end
	s.plasma = sky
end

-- La lumière part du trait d'argent existant. Les coordonnées sont propres à chaque carton.
function E.Inscribe(s, mat, x, y, w, h, age)
	if s.reduced or not title or age >= 6.8 or (post and not post:GetBool()) then
		return E.Ramp(age, 0, 1.65)
	end
	if engraving ~= mat then
		engraving = mat
		title:SetTexture("$basetexture", mat:GetTexture("$basetexture"))
		title:SetFloat("$c0_y", (s.back and 488 or 493) / 941)
		title:SetFloat("$c0_z", s.back and 0.353 or 0.291)
		title:SetFloat("$c0_w", s.back and -1 or 1)
		title:SetFloat("$c1_x", s.back and 0.36 or 0.53)
		title:SetFloat("$c1_y", s.back and 0.79 or 0.74)
		title:SetFloat("$c1_z", 1)
	end
	title:SetFloat("$c0_x", age)
	render.SetMaterial(title)
	render.DrawScreenQuadEx(x, y, w, h)

	return E.Ramp(age, 5.84, 6.73)
end

