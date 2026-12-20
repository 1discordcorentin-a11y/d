-- oink.industries
-- lua source: addons/pulse_mdt/lua/autorun/client/cl_mdt_map.lua
--[[---------------------------------------------------------
    PULSE RP - Tablette MDT : CARTE STYLISÉE AUTOMATIQUE
    La tablette analyse ta map (tirs verticaux) et dessine :
    routes, trottoirs, bâtiments, herbe, eau - en couleurs vives,
    alignée sur les coordonnées du monde (position EXACTE).
    Rues nommées par les chefs + numéros de bâtiments au clic.
-----------------------------------------------------------]]

if not CLIENT then return end

MDT = MDT or {}
MDT.MapBG = MDT.MapBG or {}
MDT.Streets = MDT.Streets or {}
local BG = MDT.MapBG

local VOID, GROUND, ROAD, SIDEWALK, GRASS, WATER, BUILDING, BORDER = 0, 1, 2, 3, 4, 5, 6, 7
BG.CLS = { VOID = VOID, GROUND = GROUND, ROAD = ROAD, SIDEWALK = SIDEWALK, GRASS = GRASS, WATER = WATER, BUILDING = BUILDING }
BG.Names = { [0] = "Vide", [1] = "Sol", [2] = "Route", [3] = "Trottoir", [4] = "Terrain / herbe", [5] = "Eau", [6] = "Bâtiment" }

-- couleurs vives, très lisibles
BG.Colors = {
    [VOID]     = Color(9, 13, 22),
    [GROUND]   = Color(92, 100, 116),
    [ROAD]     = Color(240, 242, 248),
    [SIDEWALK] = Color(176, 184, 198),
    [GRASS]    = Color(76, 142, 88),
    [WATER]    = Color(60, 124, 204),
    [BUILDING] = Color(236, 148, 56),
    [BORDER]   = Color(128, 70, 20),
}

local function Cfg()
    return (MDT.Config and MDT.Config.AutoMap) or {}
end

---------------------------------------------------------------
-- Textures apprises (fichier côté joueur)
---------------------------------------------------------------
local LEARN_FILE = "pulse_mdt_maptex.txt"
local LEARN_KEYS = { "road", "sidewalk", "grass", "water", "ground" }
local KEY_CLS = { road = ROAD, sidewalk = SIDEWALK, grass = GRASS, water = WATER, ground = GROUND }

function BG.LoadLearned()
    local raw = file.Read(LEARN_FILE, "DATA")
    local t = raw and util.JSONToTable(raw)
    if not istable(t) then t = {} end
    for _, k in ipairs(LEARN_KEYS) do t[k] = istable(t[k]) and t[k] or {} end
    BG.Learned = t
end

function BG.SaveLearned()
    file.Write(LEARN_FILE, util.TableToJSON(BG.Learned))
end

local function MatchAny(name, list)
    for _, p in ipairs(list or {}) do
        if string.find(name, p, 1, true) then return true end
    end
    return false
end

local function ClassOfTex(info)
    if not BG.Learned then BG.LoadLearned() end
    local n = info.name
    for _, k in ipairs(LEARN_KEYS) do
        if BG.Learned[k][n] then return KEY_CLS[k] end
    end
    local cfg = Cfg()
    if info.prop == "asphalt" or MatchAny(n, cfg.RoadPatterns) then return ROAD end
    if MatchAny(n, cfg.SidewalkPatterns) then return SIDEWALK end
    if info.mat == MAT_SLOSH or MatchAny(n, cfg.WaterPatterns) then return WATER end
    if info.mat == MAT_GRASS or MatchAny(n, cfg.GrassPatterns) then return GRASS end
    return GROUND
end

function BG.SetTexClass(tex, key)
    if not tex or not BG.Learned then BG.LoadLearned() end
    if not tex then return end
    for _, k in ipairs(LEARN_KEYS) do BG.Learned[k][tex] = nil end
    if key then BG.Learned[key][tex] = true end
    BG.SaveLearned()
    BG.Request("reclass")
end

---------------------------------------------------------------
-- Analyse de la map (coroutine : ne fige pas le jeu)
---------------------------------------------------------------
local startV, endV, outTr = Vector(0, 0, 0), Vector(0, 0, 0), {}
local td = {
    start = startV, endpos = endV, output = outTr,
    mask = bit.bor(MASK_SOLID, MASK_WATER),   -- l'eau est maintenant détectée aussi
    filter = function(e) return e:IsWorld() end,
}

local function Down(x, y, z1, z2)
    startV.x, startV.y, startV.z = x, y, z1
    endV.x, endV.y, endV.z = x, y, z2
    util.TraceLine(td)
    return outTr
end

-- textures invisibles (clip, nodraw...) : on traverse
local function IsInvisible(tr)
    local n = string.lower(tr.HitTexture or "")
    return string.sub(n, 1, 6) == "tools/" and not tr.HitSky
end

local function Valid(tr)
    return tr.Hit and not tr.HitSky and not tr.StartSolid
end

-- Tir vertical ROBUSTE : plusieurs hauteurs de départ + décalages + traversée des textures invisibles.
-- C'est ce qui bouchait mal les "trous" (bâtiments hauts, plafonds de ciel, brushes sans texture).
local OFFS = { { 0.3, 0.3 }, { -0.3, 0.3 }, { 0.3, -0.3 }, { -0.3, -0.3 } }

local function TryColumn(xx, yy, z0, zBot)
    local tr = Down(xx, yy, z0, zBot)
    local guard = 0
    while tr.Hit and not tr.HitSky and not tr.StartSolid and IsInvisible(tr) and guard < 4 do
        tr = Down(xx, yy, tr.HitPos.z - 2, zBot)
        guard = guard + 1
    end
    if Valid(tr) then return tr end
end

-- deep = true quand la case touche déjà du terrain valide (bord de zone / trou possible) :
-- on insiste alors avec plus de hauteurs et de décalages. Les cases du vide lointain restent rapides.
local function Sample(x, y, zTop, zBot, pz, cw, ch, deep)
    local tr = TryColumn(x, y, zTop, zBot)
    if tr then return tr end
    tr = TryColumn(x, y, pz + 450, zBot)
    if tr or not deep then return tr end
    for _, z0 in ipairs({ pz + 1200, pz + 900, pz + 650, pz + 300, pz + 180 }) do
        if z0 > zBot + 50 then
            tr = TryColumn(x, y, z0, zBot)
            if tr then return tr end
        end
    end
    for _, o in ipairs(OFFS) do
        for _, z0 in ipairs({ zTop, pz + 450 }) do
            tr = TryColumn(x + o[1] * cw, y + o[2] * ch, z0, zBot)
            if tr then return tr end
        end
    end
end

local function Job(mode)
    local cfg = Cfg()
    local lp = LocalPlayer()
    local ppos = lp:GetPos()
    local t0 = SysTime()
    local function Tick(msg, frac)
        BG.Status = msg .. " " .. math.floor(frac * 100) .. "%"
        if SysTime() - t0 > 0.004 then
            coroutine.yield()
            t0 = SysTime()
        end
    end

    if mode == "full" then
        local N = math.Clamp(math.floor(tonumber(cfg.Grid) or 640), 128, 1024)
        local zTop = cfg.ScanZ or (ppos.z + (cfg.ScanHeight or 1500))
        local zBot = zTop - (cfg.ScanDepth or 5000)
        BG.ScanZ = zTop

        -- 1) limites de la zone jouable
        local minx, miny, maxx, maxy
        if cfg.Bounds and cfg.Bounds.mins and cfg.Bounds.maxs then
            minx, miny, maxx, maxy = cfg.Bounds.mins.x, cfg.Bounds.mins.y, cfg.Bounds.maxs.x, cfg.Bounds.maxs.y
        else
            local wm, wM
            local w = game.GetWorld()
            if IsValid(w) and w.GetModelBounds then wm, wM = w:GetModelBounds() end
            if not wm or not wM then wm, wM = Vector(-16384, -16384, 0), Vector(16384, 16384, 0) end
            local CN = 160
            local sx, sy = (wM.x - wm.x) / CN, (wM.y - wm.y) / CN
            local hit = {}
            for j = 0, CN - 1 do
                for i = 0, CN - 1 do
                    local tr = Down(wm.x + (i + 0.5) * sx, wM.y - (j + 0.5) * sy, zTop, zBot)
                    hit[j * CN + i + 1] = tr.Hit and true or false
                end
                Tick("Repérage de la zone", (j + 1) / CN * 0.15)
            end
            -- zone connectée à ta position (écarte le skybox 3D lointain)
            local ci = math.Clamp(math.floor((ppos.x - wm.x) / sx), 0, CN - 1)
            local cj = math.Clamp(math.floor((wM.y - ppos.y) / sy), 0, CN - 1)
            local startK
            for r = 0, 6 do
                for dj = -r, r do
                    for di = -r, r do
                        local ii, jj = ci + di, cj + dj
                        if not startK and ii >= 0 and jj >= 0 and ii < CN and jj < CN and hit[jj * CN + ii + 1] then
                            startK = jj * CN + ii + 1
                        end
                    end
                end
                if startK then break end
            end
            local bi0, bi1, bj0, bj1 = CN, -1, CN, -1
            local count = 0
            if startK then
                local seen, q, qi = { [startK] = true }, { startK }, 1
                while qi <= #q do
                    local c = q[qi]; qi = qi + 1
                    local i, j = (c - 1) % CN, math.floor((c - 1) / CN)
                    count = count + 1
                    if i < bi0 then bi0 = i end
                    if i > bi1 then bi1 = i end
                    if j < bj0 then bj0 = j end
                    if j > bj1 then bj1 = j end
                    for dj = -1, 1 do
                        for di = -1, 1 do
                            local ii, jj = i + di, j + dj
                            if ii >= 0 and jj >= 0 and ii < CN and jj < CN then
                                local k = jj * CN + ii + 1
                                if hit[k] and not seen[k] then seen[k] = true; q[#q + 1] = k end
                            end
                        end
                    end
                    if qi % 2000 == 0 then coroutine.yield() end
                end
            end
            if count < 10 then
                minx, miny, maxx, maxy = wm.x, wm.y, wM.x, wM.y
            else
                local pad = 2
                bi0, bi1 = math.max(bi0 - pad, 0), math.min(bi1 + pad, CN - 1)
                bj0, bj1 = math.max(bj0 - pad, 0), math.min(bj1 + pad, CN - 1)
                minx, maxx = wm.x + bi0 * sx, wm.x + (bi1 + 1) * sx
                maxy, miny = wM.y - bj0 * sy, wM.y - (bj1 + 1) * sy
            end
        end

        BG.N, BG.MinX, BG.MaxX, BG.MinY, BG.MaxY = N, minx, maxx, miny, maxy
        BG.CellX, BG.CellY = (maxx - minx) / N, (maxy - miny) / N

        -- 2) tirs verticaux sur toute la grille
        BG.H, BG.T, BG.TexInfo = {}, {}, {}
        local texIdx = {}
        local H, T = BG.H, BG.T
        for j = 0, N - 1 do
            local y = maxy - (j + 0.5) * BG.CellY
            for i = 0, N - 1 do
                local x = minx + (i + 0.5) * BG.CellX
                local k = j * N + i + 1
                local deep = (i > 0 and T[k - 1] > 0) or (j > 0 and T[k - N] > 0)
                local tr = Sample(x, y, zTop, zBot, ppos.z, BG.CellX, BG.CellY, deep)
                if tr then
                    local n = string.lower(tr.HitTexture or "?")
                    local id = texIdx[n]
                    if not id then
                        id = #BG.TexInfo + 1
                        texIdx[n] = id
                        BG.TexInfo[id] = {
                            name = n,
                            prop = util.GetSurfacePropName(tr.SurfaceProps) or "",
                            mat = tr.MatType,
                            count = 0,
                        }
                    end
                    BG.TexInfo[id].count = BG.TexInfo[id].count + 1
                    T[k], H[k] = id, tr.HitPos.z
                else
                    T[k], H[k] = 0, 0
                end
            end
            Tick("Analyse de la map", 0.15 + (j + 1) / N * 0.6)
        end

        -- 2b) BOUCHAGE DES TROUS : fissures + zones vides entourées de carte
        local VN = N * N
        local function Neigh8(k)
            local i, j = (k - 1) % N, math.floor((k - 1) / N)
            local c, sumH, firstT = 0, 0, nil
            for dj = -1, 1 do
                for di = -1, 1 do
                    if di ~= 0 or dj ~= 0 then
                        local ii, jj = i + di, j + dj
                        if ii >= 0 and jj >= 0 and ii < N and jj < N then
                            local kk = jj * N + ii + 1
                            if T[kk] > 0 then c = c + 1; sumH = sumH + H[kk]; firstT = firstT or T[kk] end
                        end
                    end
                end
            end
            return c, sumH, firstT
        end
        for pass = 1, 3 do          -- fissures : case vide avec 5+ voisines pleines
            local add = {}
            for k = 1, VN do
                if T[k] == 0 then
                    local c, sumH, ft = Neigh8(k)
                    if c >= 5 then add[#add + 1] = { k, ft, sumH / c } end
                end
                if k % 20000 == 0 then Tick("Bouchage des trous", 0.75 + (pass - 1) * 0.02) end
            end
            for _, a in ipairs(add) do T[a[1]], H[a[1]] = a[2], a[3] end
            if #add == 0 then break end
        end
        -- zones vides NON reliées au bord = trous : on les remplit de proche en proche
        local outside, q, qi = {}, {}, 1
        local function Push(k) if T[k] == 0 and not outside[k] then outside[k] = true; q[#q + 1] = k end end
        for i = 0, N - 1 do Push(i + 1); Push((N - 1) * N + i + 1) end
        for j = 0, N - 1 do Push(j * N + 1); Push(j * N + N) end
        while qi <= #q do
            local k = q[qi]; qi = qi + 1
            local i, j = (k - 1) % N, math.floor((k - 1) / N)
            if i > 0     then Push(k - 1) end
            if i < N - 1 then Push(k + 1) end
            if j > 0     then Push(k - N) end
            if j < N - 1 then Push(k + N) end
            if qi % 4000 == 0 then Tick("Bouchage des trous", 0.79) end
        end
        for round = 1, 60 do
            local add = {}
            for k = 1, VN do
                if T[k] == 0 and not outside[k] then
                    local c, sumH, ft = Neigh8(k)
                    if c > 0 then add[#add + 1] = { k, ft, sumH / c } end
                end
                if k % 20000 == 0 then Tick("Bouchage des trous", 0.8) end
            end
            if #add == 0 then break end
            for _, a in ipairs(add) do T[a[1]], H[a[1]] = a[2], a[3] end
        end
    end

    -- 3) classification (reprise ici aussi pour "reclass" sans retirer)
    local N = BG.N
    local H, T = BG.H, BG.T
    local texClass = {}
    for id, info in ipairs(BG.TexInfo) do texClass[id] = ClassOfTex(info) end
    BG.TexClass = texClass

    local BS = 12
    local NB = math.ceil(N / BS)
    -- niveau de la rue par bloc : 15e centile des hauteurs (ignore fossés / sous-sols)
    local lists = {}
    for b = 1, NB * NB do lists[b] = {} end
    for j = 0, N - 1 do
        for i = 0, N - 1 do
            local k = j * N + i + 1
            if T[k] > 0 then
                local l = lists[math.floor(j / BS) * NB + math.floor(i / BS) + 1]
                l[#l + 1] = H[k]
            end
        end
        if j % 8 == 0 then Tick("Classification", 0.75 + j / N * 0.06) end
    end
    local bmin = {}
    for b = 1, NB * NB do
        local l = lists[b]
        if #l == 0 then
            bmin[b] = math.huge
        else
            table.sort(l)
            bmin[b] = l[math.max(1, math.ceil(#l * 0.15))]
        end
        if b % 64 == 0 then Tick("Classification", 0.81 + b / (NB * NB) * 0.04) end
    end
    lists = nil

    local bh = cfg.BuildingHeight or 200
    local cls = {}
    for j = 0, N - 1 do
        local bj = math.floor(j / BS)
        for i = 0, N - 1 do
            local k = j * N + i + 1
            if T[k] == 0 then
                cls[k] = VOID
            else
                local bi = math.floor(i / BS)
                local ref = math.huge
                for dj = -1, 1 do
                    for di = -1, 1 do
                        local xx, yy = bi + di, bj + dj
                        if xx >= 0 and xx < NB and yy >= 0 and yy < NB then
                            local v = bmin[yy * NB + xx + 1]
                            if v < ref then ref = v end
                        end
                    end
                end
                cls[k] = (H[k] - ref > bh) and BUILDING or texClass[T[k]]
            end
        end
        if j % 8 == 0 then Tick("Classification", 0.85 + j / N * 0.08) end
    end

    -- 4) bâtiments : composantes connexes, on écarte les petits objets
    local minCells = cfg.MinBuildingCells or 10
    local bid, buildings, nextId = {}, {}, 0
    for k0 = 1, N * N do
        if cls[k0] == BUILDING and not bid[k0] then
            local q, qi = { k0 }, 1
            bid[k0] = -1
            while qi <= #q do
                local c = q[qi]; qi = qi + 1
                local i, j = (c - 1) % N, math.floor((c - 1) / N)
                if i > 0     and cls[c - 1] == BUILDING and not bid[c - 1] then bid[c - 1] = -1; q[#q + 1] = c - 1 end
                if i < N - 1 and cls[c + 1] == BUILDING and not bid[c + 1] then bid[c + 1] = -1; q[#q + 1] = c + 1 end
                if j > 0     and cls[c - N] == BUILDING and not bid[c - N] then bid[c - N] = -1; q[#q + 1] = c - N end
                if j < N - 1 and cls[c + N] == BUILDING and not bid[c + N] then bid[c + N] = -1; q[#q + 1] = c + N end
            end
            if #q >= minCells then
                nextId = nextId + 1
                local sx, sy = 0, 0
                for _, c in ipairs(q) do
                    bid[c] = nextId
                    sx = sx + (c - 1) % N
                    sy = sy + math.floor((c - 1) / N)
                end
                buildings[nextId] = {
                    id = nextId,
                    x = BG.MinX + (sx / #q + 0.5) * BG.CellX,
                    y = BG.MaxY - (sy / #q + 0.5) * BG.CellY,
                    cells = #q,
                }
            else
                for _, c in ipairs(q) do bid[c] = nil; cls[c] = GROUND end
            end
        end
        if k0 % 4096 == 0 then Tick("Bâtiments", 0.93 + k0 / (N * N) * 0.07) end
    end

    BG.Cls, BG.Bid, BG.Buildings = cls, bid, buildings
    BG.Recompute()
end

---------------------------------------------------------------
-- Lancement / dessin dans la render target
---------------------------------------------------------------
function BG.Request(mode)
    if BG.Co then return end
    if not IsValid(LocalPlayer()) then return end
    if mode ~= "reclass" or not BG.TexInfo then mode = "full" end
    if not BG.Learned then BG.LoadLearned() end
    BG.Failed = false
    BG.Ready = false
    BG.DrawPending = false
    BG.Status = "Préparation..."
    BG.Co = coroutine.create(function() Job(mode) end)
end

function BG.Get()
    local fixed = MDT.Config and MDT.Config.Map
    if fixed and fixed.material then
        BG.FixedMat = BG.FixedMat or Material(fixed.material)
        return BG.FixedMat, fixed.mins, fixed.maxs, 255
    end
    if not Cfg().Enabled then return nil end
    if BG.Ready and BG.Mat then
        return BG.Mat, Vector(BG.MinX, BG.MinY, 0), Vector(BG.MaxX, BG.MaxY, 0), 255
    end
    if not BG.Co and not BG.DrawPending and not BG.Failed then BG.Request("full") end
    return nil
end

hook.Add("Think", "MDT_MapBG_Think", function()
    local co = BG.Co
    if not co then return end
    local ok, err = coroutine.resume(co)
    if not ok then
        BG.Co, BG.Failed, BG.Status = nil, true, "Erreur"
        ErrorNoHalt("[MDT] Erreur analyse carte : " .. tostring(err) .. "\n")
        return
    end
    if coroutine.status(co) == "dead" then
        BG.Co = nil
        local res = tonumber(Cfg().RTRes) or 2048
        BG.Res = res
        BG.RT = GetRenderTarget("mdt_map_rt3_" .. res, res, res)
        BG.Mat = BG.Mat or CreateMaterial("mdt_map_mat3_" .. res, "UnlitGeneric", {
            ["$basetexture"] = BG.RT:GetName(),
            ["$vertexcolor"] = 1,
            ["$vertexalpha"] = 1,
            ["$nolod"] = 1,
        })
        BG.DrawPending, BG.DrawRow = true, 0
        BG.Status = "Dessin..."
    end
end)

local function CellDrawClass(i, j)
    local N, cls = BG.N, BG.Cls
    local c = cls[j * N + i + 1]
    if c == BUILDING then
        if i == 0 or j == 0 or i == N - 1 or j == N - 1
            or cls[j * N + i] ~= BUILDING or cls[j * N + i + 2] ~= BUILDING
            or cls[(j - 1) * N + i + 1] ~= BUILDING or cls[(j + 1) * N + i + 1] ~= BUILDING then
            return BORDER
        end
    end
    return c
end

hook.Add("PostRender", "MDT_MapBG_Draw", function()
    if not BG.DrawPending then return end
    local N, res = BG.N, BG.Res
    local px = res / N

    render.PushRenderTarget(BG.RT)
    cam.Start2D()
    draw.NoTexture()
    if BG.DrawRow == 0 then
        local v = BG.Colors[VOID]
        surface.SetDrawColor(v.r, v.g, v.b, 255)
        surface.DrawRect(0, 0, res, res)
    end
    local t0 = SysTime()
    while BG.DrawRow < N and SysTime() - t0 < 0.006 do
        local j = BG.DrawRow
        local y1, y2 = math.floor(j * px), math.ceil((j + 1) * px)
        local i = 0
        while i < N do
            local c = CellDrawClass(i, j)
            local i2 = i + 1
            while i2 < N and CellDrawClass(i2, j) == c do i2 = i2 + 1 end
            if c ~= VOID then
                local col = BG.Colors[c]
                surface.SetDrawColor(col.r, col.g, col.b, 255)
                local x1, x2 = math.floor(i * px), math.ceil(i2 * px)
                surface.DrawRect(x1, y1, x2 - x1, y2 - y1)
            end
            i = i2
        end
        BG.DrawRow = j + 1
    end
    cam.End2D()
    render.PopRenderTarget()

    if BG.DrawRow >= N then
        BG.DrawPending = false
        BG.Ready = true
        BG.Status = ""
        local nb = 0
        for _ in pairs(BG.Buildings or {}) do nb = nb + 1 end
        print(string.format("[MDT] Carte prête : %d bâtiments. Pour que TOUS les agents aient la même carte (et les mêmes numéros), colle dans sh_mdt.lua > AutoMap :", nb))
        print(string.format("    ScanZ = %d,", BG.ScanZ or 0))
        print(string.format("    Bounds = { mins = Vector(%d, %d, 0), maxs = Vector(%d, %d, 0) },", BG.MinX, BG.MinY, BG.MaxX, BG.MaxY))
    end
end)

---------------------------------------------------------------
-- Lecture de la carte : case, bâtiment, rue
---------------------------------------------------------------
function BG.CellAt(x, y)
    if not BG.Cls then return end
    local i = math.floor((x - BG.MinX) / BG.CellX)
    local j = math.floor((BG.MaxY - y) / BG.CellY)
    if i < 0 or j < 0 or i >= BG.N or j >= BG.N then return end
    return j * BG.N + i + 1
end

function BG.NearestStreet(x, y)
    local best, bd, bi = nil, (Cfg().StreetRange or 2500) ^ 2, nil
    for idx, s in ipairs(MDT.Streets or {}) do
        local d = (s.x - x) ^ 2 + (s.y - y) ^ 2
        if d < bd then best, bd, bi = s, d, idx end
    end
    return best, bi
end

-- Numérote les bâtiments : pour chaque rue, impairs d'un côté, pairs de l'autre
function BG.Recompute()
    if not BG.Buildings then return end
    local groups = {}
    for _, b in pairs(BG.Buildings) do
        b.num, b.street = nil, nil
        local s = BG.NearestStreet(b.x, b.y)
        if s then
            b.street = s.name
            groups[s.name] = groups[s.name] or {}
            table.insert(groups[s.name], b)
        end
    end
    for name, list in pairs(groups) do
        local minx, maxx, miny, maxy = math.huge, -math.huge, math.huge, -math.huge
        for _, a in ipairs(MDT.Streets) do
            if a.name == name then
                minx, maxx = math.min(minx, a.x), math.max(maxx, a.x)
                miny, maxy = math.min(miny, a.y), math.max(maxy, a.y)
            end
        end
        local alongX = (maxx - minx) >= (maxy - miny)
        local ref = alongX and (miny + maxy) / 2 or (minx + maxx) / 2
        local L, R = {}, {}
        for _, b in ipairs(list) do
            local perp = alongX and b.y or b.x
            if perp < ref then L[#L + 1] = b else R[#R + 1] = b end
        end
        local function along(b) return alongX and b.x or b.y end
        table.sort(L, function(a, b) return along(a) < along(b) end)
        table.sort(R, function(a, b) return along(a) < along(b) end)
        for k, b in ipairs(L) do b.num = 2 * k - 1 end
        for k, b in ipairs(R) do b.num = 2 * k end
    end
end

function BG.Pick(x, y)
    local p = { x = x, y = y }
    local k = BG.CellAt(x, y)
    if k then
        p.cls = BG.Cls[k]
        p.tex = BG.TexInfo[BG.T[k]]
        local id = BG.Bid[k]
        if id then p.building = BG.Buildings[id] end
    end
    local s = BG.NearestStreet(x, y)
    p.street = p.building and p.building.street or (s and s.name)
    return p
end

---------------------------------------------------------------
-- Réseau : rues nommées
---------------------------------------------------------------
net.Receive("MDT_Streets", function()
    MDT.Streets = net.ReadTable() or {}
    BG.Recompute()
    MDT.Refresh("streets")
end)

function BG.AddStreet(name, x, y)
    net.Start("MDT_StreetAdd")
    net.WriteString(name)
    net.WriteFloat(x)
    net.WriteFloat(y)
    net.SendToServer()
end

function BG.DelStreet(idx)
    local s = MDT.Streets[idx]
    if not s then return end
    net.Start("MDT_StreetDel")
    net.WriteUInt(idx, 16)
    net.WriteString(s.name)
    net.SendToServer()
end

---------------------------------------------------------------
-- Commandes console
---------------------------------------------------------------
concommand.Add("mdt_map_rebuild", function()
    BG.Co = nil
    BG.Request("full")
end)

-- liste les textures vues et leur classe : utile pour régler les mots-clés
concommand.Add("mdt_map_debug", function()
    if not BG.TexInfo then print("[MDT] Pas encore de carte.") return end
    local list = {}
    for id, info in ipairs(BG.TexInfo) do
        list[#list + 1] = { n = info.name, c = info.count, cl = BG.Names[(BG.TexClass or {})[id] or 1], p = info.prop }
    end
    table.sort(list, function(a, b) return a.c > b.c end)
    print("[MDT] Textures rencontrées (nombre de cases / classe / surfaceprop) :")
    for i = 1, math.min(#list, 60) do
        print(string.format("  %6d  %-16s %-12s %s", list[i].c, list[i].cl, list[i].p, list[i].n))
    end
end)

