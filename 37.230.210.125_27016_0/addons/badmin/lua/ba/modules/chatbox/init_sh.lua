-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/chatbox/init_sh.lua
nw.Register 'IsTyping'
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()
	:SetNoSync()

function PLAYER:IsTyping()
	return (self:GetNetVar('IsTyping') == true)
end
