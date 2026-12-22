-- oink.industries
-- lua source: addons/event_1200s/lua/event_1200s/cl_overlay.lua
local E = PPEvent1200
local CAPTIONS = CreateClientConVar("pp_event1200_soustitres", "1", true, false, "Sous-titres de L’Heure Morte.", 0, 1)
local SILVER = Color(203, 222, 242)
local INK = Color(241, 245, 249)
local OLD = Color(254, 226, 182)
local CUES = {
	[E.OUT] = {
		{3.18, 8.44, "Depuis 72 heures, toutes les horloges du site", "se figent à la même minute."},
		{10.91, 14.93, "Pour les hommes de la patrouille,", "il s’était écoulé dix minutes."},
		{15.83, 19.37, "La Fondation, elle, les cherchait depuis deux jours."},
		{20.45, 22.72, "Équipe d’intervention, vous me recevez ?"},
		{23.23, 28.36, "Puis, des messages sont arrivés…", "avant même d’avoir été envoyés."},
		{29.81, 35.74, "SCP-7346-PP. L’Heure Morte."},
		{35.95, 38.06, "Son confinement venait de céder."},
		{39.04, 41.22, "Équipe d’intervention, vous me recevez ?"},
		{41.24, 44.79, "La faille s’étend !", "Capturez l’anomalie, vite !"},
		{49.74, 54.45, "Septembre 1373.", "Devant les murs de Troyes."},
		{55.58, 59.42, "Dans notre histoire, les Français", "regagnent les remparts."},
		{60.13, 63.53, "Le duc de Lancastre repart sans livrer bataille."},
		{66.58, 70.24, "Monseigneur ! Les Français se replient", "vers les portes.", OLD},
		{70.29, 72.62, "Je les ai vus, de mes yeux.", nil, OLD},
		{73.05, 77.04, "Regardez-moi. Quand avez-vous vu cela ?", nil, OLD},
		{77.74, 79.44, "Au troisième coup de cloche.", nil, OLD},
		{79.47, 81.98, "Seulement… elle n’a pas encore sonné.", nil, OLD},
		{82.08, 83.64, "Écoutez.", nil, OLD},
		{91.04, 93.35, "Qu’on leur coupe la retraite.", nil, OLD},
		{93.45, 96.04, "Archers ! En position !", nil, OLD},
		{96.09, 99.03, "C’est ici que nous livrerons bataille !", nil, OLD},
		{101.32, 103.16, "Quelques secondes d’avance."},
		{103.23, 107.24, "C’est tout ce qu’il a fallu à Lancastre", "pour changer le cours de l’Histoire."},
		{108.13, 111.14, "Le passé qui vous attend n’est déjà plus le nôtre."},
		{111.94, 114.12, "Non, non, reculez !"},
		{114.14, 117.26, "La faille vous aspire !", "Accrochez-vous ! Répondez !"},
	},
	[E.BACK] = {
		{11.4, 13.42, "Allez, répondez…"},
		{13.48, 15.89, "Équipe d’intervention, vous me recevez ?"},
		{26.98, 30.91, "Sur le site de la Fondation,", "une aiguille vient de bouger."},
		{42.04, 44.13, "Remonte un peu le son… Stop !"},
		{44.15, 46.74, "Là, c’est eux ! J’ai leurs balises !"},
		{60.86, 63.71, "Vous m’entendez ?", "Allez, suivez ma voix."},
		{63.92, 67.58, "La faille est stable.", "Encore un peu… Je suis là."},
		{81.61, 84.92, "Une seconde. Puis une autre."},
		{85.27, 87.49, "Le temps reprend son cours."},
		{113.34, 116.49, "Je vous vois… Oh, vous êtes tous là !"},
		{116.51, 118.07, "Bienvenue chez vous."},
	},
}

local function fonts(s)
	if s.fonts then return s.fonts end
	local ui = PP and PP.UI
	ui = ui and (ui.Modern or ui)
	if ui and ui.Font then
		s.fonts = {ui.Font(25, 550), ui.Font(34, 600), ui.Font(96, 600)}
	else
		s.fonts = {ScrW() >= 900 and "Trebuchet24" or "DermaDefaultBold", "Trebuchet24", "DermaLarge"}
	end

	return s.fonts
end

local function caption(s, w, h)
	if not CAPTIONS:GetBool() then return end
	local list, i = CUES[s.mode], s.cue or 1
	while list[i] and s.t > list[i][2] do i = i + 1 end
	s.cue = i
	local row = list[i]
	if not row or s.t < row[1] then return end
	local font = fonts(s)[1]
	surface.SetFont(font)
	local width, height = surface.GetTextSize(row[3])
	if row[4] then width = math.max(width, (surface.GetTextSize(row[4]))) end
	local y = math.floor(h * 0.875) - (row[4] and height or 0)
	local x = math.floor(w * 0.5)
	local padding = math.ceil(height * 0.28)
	local color = row[5] or INK
	surface.SetDrawColor(0, 0, 0, 174)
	surface.DrawRect(x - width * 0.5 - padding * 2, y - padding, width + padding * 4,
		height * (row[4] and 2 or 1) + padding * 2)
	draw.SimpleText(row[3], font, x, y, color, TEXT_ALIGN_CENTER)
	if row[4] then draw.SimpleText(row[4], font, x, y + height, color, TEXT_ALIGN_CENTER) end
end

local function title(s, w, h)
	local mat = E.Images[s.title]
	local age = s.t - E.TITLE
	if mat then
		local ratio = s.back and 1671 / 941 or 1672 / 941
		local width = math.floor(math.min(w, h * ratio) + 0.5)
		local height = math.floor(width / ratio + 0.5)
		local x, y = math.floor((w - width) * 0.5), math.floor((h - height) * 0.5)
		local alpha = E.Inscribe(s, mat, x, y, width, height, age)
		if alpha <= 0 then return end
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, alpha * 255)
		surface.DrawTexturedRect(x, y, width, height)

		return
	end
	local f = fonts(s)
	local x, y = w * 0.5, h * 0.5
	local align = TEXT_ALIGN_CENTER
	local top = s.back and "RETOUR AU" or "ROYAUME DE FRANCE"
	SILVER.a = 255 * E.Ramp(age, 0.55, 2.4)
	INK.a = 255 * E.Ramp(age, 0, 1.65)
	draw.SimpleText(top, f[2], x, y - h * 0.104, SILVER, align, align)
	draw.SimpleText(s.back and "PRÉSENT" or "1373", f[3], x, y, INK, align, align)
	if not s.back then draw.SimpleText("GUERRE DE CENT ANS", f[2], x, y + h * 0.108, SILVER, align, align) end
	INK.a = 255
	SILVER.a = 255
end

local function finish(s, w, h)
	if s.frozen and s.t < E.TITLE then
		render.SetMaterial(s.frozen)
		render.DrawScreenQuad()
	end
	local alpha = s.frozen and E.Ramp(s.t, E.TITLE - 0.98, E.TITLE - 0.17) or 1
	surface.SetDrawColor(0, 0, 0, alpha * 255)
	surface.DrawRect(0, 0, w, h)
	if s.t >= E.TITLE then title(s, w, h) end
end

local function usingMenu()
	local ply = LocalPlayer()
	if gui.IsConsoleVisible() or gui.IsGameUIVisible() then return true end
	if not IsValid(ply) then return false end
	if ply:IsTyping() then return true end

	return vgui.CursorVisible() and ply.HasPermission and ply:HasPermission("map") == true
end

function E.BehindMenus()
	local s = E.Session
	if not s or not s.locked or render.GetRenderTarget() then return end
	if usingMenu() then
		finish(s, ScrW(), ScrH())
		s.below = FrameNumber()
	end
end

function E.Overlay()
	local s = E.Session
	if not s or render.GetRenderTarget() then return end
	local w, h = ScrW(), ScrH()
	if s.locked then
		if s.below ~= FrameNumber() then finish(s, w, h) end

		return
	end
	-- Certaines caméras et configurations désactivent la passe de post-traitement.
	if s.lensFrame ~= FrameNumber() and s.t > 1.5 then E.Simple(s, w, h, false) end
	caption(s, w, h)
end

