-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/client/cl_pp_fire_pool.lua
-- Flammes bornées par vue : aucune particule persistante ni lumière dynamique.
local pools = {}
local flame = {Material("effects/fire_cloud1"), Material("effects/fire_cloud2")}
local tint = Color(255, 190, 100, 210)
local maxDistanceSqr = 3000 * 3000
local maxSprites = 192
local maxPools = 64
local layouts = {}

-- Positions réutilisées : aucune construction de géométrie ni émission de particules.
for count = 3, 12 do
    layouts[count] = {}
    for i = 1, count do
        local angle = (i - 1) * math.pi * 2 / count
        local radius = count >= 8 and (i % 3 == 0 and 38 or 98) or 80
        layouts[count][i] = Vector(math.cos(angle) * radius, math.sin(angle) * radius, 0)
    end
end

function ARC9.RegisterFirePool(ent)
    if IsValid(ent) then pools[ent] = true end
end

function ARC9.UnregisterFirePool(ent)
    pools[ent] = nil
end

hook.Add("PostDrawTranslucentRenderables", "ARC9.PP.FirePools", function(depth, skybox, skybox3D)
    if depth or skybox or skybox3D then return end
    local eye, visible = EyePos(), {}
    for ent in pairs(pools) do
        if not IsValid(ent) then
            pools[ent] = nil
        elseif not ent:IsDormant() then
            local distance = eye:DistToSqr(ent:GetPos())
            if distance < maxDistanceSqr then
                visible[#visible + 1] = {ent = ent, distance = distance}
            end
        end
    end
    if #visible == 0 then return end
    table.sort(visible, function(a, b)
        if a.distance == b.distance then return a.ent:EntIndex() < b.ent:EntIndex() end
        return a.distance < b.distance
    end)

    -- Budget local à cet appel : une vue d'optique/RT ne prive pas la vue principale.
    local count = math.min(#visible, maxPools)
    local share = math.floor(maxSprites / count)
    local now = CurTime()
    -- Deux lots additifs : deux changements de matériau au plus, même avec 64 foyers.
    for variant = 1, 2 do
        render.SetMaterial(flame[variant])
        for index = 1, count do
            local entry = visible[index]
            local ent, distance = entry.ent, math.sqrt(entry.distance)
            local lod = distance < 1200 and 12 or (distance < 2200 and 8 or 4)
            local number = math.min(lod, share)
            local origin = ent:GetPos()
            local phase = ent:EntIndex() * 0.73
            tint.a = 210 * math.min(1, (3000 - distance) / 500)
            for i = variant == 1 and 2 or 1, number, 2 do
                local height = 92 + 24 * math.sin(now * 8 + phase + i * 1.91)
                local width = number <= 4 and 112 or (number <= 8 and 84 or 68)
                local position = origin + layouts[number][i] + Vector(0, 0, height * 0.36)
                render.DrawSprite(position, width, height, tint)
            end
        end
    end
end)

