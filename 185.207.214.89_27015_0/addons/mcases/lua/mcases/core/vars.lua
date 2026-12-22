-- oink.industries
-- lua source: addons/mcases/lua/mcases/core/vars.lua
nw.Register("mCases_Claimed")
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetLocalPlayer()
	:Accessor("MCasesClaimed")
