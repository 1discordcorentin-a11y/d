-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/darkrp/bans/bans_sh.lua
nw.Register('IsBanned', {
    Read     = net.ReadBool,
    Write    = net.WriteBool,
    LocalVar = true
})

function PLAYER:IsBanned()
	return (self:GetNetVar('IsBanned') == true)
end
