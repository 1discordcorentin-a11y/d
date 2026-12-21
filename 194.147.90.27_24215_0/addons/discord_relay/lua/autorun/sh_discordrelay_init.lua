-- oink.industries
-- lua source: addons/discord_relay/lua/autorun/sh_discordrelay_init.lua








do
 local enable=CreateClientConVar("discordrelay_enable","1",true)

net.Receive("discordrelay_message",function()
if!enable:GetBool()then return end
 chat.AddText(Color(88,101,242),"[Discord] ",Color(255,255,100),net.ReadString(),color_white,": ".. net.ReadString())
end)
end
