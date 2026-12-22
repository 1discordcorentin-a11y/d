-- oink.industries
-- lua source: lua/autorun/client/snowtexture_cl.lua
if SnowTextures then
    SnowTextures(false)
    SnowTextures = nil
end

local map = game.GetMap()
local materials
local snowPatches = {}
local dryPatches = {}

if map == "rp_bangclaw_bonus" then
    materials = {
        [ "maps/rp_bangclaww_back/metal/metalroof006a_3224_-2651_560" ] = "nature/snowwall001a",
        [ "maps/rp_bangclaww_back/metal/metalroof008a_3224_-2651_560" ] = "nature/snowwall001a",
        [ "maps/rp_bangclaww_back/metal/metalroof005a_3224_-2651_560" ] = "nature/snowwall001a",
		[ "maps/rp_bangclaww_back/metal/metalroof006a_1048_1799_-864" ] = "nature/snowwall001a",
		[ "maps/rp_bangclaww_back/metal/metalroof008a_1048_1799_-864" ] = "nature/snowwall001a",
		[ "maps/rp_bangclaww_back/metal/metalroof004a_3224_-2651_560" ] = "nature/snowwall001a",
		[ "maps/rp_bangclaww_back/metal/metalroof004a_3208_509_-488" ] = "nature/snowwall001a",
		[ "maps/rp_bangclaww_back/metal/metalroof004a_1048_1799_-864" ] = "nature/snowwall001a",
        [ "maps/rp_bangclaw_test22222/metal/metalroof008a_3224_-2651_560" ] = "concrete/offflrasnow",
		[ "maps/rp_bangclaww_back/metal/metalroof006a_3044_1624_-865" ] = "nature/snowwall001a",
		[ "PROPS/RUBBERROOF002A" ] = "nature/snowwall001a",

		[ "maps/rp_bangclaw_test22222/metal/metalroof006a_3044_1624_-865" ] = "nature/snowwall001a",

		[ "maps/rp_bangclaww_back/concrete/concretefloor005a_3224_-2651_560" ] = "nature/snowfloor001a",
		[ "maps/rp_bangclaw_test22222/concrete/concretefloor033o_3224_-2651_560" ] = "nature/snowfloor001a",
		[ "maps/rp_bangclaw_test22222/concrete/concretefloor033a_3224_-2651_560" ] = "nature/snowfloor003a",
        [ "maps/rp_bangclaw_test22222/concrete/concretefloor033k_c17_3208_509_-488" ] = "nature/snowfloor001a",
		[ "maps/rp_bangclaww_back/concrete/concretefloor033k_c17_3224_-2651_560" ] = "nature/snowfloor001a",
		[ "maps/rp_bangclaww_back/concrete/concretefloor033a_3224_-2651_560" ] = "nature/snowfloor001a",
		[ "maps/rp_bangclaww_back/concrete/concretefloor033k_c17_3208_509_-488" ] = "nature/snowfloor001a",
		[ "maps/rp_bangclaww_back/concrete/concretefloor033o_3224_-2651_560" ] = "nature/snowfloor001a",
		[ "CONCRETE/CONCRETEFLOOR008A" ] = "concrete/offflrasnow",

		[ "TILE/INFROOFB" ] = "nature/snowwall001a",

        [ "CS_ITALY/TILEROOF01" ] = "concrete/offflrasnow",
        [ "maps/rp_bangclaw_test22222/concrete/concretefloor005a_3224_-2651_560" ] = "concrete/offflrasnow",
        [ "PROPS/TARPAPERROOF002A" ] = "nature/snowfloor001a",
        [ "maps/rp_bangclaww_back/nature/blendsandgrass008a_wvt_patch" ] = "nature/snowfloor001a",
		[ "maps/rp_bangclaww_back/nature/blendsandsand008a_wvt_patch" ] = "nature/snowfloor001a",
		[ "nature/blenddirtgrass006a" ] = "nature/snowfloor003a",
        [ "building_template/roof_template001a" ] = "concrete/concwsnow01",
        [ "concrete/concretewall001a" ] = "concrete/offflrasnow",
        [ "concrete/concretewall065a" ] = "concrete/offflrasnow",
		[ "CONCRETE/CONCRETEFLOOR023A" ] = "concrete/concwsnow01",
        [ "de_train/train_grass_floor_01" ] = "nature/snowfloor003a",
        [ "nature/blendmilground004_2" ] = "nature/snowfloor003a",
        [ "nature/grassfloor002a" ] = "nature/snowfloor003a",
		[ "CONCRETE/CONCRETEFLOOR031A" ] = "concrete/offflrasnow",
		[ "CONCRETE/CONCRETEFLOOR027A" ] = "nature/snowfloor001a",
        [ "CONCRETE/CONCRETEFLOOR026A" ] = "concrete/offflrasnow",
        [ "CONCRETE/CONCRETEFLOOR015A_C17" ] = "concrete/concwsnow01",
        [ "CONCRETE/CONCRETEFLOOR036A" ] = "concrete/offflrasnow",
        [ "CONCRETE/PRODFLRB" ] = "concrete/offflrasnow",
        [ "CS_HAVANA/CONCRETEFLOOR011A" ] = "concrete/concwsnow01",
        [ "DE_TRAIN/TRAIN_CEMENT_FLOOR_01" ] = "concrete/offflrasnow",
        [ "REALWORLDTEXTURES2/GROUND/BRICK_PAVER_05" ] = "concrete/concwsnow01",
        [ "cs_italy/ivy06b" ] = "models/airboat/airboat_blur02",
        [ "gm_forest/3dm_rockbig_001" ] = "nature/snowfloor003a",
        [ "gm_forest/brg_alder_brn" ] = "models/airboat/airboat_blur02",
        [ "gm_forest/brg_berk_brn" ] = "models/airboat/airboat_blur02",
        [ "mazur/gtatallgrassblend" ] = "nature/snowfloor003a",
        [ "models/props/nature/rd_palmleaves01" ] = "models/airboat/airboat_blur02",
        [ "models/props_foliage/hedgerow_01" ] = "models/airboat/airboat_blur02",
        [ "models/props_foliage/mall_trees_branches01" ] = "models/airboat/airboat_blur02",
        [ "models/shiroko/ot_branches1" ] = "models/airboat/airboat_blur02",

        [ "nature/blendrocksand008d" ] = "nature/snowfloor001a",
		[ "nature/blendsandgrass008a" ] = "nature/snowfloor001a",
    }
elseif map == "rp_bangclaw_micvol" then
    materials = {
        ["nature/desert_sand_pure"] = "nature/snowfloor001a",
        ["nature/blendsandsand008a_pure"] = "nature/snowfloor001a",
        ["nature/blenddirtgrass006a_pure"] = "nature/snowfloor003a",
        ["nature/blenddirtgrass006a"] = "nature/snowfloor003a",
        ["maps/rp_bangclaw_micvol_test/nature/blendsandgrass008a_wvt_patch"] = "nature/snowfloor001a",
        ["maps/rp_bangclaw_micvol_test/nature/blendsandsand008a_wvt_patch"] = "nature/snowfloor001a",
        ["maps/rp_bangclaw_micvol_test/nature/blendsandsand008b_antlion_wvt_patch"] = "nature/snowfloor001a",
        ["nature/grassfloor002a"] = "nature/snowfloor003a",
        ["concrete/concretefloor023a"] = "concrete/concwsnow01",
        ["concrete/concretefloor033k_c17"] = "nature/snowfloor001a",
        ["concrete/concretefloor033a"] = "nature/snowfloor001a",
        ["concrete/concretefloor005a"] = "nature/snowfloor001a",
        ["props/tarpaperroof002a"] = "nature/snowfloor001a",
        ["building_template/roof_template001a"] = "nature/snowfloor001a",
        ["tile/infroofb"] = "nature/snowwall001a",
        ["cs_italy/tileroof01"] = "nature/snowwall001a",
        ["metal/metalroof004a"] = "nature/snowwall001a",
        ["metal/metalroof005a"] = "nature/snowwall001a",
        ["metal/metalroof006a"] = "nature/snowwall001a",
        ["metal/metalroof008a"] = "nature/snowwall001a",
        ["metal/milroof002"] = "nature/snowwall001a",
    }

    local function rectangle(x1, y1, x2, y2, z)
        return {Vector(x1, y1, z), Vector(x1, y2, z), Vector(x2, y2, z), Vector(x2, y1, z)}
    end

    snowPatches = {
        rectangle(2240, -768, 2880, -384, 568),
        rectangle(1936, 912, 2168, 1152, 64),
        rectangle(2832, 912, 3064, 1152, 64),
        rectangle(3784, 912, 4016, 1152, 64),
        rectangle(4696, 912, 4928, 1152, 64),
        rectangle(3776, 1472, 4032, 1792, 64),
        rectangle(4928, 1472, 5184, 1792, 64),
        rectangle(528, -1920, 1056, -1536, 72),
        {Vector(464, -1920, 72), Vector(528, -1856, 72), Vector(528, -1920, 72)},
        {Vector(384, -2880, 72), Vector(384, -2560, 72), Vector(448, -2560, 64), Vector(448, -2880, 64)},
    }

    local function roadSection(patch, u, v)
        patch.u, patch.v = u, v
        return patch
    end

    local tunnelU = Vector(0, 2.5, -144)
    local westU, westV = Vector(0, 2.5, 144), Vector(2.5, 0, 56)
    dryPatches = {
        roadSection(rectangle(4992, 0, 5376, 320, -192), tunnelU, Vector(2.5, 0, -416)),
        roadSection(rectangle(6400, 0, 6784, 320, -192), tunnelU, Vector(2.5, 0, -352)),
        roadSection({Vector(3904, -1152, 72), Vector(4480, -1152, 72), Vector(4736, -1408, 72),
            Vector(3904, -1408, 72)}, Vector(0, -2.5, -384), Vector(-2.5, 0, 496)),
        roadSection({Vector(4784, -1408, 72), Vector(4736, -1408, 72), Vector(4480, -1152, 72),
            Vector(4784, -1152, 72)}, Vector(2.5, 0, 0), Vector(0, -2.5, -384)),
        roadSection(rectangle(-1664, -1344, -1280, -1024, 64), westU, westV),
        roadSection(rectangle(-1672, -1320, -1664, -1048, 64), westU, westV),
        roadSection(rectangle(-912, 2176, -864, 2688, 64), Vector(2.5, 0, 88), Vector(0, -2.5, 144)),
    }
else
    return
end

local originals = {}
local snowyAliases = {}
local snowColor = Vector(0.5, 0.5, 0.5)
local enabled = false
local layers = {}
if #snowPatches > 0 then
    layers = {
        {patches = snowPatches, material = CreateMaterial("darkrp_snow_pavement", "UnlitGeneric", {
            ["$basetexture"] = "nature/snowfloor001a", ["$vertexcolor"] = "1"
        })},
        {patches = dryPatches, material = CreateMaterial("darkrp_sheltered_pavement", "UnlitGeneric", {
            ["$basetexture"] = "concrete/concretefloor033k", ["$vertexcolor"] = "1",
            ["$detail"] = "detail/noise_detail_01", ["$detailscale"] = "7.345", ["$detailblendfactor"] = "0.6"
        })},
    }
end

local function baseMaterial(name)
    return (name:gsub("^maps/[^/]+/", ""):gsub("_%-?%d+_%-?%d+_%-?%d+$", ""):gsub("_wvt_patch$", ""))
end

local function buildPatchMesh(layer)
    local function lightByte(linear)
        return 255 * math.max(0, linear) ^ (1 / 2.2)
    end

    local triangles = {}
    for _, patch in ipairs(layer.patches) do
        local normal = (patch[3] - patch[1]):Cross(patch[2] - patch[1]):GetNormalized()
        patch.normal = normal
        local center = Vector()
        for _, pos in ipairs(patch) do center:Add(pos) end
        center:Div(#patch)

        local function vertex(pos)
            local sample = pos + (center - pos) * 0.02 + normal * 4
            local light = render.ComputeLighting(sample, normal)
            light:Div(math.max(1, light.x, light.y, light.z))
            local u, v = pos.x / 128, pos.y / 128
            if patch.u then
                u = (pos.x * patch.u.x + pos.y * patch.u.y + patch.u.z) / 512
                v = (pos.x * patch.v.x + pos.y * patch.v.y + patch.v.z) / 512
            end
            return {
                pos = pos + normal * 0.3, normal = normal, u = u, v = v,
                color = Color(lightByte(light.x), lightByte(light.y), lightByte(light.z))
            }
        end
        local middle = vertex(center)
        local corners = {}
        for i, pos in ipairs(patch) do corners[i] = vertex(pos) end
        for i, corner in ipairs(corners) do
            triangles[#triangles + 1] = middle
            triangles[#triangles + 1] = corner
            triangles[#triangles + 1] = corners[i % #corners + 1]
        end
    end
    layer.mesh = Mesh(layer.material)
    layer.mesh:BuildFromTriangles(triangles)
end

local function onPatch(patches, pos)
    for _, patch in ipairs(patches) do
        if patch.normal and math.abs((pos - patch[1]):Dot(patch.normal)) <= 2 then
            local inside = true
            for i, a in ipairs(patch) do
                local b = patch[i % #patch + 1]
                if (b.x - a.x) * (pos.y - a.y) > (b.y - a.y) * (pos.x - a.x) then
                    inside = false
                    break
                end
            end
            if inside then return true end
        end
    end
    return false
end

hook.Add("PostDrawOpaqueRenderables", "DarkRP.SnowPavement", function(depth, _, sky3D)
    if not enabled or depth or sky3D then return end
    for _, layer in ipairs(layers) do
        render.SetMaterial(layer.material)
        layer.mesh:Draw()
    end
end)

function SnowTextures(value)
    if enabled == value then return end
    enabled = value

    if value then
        for _, layer in ipairs(layers) do buildPatchMesh(layer) end
        for name, replacement in pairs(materials) do
            local mat = Material(name)
            if not mat:IsError() then
                local base = mat:GetTexture("$basetexture")
                if base then
                    local blend = mat:GetTexture("$basetexture2")
                    local color = mat:GetVector("$color")
                    originals[name:lower()] = {mat = mat, base = base, blend = blend, color = color,
                        snowy = replacement:StartWith("nature/snow")}
                    if map == "rp_bangclaw_micvol" and originals[name:lower()].snowy then
                        snowyAliases[baseMaterial(name:lower())] = true
                    end
                    mat:SetTexture("$basetexture", replacement)
                    if blend then mat:SetTexture("$basetexture2", replacement) end
                    if color then mat:SetVector("$color", snowColor) end
                end
            end
        end
    else
        for _, layer in ipairs(layers) do
            layer.mesh:Destroy()
            layer.mesh = nil
        end
        for _, saved in pairs(originals) do
            saved.mat:SetTexture("$basetexture", saved.base)
            if saved.blend then saved.mat:SetTexture("$basetexture2", saved.blend) end
            if saved.color then saved.mat:SetVector("$color", saved.color) end
        end
        originals = {}
        snowyAliases = {}
    end
end

local function applyPreference()
    SnowTextures(cvar.GetValue("enable_snow"))
end
hook.Add("InitPostEntity", "SnowTexture", applyPreference)
hook.Add("ShutDown", "SnowTexture", function() SnowTextures(false) end)
hook.Add("cvar.enable_snow", "snow-texture", function(_, value) SnowTextures(value) end)
if IsValid(LocalPlayer()) then applyPreference() end

hook.Remove("EntityEmitSound", "DarkRP.SnowFootsteps")
hook.Add("PlayerFootstep", "DarkRP.SnowFootsteps", function(ply, pos, _, _, volume)
    if not enabled then return end

    local ground = util.TraceLine({start = pos + vector_up * 8, endpos = pos - vector_up * 64,
        mask = MASK_SOLID, filter = ply})
    if not ground.HitWorld or ground.HitNormal.z < 0.5 then return end
    local name = (ground.HitTexture or ""):lower()
    local hitPos = ground.HitPos
    local snow = originals[name]
    local snowy = snow and snow.snowy
    if map == "rp_bangclaw_micvol" then
        name = baseMaterial(name)
        snowy = snowyAliases[name]
        if name == "**displacement**" then
            snowy = (originals["nature/blenddirtgrass006a_pure"] or originals["nature/blenddirtgrass006a"])
                and hitPos.x >= 64 and hitPos.x <= 1344 and hitPos.y >= -1024 and hitPos.y <= -64
        elseif name == "concrete/concretefloor033o" or name == "concrete/concretefloor008a" then
            snowy = onPatch(snowPatches, hitPos)
        elseif name == "concrete/concretefloor033k_c17" then
            snowy = snowy and not onPatch(dryPatches, hitPos)
        end
    end
    if not snowy then return end

    if IsFirstTimePredicted() then
        ply:EmitSound("player/footsteps/snow" .. math.random(1, 6) .. ".wav", 75, 100, volume, CHAN_BODY)
    end
    return true
end)

