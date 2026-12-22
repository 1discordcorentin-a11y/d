-- oink.industries
-- lua source: addons/event_1200s/lua/event_1200s/cl_effects.lua
local E = PPEvent1200
local ramp = E.Ramp
local ROOT = "event_1200s/"
local VCS = "shaders/fxc/pp_event1200_ps20b.vcs"
local IMAGE_ASPECT = 1672 / 941
local PASSAGE = 109.6
local PRELOAD = {
	[E.OUT] = {"1373", "faille", "troyes", "montre", "tocsin", "chevauchee", "site"},
	[E.BACK] = {"present", "faille", "site", "tocsin", "montre", "sas"},
}

-- Début, durée et exposition de chaque réminiscence, en secondes de la bande-son.
local VISIONS = {
	[E.OUT] = {
		{6.62, 3.34, "montre", 0.32},
		{15.64, 3.28, "site", 0.28},
		{22.38, 2.37, "montre", 0.42},
		{31.46, 3.62, "montre", 0.64},
		{44.04, 2.88, "tocsin", 0.44},
		{49.41, 5.17, "troyes", 0.65},
		{57.22, 3.73, "chevauchee", 0.55},
		{64.43, 2.97, "chevauchee", 0.44},
		{69.41, 3.07, "troyes", 0.43},
		{78.43, 2.78, "tocsin", 0.34},
		{84.31, 5.91, "tocsin", 0.82},
		{91.84, 3.21, "chevauchee", 0.69},
		{95.3, 5.04, "troyes", 0.91},
		{103.23, 2.49, "montre", 0.54},
		{106.06, 3.41, "chevauchee", 0.57},
	},
	[E.BACK] = {
		{5.91, 3.68, "tocsin", 0.31},
		{19.78, 3.12, "montre", 0.36},
		{27.17, 3.32, "sas", 0.33},
		{35.31, 4.52, "montre", 0.62},
		{45.82, 3.46, "sas", 0.54},
		{51.14, 4.09, "tocsin", 0.48},
		{62.73, 4.25, "montre", 0.69},
		{71.82, 2.81, "site", 0.56},
		{80.1, 2.67, "sas", 0.61},
		{86.13, 3.2, "tocsin", 0.47},
		{92.54, 2.94, "montre", 0.58},
		{99.06, 3.89, "site", 0.77},
		{105.32, 3.35, "sas", 0.74},
	},
}
-- Les cloches partent à l'attaque du bronze dans les WAV, sans pré-éclair.
local bells = {}
local function bell(at)
	bells[at] = true

	return at
end

local STRIKES = {
	[E.OUT] = {9, 20.62, 31.52, 39.4, 45.48, 50.1, 64.71, bell(84.88), bell(87.105), bell(89.28), 96.2, 100.29, 109.14, 112.27},
	[E.BACK] = {bell(7.20), 20.4, 28.6, 35.55, 46.5, 53.77, 64.1, 72.71, 81.32, 87.12, 93.6, 99.87, 107.62, 112.27},
}
local images, shader, exposure, still = {}, nil, nil, nil
local post = GetConVar("mat_postprocess_enable")
E.Images = images

local function loadImage(name)
	if images[name] then return true end
	local path = ROOT .. name .. ".png"
	if not file.Exists("materials/" .. path, "GAME") then return false end
	local mat = Material(path, "smooth")
	if mat:IsError() or not mat:GetTexture("$basetexture") then return false end
	images[name] = mat

	return true
end

local function loadShader()
	if shader or render.GetDXLevel() < 90 then return end
	if not file.Exists(VCS, "GAME") or not file.Exists("materials/" .. ROOT .. "passage.vmt", "GAME") then return end
	local mat = Material(ROOT .. "passage")
	if not mat:IsError() then shader = mat end
end

local function buffer()
	if exposure then return end
	exposure = GetRenderTargetEx("pp_event1200_still", -1, -1, RT_SIZE_FULL_FRAME_BUFFER,
		MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_DEFAULT)
	still = CreateMaterial("pp_event1200_silver", "UnlitGeneric", {
		["$basetexture"] = exposure:GetName(),
		["$ignorez"] = 1,
		["$nofog"] = 1,
	})
end

function E.Prepare(s, now)
	if now < (s.nextAsset or 0) then return end
	local ui = PP and PP.UI
	s.reduced = ui and ui.ReducedMotion and ui.ReducedMotion() or false
	local list = PRELOAD[s.mode]
	local index = s.asset or 1
	s.title = list[1]
	if s.t >= E.TITLE then
		loadImage(s.title)
		if s.t < E.TITLE + 6.8 then E.PrepareRift(s) end
		s.nextAsset = now + 2

		return
	end
	if not exposure then buffer() end
	if index == 1 then loadShader() end
	if not s.asset and s.t > 5 then
		-- Un joueur arrivé pendant la traversée peut figer sa toute première image.
		-- Charger la vision en cours avant de remplir le reste du cache.
		if s.t >= 16 then loadImage("faille") end
		if s.t >= PASSAGE then
			loadImage(list[3])
		else
			for _, cut in ipairs(VISIONS[s.mode]) do
				if s.t < cut[1] + cut[2] then
					if s.t >= cut[1] - 1 then loadImage(cut[3]) end
					break
				end
			end
		end
	end
	loadImage(list[index])
	if index <= 2 then E.PrepareRift(s) end
	s.asset = index % #list + 1
	s.nextAsset = now + (s.asset == 1 and 2 or 0.12)
end

function E.Resize()
	local s = E.Session
	if not s then return end
	s.frozen, s.fonts = nil, nil
	s.bound, s.visionBound = nil, nil
end

local function cues(s, t)
	local cuts = VISIONS[s.mode]
	local i = s.cut or 1
	while cuts[i] and t >= cuts[i][1] + cuts[i][2] do i = i + 1 end
	s.cut = i
	local cut = cuts[i]
	s.vision, s.appearance = nil, 0
	if cut and t >= cut[1] then
		local fraction = (t - cut[1]) / cut[2]
		s.vision = images[cut[3]]
		s.appearance = cut[4] * ramp(fraction, 0, 0.26) * ramp(fraction, 1, 0.56)
	end

	local hits = STRIKES[s.mode]
	i = s.strike or 1
	while hits[i + 1] and t >= hits[i + 1] - 0.5 do i = i + 1 end
	if s.strike ~= i then
		s.strike = i
		s.bellStart = nil
	end
	local at = hits[i]
	local dt = t - at
	if bells[at] then
		-- Lire le curseur uniquement à l'approche du coup. Une fois l'onde
		-- lancée, sa propagation ne dépend plus des aléas du lecteur.
		if s.bellStart then
			dt = t - s.bellStart
		elseif dt >= -0.5 and dt < 1.4 then
			local channel = s.audio
			if IsValid(channel) and channel:GetState() == GMOD_CHANNEL_PLAYING then
				local position = channel:GetTime()
				if math.abs(position - t) <= 0.35 then dt = position - at end
			end
			if dt >= 0 then s.bellStart = t - dt end
		end
		s.pulse = dt >= 0 and ramp(dt, 1.08, 0.03) or 0
		s.wave = math.max(0, dt) * 1.43

		return
	end
	s.pulse = ramp(dt, -0.22, 0.03) * ramp(dt, 1.08, 0.03)
	s.wave = -0.06 + math.max(0, dt) * 1.43
end

function E.Evaluate(s)
	if s.t >= E.TITLE then return end
	local t = math.min(s.t, E.FREEZE)
	cues(s, t)
	local late = ramp(t, 76, 112)
	local run = math.max(0, t - E.FINAL_BRAKE)
	local brake = run / (E.FREEZE - E.FINAL_BRAKE)
	local time = t - run * brake * 0.5
	s.flow = (s.back and -1 or 1) * time
	s.sky = ramp(t, 0, 19)
	s.grade = ramp(t, 1.5, 28) * 0.52 + late * 0.45
	s.open = ramp(t, 16, 39) * (1 - ramp(t, 60, 94))
	s.amount = ramp(t, 13, 71) * 0.33 + late * 0.46 + s.pulse * 0.21
	s.drag = ramp(t, 87, 112.9) * (1 - 0.65 * brake)
	s.warm = s.back and 1 - ramp(t, 13, 98) or ramp(t, 40, 97) * 0.89
	s.tear = ramp(t, 43, 91) * 0.36 + ramp(t, 91, 109) * 0.64
	s.span = 0.68 + 1.04 * ramp(t, 51, 101) + 1.78 * ramp(t, 105, E.FREEZE)
	s.window = ramp(t, PASSAGE, 117.2)
	if s.window > 0 then s.vision = images[PRELOAD[s.mode][3]] end
	s.dust = ramp(t, 16, 78)
	s.brake = brake
end

local function bind(s, mat, scene, breach)
	if s.bound ~= scene then
		s.bound = scene
		mat:SetTexture("$basetexture", scene)
	end
	if s.vision and s.visionBound ~= s.vision then
		s.visionBound = s.vision
		mat:SetTexture("$texture2", s.vision:GetTexture("$basetexture"))
	end
	if breach and s.riftBound ~= breach then
		mat:SetTexture("$texture3", breach:GetTexture("$basetexture"))
		s.riftBound = breach
	end
end

local function drawLens(s, mat, w, h)
	render.UpdateScreenEffectTexture()
	local scene = render.GetScreenEffectTexture()
	local aspect = w / h
	local breach = s.plasma or images.faille
	bind(s, mat, scene, breach)
	mat:SetFloat("$c0_x", w / scene:Width())
	mat:SetFloat("$c0_y", h / scene:Height())
	mat:SetFloat("$c0_z", aspect)
	mat:SetFloat("$c0_w", s.flow)
	mat:SetFloat("$c1_x", s.grade)
	mat:SetFloat("$c1_y", s.amount)
	mat:SetFloat("$c1_z", s.pulse)
	mat:SetFloat("$c1_w", s.drag)
	mat:SetFloat("$c2_x", 1 / w)
	mat:SetFloat("$c2_y", s.vision and s.appearance - s.window or 0)
	mat:SetFloat("$c2_z", math.min(1, aspect / IMAGE_ASPECT))
	mat:SetFloat("$c2_w", math.min(1, IMAGE_ASPECT / aspect))
	mat:SetFloat("$c3_x", breach and s.tear or 0)
	mat:SetFloat("$c3_y", s.span)
	mat:SetFloat("$c3_z", s.warm)
	mat:SetFloat("$c3_w", s.wave)
	render.SetMaterial(mat)
	render.DrawScreenQuad()
end

local colors = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0,
	["$pp_colour_inv"] = 0,
}

local function image(mat, w, h, width, ratio, alpha)
	local height = width / ratio
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, alpha * 255)
	surface.DrawTexturedRect((w - width) * 0.5, (h - height) * 0.5, width, height)
end

function E.Simple(s, w, h, postProcess)
	local k = s.reduced and 0.56 or 1
	local strength = k * s.grade
	if postProcess then
		colors["$pp_colour_addr"] = strength * s.warm * 0.098
		colors["$pp_colour_addb"] = strength * (1 - s.warm) * 0.12
		colors["$pp_colour_brightness"] = -0.084 * strength
		colors["$pp_colour_contrast"] = 1 + 0.17 * strength
		colors["$pp_colour_colour"] = 1 - 0.59 * strength
		DrawColorModify(colors)
	else
		surface.SetDrawColor(24 + 113 * s.warm, 50, 128 - 94 * s.warm, 77 * strength)
		surface.DrawRect(0, 0, w, h)
	end
	if s.vision then
		local opacity = math.max(s.appearance, 0.88 * s.window)
		image(s.vision, w, h, math.max(w, h * IMAGE_ASPECT), IMAGE_ASPECT, k * opacity)
	end
	if s.tear > 0 and images.faille then
		local size = s.reduced and math.min(s.span, 1.78) or s.span
		image(s.plasma or images.faille, w, h, h * size, 2, k * s.tear * (1 - 0.92 * s.window))
	end
end

function E.Lens()
	local s = E.Session
	if not s or s.t < 1.5 or s.t >= E.TITLE or render.GetRenderTarget() then return end
	local frame = FrameNumber()
	if s.lensFrame == frame or s.frozen then return end
	s.lensFrame = frame
	local w, h = ScrW(), ScrH()
	local enabled = not post or post:GetBool()
	if enabled and shader and not s.reduced then
		drawLens(s, shader, w, h)
	else
		E.Simple(s, w, h, enabled)
	end
	-- Seul l’arrêt final conserve le décor. En mouvement, la lentille
	-- travaille exclusivement sur la vue courante, quelle que soit la caméra.
	if s.locked then
		render.CopyRenderTargetToTexture(exposure)
		s.frozen = still
	end
end

