-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/radial/config/config_cl.lua
local radialMenu = vg.addons.radialMenu

radialMenu.config = {}

local function Request(title, text, func)
    return function()
        ui.StringRequest(title, text, nil, function(s)
            func(s)
        end)
    end
end

local function isCP()
    return LocalPlayer():IsCP()
end

local function isMayor()
    return LocalPlayer():Team() == TEAM_MAYOR
end

local gpspos = {}

local function DrawPosInfo(icon, pos, text)
    local d = math.floor(LocalPlayer():GetPos():Distance(pos) / 100)
    local sp = pos:ToScreen()
    local x, y = math.Clamp(sp.x, 0, ScrW() - 26), math.Clamp(sp.y, 0, ScrH() - 26)

    if sp.x > 0 and sp.x < ScrW() and sp.y > 0 and sp.y < ScrH() then
        local h = select(2, draw.SimpleText(text, 'ui.22', sp.x + 30, sp.y, color_white, 0, 0))
        draw.SimpleText("Дистанция: " .. d .. "m", 'ui.22', sp.x + 30, sp.y + h, color_white, 0, 0)
    end

    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(WebMaterial(icon))
    surface.DrawTexturedRect(x, y, 21, 21)
end

local function AddGPSPos(pos, time, text, icon)
    gpspos[text] = { p = pos, i = icon }

    timer.Simple(time, function()
        gpspos[text] = nil
    end)
end

hook.Add('HUDPaint', 'vg.radial.gps', function()
    for k, v in pairs(gpspos) do
        DrawPosInfo(v.i, v.p, k)

        if LocalPlayer():GetPos():DistToSqr(v.p) <= 90000 then
            gpspos[k] = nil
            chat.AddText(Color(0, 255, 128), "[GPS] ", color_white, "Вы пришли к месту назначения!")
            EmitSound(Sound("garrysmod/balloon_pop_cute.wav"), LocalPlayer():GetPos(), 1, CHAN_AUTO, 1, 75, 0, 100)
        end
    end
end)

local gps = {
    ["Скупщик героина"]  = { Vector(47.776630, 1203.029297, 136.031250), "sup/entities/druglab.png" },
    ["Скупщик мета"]     = { Vector(5104.318848, -4366.061523, 142.231827), "sup/entities/npcs/mef.png" },
    ["Скупщик таблеток"] = { Vector(3950.375, -3109.25, 72.03125), "sup/entities/genome.png" },
    ["Наркобарон"]       = { Vector(67, 1224, 72.03125), "sup/entities/druglab.png" },
}

local function opt(target, name, action, check, icon, color)
    if check and not check() then return end
    local item = { name = name, action = action, icon = icon, color = color }
    target[#target + 1] = item
    return item
end

local function subMenu(target, name, func, check, icon)
    if check and not check() then return end

    local children = {}
    local fake = {}

    function fake:AddOption(t, fn)
        local item = { name = t, action = fn }
        children[#children + 1] = item
        function item:SetImage() return self end
        function item:SetColor() return self end
        return item
    end
    function fake:AddSpacer() end

    func(fake)

    if #children > 0 then
        local item = { name = name, children = children, icon = icon }
        target[#target + 1] = item
        return item
    end
end

local function applyColor(items, color)
    for _, item in ipairs(items) do
        item.color = item.color or color
        if item.children then applyColor(item.children, color) end
    end
end

local function addCategory(config, name, builder, gate, icon, color)
    if gate and not gate() then return end

    local children = {}
    builder(children)

    if #children > 0 then
        if color then applyColor(children, color) end
        local item = { name = name, children = children, icon = icon or 'icon16/user.png', color = color }
        config[#config + 1] = item
        return item
    end
end

function radialMenu.buildConfig()
    local config = {}

    addCategory(config, 'Действия', function(t)
        opt(t, 'Купить патроны', function()
            local wep = LocalPlayer():GetActiveWeapon()
            if not IsValid(wep) or not wep.Primary or not wep.Primary.Ammo then
                chat.AddText(Color(255, 0, 0), "[Ошибка] Нельзя купить патроны для этого оружия!")
                return
            end
            RunConsoleCommand("rp", "buyammo", wep.Primary.Ammo)
        end, nil, 'vorngames/radial/picon_ammo.png')

        opt(t, 'Выкинуть оружие', function()
            RunConsoleCommand("rp", "drop")
        end, nil, 'vorngames/radial/mdi_gun.png')

        opt(t, 'Продать двери', function()
            RunConsoleCommand("rp", "sellall")
        end, nil, 'vorngames/radial/mingcute_door-fill.png')

        opt(t, 'Вызвать полицию', function()
            if LocalPlayer():IsCP() then
                chat.AddText(Color(255, 125, 125), "Вы не можете вызвать полицию!")
                return
            end
            ui.StringRequest("Вызов полиции", "Сообщение полиции?", "", function(text)
                net.Start("rp.GovernmentRequare")
                    net.WriteString(text)
                net.SendToServer()
            end)
        end, nil, 'vorngames/radial/mdi_police-badge.png')

        opt(t, 'Радио', Request("Оповещение городу", "Введите сообщение", function(s)
            RunConsoleCommand("say", "/radiobrodact " .. s)
        end), function()
            return LocalPlayer():Team() == TEAM_RADIO
        end, 'vorngames/radial/material-symbols_radio.png')

        opt(t, 'Бросить деньги', Request("Бросить деньги", "Сколько хотите бросить денег?", function(s)
            RunConsoleCommand("rp", "dropmoney", s)
        end), nil, 'vorngames/radial/streamline_payment-cash-out-3-solid.png')

        subMenu(t, 'Рандом', function(self)
            for _, v in ipairs({ { "dice", 'Бросить кубики' }, { "cards", 'Вытащить карту' }, { "roll", 'Играть в рулетку' } }) do
                self:AddOption(v[2], function()
                    RunConsoleCommand("rp", v[1])
                end)
            end
        end, nil, 'vorngames/radial/dice.png')

        opt(t, 'Доступ к пропам', function()
            rp.pp.SharePropMenu()
        end, nil, 'vorngames/radial/ion_cube.png')

        opt(t, 'Маскировка', function()
            rp.DisguiseMenu()
        end, function()
            local team = LocalPlayer():GetTeamTable()
            return (team and team.candisguise)
        end, 'vorngames/radial/sidekickicons_mask-16-solid.png')

        opt(t, 'Уволить игрока', function()
            ui.PlayerRequest(function(target)
                ui.StringRequest("Уволить", "Почему вы хотите уволить игрока?", nil, function(reason)
                    if not IsValid(target) then return end

                    RunConsoleCommand("rp", "demote", target:SteamID(), reason)
                end)
            end)
        end, nil, 'vorngames/radial/tabler_briefcase-filled.png')
    end, nil, 'vorngames/radial/icon-park-solid_play.png', '3BD16F')

    local fun = addCategory(config, 'Развлечения', function(t)
        if radialMenu.emojis then
            local emojis = {}
            for i, v in ipairs(radialMenu.emojis) do
                emojis[#emojis + 1] = {
                    name = v.name,
                    image = v.url,
                    action = function()
                        net.Start('vg.radial.emoji')
                            net.WriteUInt(i, 8)
                        net.SendToServer()
                    end,
                }
            end
            t[#t + 1] = { name = 'Эмодзи', children = emojis, icon = 'vorngames/radial/reicon_emoji-circle-filled.png' }
        end

        subMenu(t, 'Жесты', function(self)
            for _, v in ipairs(rp.Gestures) do
                self:AddOption(v[2], function()
                    RunConsoleCommand("act", v[1])
                end)
            end
        end, nil, 'vorngames/radial/boxicons_like-filled.png')

        subMenu(t, 'Танцы', function(self)
            local dances = {
                { "floss", 'Флосс' },
                { "orangejustice", 'Оранжевое настроение' },
                { "takethel", 'Принять поражение' },
                { "electroshuffle", 'Электро Шаффл' },
                { "fresh", 'Свежак' },
                { "hype", 'Хайп' },
                { "bestmates", 'Лучшие Друзья' },
                { "infinidab", 'Дэб' },
                { "wiggle", 'Виггл' },
                { "discofever", 'Лихорадка' },
                { "boneless", 'Бескостный' },
                { "breakdown", 'Брейкданс' },
                { "dancemoves", 'Танцевальные Движения' },
                { "eagle", 'Орёл' },
                { "flippinincredible", 'Невероятный' },
                { "flippinsexy", 'Секси' },
                { "gentlemandab", 'Дэб 2' },
                { "groovejam", 'Грув Джем' },
                { "handsignals", 'Сигналы Руками' },
                { "intensity", 'Интенсивность' },
                { "jubilation", 'Ликование' },
                { "laughitup", 'Смех' },
                { "livinglarge", 'На Широкую Ногу' },
                { "poplock", 'Поп Лок' },
                { "rambunctious", 'Буйство' },
                { "reanimated", 'Реанимация' },
                { "starpower", 'Сила Звезды' },
                { "swipeit", 'Свайп' },
                { "trueheart", 'Настоящее Сердце' },
                { "twist", 'Твист' },
                { "youreawesome", 'Ты Молодец' },
                { "zany", 'Чудик' },
            }

            for _, v in ipairs(dances) do
                self:AddOption(v[2], function()
                    RunConsoleCommand("act_wos_fn", v[1])
                end)
            end
        end, nil, 'vorngames/radial/mingcute_jump-fill.png')
    end, nil, 'vorngames/radial/mdi_puzzle.png', 'A855F7')

    if fun then
        fun.locked = function() return not rp.paid.Has(LocalPlayer(), 'emotes') end
        fun.lockedText = 'Чтобы пользоваться развлечениями (танцы, эмоции, жесты), нужно приобрести пак в донате!'
        fun.onLocked = function() rp.paid.Request('emotes') end
    end

    local gangs = vg.addons.gangs
    if gangs then
        local function openGangMenu()
            timer.Simple(0, gangs.open)
        end

        if LocalPlayer():InGang() then
            addCategory(config, 'Банда', function(t)
                opt(t, 'Открыть меню', openGangMenu, nil, 'vorngames/radial/mdi_users-group.png')

                local market = opt(t, 'Чёрный рынок', function()
                    timer.Simple(0, gangs.openBlackMarket)
                end, nil, 'vorngames/radial/fluent_building-shop-24-filled.png')

                market.locked = function()
                    local gang = LocalPlayer():GetGang()
                    return not gang or not gang:HasShopItem(gangs.config.shop.MARKET)
                end
                market.lockedText = 'Банда ещё не купила чёрный рынок.'
            end, nil, 'vorngames/radial/gang.png', '20C997')
        else
            opt(config, 'Банда', openGangMenu, nil, 'vorngames/radial/gang.png', '20C997')
        end
    end

    addCategory(config, 'Работа', function(t)
        opt(t, 'Комендантский час', Request("Комендантский час", "Укажите причину", function(s)
            RunConsoleCommand("rp", "lockdown", s)
        end), function()
            return not GetGlobalBool('lockdown') and not timer.Exists("spamlock")
        end, 'vorngames/radial/heroicons_home-20-solid.png')

        opt(t, 'Убрать комендантский час', function()
            RunConsoleCommand("rp", "unlockdown")
        end, function()
            return GetGlobalBool('lockdown')
        end, 'vorngames/radial/heroicons_home-20-solid.png')

        opt(t, 'Запустить лотерею', Request("Запустить лотерею", "Сумма ($1,000 - $1,000,000)", function(s)
            RunConsoleCommand("rp", "lottery", s)
        end), nil, 'vorngames/radial/mingcute_coupon-fill.png')

        opt(t, 'Оповещение городу', Request("Оповещение городу", "Введите сообщение", function(s)
            RunConsoleCommand("say", "/broadcast " .. s)
        end), nil, 'vorngames/radial/boxicons_megaphone-filled.png')

        opt(t, 'Изменить законы', function()
            RunConsoleCommand("LawEditor")
        end, nil, 'vorngames/radial/solar_pen-bold.png')
    end, isMayor, 'vorngames/radial/tabler_briefcase-filled.png', 'F5A623')

    addCategory(config, 'Полиция', function(t)
        opt(t, 'В розыск', function()
            ui.PlayerRequest(function(target)
                ui.StringRequest("В розыск", "Причина розыска?", nil, function(reason)
                    if not IsValid(target) then return end

                    cmd.Run('want', target:SteamID(), reason)
                end)
            end)
        end, nil, 'vorngames/radial/material-symbols_star-rounded.png', 'FF4D4D')

        opt(t, 'Снять розыск', function()
            ui.PlayerRequest(table.Filter(player.GetAll(), function(v)
                return v:IsWanted()
            end), function(target)
                if not IsValid(target) then return end

                cmd.Run('unwant', target:SteamID())
            end)
        end, function()
            for _, v in ipairs(player.GetAll()) do
                if v:IsWanted() then return true end
            end
        end, 'vorngames/radial/material-symbols_star-rounded.png', '20C997')

        opt(t, 'Запросить ордер', function()
            ui.PlayerRequest(function(target)
                ui.StringRequest("Ордер", "Причина обыска?", nil, function(reason)
                    if not IsValid(target) then return end

                    cmd.Run('warrant', target:SteamID(), reason)
                end)
            end)
        end, nil, 'vorngames/radial/basil_document-solid.png', 'F5A623')
    end, isCP, 'vorngames/radial/mdi_police-badge.png', '4C6FFF')

    addCategory(config, 'Админ', function(t)
        opt(t, 'Админ-мод', function()
            RunConsoleCommand("ba", "adminmode")
        end, function()
            return LocalPlayer():HasAccess('h')
        end, 'vorngames/radial/griddy-icons_shield-filled.png')

        subMenu(t, 'Админ-меню', function(self)
            for _, v in ipairs({ { "logs", 'Логи' }, { "menu", 'Админ-панель' }, { "sit", 'Админ-зона' } }) do
                self:AddOption(v[2], function()
                    RunConsoleCommand("ba", v[1])
                end)
            end
        end, function()
            return LocalPlayer():IsAdmin() or LocalPlayer():HasAccess('m')
        end, 'vorngames/radial/ep_menu.png')
    end, nil, 'vorngames/radial/frame_24.png', 'FF4D4D')

    addCategory(config, 'Системы', function(t)
        opt(t, 'Уровни', function()
            RunConsoleCommand("levels_menu")
        end, nil, 'vorngames/radial/mdi_arrow-up-bold.png')

        opt(t, 'Магазин дубликатов', function()
            RunConsoleCommand("IMarket")
        end, nil, 'vorngames/radial/fluent_building-shop-24-filled.png')

        subMenu(t, 'GPS', function(self)
            for k, v in pairs(gps) do
                self:AddOption(k, function()
                    AddGPSPos(v[1], 450, k, v[2])
                end)
            end

            for _, v in ipairs(player.GetAll()) do
                if v:Team() == TEAM_COOK or v:Team() == TEAM_DOCTOR or v:Team() == TEAM_GUN then
                    self:AddOption(v:GetJobName() .. " (" .. v:Name() .. ")", function()
                        rp.RequestJobGPS(v, AddGPSPos)
                    end)
                end
            end
        end, nil, 'vorngames/radial/jam_gps-f.png')
    end, nil, 'vorngames/radial/icon-park-solid_system.png', '34AAFF')

    addCategory(config, 'Косметика', function(t)
        opt(t, 'Модели', function()
            MCrafts.OpenModelMenu()
        end, nil, 'vorngames/radial/sidekickicons_mask-16-solid.png')

        opt(t, 'Эффекты', function()
            RunConsoleCommand("mae", "menu")
        end, nil, 'vorngames/radial/icon-park-solid_effects.png')

        opt(t, 'Питомцы', function()
            MCrafts.OpenPetMenu()
        end, nil, 'vorngames/radial/solar_cat-bold.png')

        local anim = subMenu(t, 'Анимации', function(self)
            for k, v in pairs(rp.Mood.HoldTypes) do
                self:AddOption(v[2], function()
                    LocalPlayer():SetMood(k)
                end)
            end
        end, nil, 'vorngames/radial/mdi_human-meditation.png')

        if anim then
            anim.locked = function() return not (LocalPlayer():HasMCraftsItem("anim_set") or LocalPlayer():IsServerStaff()) end
            anim.lockedText = 'Чтобы пользоваться анимациями, нужно скрафтить их!'
        end
    end, nil, 'vorngames/radial/material-symbols_palette.png', 'FF5FA2')

    opt(config, 'Подать жалобу', Request("Вызвать администратора", "Опишите причину", function(s)
        RunConsoleCommand("say", "/report " .. s)
    end), nil, 'vorngames/radial/basil_document-solid.png', 'FFCC33')

    return config
end

function radialMenu.buildPlayerConfig(target)
    local config = {}

    opt(config, 'Дать денег', Request("Дать денег", "Сколько дать игроку?", function(s)
        radialMenu.sendAction('give', target, s)
    end), nil, 'vorngames/radial/solar_hand-money-bold.png', '3BD16F')

    opt(config, 'В розыск', Request("В розыск", "Причина розыска?", function(s)
        radialMenu.sendAction('want', target, s)
    end), function()
        return isCP() and not target:IsWanted()
    end, 'vorngames/radial/material-symbols_star-rounded.png', 'FF4D4D')

    opt(config, 'Снять розыск', function()
        radialMenu.sendAction('unwant', target)
    end, function()
        return isCP() and target:IsWanted()
    end, 'vorngames/radial/material-symbols_star-rounded.png', '20C997')

    opt(config, 'Запросить ордер', Request("Ордер", "Причина обыска?", function(s)
        radialMenu.sendAction('warrant', target, s)
    end), isCP, 'vorngames/radial/basil_document-solid.png', 'F5A623')

    opt(config, 'Выдать лицензию', function()
        radialMenu.sendAction('givelicense', target)
    end, isMayor, 'vorngames/radial/basil_document-solid.png', '34AAFF')

    return config
end

