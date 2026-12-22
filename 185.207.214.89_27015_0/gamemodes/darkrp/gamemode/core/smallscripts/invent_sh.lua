-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/invent_sh.lua
nw.Register 'eventInfo'
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetGlobal()

ba.cmd.Create('eventlegacy', function(pl, args)
	if not (eventmenu and eventmenu.IsEventer(pl)) then
		rp.Notify(pl, NOTIFY_ERROR, 'Меню ивентов доступно только ивентерам!')
		return
	end

	net.Start("eventMenu")
	net.Send(pl)
end)
:SetFlag('u')
:SetHelp('Открыть ивент меню')

