-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/cl_flir.lua
-- Render thermal highlighting to the currently active RT.

-- Les matériaux de base appartiennent au modèle. Ne jamais mémoriser
-- la visibilité, la température ou le camouflage d’une entité entre deux rendus.
local glassModels, glassBrushes = {}, setmetatable({}, {__mode = "k"})
local function invalidateGlass()
    glassModels = {}
    glassBrushes = setmetatable({}, {__mode = "k"})
end
hook.Add("OnReloaded", "PP.ARC9.ThermalMaterials", invalidateGlass)
hook.Add("GameContentChanged", "PP.ARC9.ThermalMaterials", invalidateGlass)
hook.Add("PreCleanupMap", "PP.ARC9.ThermalMaterials", invalidateGlass)

local coldtime = 20

local monochrometable = {
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 0,
    ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0,
    ["$pp_colour_inv"] = 0
}

local defaultcolortable = {
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0,
    ["$pp_colour_inv"] = 0
}

local mat_ColorMod = Material( "pp/colour" )

local ref = 32
local r_def = 2048

local function resetcolormod()
    for k, v in pairs( defaultcolortable ) do
        mat_ColorMod:SetFloat( k, v )
    end
end

local scrw, scrh = ScrW(), ScrH()

local rt_spare = GetRenderTargetEx( "arc9_optic_cheap_spare", scrw, scrh, 
    RT_SIZE_FULL_FRAME_BUFFER, 
    MATERIAL_RT_DEPTH_SHARED, 
    bit.bor(4,8,256,512), 
    0, 
    IMAGE_FORMAT_RGB888
)

local rt_cheap = GetRenderTargetEx("arc9_optic_cheap",  scrw, scrh, 
    RT_SIZE_FULL_FRAME_BUFFER, 
    MATERIAL_RT_DEPTH_NONE, 
    bit.bor(4,8,256,512), 
    0, 
    IMAGE_FORMAT_RGB888
)

local opaqueglass = Material("effects/arc9/opaqueglass")
local opaqueglassbrush = Material("effects/arc9/opaqueglassbrush")

local function isglass(ent)
    if ent.ARC9_IsGlass then return true end
    local class = ent:GetClass()
    if class == "func_breakable_surf" then return true end
    if class == "func_breakable" and ent.GetBrushSurfaces then
        local known = glassBrushes[ent]
        if known ~= nil then return known end
        local surfaces = ent:GetBrushSurfaces()
        local material = surfaces and surfaces[1] and surfaces[1]:GetMaterial()
        if not material then return false end
        local result = material:GetName():find("glass", 1, true) ~= nil
        glassBrushes[ent] = result
        return result
    end
    if class ~= "prop_dynamic" and class ~= "prop_static" and class ~= "prop_physics" then return false end
    local model = ent:GetModel()
    local known = glassModels[model]
    if known ~= nil then return known end
    local materials = ent.GetMaterials and ent:GetMaterials()
    local first = materials and materials[1]
    if not first then return false end
    local result = first:find("glass", 1, true) ~= nil
    if model and model ~= "" then glassModels[model] = result end
    return result
end

function SWEP:DoFLIR(atttbl, cheap, force, scope)
    if cheap then
        if screen and screen:GetName()  == "_rt_resolvedfullframedepth" then return end
        render.CopyTexture( screen, rt_spare )

        if scope then scope:PushRenderTarget(screen) else render.PushRenderTarget(screen) end
    end

    if force or self:GetSightAmount() > 0.1 then
        render.SetStencilEnable(true)
        render.SetStencilWriteMask(255)
        render.SetStencilTestMask(255)
        render.ClearStencil()

        local range = (atttbl.FLIRRange or r_def)/ARC9.HUToM
        local owner = self:GetOwner()
        local hidden = PPSensors and PPSensors.Hidden

        render.SuppressEngineLighting(true)
        render.SetColorModulation(0, 0, 0)
            render.SetBlend(1)

        if !atttbl.RTScopeFLIRSolid then
            render.SetBlend(atttbl.RTScopeFLIRBlend or 0.25)
            render.SetColorModulation(1, 1, 1)
        else
            render.SetBlend(1)
        end

        cam.IgnoreZ(false)
        render.SetStencilReferenceValue(ref)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)

        local glassstuff
        for _, ent in ents.Iterator() do
            if ent == owner or not IsValid(ent) then continue end
            -- Les callbacks personnalisés et le refroidissement des corps ne
            -- doivent jamais observer une cible hors du champ de visibilité PP.
            local checkFirst = atttbl.FLIRHotFunc or ent:IsRagdoll()
            if checkFirst and hidden and hidden(ent) then continue end
            local hot = self:GetEntityHot(ent, range, true)
            if atttbl.FLIRHotFunc then hot = atttbl.FLIRHotFunc(self, ent) end
            if checkFirst and not IsValid(ent) then continue end
            local glass = isglass(ent)
            if not glass and not hot then continue end
            if not checkFirst and hidden and hidden(ent) then continue end
            if glass then
                glassstuff = glassstuff or {}
                glassstuff[#glassstuff + 1] = ent
            end
            ent:DrawModel()
        end

        -- cam.IgnoreZ(true)

        render.SetColorModulation(1, 1, 1)
        render.SuppressEngineLighting(false)
        render.SetBlend(1)

        render.SetStencilReferenceValue(ref)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)

        render.SetStencilEnable(false)

        
        if glassstuff then
            render.MaterialOverride(opaqueglass)
            render.BrushMaterialOverride(opaqueglassbrush)
            for _, ent in ipairs(glassstuff) do ent:DrawModel() end
            render.MaterialOverride()
            render.BrushMaterialOverride()
        end

        render.SetStencilEnable(true)

        if atttbl.RTScopeFLIRSolid then
            render.SetColorMaterial()
            render.DrawScreenQuad()
        end

        if atttbl.RTScopeFLIRMonochrome then
            render.SetStencilCompareFunction(STENCIL_ALWAYS)
            DrawColorModify(monochrometable)
        end

        if atttbl.RTScopeFLIRCCCold then
            render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
            if !atttbl.RTScopeFLIRCCCold["pp_colour_inv"] then atttbl.RTScopeFLIRCCCold["pp_colour_inv"] = 0 end
            DrawColorModify(atttbl.RTScopeFLIRCCCold)
        end

        if atttbl.RTScopeFLIRCCHot then
            render.SetStencilCompareFunction(STENCIL_EQUAL)
            if !atttbl.RTScopeFLIRCCHot["pp_colour_inv"] then atttbl.RTScopeFLIRCCHot["pp_colour_inv"] = 0 end
            DrawColorModify(atttbl.RTScopeFLIRCCHot)
        end

        render.UpdateScreenEffectTexture()

        if atttbl.RTScopeFLIRFunc then
            atttbl.RTScopeFLIRFunc(self)
        end

        if atttbl.RTScopeFLIRHotOnlyFunc then
            atttbl.RTScopeFLIRHotOnlyFunc(self)
        end

        render.SetStencilEnable(false)

    else
        if atttbl.RTScopeFLIRCCCold then
            render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
            if !atttbl.RTScopeFLIRCCCold["pp_colour_inv"] then atttbl.RTScopeFLIRCCCold["pp_colour_inv"] = 0 end
            DrawColorModify(atttbl.RTScopeFLIRCCCold)
        end
        render.UpdateScreenEffectTexture()
    end

    if cheap then
        if scope then scope:PopRenderTarget() else render.PopRenderTarget() end
        render.CopyTexture( screen, rt_cheap )
        render.DrawTextureToScreen(rt_spare)
        -- render.UpdateFullScreenDepthTexture()
    end

	resetcolormod() -- just in case
end

-- local maxrange = (160/ARC9.HUToM)^2 -- 160 m

function SWEP:GetEntityHot(ent, range, checkingVisibility)
    if not checkingVisibility and PPSensors and PPSensors.Hidden(ent) then return false end
    if !ent:IsValid() or ent:IsWorld() then return false end

    if self:GetPos():DistToSqr(ent:GetPos()) > (range or r_def) ^ 2 then return end

    if ent:IsPlayer() then
        if ent.ArcticMedShots_ActiveEffects and ent.ArcticMedShots_ActiveEffects["coldblooded"] or ent:Health() <= 0 then return false end -- arc stims
        return true
    end

    if ent:IsNPC() or ent:IsNextBot() then -- npcs
        if ent.ARC9CLHealth and ent.ARC9CLHealth <= 0 or ent:Health() <= 0 then return false end
        return true
    end

    if ent:IsRagdoll() then -- ragdolling
        if !ent.ARC9_ColdTime then ent.ARC9_ColdTime = CurTime() + coldtime end
        return ent.ARC9_ColdTime > CurTime()
    end
    if ent:IsVehicle() or ent:IsOnFire() or ent.ArcCW_Hot or ent:IsScripted() and !ent:GetOwner():IsValid() and ent:EntIndex() > 0 then -- arccw_hot for compatibillity
        return true
    end

    if ent:GetClass() == "class CLuaEffect" then
        return true
    end

    return false
end

-- local mat = Material("effects/arc9/opaqueglass")

-- hook.Add("PreDrawTranslucentRenderables", "GlassThermal", function()
--     if !bDrawThermal then return end
--     -- render.WorldMaterialOverride(mat)
--     render.BrushMaterialOverride(mat)
-- end)

-- hook.Add("PostDrawTranslucentRenderables", "GlassThermal", function()
--     if !bDrawThermal then return end
--     -- render.WorldMaterialOverride()
--     render.BrushMaterialOverride()
-- end)
