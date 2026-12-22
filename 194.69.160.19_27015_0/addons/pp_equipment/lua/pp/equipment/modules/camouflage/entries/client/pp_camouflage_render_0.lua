-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/camouflage/entries/client/pp_camouflage_render.lua
return function(...)
if not CLIENT then return end

PPCamouflageRender = PPCamouflageRender or {}
local API = PPCamouflageRender
local drawing = false
local nextError = 0
local HIDDEN = CreateMaterial("pp_camouflage/absent_v3", "UnlitGeneric", {
	["$model"] = "1", ["$no_draw"] = "1", ["$basetexture"] = "color/white",
	["$translucent"] = "1", ["$alpha"] = "0"
})
local SHIMMER = CreateMaterial("pp_camouflage/refraction_v5", "Refract", {
	["$model"] = "1", ["$normalmap"] = "effects/conc_normal", ["$refractamount"] = "0.015",
	["$bluramount"] = "1", ["$translucent"] = "1", ["$vertexalpha"] = "1", ["$forcerefract"] = "1"
})
local FALLBACK = CreateMaterial("pp_camouflage/veil", "UnlitGeneric", {
	["$model"] = "1", ["$basetexture"] = "color/white", ["$color"] = "[0.5 0.6 0.65]",
	["$translucent"] = "1", ["$vertexalpha"] = "1"
})
local OPTIONAL = {
	fim_ghillie_leaf = true, medical_medbag_1 = true, patch_medical = true, patch_fonction = true,
	patch_brassard = true, patch_grade = true, patch_regiment = true, medical_screen_frame = true,
	oled = true, fim_infiltration_devices = true, fim_infiltration_visor = true, fim_spectre_displays = true,
	fim_pilot_display = true, fim_m50_lenses = true, fim_nrbc_glass = true, t_helmet_glass_glass_basecolor = true
}
local layouts = {}
local SLOT_LIMIT = 32
local function uniformLayout(ply)
	local model = ply:GetModel()
	if not model or not string.StartWith(model, "models/pp/fim/") then return end
	if layouts[model] ~= nil then return layouts[model] or nil end

	local materials = ply:GetMaterials()
	if #materials == 0 then return end
	local profile = {mask = {}, body = {}}
	local human = false
	for slot = 1, math.min(SLOT_LIMIT, #materials) do
		local name = string.lower(materials[slot]):match("([^/]+)$")
		name = name:gsub("_visible$", "")
		if name == "fim_clothing_atlas" then human = true end
		-- Les iris et le visage passent par la même réfraction que le corps.
		local group = OPTIONAL[name] and profile.mask or profile.body
		group[#group + 1] = slot - 1
	end
	layouts[model] = human and profile or false

	return layouts[model] or nil
end

hook.Add("GameContentChanged", "PP/Camouflage/materials", function()
	layouts = {}
end)

local function override(slots, material)
	for i = 1, #slots do render.MaterialOverrideByIndex(slots[i], material) end
end

local function refraction(ply)
	local visibility, distortion = API.MotionVisibility(ply)
	local normal = SHIMMER:GetTexture("$normalmap")
	if SHIMMER:IsError() or not normal or normal:IsError() then
		return FALLBACK, 0.1 * visibility
	end
	SHIMMER:SetFloat("$refractamount", 0.015 * distortion)
	render.UpdateRefractTexture()

	return SHIMMER, 0.4 + 0.28 * visibility
end

function API.MotionVisibility(ply)
	local distance = math.max(1, EyePos():Distance(ply:WorldSpaceCenter()))

	return math.Clamp(900 / distance, 0.35, 1), math.Clamp(500 / distance, 0.3, 1)
end

-- L'alpha des iris et des surfaces à proxy ne suit pas toujours SetBlend.
-- Pendant le fondu, conserver le fond avant le dessin puis le mélanger au modèle
-- fini. Aucune passe supplémentaire sur le personnage en mouvement.
local backdrop
local function background()
	if render.GetRenderTarget() then return end
	local texture = render.GetScreenEffectTexture(1)
	if not texture or texture:IsError() then return end
	if not backdrop then
		backdrop = CreateMaterial("pp_camouflage/fond_v4", "UnlitGeneric", {
			["$basetexture"] = texture:GetName(), ["$ignorez"] = "1",
			["$translucent"] = "1", ["$nolod"] = "1"
		})
	end
	render.UpdateScreenEffectTexture(1)
	return backdrop
end

function API.DrawTranslucent(ply, alpha, drawModel)
	local color, mode = ply:GetColor(), ply:GetRenderMode()
	local oldBlend, previousDrawing = render.GetBlend(), drawing
	local moving = alpha < 100 and ply:GetNWBool("CloakActive", false)
		and ply:GetNWFloat("CloakTransitionStart", 0) <= 0
	local layout = moving and uniformLayout(ply)
	local skin = layout and ply:GetSkin()
	local overlay = false
	drawing = true
	local ok, err = xpcall(function()
		ply:SetColor(color_white)
		ply:SetRenderMode(RENDERMODE_NORMAL)
		render.SetBlend(1)
		if not moving then
			local scene = background()
			if not scene then render.SetBlend(alpha / 255) end
			drawModel(ply)
			if not scene then return end

			scene:SetFloat("$alpha", 1 - alpha / 255)
			cam.Start2D()
			overlay = true
			render.OverrideAlphaWriteEnable(true, false)
			render.SetMaterial(scene)
			render.DrawScreenQuad()
			return
		end

		-- Une couche colorée sous la réfraction réaffiche les matériaux dont le proxy
		-- impose l'alpha. Le mouvement ne dessine qu'une silhouette réfractée.
		local material, blend = refraction(ply)
		if layout then
			-- Les variantes de peau utilisent les mêmes faces, mais déplacent le matériau
			-- du visage au-delà des 32 index accessibles par le moteur.
			if skin ~= 0 then ply:SetSkin(0) end
			override(layout.mask, HIDDEN)
			override(layout.body, material)
		else
			render.MaterialOverride(material)
		end
		render.SetBlend(blend)
		drawModel(ply)
	end, debug.traceback)

	if layout then
		override(layout.body, nil)
		override(layout.mask, nil)
	elseif moving then
		render.MaterialOverride(nil)
	elseif overlay then
		render.OverrideAlphaWriteEnable(false)
		cam.End2D()
	end
	render.SetBlend(oldBlend)
	if IsValid(ply) then
		if skin and skin ~= 0 then ply:SetSkin(skin) end
		ply:SetColor(color)
		ply:SetRenderMode(mode)
	end
	drawing = previousDrawing
	if not ok and RealTime() >= nextError then
		nextError = RealTime() + 5
		ErrorNoHalt("[pp_camouflage] Render: " .. tostring(err) .. "\n")
	end

	return ok
end

local getColor = FindMetaTable("Entity").GetColor
local colorInfo = getColor and debug.getinfo(getColor, "S")
local engineColor = colorInfo and colorInfo.source:match("includes/extensions/entity%.lua$") and getColor
local function playerOpacity(ply)
    if engineColor and ply.GetColor == engineColor and ply.GetColor4Part then
        local _, _, _, alpha = ply:GetColor4Part()
        return alpha
    end
    return ply:GetColor().a
end
hook.Add("PrePlayerDraw", "PPCamouflage.ConsistentTransparency", function(ply, flags)
    if drawing or not IsValid(ply) then return end
    if PPLimbo and PPLimbo.ResidentsDrawing then return end
	local alpha = playerOpacity(ply)
	if alpha >= 255 then return end
	if not ply:GetNWBool("CloakActive", false) and ply:GetNWFloat("CloakTransitionStart", 0) <= 0 then return end
	if alpha <= 0 or ply:GetNoDraw() or ply:GetNWBool("PP_CoreStaffNoClipActive", false) then return true end
	if ply.sam_get_nwvar and ply:sam_get_nwvar("cloaked", false) then return true end
	if flags and bit.band(flags, STUDIO_RENDER) == 0 then return end
    if API.DrawTranslucent(ply, alpha, function(entity) entity:DrawModel(flags) end) then
        return true
    end
end)

end

