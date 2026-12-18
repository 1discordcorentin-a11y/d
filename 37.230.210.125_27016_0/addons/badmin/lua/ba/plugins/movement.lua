-- oink.industries
-- lua source: addons/badmin/lua/ba/plugins/movement.lua
term.Add('AdminGoneTo', '# телепортировался к #.')
term.Add('AdminRoomUnset', 'Админ комната не установлена!')
term.Add('AdminGoneToAdminRoom', '# телепортировался в админ зону.')
term.Add('AdminRoomSet', 'Админ комната была обозначена.')
term.Add('AdminReturnedSelf', '# вернул себя на spawn.')
term.Add('NoKnownPosition', 'У вас нет последней локации.')
term.Add('NoKnownPositionPlayer', 'У # нет последней локации!')

-------------------------------------------------
-- Tele
-------------------------------------------------
ba.cmd.Create('Tele', function(pl, args)
	for k, v in ipairs(args.targets) do
		if (not v:Alive()) then
			v:Spawn()
		end

		if v:InVehicle() then
			v:ExitVehicle()
		end

		v:SetBVar('ReturnPos', v:GetPos())

		v:SetPos(util.FindEmptyPos(pl:GetEyeTrace().HitPos))
		hook.Call("AdmTpPlayer", GAMEMODE, v, pl) --1
	end

	ba.notify_staff('# телепортировал к себе ' .. ('# '):rep(#args.targets) .. '.', pl, unpack(args.targets))
end)
:AddParam('player_entity_multi', 'targets')
:SetFlag 'M'
:SetHelp 'Телепортировать игрока к себе.'
:SetIcon('icon16/arrow_down.png')
:AddAlias 'tp'

-------------------------------------------------
-- Goto
-------------------------------------------------
ba.cmd.Create('Goto', function(pl, args)
	if not pl:Alive() then
		pl:Spawn()
	end
		
	if pl:InVehicle() then
		pl:ExitVehicle()
	end

	pl:SetBVar('ReturnPos', pl:GetPos())

	local pos = util.FindEmptyPos(args.target:GetPos()) 

	pl:SetPos(pos)

	ba.notify_staff(term.Get('AdminGoneTo'), pl, args.target)
	hook.Call("AdmGotoPlayer", GAMEMODE, args.target, pl) --1
end)
:AddParam('player_entity', 'target')
:SetFlag 'M'
:SetIcon('icon16/arrow_up.png')
:SetHelp 'Телепорт к игроку.'

-------------------------------------------------
-- Sit
-------------------------------------------------

if (SERVER) then
	ba.adminRoom = rp.cfg.AdminBase[game.GetMap()].Pos
	
end

ba.cmd.Create('Sit', function(pl, args)
	if not rp.cfg.AdminBase[game.GetMap()].Pos then
		ba.notify_err(pl, term.Get('AdminRoomUnset'))
		return
	end
		
	if (not pl:Alive()) then
		pl:Spawn()
	end

	if pl:InVehicle() then
		pl:ExitVehicle()
	end

	pl:SetBVar('ReturnPos', pl:GetPos())

	local pos = util.FindEmptyPos(ba.adminRoom)

	pl:SetPos(pos)

	ba.notify_staff(term.Get('AdminGoneToAdminRoom'), pl)
	hook.Call("AdmGotoSit", GAMEMODE, pl) --1
end)
:SetFlag 'M'
:SetHelp 'Телепорт в админ зону.'

-------------------------------------------------
-- Set Admin Room
-------------------------------------------------


-------------------------------------------------
-- Return
-------------------------------------------------
ba.cmd.Create('Return', function(pl, args)
	if (args.targets == nil) then
		if (pl:GetBVar('ReturnPos') ~= nil) then
			if not pl:Alive() then
				pl:Spawn()
			end
			
			local pos = util.FindEmptyPos(pl:GetBVar('ReturnPos'))
			pl:SetPos(pos)

			pl:SetBVar('ReturnPos', nil)

			ba.notify_staff(term.Get('AdminReturnedSelf'), pl)
			hook.Call("AdmReturnSelf", GAMEMODE, pl)
		else
			ba.notify_err(pl, term.Get('NoKnownPosition'))
		end
		return
	end

	for k, v in ipairs(args.targets) do
		if (v:GetBVar('ReturnPos') == nil) then
			ba.notify_err(pl, term.Get('NoKnownPositionPlayer'), v)
			return
		end

		if not v:Alive() then
			v:Spawn()
		end
			
		if v:InVehicle() then
			v:ExitVehicle()
		end

		local pos = util.FindEmptyPos(v:GetBVar('ReturnPos'))

		v:SetPos(pos)
		hook.Call("AdmReturnPlayer", GAMEMODE, v, pl)
		v:SetBVar('ReturnPos', nil)
	end

	ba.notify_staff('# вернул ' .. ('# '):rep(#args.targets) .. ' в последнюю локацию.', pl, unpack(args.targets))
end)
:AddParam('player_entity_multi', 'targets', 'optional')
:SetFlag('M')
:SetHelp('Returns you or your tragets to their last known position')
:SetIcon('icon16/arrow_redo.png')

ba.cmd.Create('spawn', function(pl, args)
 local map = game.GetMap()
 local test 	= rp.cfg.SpawnPos[map]
 pos = test[math.random(1, #test)]
	if (args.targets == nil) then
		
			if not pl:Alive() then
				pl:Spawn()
			end
			
			if pl:IsJailed() or pl:IsArrested() or pl:IsBanned() then ba.notify_err(pl, "Недоступно.") return end
			
			pl:SetPos(pos)

			pl:SetBVar('ReturnPos', nil)

			ba.notify_staff(term.Get('AdminReturnedSelf'), pl)

			hook.Call("AdmSpawnSelf", GAMEMODE, pl) --1
		
		return
	end

	for k, v in ipairs(args.targets) do
	
	if v:IsJailed() or v:IsArrested() or  v:IsBanned() then ba.notify_err(pl, "Недоступно.") return end	

		if not v:Alive() then
			v:Spawn()
		end
			
		if v:InVehicle() then
			v:ExitVehicle()
		end

		--print(pos)
		v:SetPos(pos)
		--v:SetBVar('ReturnPos', nil)
		hook.Call("AdmSpawnPlayer", GAMEMODE, v, pl) --1
	end

	ba.notify_staff('# вернул ' .. ('# '):rep(#args.targets) .. ' на спавн.', pl, unpack(args.targets))
end)
:AddParam('player_entity_multi', 'targets', 'optional')
:SetFlag 'M'
:SetIcon('icon16/arrow_rotate_anticlockwise.png')
:SetHelp 'Вернуть игрока на spawn.'


-------------------------------------------------
-- Player physgun      
-------------------------------------------------
if (SERVER) then


	hook.Add('PhysgunDrop', 'ba.PhysgunDrop.PlayerPhysgun', function(pl, ent)
		if isplayer(ent) then
			ent:Freeze(ent:GetBVar('PrePhysFrozen'))
			ent:GetBVar('PrePhysFrozen', nil)
			ent:SetMoveType(MOVETYPE_WALK) 
			
			timer.Simple(0.2, function()
				if (!pl:IsValid()) then return end
				
				pl:SetBVar('HoldingPlayer', nil)
			end)
		end
	end)

	hook.Add('KeyRelease', 'ba.KeyRelease.PlayerPhysgun', function(pl, key)
		if IsValid(pl:GetBVar('HoldingPlayer')) and (key == IN_ATTACK2) then
			pl:ConCommand('ba freeze ' ..  pl:GetBVar('HoldingPlayer'):SteamID())
		end
	end)
end

-------------------------------------------------
-- Noclip
-------------------------------------------------
hook.Add('PlayerNoClip', 'ba.PlayerNoClip', function(pl)
	if (SERVER) and pl:HasAccess('m') then
		hook.Run('FastRPNoClipRequested', pl)
		return (ba.canAdmin(pl) and (pl:GetBVar('CanNoclip') ~= false) or false)
	elseif (CLIENT) then
		return false
	end
end)
