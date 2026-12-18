-- oink.industries
-- lua source: addons/badmin/lua/ba/plugins/abuse.lua
-------------------------------------------------
-- Slay
-------------------------------------------------
term.Add('AbusePlayerNotAlive', '# уже мертв.')
term.Add('AbuseAdminSlainPlayer', '# убил #.')

ba.cmd.Create('Slay', function(pl, args)
	if (not args.target:Alive()) then
		ba.notify_err(pl, term.Get('AbusePlayerNotAlive'), args.target)
		return
	end

	args.target:SetVelocity(Vector(0, 0, 2048))
	timer.Simple(0.2, function()	
		local effect = EffectData()
		effect:SetOrigin(args.target:GetPos())
		effect:SetMagnitude(512)
		effect:SetScale(128)
		util.Effect('Explosion', effect)
		args.target:Kill()
	end)
	hook.Call("AdmSlayPlayer", GAMEMODE, args.target, pl)
	ba.notify_staff(term.Get('AbuseAdminSlainPlayer'), pl, args.target)
end)
:AddParam('player_entity', 'target')
:SetFlag 'S'
:SetIcon('icon16/bomb.png')
:SetHelp 'Убить выбранного игрока.'
