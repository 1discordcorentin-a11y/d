-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/adverts_cl.lua
local curStep = 0
timer.Create('rp.Adverts', rp.cfg.AnnouncementDelay, 0, function()
	curStep = curStep + 1
	if (not rp.cfg.Announcements[curStep]) then 
		curStep = 1
	end

	local msg = rp.cfg.Announcements[curStep]

	chat.AddText(ui.col.Green, msg)
end)


