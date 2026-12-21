-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/duplicator/transport.lua































































do

 local buffer=""
net.Receive("ReceiveDupe",function()

local part=net.ReadUInt(8)
local total=net.ReadUInt(8)

local length=net.ReadUInt(32)
local data=net.ReadData(length)

buffer=buffer .. data



 if part!=total then return end

 MsgN("Received dupe. Size: ".. buffer:len())

local uncompressed=util.Decompress(buffer)
buffer=""

if!uncompressed then
 MsgN("Received dupe - but couldn't decompress!?")
return
 end





 g_ClientSaveDupe=util.JSONToTable(uncompressed)

end)

end
