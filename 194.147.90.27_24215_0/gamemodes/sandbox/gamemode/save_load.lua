-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/save_load.lua


































































































do

 local buffer=""
net.Receive("GModSave",function()
local done=net.ReadBool()
local showsave=net.ReadBool()

local length=net.ReadUInt(16)
local data=net.ReadData(length)

buffer=buffer .. data

 if!done then return end

 MsgN("Received save. Size: ".. buffer:len())

local uncompressed=util.Decompress(buffer)
if!uncompressed then
 MsgN("Received save - but couldn't decompress!?")
buffer=""
return
 end

 engine.WriteSave(buffer,game.GetMap().. " ".. util.DateStamp())
buffer=""

if showsave then
 hook.Run("PostGameSaved")
end

 end)

end
