-- oink.industries
-- lua source: addons/badmin/lua/ba/plugins/managment.lua
-------------------------------------------------
-- Freeze
-------------------------------------------------
term.Add('AdminFrozePlayer', '# заморозил #.')
term.Add('AdminUnfrozePlayer', '# разморозил #.')
term.Add('PlayerIsFrozen', '# уже заморожен!')
term.Add('PlayerIsNotFrozen', '# не заморожен!')

ba.cmd.Create('Freeze', function(pl, args)
	if not args.target:Alive() then
		args.target:Spawn()
	end
		
	if args.target:InVehicle() then
		args.target:ExitVehicle()
	end

	if not args.target:IsFrozen() then
		args.target:Freeze(true)
		hook.Call("AdmFreezePlayer", GAMEMODE, args.target, pl)
		ba.notify_staff(term.Get('AdminFrozePlayer'), pl, args.target)
	else
		args.target:Freeze(false)
		hook.Call("AdmUnFreezePlayer", GAMEMODE, args.target, pl)
		ba.notify_staff(term.Get('AdminUnfrozePlayer'), pl, args.target)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('M')
:SetHelp('Замораживает/Размораживает выбранного игрока.')
:SetIcon('icon16/lock.png')

-------------------------------------------------
-- Mute
-------------------------------------------------
term.Add('AdminMutedPlayer', '# дал мут # на #. Причина: #.')
term.Add('AdminMutedYou', '# дал вам мут на #. Причина: #.')
term.Add('AdminUnmutedYou', '# с вас был снят мут.')
term.Add('AdminUnmutedPlayer', '# снял мут с #.')
term.Add('YouAreUnmuted', 'С вас сняли мут.')
term.Add('PlayerAlreadyMuted', '# на нем уже есть мут.')
term.Add('PlayerNotMuted', '# не имеет мута.')

ba.cmd.Create('Mute', function(pl, args)
local check = filtergovna(3, args.target, args.raw.time, args.reason, pl, args.time)	
if !check then return end
	pl.lastMutedPlayer = pl.lastMutedPlayer or 0
	if CurTime() > pl.lastMutedPlayer + 30 or pl:IsRoot() or pl:IsNabor() then 
	pl.lastMutedPlayer = CurTime()
	if (not args.target:IsChatMuted()) or (not args.target:IsVoiceMuted()) then
		args.target:ChatMute(args.time, function()
			ba.notify(args.target, term.Get('YouAreUnmuted'))
		end)

		args.target:VoiceMute(args.time)
		ba.notify(args.target, term.Get('AdminMutedYou'), pl, args.raw.time, args.reason)
		hook.Call("AllChatMute", GAMEMODE, args.target, pl, args.raw.time, args.reason) 
		return ba.notify_staff(term.Get('AdminMutedPlayer'), pl, args.target, args.raw.time, args.reason)
	end

	return ba.notify_err(pl, term.Get('PlayerAlreadyMuted'), args.target)
	else
		ba.notify_err( pl,"Подождите еще "..string.FormattedTime( 30 - math.abs( pl.lastMutedPlayer - CurTime() ) ,"%02i:%02i:%02i").." секунд перед следующим мутом." )
	end
end)
:AddParam('player_entity', 'target')
:AddParam('time', 'time')
:AddParam('string', 'reason')
:SetFlag 'M'
:SetIcon('icon16/telephone_delete.png')
:SetHelp 'Замутить оба чата(текстовый и голосовой).'

ba.cmd.Create('UnMute', function(pl, args)
	if (args.target:IsChatMuted() or args.target:IsVoiceMuted()) then
		args.target:UnChatMute()
		args.target:UnVoiceMute()
		ba.notify(args.target, term.Get('AdminUnmutedYou'), pl)
		hook.Call("AdmUnMute", GAMEMODE, args.target, pl) 
		return ba.notify_staff(term.Get('AdminUnmutedPlayer'), pl, args.target)
	end

	return ba.notify_err(pl, term.Get('PlayerNotMuted'), args.target)
end)
:AddParam('player_entity', 'target')
:SetFlag 'M'
:SetIcon('icon16/telephone.png')
:SetHelp 'Размутить чат/голос'

-------------------------------------------------
-- Mute Chat
-------------------------------------------------
term.Add('AdminUnmutedPlayerChat', '# снял мут чата с #.')
term.Add('AdminUnmutedYouChat', '# снял с вас мут чата.')
term.Add('YouAreUnmutedChat', 'С вас сняли мут чата.')
term.Add('AdminMutedPlayerChat', '# дал мут чата # на #. Причина: #.')
term.Add('AdminMutedYouChat', '# дал вам мут чата на #. Причина: #.')

ba.cmd.Create('MuteChat', function(pl, args)
	pl.lastMutedPlayer = pl.lastMutedPlayer or 0
	if CurTime() > pl.lastMutedPlayer + 30 or pl:IsRoot() or pl:IsNabor() then 
	local check = filtergovna(4, args.target, args.raw.time, args.reason, pl, args.time)
    if !check then return end
	pl.lastMutedPlayer = CurTime()
	if (not args.target:IsChatMuted()) then
		args.target:ChatMute(args.time, function()
			ba.notify(args.target, term.Get('YouAreUnmutedChat'))
		end)

		ba.notify(args.target, term.Get('AdminMutedYouChat'), pl, args.raw.time, args.reason)
		hook.Call("AdmChatMute", GAMEMODE, args.target, pl, args.raw.time, args.reason) 
		return ba.notify_staff(term.Get('AdminMutedPlayerChat'), pl, args.target, args.raw.time, args.reason)
	end

	return ba.notify_err(pl, term.Get('PlayerAlreadyMuted'), args.target)
	else
		ba.notify_err( pl,"Подождите еще "..string.FormattedTime( 30 - math.abs( pl.lastMutedPlayer - CurTime() ) ,"%02i:%02i:%02i").." секунд перед следующим мутом." )
	end
end)
:AddParam('player_entity', 'target')
:AddParam('time', 'time')
:AddParam('string', 'reason')
:SetFlag 'M'
:SetIcon('icon16/keyboard_mute.png')
:SetHelp 'Замутить текстовый чат.'

ba.cmd.Create('UnMuteChat', function(pl, args)
	if args.target:IsChatMuted() then
		args.target:UnChatMute()
		ba.notify(args.target, term.Get('AdminUnmutedYouChat'), pl)
		hook.Call("AdmUnMuteChat", GAMEMODE, args.target, pl) 
		return ba.notify_staff(term.Get('AdminUnmutedPlayerChat'), pl, args.target)
	end

	return ba.notify_err(pl, term.Get('PlayerNotMuted'), args.target)
end)
:AddParam('player_entity', 'target')
:SetFlag 'M'
:SetIcon('icon16/keyboard_add.png')
:SetHelp 'Размутить текстовый чат.'

-------------------------------------------------
-- Mute Voice
-------------------------------------------------
term.Add('AdminUnmutedPlayerVoice', '# снял мут голосового чата с #.')
term.Add('AdminUnmutedYouVoice', '# снял с вас мут голосового чата.')
term.Add('YouAreUnmutedVoice', 'С вас сняли мут голосового чата.')
term.Add('AdminMutedPlayerVoice', '# дал мут голосового чата # на #. Причина: #.')
term.Add('AdminMutedYouVoice', '# дал вам мут голосового чата на #. Причина: #.')

ba.cmd.Create('MuteVoice', function(pl, args)
	pl.lastMutedPlayer = pl.lastMutedPlayer or 0
	if CurTime() > pl.lastMutedPlayer + 30 or pl:IsRoot() or pl:IsNabor() then 
	pl.lastMutedPlayer = CurTime()
	local check = filtergovna(5, args.target, args.raw.time, args.reason, pl, args.time)
    if !check then return end
	if (not args.target:IsVoiceMuted()) then
		args.target:VoiceMute(args.time, function()
			ba.notify(args.target, term.Get('YouAreUnmutedVoice'))
		end)
		ba.notify(args.target, term.Get('AdminMutedYouVoice'), pl, args.raw.time, args.reason)
		hook.Call("AdmUnVoiceMute", GAMEMODE, args.target, pl, args.raw.time, args.reason) 
		return ba.notify_staff(term.Get('AdminMutedPlayerVoice'), pl, args.target, args.raw.time, args.reason)
	end

	return ba.notify_err(pl, term.Get('PlayerAlreadyMuted'), args.target)
	else
		ba.notify_err( pl,"Подождите еще "..string.FormattedTime( 30 - math.abs( pl.lastMutedPlayer - CurTime() ) ,"%02i:%02i:%02i").." секунд перед следующим мутом." )
	end
end)
:AddParam('player_entity', 'target')
:AddParam('time', 'time')
:AddParam('string', 'reason')
:SetFlag 'M'
:SetIcon('icon16/sound_mute.png')
:SetHelp 'Замутить голосовой чат.'

ba.cmd.Create('UnMuteVoice', function(pl, args)
	if args.target:IsVoiceMuted() then
		args.target:UnVoiceMute()
		ba.notify(args.target, term.Get('AdminUnmutedYouVoice'), pl)
		hook.Call("AdmUnMuteVoiceChat", GAMEMODE, args.target, pl) 
		return ba.notify_staff(term.Get('AdminUnmutedPlayerVoice'), pl, args.target)
	end

	return ba.notify_err(pl, term.Get('PlayerNotMuted'), args.target)
end)
:AddParam('player_entity', 'target')
:SetFlag 'M'
:SetIcon('icon16/sound_add.png')
:SetHelp 'Размутить голосовой чат.'

---------------------------------------------------
-- Spectate
-----------------------------------------------------

local function StartSpec(pl, target)
    if target then 
        if not SpecData[target] then
            SpecData[target] = {admins = {}}
        end
    
        table.insert(SpecData[target].admins, pl)
        
        pl.SpecEnt = target
    end

    pl.Spec = true
    pl:ExitVehicle()

    net.Start('ba_SpecStart')
        net.WriteBool(target == nil)
        if IsValid(pl.SpecEnt) then
            net.WriteEntity(pl.SpecEnt)
        end
    net.Send(pl)

    hook.Run('ba_SpecStarted', pl)
end

ba.cmd.Create('spectate', function(pl, args)
    if pl == args.target then return ba.notify_err(pl, 'Нельзя.') end

    if not args.target then
        if not pl:IsNabor() then return ba.notify_err(pl, 'Свободная слежка только для персонала!') end
        if not pl:IsHeadStaff() then hook.Call('AdmFreeSpec', GAMEMODE, pl) end

        StartSpec(pl, args.target)
        ba.notify(pl, 'Свободная слежка.')
    else
        if not pl:IsHeadStaff() then hook.Call('AdmSpecPlayer', GAMEMODE, args.target, pl) end

        StartSpec(pl, args.target)
        ba.notify(pl, 'Слежка за #.', args.target)
    end
end)
:AddParam('player_entity', 'target', 'optional')
:SetFlag('a')
:SetHelp('Слежка за игроком\n/spec <Ник/SteamID>')
:SetIcon('icon16/eye.png')
:AddAlias('spec')
:AddAlias('sp')


--[[
-------------------------------------------------
-- Spectate
-------------------------------------------------
ba.cmd.Create('Spectate', function(ply, args)
      startSpectating1(ply, args.target)
      if target then
      	hook.Call("AdmSpecPlayer", GAMEMODE, args.target, ply) 
      else
      	hook.Call("AdmFreeSpec", GAMEMODE, ply) 
      end
end)
:AddParam('player_entity', 'target', 'optional')
:SetFlag('A')
:SetHelp('Включает слежку за выбранным игроком.')
:SetIcon('icon16/eye.png')
:AddAlias('spec')

function startSpectating1(ply, target)
	if !ply:IsSOD() and !ply:GetBVar('adminmode') and !ply:IsRoot() then ba.notify_err(ply, "Сначала включи админмод или зайди за админпрофу.")  return end -- либо так и задумано, либо хз, мб добавить доступ и для персонала без админмода? and !ply:IsNabor()
    if !ply:HasAccess('a') then return end
    ply.FSpectatingEnt = target
    ply.FSpectating = true
    ply:ExitVehicle()
    if ( ply.FSpectatingEnt == ply ) then return end
    if ( ply.FSpectatingEnt == nil ) and !ply:IsRoot() and !ply:IsNabor() then ba.notify_err(ply, "Свободная слежка доступна только для персонала.")  return end
   		net.Start("FSpectate")
        net.WriteBool(target == nil)
        if IsValid(ply.FSpectatingEnt) then
            net.WriteEntity(ply.FSpectatingEnt)
        end
    net.Send(ply)

    local targetText = IsValid(target) and target:IsPlayer() and (target:Nick() .. " (" .. target:SteamID() .. ")") or IsValid(target) and "an entity" or ""
    if target then
  	  ply:ChatPrint("Слежка включена за" .. targetText)
  	else
	  ply:ChatPrint("Свободная слежка")
	end
end
]]
