-- oink.industries
-- lua source: addons/ulx/lua/ulx/modules/sh/chat.lua

local CATEGORY_NAME="Chat"












local psay=ulx.command(CATEGORY_NAME,"ulx psay",ulx.psay,"!p",true)
psay:addParam{type=ULib.cmds.PlayerArg,target="!^",ULib.cmds.ignoreCanTarget}
psay:addParam{type=ULib.cmds.StringArg,hint="message",ULib.cmds.takeRestOfLine}
psay:defaultAccess(ULib.ACCESS_ALL)
psay:help("Send a private message to target.")


local seeasayAccess="ulx seeasay"
























local asay=ulx.command(CATEGORY_NAME,"ulx asay",ulx.asay,"@",true,true)
asay:addParam{type=ULib.cmds.StringArg,hint="message",ULib.cmds.takeRestOfLine}
asay:defaultAccess(ULib.ACCESS_ALL)
asay:help("Send a message to currently connected admins.")











local tsay=ulx.command(CATEGORY_NAME,"ulx tsay",ulx.tsay,"@@",true,true)
tsay:addParam{type=ULib.cmds.StringArg,hint="message",ULib.cmds.takeRestOfLine}
tsay:defaultAccess(ULib.ACCESS_ADMIN)
tsay:help("Send a message to everyone in the chat box.")











local csay=ulx.command(CATEGORY_NAME,"ulx csay",ulx.csay,"@@@",true,true)
csay:addParam{type=ULib.cmds.StringArg,hint="message",ULib.cmds.takeRestOfLine}
csay:defaultAccess(ULib.ACCESS_ADMIN)
csay:help("Send a message to everyone in the middle of their screen.")















local thetime=ulx.command(CATEGORY_NAME,"ulx thetime",ulx.thetime,"!thetime")
thetime:defaultAccess(ULib.ACCESS_ALL)
thetime:help("Shows you the server time.")



ulx.adverts=ulx.adverts||{}
local adverts=ulx.adverts































































ulx.gimpSays=ulx.gimpSays||{}
local gimpSays=ulx.gimpSays
local ID_GIMP=1
local ID_MUTE=2



























local gimp=ulx.command(CATEGORY_NAME,"ulx gimp",ulx.gimp,"!gimp")
gimp:addParam{type=ULib.cmds.PlayersArg}
gimp:addParam{type=ULib.cmds.BoolArg,invisible=true}
gimp:defaultAccess(ULib.ACCESS_ADMIN)
gimp:help("Gimps target(s) so they are unable to chat normally.")
gimp:setOpposite("ulx ungimp",{_,_,true},"!ungimp")


















































local mute=ulx.command(CATEGORY_NAME,"ulx mute",ulx.mute,"!mute")
mute:addParam{type=ULib.cmds.PlayerArg}
mute:addParam{type=ULib.cmds.NumArg,min=0,max=1800,default=0,hint="seconds, 0 is forever",ULib.cmds.round,ULib.cmds.optional}
mute:addParam{type=ULib.cmds.StringArg,hint="reason",ULib.cmds.optional}
mute:addParam{type=ULib.cmds.BoolArg,invisible=true}
mute:defaultAccess(ULib.ACCESS_ADMIN)
mute:help("Mutes target so they are unable to chat.")
mute:setOpposite("ulx unmute",{_,_,_,_,true},"!unmute")






































































local gag=ulx.command(CATEGORY_NAME,"ulx gag",ulx.gag,"!gag")
gag:addParam{type=ULib.cmds.PlayerArg}
gag:addParam{type=ULib.cmds.NumArg,min=0,max=1800,default=0,hint="seconds, 0 is forever",ULib.cmds.round,ULib.cmds.optional}
gag:addParam{type=ULib.cmds.StringArg,hint="reason",ULib.cmds.optional}
gag:addParam{type=ULib.cmds.BoolArg,invisible=true}
gag:defaultAccess(ULib.ACCESS_ADMIN)
gag:help("Gag target, disables microphone.")
gag:setOpposite("ulx ungag",{_,_,_,_,true},"!ungag")
















































































do
 net.Receive("ULX_CustomMe",function()
local sender=net.ReadPlayer()
if!sender:IsValid()then return end

 chat.AddText(sender,net.ReadString())
end)
end
