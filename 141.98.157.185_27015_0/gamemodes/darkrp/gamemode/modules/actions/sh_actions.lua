-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/actions/sh_actions.lua
DarkRP.AlertMessageID = Cloud.Message.Register(Color(245, 20, 20), "Alert")

Cloud.Questions.Register("mug", "Mug", "Accept %s mug for %s?", 2, true, 30)

nw.Register "surrendered"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()
