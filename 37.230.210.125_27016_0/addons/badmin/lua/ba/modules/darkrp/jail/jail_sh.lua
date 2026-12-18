-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/darkrp/jail/jail_sh.lua
nw.Register 'JailReason'
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetLocalPlayer()
	
nw.Register 'AdminReason'
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetLocalPlayer()
	


nw.Register'JailTime':Write(net.WriteUInt, 32):Read(net.ReadUInt, 32):SetLocalPlayer()
 


term.Add('JailNotSet', 'Ошибка: место для jail не используется!')
term.Add('MissingArgTime', 'Ошибка: укажите время!')
term.Add('MissingArgReason', 'Ошибка: некорректная причина!')
term.Add('JailTimeRestriction', 'Вы не можете посадить в jail больше чем на 50 минут!')
term.Add('JailTimeRestriction1', 'Вы не можете посадить в jail больше чем на 90 минут!')
term.Add('AdminJailedPlayer', '# посадил в jail # на #. Причина: #.')
term.Add('AdminJailedYou', '# посадил вас в jail на #. Причина: #.')
term.Add('AdminUnjailedPlayer', '# выпустил из jail #.')
term.Add('AdminUnjailedYou', '# выпустил вас из jail.')
term.Add('JailroomSet', 'Место для jail установлено.')
term.Add('PlayerJailReleased', '# выпущен из jail.')
term.Add('YouJailReleased', 'Вы выпущены из jail.')

function PLAYER:IsJailed()
	return ((SERVER) and (ba.jailedPlayers[self:SteamID()] ~= nil) or (self:GetNetVar('JailReason') ~= nil))
end

local cmd = ba.cmd.Create('Jail', function(pl, args)
	if not rp.cfg.AdminJail[game.GetMap()].Pos then
		ba.notify_err(pl, term.Get('JailNotSet'))
		return
	end
local check = filtergovna(6, args.target, args.raw.time, args.reason, pl, args.time)	
    if !check then return end
	
	if not args.target:IsJailed() then
		if (args.time == nil) then
			ba.notify_err(pl, term.Get('MissingArgTime'))
			return
		end

		if (args.reason == nil) then
			ba.notify_err(pl, term.Get('MissingArgReason'))
			return
		end

		if (args.time > 3000) and not pl:HasAccess('w') then 
			ba.notify_err(pl, term.Get('JailTimeRestriction'))
			return
		end

		if (args.time > 5400) and not pl:HasAccess('s') then 
			ba.notify_err(pl, term.Get('JailTimeRestriction1'))
			return
		end


		ba.jailPlayer(args.target, args.time, args.reason, pl)
		ba.notify_staff(term.Get('AdminJailedPlayer'), pl, args.target, args.raw.time, args.reason)
		ba.notify(args.target, term.Get('AdminJailedYou'), pl, args.raw.time, args.reason)
		hook.Call("AdmJailedPlayer", GAMEMODE,  args.target, pl, args.raw.time, args.reason) 
		hook.Call( "LogsSend", nil, pl, "AdmJailPlayer", {ba.InfoTo32(args.target), args.raw.time, args.reason} )
	else
		ba.unJailPlayer(args.target)
		ba.notify_staff(term.Get('AdminUnjailedPlayer'), pl, args.target)
		ba.notify(args.target, term.Get('AdminUnjailedYou'), pl)
		hook.Call("AdmUnJailedPlayer", GAMEMODE, args.target, pl) 
		hook.Call( "LogsSend", nil, pl, "AdmUnJailPlayer", {ba.InfoTo32(args.target)} )
	end
end)
cmd:AddParam('player_entity', 'target')
cmd:AddParam('time', 'time', 'optional')
cmd:AddParam('string', 'reason', 'optional')
cmd:SetFlag('M')
cmd:SetHelp('Посадить в jail')
cmd:SetIcon('icon16/anchor.png')

local cmd = ba.cmd.Create('unjail', function(pl, args)
	if not rp.cfg.AdminJail[game.GetMap()].Pos then
		ba.notify_err(pl, term.Get('JailNotSet'))
		return
	end

	if args.target:IsJailed() then
		ba.unJailPlayer(args.target)
		ba.notify_staff(term.Get('AdminUnjailedPlayer'), pl, args.target)
		ba.notify(args.target, term.Get('AdminUnjailedYou'), pl)
		hook.Call("AdmUnJailedPlayer", GAMEMODE, args.target, pl) 
		hook.Call( "LogsSend", nil, pl, "AdmUnJailPlayer", {ba.InfoTo32(args.target)} )
	else
		ba.notify_err(pl, "Игрок не в jail.")
	end
	
end)
cmd:AddParam('player_entity', 'target')
cmd:SetFlag('M')
cmd:SetHelp('Выпустить из jail')
cmd:SetIcon('icon16/application_side_expand.png')

-------------------------------------------------
-- Set Admin Room
-------------------------------------------------

