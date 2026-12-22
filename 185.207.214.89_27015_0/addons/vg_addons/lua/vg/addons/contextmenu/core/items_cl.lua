-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/contextmenu/core/items_cl.lua
local contextmenu = vg.addons.contextmenu

local addOption = contextmenu.addOption
local addSubMenu = contextmenu.addSubMenu
local addSpacer = contextmenu.addSpacer
local request = contextmenu.request
local locked = contextmenu.locked

local function icon(name, color)
    return {vg.material('icon16/' .. name), vg.color(color)}
end

contextmenu.items = {}

local function isCP()
    return LocalPlayer():IsCP()
end

local function isMayor()
    return LocalPlayer():Team() == TEAM_MAYOR
end

local function getJobIcon(teamID)
    if teamID == TEAM_COOK then
        return icon('mdi_chef-hat', 'FDE68A')
    end

    if teamID == TEAM_DOCTOR then
        return icon('reicon_pills-filled', 'F87171')
    end

    return icon('fa6-solid_person-rifle', 'D1D5DB')
end

local points = {
    {'Скупщик героина', 'npc_rp_meth', 'sup/entities/druglab.png'},
    {'Скупщик мета', 'eml_buyer', 'sup/entities/npcs/mef.png'},
    {'Наркобарон', 'npc_drugbuyer', 'sup/entities/druglab.png'},
    {'Донат NPC', 'npc_igs', icon('ant-design_star-filled', 'FACC15')},
    {'Магазин построек', 'npc_dubs', icon('fa7-solid_door-closed', 'D97706')},
}

local randoms = {
    {'dice', 'Бросить кубики'},
    {'cards', 'Вытащить карту'},
    {'roll', 'Играть в рулетку'},
}

local gestures = {
    {'cheer', 'Радость'},
    {'laugh', 'Смех'},
    {'muscle', 'Мускулы'},
    {'zombie', 'Зомби'},
    {'robot', 'Робот'},
    {'dance', 'Танец'},
    {'agree', 'Согласие'},
    {'becon', 'Подозвать'},
    {'disagree', 'Несогласие'},
    {'salute', 'Отдать честь'},
    {'wave', 'Помахать'},
    {'forward', 'Вперёд'},
    {'pers', 'Упорство'},
}

local dances = {
    {'floss', 'Флосс'},
    {'orangejustice', 'Оранжевое настроение'},
    {'takethel', 'Принять поражение'},
    {'electroshuffle', 'Электро Шаффл'},
    {'fresh', 'Свежак'},
    {'hype', 'Хайп'},
    {'bestmates', 'Лучшие Друзья'},
    {'infinidab', 'Дэб'},
    {'wiggle', 'Виггл'},
    {'discofever', 'Лихорадка'},
    {'boneless', 'Бескостный'},
    {'breakdown', 'Брейкданс'},
    {'dancemoves', 'Танцевальные Движения'},
    {'eagle', 'Орёл'},
    {'flippinincredible', 'Невероятный'},
    {'flippinsexy', 'Секси'},
    {'gentlemandab', 'Дэб 2'},
    {'groovejam', 'Грув Джем'},
    {'handsignals', 'Сигналы Руками'},
    {'intensity', 'Интенсивность'},
    {'jubilation', 'Ликование'},
    {'laughitup', 'Смех'},
    {'livinglarge', 'На Широкую Ногу'},
    {'poplock', 'Поп Лок'},
    {'rambunctious', 'Буйство'},
    {'reanimated', 'Реанимация'},
    {'starpower', 'Сила Звезды'},
    {'swipeit', 'Свайп'},
    {'trueheart', 'Настоящее Сердце'},
    {'twist', 'Твист'},
    {'youreawesome', 'Ты Молодец'},
    {'zany', 'Чудик'},
}

local adminMenu = {
    {'logs', 'Логи'},
    {'menu', 'Админ-панель'},
    {'sit', 'Админ-зона'},
}

addOption('Купить патроны', icon('at-icons_ammunition', 'FBBF24'), function()
    local wep = LocalPlayer():GetActiveWeapon()

    if not IsValid(wep) or not wep.Primary or not wep.Primary.Ammo then
        rp.Notify(NOTIFY_ERROR, 'Нельзя купить патроны для этого оружия!')
        return
    end

    RunConsoleCommand('rp', 'buyammo', wep.Primary.Ammo)
end)

addOption('Выкинуть оружие', icon('mdi_pistol', 'D1D5DB'), function()
    RunConsoleCommand('rp', 'drop')
end)

addOption('Продать двери', icon('fa7-solid_door-closed', 'D97706'), function()
    RunConsoleCommand('rp', 'sellall')
end)

addOption('Вызвать полицию', icon('bxs_phone-call', '60A5FA'), function()
    if isCP() then
        rp.Notify(NOTIFY_ERROR, 'Вы не можете вызвать полицию!')
        return
    end

    ui.StringRequest('Вызов полиции', 'Сообщение полиции?', '', function(text)
        net.Start('rp.GovernmentRequare')
            net.WriteString(text)
        net.SendToServer()
    end)
end)

addOption('Радио', icon('ix_sound-loud-filled', '22D3EE'), request('Оповещение городу', 'Введите сообщение', function(text)
    RunConsoleCommand('say', '/radiobrodact ' .. text)
end), function()
    return LocalPlayer():Team() == TEAM_RADIO
end)

addOption('Бросить деньги', icon('reicon_hand-money-filled-1', '4ADE80'), request('Бросить деньги', 'Сколько хотите бросить денег?', function(amount)
    RunConsoleCommand('rp', 'dropmoney', amount)
end))

addOption('Дать денег', icon('reicon_hand-money-filled', '34D399'), request('Дать денег', 'Сколько дать игроку, на которого смотрите?', function(amount)
    RunConsoleCommand('rp', 'give', amount)
end))

addSubMenu('Рандом', icon('mingcute_random-fill', 'FB923C'), function(menu)
    for _, v in ipairs(randoms) do
        menu:AddOption(v[2], function()
            RunConsoleCommand('rp', v[1])
        end)
    end
end)

addOption('Доступ к пропам', icon('props-ca', '7DD3FC'), function()
    if not rp.pp or not rp.pp.SharePropMenu then return end

    rp.pp.SharePropMenu()
end)

addOption('Маскировка', icon('bxs_mask', 'A78BFA'), function()
    rp.DisguiseMenu()
end, function()
    local teamTable = LocalPlayer():GetTeamTable()

    return teamTable and teamTable.candisguise
end)

addOption('Уволить игрока', icon('fa6-solid_user-xmark', 'F87171'), function()
    ui.PlayerRequest(function(target)
        ui.StringRequest('Уволить', 'Почему вы хотите уволить игрока?', nil, function(reason)
            if not IsValid(target) then return end

            RunConsoleCommand('rp', 'demote', target:SteamID(), reason)
        end)
    end)
end)

addSubMenu('Фонарик', icon('bi_lightning-charge-fill', 'FDE047'), function(menu)
    menu:AddOption('Включить / выключить фонарик', function()
        RunConsoleCommand('impulse', '100')
    end)

    menu:AddOption('Включить тени и фонарик (-FPS)', function()
        RunConsoleCommand('gmodrp_shadows', '1')
        rp.Notify(NOTIFY_GENERIC, 'Тени и освещение фонариком включены. FPS может снизиться.')
    end)

    menu:AddOption('Выключить тени (+FPS)', function()
        RunConsoleCommand('gmodrp_shadows', '0')
        rp.Notify(NOTIFY_GENERIC, 'Тени выключены для повышения FPS.')
    end)
end)

addSubMenu('Туман', {Material('icon16/weather_clouds.png', 'smooth'), vg.color('CBD5E1')}, function(menu)
    menu:AddOption('Включить туман карты', function()
        net.Start('GmodRP.MapFog')
        net.WriteBool(true)
        net.SendToServer()
    end)

    menu:AddOption('Выключить туман карты', function()
        net.Start('GmodRP.MapFog')
        net.WriteBool(false)
        net.SendToServer()
    end)
end)

addOption('Снег', icon('famicons_snow', 'BAE6FD'), function()
    RunConsoleCommand('enable_snow')
end, function() return SnowTextures ~= nil end)

addSpacer()

local fun = addSubMenu('Развлечения', icon('reicon_medal-star-duotone', 'A855F7'), function(menu)
    menu:AddSubMenu('Жесты', icon('boxicons_hand-rock-filled', 'FCD34D'), function(sub)
        for _, v in ipairs(rp.Gestures or gestures) do
            sub:AddOption(v[2], function()
                RunConsoleCommand('act', v[1])
            end)
        end
    end)

    menu:AddSubMenu('Танцы', icon('bi_lightning-charge-fill', 'F472B6'), function(sub)
        for _, v in ipairs(dances) do
            sub:AddOption(v[2], function()
                RunConsoleCommand('act_wos_fn', v[1])
            end)
        end
    end)
end)

fun.locked = function()
    return rp.paid and not rp.paid.Has(LocalPlayer(), 'emotes')
end
fun.lockedText = 'Чтобы пользоваться развлечениями (танцы, эмоции, жесты), нужно приобрести пак в донате!'
fun.onLocked = function()
    rp.paid.Request('emotes')
end

local function openGangMenu()
    timer.Simple(0, vg.addons.gangs.open)
end

addSubMenu('Банда', icon('fa7-solid_users', '20C997'), function(menu)
    local gangs = vg.addons.gangs

    menu:AddOption('Открыть меню', openGangMenu, icon('fa7-solid_users', '20C997'))

    local gang = LocalPlayer():GetGang()
    local marketIcon = icon('fa7-solid_money-check-alt', '86EFAC')

    if not gang or not gang:HasShopItem(gangs.config.shop.MARKET) then
        menu:AddOption('Чёрный рынок', locked('Банда ещё не купила чёрный рынок.'), marketIcon)
        return
    end

    menu:AddOption('Чёрный рынок', function()
        timer.Simple(0, gangs.openBlackMarket)
    end, marketIcon)
end, function()
    return vg.addons.gangs and LocalPlayer():InGang()
end)

addOption('Банда', icon('fa7-solid_users', '20C997'), openGangMenu, function()
    return vg.addons.gangs and not LocalPlayer():InGang()
end)

addSubMenu('Работа', icon('ant-design_folder-filled', 'F5A623'), function(menu)
    if not GetGlobalBool('lockdown') and not timer.Exists('spamlock') then
        menu:AddOption('Комендантский час', request('Комендантский час', 'Укажите причину', function(reason)
            RunConsoleCommand('rp', 'lockdown', reason)
        end), icon('boxicons_home-filled', 'F87171'))
    end

    if GetGlobalBool('lockdown') then
        menu:AddOption('Убрать комендантский час', function()
            RunConsoleCommand('rp', 'unlockdown')
        end, icon('boxicons_home-filled', '4ADE80'))
    end

    menu:AddOption('Запустить лотерею', request('Запустить лотерею', 'Сумма ($1,000 - $1,000,000)', function(amount)
        RunConsoleCommand('rp', 'lottery', amount)
    end), icon('griddy-icons_lottery-filled', 'FACC15'))

    menu:AddOption('Оповещение городу', request('Оповещение городу', 'Введите сообщение', function(text)
        RunConsoleCommand('say', '/broadcast ' .. text)
    end), icon('ix_sound-loud-filled', '22D3EE'))

    menu:AddOption('Изменить законы', function()
        RunConsoleCommand('LawEditor')
    end, icon('basil_document-solid-1', '93C5FD'))
end, isMayor)

addSubMenu('Полиция', icon('bitcoin-icons_shield-filled', '60A5FA'), function(menu)
    menu:AddSubMenu('Повесить розыск', icon('andrsrxn_star-filled', 'EF4444'), function(sub)
        for _, ply in ipairs(player.GetAll()) do
            if ply == LocalPlayer() or ply:IsWanted() then continue end

            sub:AddOption(ply:Name(), request('В розыск', 'Причина розыска?', function(reason)
                if not IsValid(ply) then return end

                RunConsoleCommand('rp', 'want', ply:SteamID(), reason)
            end), nil, team.GetColor(ply:Team()))
        end
    end)

    menu:AddSubMenu('Снять розыск', icon('andrsrxn_star-filled-1', '4ADE80'), function(sub)
        for _, ply in ipairs(player.GetAll()) do
            if not ply:IsWanted() then continue end

            sub:AddOption(ply:Name(), function()
                if not IsValid(ply) then return end

                RunConsoleCommand('rp', 'unwant', ply:SteamID())
            end, nil, team.GetColor(ply:Team()))
        end
    end)

    menu:AddSubMenu('Запросить ордер', icon('basil_document-solid', 'FBBF24'), function(sub)
        for _, ply in ipairs(player.GetAll()) do
            if ply == LocalPlayer() then continue end

            sub:AddOption(ply:Name(), request('Ордер', 'Причина обыска?', function(reason)
                if not IsValid(ply) then return end

                RunConsoleCommand('rp', 'warrant', ply:SteamID(), reason)
            end), nil, team.GetColor(ply:Team()))
        end
    end)
end, isCP)

addSubMenu('Админ', icon('majesticons_shield-plus', 'FF4D4D'), function(menu)
    local ply = LocalPlayer()

    if ply:HasAccess('h') then
        menu:AddOption('Админ-мод', function()
            RunConsoleCommand('ba', 'adminmode')
        end, icon('fluent_crown-16-filled', 'FACC15'))
    end

    if not ply:IsAdmin() and not ply:HasAccess('m') then return end

    menu:AddSubMenu('Админ-меню', icon('eos-icons_application-incomplete', 'A78BFA'), function(sub)
        for _, v in ipairs(adminMenu) do
            sub:AddOption(v[2], function()
                RunConsoleCommand('ba', v[1])
            end)
        end
    end)
end, function()
    local ply = LocalPlayer()

    return ply:HasAccess('h') or ply:IsAdmin() or ply:HasAccess('m')
end)

addSubMenu('Системы', icon('griddy-icons_console-filled', '34AAFF'), function(menu)
    menu:AddOption('Уровни', function()
        RunConsoleCommand('levels_menu')
    end, icon('mdi_medal', 'FDE047'))

    menu:AddOption('GMod Pass', function()
        RunConsoleCommand('battlepass')
    end, icon('bi_award-fill', 'FACC15'))

    menu:AddOption('Магазин построек', function()
        RunConsoleCommand('IMarket')
    end, icon('bxs_dollar-circle', '4ADE80'))

    menu:AddSubMenu('GPS', icon('jam_gps-f', '38BDF8'), function(sub)
        for _, v in ipairs(points) do
            local nearest, distance
            for _, ent in ipairs(ents.FindByClass(v[2])) do
                local dist = LocalPlayer():GetPos():DistToSqr(ent:GetPos())
                if not distance or dist < distance then
                    nearest, distance = ent, dist
                end
            end
            if not IsValid(nearest) then continue end

            sub:AddOption(v[1], function()
                if not IsValid(nearest) then return end

                AddGPSPos(nearest:GetPos(), 450, v[1], v[3])
            end)
        end

        sub:AddSpacer()

        for _, ply in ipairs(player.GetAll()) do
            local teamID = ply:Team()
            if teamID ~= TEAM_COOK and teamID ~= TEAM_DOCTOR and teamID ~= TEAM_GUN then continue end

            sub:AddOption(ply:GetJobName() .. ' (' .. ply:Name() .. ')', function()
                if not IsValid(ply) then return end

                rp.RequestJobGPS(ply, AddGPSPos, getJobIcon(teamID))
            end)
        end
    end)
end)

addSubMenu('Косметика', icon('basil_diamond-solid', 'FF5FA2'), function(menu)
    menu:AddOption('Модели', function()
        if not MCrafts or not MCrafts.OpenModelMenu then return end

        MCrafts.OpenModelMenu()
    end, icon('fa7-solid_user', 'FDBA74'))

    menu:AddOption('Эффекты', function()
        RunConsoleCommand('mae', 'menu')
    end, icon('fluent_flash-add-20-filled', 'C084FC'))

    menu:AddOption('Питомцы', function()
        if not MCrafts or not MCrafts.OpenPetMenu then return end

        MCrafts.OpenPetMenu()
    end, icon('griddy-icons_pet-friendly-filled', 'FCA5A5'))

    local ply = LocalPlayer()
    local animIcon = icon('fa-solid_asterisk', '67E8F9')

    if not ply:HasMCraftsItem('anim_set') and not (ply.IsStaff and ply:IsStaff()) then
        menu:AddOption('Анимации', locked('Чтобы пользоваться анимациями, нужно скрафтить их!'), animIcon)
        return
    end

    menu:AddSubMenu('Анимации', animIcon, function(sub)
        for k, v in pairs(rp.Mood.HoldTypes) do
            sub:AddOption(v[2], function()
                LocalPlayer():SetMood(k)
            end)
        end
    end)
end)

addSpacer()

addOption('Подать жалобу', icon('basil_document-solid', 'FFCC33'), request('Вызвать администратора', 'Опишите причину', function(reason)
    RunConsoleCommand('say', '/report ' .. reason)
end))

