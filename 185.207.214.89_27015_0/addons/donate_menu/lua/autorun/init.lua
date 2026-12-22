-- oink.industries
-- lua source: addons/donate_menu/lua/autorun/init.lua
donate = donate or {}

if SERVER then
    local enabled = CreateConVar('gmodrp_minigames_enabled', '0', FCVAR_ARCHIVE)
    local function syncEnabled()
        SetGlobalBool('gmodrp_minigames_enabled', enabled:GetBool())
    end
    cvars.AddChangeCallback('gmodrp_minigames_enabled', syncEnabled, 'donate.minigames')
    syncEnabled()
end

HexColor = _G.HexToColor

donate.miner = donate.miner or {}
donate.miner.BOMBS = {
    [1] = 3,
    [2] = 5,
    [3] = 10,
    [4] = 24
}
donate.miner.SHOUD_OPEN = {
    [1] = 4,
    [2] = 3,
    [3] = 2,
    [4] = 1
}
donate.spins = donate.spins or {}


donate.spins.colors = {
    [100] = HexToColor('FF0E10'),
    [10] = HexToColor('FE6D2E'),
    [5] = HexToColor('8023E1'),
    [4] = HexToColor('0AAE60'),
    [3] = HexToColor('F4A408'),
    [2] = HexToColor('4B69FF'),
    [1] = HexToColor('FFEE00'),
    [0.5] = HexToColor('F58088'),
    [0] = HexToColor('707070')
}

donate.spins.chances = {
    rare = {
        0, 10, 0, 5, 3, 0,
        2, 1, 0, 4, 3, 2,
        0, 0, 5, 4, 1, 0,
        3, 2, 10, 0, 1, 0
    },
    epic = {
        100, 0, 10, 5, 0, 4,
        3, 0, 100, 3, 2, 0,
        10, 4, 1, 0, 5, 0,
        2, 1, 10, 0, 3, 0.5,
    },
    legendary = {
        100, 0, 10, 5, 4, 0,
        3, 100, 2, 0, 1, 0.5,
        100, 0, 10, 5, 3, 0,
        4, 2, 10, 0, 3, 5,
    }
}

donate.spins.mods = {
    rare = {
        clr = HexToColor('4B69FF'),
        text = 'обычный',
        price = 50
    },
    epic = {
        clr = HexToColor('D32CE6'),
        text = 'эпический',
        price = 200

    },
    legendary = {
        clr = HexToColor('EAC159'),
        text = 'легендарный',
        price = 500
    }
}

local TOTAL_CELLS = 25
local MAX_CF = 50

donate.miner.CalcCf = function(bombs, streak)
    if streak <= 0 then return 1 end
    if bombs >= 24 then return 50 end

    local maxStreak = TOTAL_CELLS - bombs
    if streak > maxStreak then streak = maxStreak end

    -- Линейная интерполяция от 1 до 25
    local progress = streak / maxStreak
    local scaledCf = 1 + (MAX_CF - 1) * math.pow(progress, 2.2) -- 2.2 = степень сглаживания

    return math.OldRound(scaledCf, 2)
end

local servers = {
    ['212.22.93.178:27016'] = 'gmodrp11',
    ['212.22.93.116:27016'] = 'gmodrp2',
    ['212.22.93.60:27016'] = 'gmodrp3',
    ['212.22.93.145:27018'] = 'gmodrp4',
    ['212.22.93.109:27015'] = 'inf1',
    ['212.22.93.109:27017'] = 'inf2'
}

donate.miner.GetServerID = function()
    return servers[game.GetIPAddress()] or 'test'
end

if CLIENT then
    ---@class Color
    local COLOR = FindMetaTable('Color')

    function COLOR:WithAlpha(scale)
        local r, g, b, a = self:Unpack()
        return Color(r, g, b, a * scale)
    end

    local sizeCache = {
        w = {},
        h = {}
    }

    hook.Add('OnScreenSizeChanged', 'updateScaleFunc', function()
        sizeCache = { w = {}, h = {} }
    end)

    function ww(w)
        local cached = sizeCache.w[w]
        if cached then
            return cached
        end
        local v = w / 1920 * ScrW()
        sizeCache.w[w] = v
        return v
    end

    function hh(h)
        local cached = sizeCache.h[h]
        if cached then
            return cached
        end
        local v = h / 1080 * ScrH()
        sizeCache.h[h] = v
        return v
    end

    function surface.Mask(drawMask, draw)
        render.ClearStencil()
        render.SetStencilEnable(true)

        render.SetStencilWriteMask(1)
        render.SetStencilTestMask(1)

        render.SetStencilFailOperation(STENCIL_REPLACE)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.SetStencilReferenceValue(1)

        drawMask()

        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilReferenceValue(1)

        draw()

        render.SetStencilEnable(false)
        render.ClearStencil()
    end

    donate.config = {
        clrs = {
            back = HexToColor('0C0C0C'):WithAlpha(0.9),
            back_active = Color(234, 193, 89, 10),
            back_hover = color_white:WithAlpha(0.062),
            tab_back = HexToColor('121212'),
            tab_back_hover = HexToColor('161616'),
            tab_border = color_white:WithAlpha(0.05),
            passive = Color(255, 255, 255, 255 * 0.2),
            active = Color(234, 193, 89, 255 * 0.5),
            active_hover = Color(255, 255, 255, 255 * 0.5),
            donate = HexToColor('AAEA59'),
            none = Color(255, 255, 255, 0),
            red = HexToColor('EB4B4B')
        },
        mats = {
            star = WebMaterial('donate/star.png', 'smooth'),
            scope = WebMaterial('donate/scope.png', 'smooth'),
            other = WebMaterial('donate/other.png', 'smooth'),
            case = WebMaterial('donate/case.png', 'smooth'),
            craft = WebMaterial('donate/craft.png', 'smooth'),
            gmodrp_pass = WebMaterial('donate/gmodrp_pass.png', 'smooth'),
            fire = WebMaterial('donate/fire.png', 'smooth'),
            close = WebMaterial('donate/close.png', 'smooth'),
            inventory = WebMaterial('donate/shop.png', 'smooth'),
            bonus = WebMaterial('donate/bonus.png', 'smooth'),
            spin = WebMaterial('donate/spin.png', 'smooth'),
            tbank = WebMaterial('donate/tbank.png', 'smooth'),
            gmdonate = WebMaterial('donate/gmdonate.png', 'smooth'),
            success = WebMaterial('donate/success.png', 'smooth'),
            convert = WebMaterial('donate/convert.png', 'smooth'),
            search = WebMaterial('donate/search.png', 'smooth'),
            sort = WebMaterial('donate/sort.png', 'smooth'),
            input = WebMaterial('donate/input.png', 'smooth'),
            bonus_back = WebMaterial('donate/bonus_back.png', 'smooth'),
            first_bonus_back = WebMaterial('donate/first_bonus_back.png', 'smooth'),
            right = WebMaterial('donate/right.png', 'smooth'),
            active_back = WebMaterial('donate/active_back.png', 'smooth noclamp'),
            border = WebMaterial('donate/border.png', 'smooth'),
            email = WebMaterial('donate/email.png', 'smooth'),
            sel_rare = WebMaterial('donate/cards/sel_rare.png', 'smooth'),
            sel_epic = WebMaterial('donate/cards/sel_epic.png', 'smooth'),
            sel_legendary = WebMaterial('donate/cards/sel_legendary.png', 'smooth'),
            selected = WebMaterial('donate/cards/selected.png', 'smooth'),
            hidden_card = WebMaterial('donate/cards/hidden_gmodrp.png', 'smooth'),
            card_rare = WebMaterial('donate/cards/card_rare.png', 'smooth'),
            card_epic = WebMaterial('donate/cards/card_epic.png', 'smooth'),
            card_legendary = WebMaterial('donate/cards/card_legendary.png', 'smooth'),
            clover = WebMaterial('donate/cards/luck.png', 'smooth'),
            minigames = WebMaterial('donate/minigame_icon.png', 'smooth'),
            minigames_cards = WebMaterial('donate/minigames/cards.png', 'smooth'),
            minigames_wheel = WebMaterial('donate/minigames/wheel.png', 'smooth'),
            home = WebMaterial('donate/home.png', 'smooth'),
            card_bomb = WebMaterial('donate/miner/card_bomb.png', 'smooth'),
            card_diamond = WebMaterial('donate/miner/card_diamond.png', 'smooth'),
            bomb = WebMaterial('donate/miner/bomb.png', 'smooth'),
            cube = WebMaterial('donate/miner/cube.png', 'smooth'),
            miner_back = WebMaterial('donate/miner/back.png', 'smooth'),
            pretty_diamond = WebMaterial('donate/miner/pretty_diamond.png', 'smooth'),
            pretty_bomb = WebMaterial('donate/miner/pretty_bomb.png', 'smooth'),
            win_back = WebMaterial('donate/miner/win_back.png', 'smooth'),
            gmodrp_card_back = WebMaterial('donate/miner/gmodrp_card_back.png', ''),
            infinity_card_back = WebMaterial('donate/miner/infinity_card_back.png', ''),
            back_img = WebMaterial('donate/back_image.png', 'smooth'),
            spins = {
                arrow = WebMaterial('donate/spin/arrow.png', 'smooth'),
                back = WebMaterial('donate/spin/back.png', 'smooth'),
                item = WebMaterial('donate/spin/item.png', 'smooth')
            }
        },
        sounds = {
            boom = 'donate/miner/boom.wav',
            card_swap = 'donate/miner/card_swap.wav',
            win = 'donate/miner/win.wav'
        }
    }

    local function CreateFont(name, font_name, size, weight)
        surface.CreateFont('donate.' .. font_name .. '.' .. size, {
            size = hh(size),
            font = name,
            size = size,
            weight = weight,
            antialias = true,
            extended = true
        })
    end

    local function LoadFonts()
        for _, v in ipairs({
            { 'Actay Wide Bd', 'bold',    18, 400 },
            { 'Actay Wide Bd', 'bold',    24, 400 },
            { 'Actay Wide Bd', 'bold',    14, 400 },
            { 'Actay Wide Bd', 'bold',    16, 400 },
            { 'Actay Wide Bd', 'bold',    18, 400 },
            { 'Actay Wide Bd', 'bold',    20, 400 },
            { 'Actay Wide Bd', 'bold',    22, 400 },
            { 'Actay Wide Bd', 'bold',    26, 400 },
            { 'Actay Wide Bd', 'bold',    28, 400 },
            { 'Actay Wide Bd', 'bold',    32, 400 },
            { 'Actay Wide Bd', 'bold',    36, 400 },
            { 'Actay Wide Bd', 'bold',    50, 400 },
            { 'Actay Wide Bd', 'bold',    88, 400 },
            { 'Actay Light',   'regular', 16, 400 },
            { 'Actay Light',   'regular', 18, 400 },
            { 'Actay Light',   'regular', 15, 400 },
            { 'Actay Light',   'regular', 20, 400 },
            { 'Actay Light',   'regular', 14, 400 },

        }) do
            CreateFont(v[1], v[2], v[3])
        end
    end


    LoadFonts() // закоментить когда закончу

    hook.Add('InitPostEntity', 'donate.fonts', LoadFonts)
    hook.Add('OnScreenSizeChanged', 'donate.fonts', LoadFonts)
    gameevent.Listen("player_spawn")
    hook.Add('player_spawn', 'donate.check.first', function(ply)
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp.HasPurchase or not IGS then return end
        if not file.Exists("first_join", "DATA") then
            file.CreateDir("first_join")
        end
        local serverID = 'gmodrp2'
        local filePath = "first_join/" .. serverID .. ".txt"
        local isfirst = true
        if file.Exists(filePath, "DATA") then
            return
        end
        file.Write(filePath, "v.uid" .. "\n")
        net.Start('donate.request.gos')
        net.SendToServer()
        local allow_db = lp:GetNetVar('igs_gos') or {}
        for k, v in pairs(IGS:GetItems()) do
            local is_activated = lp:HasPurchase(v.uid) and lp:HasPurchase(v.uid) or
                allow_db[v.uid] ~= nil
            if is_activated and v.swep then
                v.activated = allow_db[v.uid] and true or false
                if isfirst and not v.activated then
                    net.Start("IGS.GiveOnSpawnWep")
                    net.WriteIGSItem(v)
                    net.WriteBool(true)
                    net.SendToServer()
                    v.activated = true
                end
            end
        end
    end)
end


local function IncludeDir(path)
    local f, d = file.Find(path .. '*', 'LUA')

    for k, v in ipairs(f) do
        if v:sub(1, 3) == 'cl_' then
            if SERVER then
                AddCSLuaFile(path .. v)
            else
                include(path .. v)
            end
        elseif v:sub(1, 3) == 'sh_' then
            if SERVER then
                AddCSLuaFile(path .. v)
            end
            include(path .. v)
        elseif v:sub(1, 3) == 'sv_' then
            if SERVER then
                include(path .. v)
            end
        end
    end

    for k, v in ipairs(d) do
        IncludeDir(path .. v .. '/')
    end
end

IncludeDir('donate/')

