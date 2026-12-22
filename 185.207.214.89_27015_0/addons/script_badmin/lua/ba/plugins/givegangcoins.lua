-- oink.industries
-- lua source: addons/script_badmin/lua/ba/plugins/givegangcoins.lua
local MAX_POINTS = 1073741823 -- vg.gangs.syncField sends points as a 30-bit unsigned integer.

ba.cmd.Create('GiveGangCoins', function(pl, args)
    if not IsValid(pl) or not pl:IsServerStaff() then
        if IsValid(pl) then
            ba.notify_err(pl, 'Вам недоступна эта команда!')
        end
        return
    end

    local gangs = vg and vg.addons and vg.addons.gangs
    if not gangs or not gangs.list or not gangs.getGang or not gangs.getByMember
        or not gangs.save or not gangs.flush or not gangs.syncField then
        ba.notify_err(pl, 'Система банд недоступна.')
        return
    end

    local amountText = tostring(args.amount or '')
    if not string.match(amountText, '^%d+$') then
        ba.notify_err(pl, 'Укажите положительное целое количество коинов.')
        return
    end

    local amount = tonumber(amountText)
    if not amount or amount < 1 or amount > MAX_POINTS then
        ba.notify_err(pl, 'Количество должно быть от 1 до ' .. MAX_POINTS .. '.')
        return
    end

    local target = tostring(args.target or '')
    local gang
    if string.match(target, '^%d+$') and #target <= 4 then
        gang = gangs.getGang(tonumber(target))
    else
        local sid = target
        if string.match(target, '^STEAM_%d:%d:%d+$') then
            sid = util.SteamIDTo64(target)
        elseif not string.match(target, '^%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d$') then
            local member = player.Find(target)
            sid = IsValid(member) and member:SteamID64() or nil
        end
        gang = sid and gangs.getByMember(sid)
    end

    if not gang then
        ba.notify_err(pl, 'Банда не найдена. Укажите ID банды или SteamID участника.')
        return
    end

    local before = gang.points or 0
    if before < 0 or before > MAX_POINTS or amount > MAX_POINTS - before then
        ba.notify_err(pl, 'Начисление превысит лимит очков банды.')
        return
    end

    gang.points = before + amount
    gangs.save(gang)
    gangs.flush(gang)
    gangs.syncField(gang, 'points', gang.points)

    local message = string.format('%s (%s) выдал банде ID %d (%s) %d коинов: %d -> %d',
        pl:Name(), pl:SteamID64(), gang.id, gang.name, amount, before, gang.points)
    print('[bAdmin] ' .. message)
    local staffMessage = string.gsub(message, '#', '№')
    local gangName = string.gsub(gang.name, '#', '№')
    ba.notify_staff(staffMessage)
    ba.notify(pl, 'Банде ' .. gangName .. ' выдано ' .. amount .. ' коинов. Баланс: ' .. gang.points .. '.')
end)
    :AddParam('string', 'target')
    :AddParam('string', 'amount')
    :SetFlag('*')
    :SetIcon('icon16/coins_add.png')
    :SetHelp('Выдать коины магазина банды. /givegangcoins <ID банды или SteamID участника> <количество>')

