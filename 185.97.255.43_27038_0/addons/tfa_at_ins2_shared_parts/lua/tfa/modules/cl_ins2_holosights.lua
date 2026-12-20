-- oink.industries
-- lua source: addons/tfa_at_ins2_shared_parts/lua/tfa/modules/cl_ins2_holosights.lua
-- If you are planning to copy this code for your own use, don't.
-- Use stencil sights feature from the base instead.
-- This code is only kept around for backwards compatibility with existing weapons.

TFA.INS2 = TFA.INS2 or {}

local IsValid = IsValid

-- stencil functions
local useStencils = render.SupportsPixelShaders_2_0() and render.SupportsVertexShaders_2_0()
local stencilMask = 68 -- common value proposed by gshader

-- https://wiki.facepunch.com/gmod/render_stencils#examplemakinganimpossiblespace
local function defineCanvas()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(stencilMask)
	render.SetStencilTestMask(stencilMask)
	render.SetStencilReferenceValue(0)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
	render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
	render.SetStencilZFailOperation(STENCILOPERATION_REPLACE)
	render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
	render.PerformFullScreenStencilOperation()

	render.SetStencilPassOperation(STENCILOPERATION_KEEP)
	render.SetStencilZFailOperation(STENCILOPERATION_KEEP)

	-- Use a dedicated stencil bit as the opening mask
	render.SetStencilReferenceValue(stencilMask)

	-- We only care about the Depth Test right now, so don't bother with the compare function
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)

	-- Start creating the opening mask
	render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
end

local function drawOn()
	-- Don't modify the mask now that it's created
	render.SetStencilFailOperation(STENCILOPERATION_KEEP)

	-- We now want to only draw where the mask is set (Stencil Buffer values match the Reference Value)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
end

local function stopCanvas()
	render.SetStencilEnable(false)
end

local CachedMaterials = {}
local function DrawHoloSight(wep, texture, parent, p, a, s)
	CachedMaterials[texture] = CachedMaterials[texture] or Material(texture, "noclamp nocull smooth")

	if wep.VMRedraw then return end
	wep.VMRedraw = true

	local model
	if isstring(parent) then
		local parentelem = wep:GetStatL("ViewModelElements." .. parent)

		if parentelem and IsValid(parentelem.curmodel) then
			model = parentelem.curmodel
		end
	end

	if IsValid(model) then
		defineCanvas()

		render.SetBlend(0)
			model:DrawModel() -- we "draw" only parent model (for models without any attachments just use rtcircle model with 0 alpha as parent)
		render.SetBlend(1)

		drawOn()
	end

	render.SetMaterial(CachedMaterials[texture])
	a = Angle(a)
	a:RotateAroundAxis(a:Right(), 90)
	render.DrawQuadEasy(p, a:Forward(), s * 2, s * 2, color_white, a.r + 90)

	if IsValid(model) then
		stopCanvas()
	end

	wep.VMRedraw = false
end
TFA.INS2.DrawHoloSight = DrawHoloSight

function TFA.INS2.GetHoloSightReticle(sighttype, rel) end

local sights = {}

function TFA.INS2.AddHoloSightType(name, material, dist, size, bone)
	assert(name and material and dist and size)

	sights[name] = {
		material = material,
		dist = dist,
		size = size,
		bone = bone,
	}
end

hook.Add("TFAAttachmentsLoaded", "!TFA_INS2_HoloSights", function()
	if not render.SupportsPixelShaders_1_4() or not render.SupportsPixelShaders_2_0() or not render.SupportsVertexShaders_2_0() then
		print("[TFA INS2] Your GPU does not support stencils - falling back to flat sights.") -- intel haHAA

		useStencils = false

		TFA.INS2.AddHoloSightType("sight_kobra", "models/weapons/tfa_ins2/optics/kobra_dot", 0, 0.075, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_eotech", "models/weapons/tfa_ins2/optics/eotech_reticule_holo", 0, 0.15, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_rds", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 0, .025, "A_RenderReticle")

		return
	end

	TFA.INS2.AddHoloSightType("sight_kobra", "models/weapons/tfa_ins2/optics/kobra_dot", 4, 0.15, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_eotech", "models/weapons/tfa_ins2/optics/eotech_reticule_holo", 7, 0.28, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_rds", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 5, .05, "A_RenderReticle")
end)

hook.Add("TFAAttachmentsInitialized", "TFA_INS2_PatchSights", function()
	for id, t in pairs(TFA.Attachments.Atts) do
		local SWEP = t.WeaponTable
		if SWEP.StencilSight then continue end

		local element = SWEP.INS2_SightVElement
		if not element then continue end

		local data = sights[element]
		if not data then continue end

		SWEP.StencilSight = true
		SWEP.StencilSight_MinPercent = 0
		SWEP.StencilSight_VElement = element
		SWEP.StencilSight_UseMask = false

		SWEP.StencilSight_ReticleType = TFA.Enum.RETICLE_QUAD
		SWEP.StencilSight_ReticleMaterial = data.material
		SWEP.StencilSight_ReticleSize = data.size * 2
		SWEP.StencilSight_ScaleReticleByProgress = false

		SWEP.StencilSight_PositionType = TFA.Enum.SIGHTSPOS_BONE
		SWEP.StencilSight_ReticleBone = data.bone

		SWEP.StencilSight_ReticleOffsetPos = Vector(0, data.dist, 0)
		SWEP.StencilSight_ReticleOffsetAng = Angle(0, 0, -90)
	
		print("[TFA INS2] Patched " .. id .. " attachment with the sight data of " .. element)
	end
end)
