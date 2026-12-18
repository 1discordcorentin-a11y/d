-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/darkrp_sh.lua
function DarkRP.notify(ply, msgtype, _, message)
	rp.Notify(ply, msgtype, message)
end


function DarkRP.notifyAll(msgtype, _, message)
	
	for k, v in pairs( player.GetAll() ) do
		rp.Notify(v, msgtype, message)
	end
end
