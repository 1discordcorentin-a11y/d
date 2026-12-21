-- oink.industries
-- lua source: lua/includes/modules/usermessage.lua


local unpack=unpack
local Msg=Msg






function SendUserMessage(name,ply,...)

do return end

























end





module("usermessage")

local Hooks={}





function GetTable()

return Hooks

end





function Hook(messagename,func,...)

Hooks[ messagename]={}

Hooks[ messagename].Function=func
 Hooks[ messagename].PreArgs={...}

end





function IncomingMessage(MessageName,msg)

if Hooks[ MessageName]then

 Hooks[ MessageName].Function(msg,unpack(Hooks[ MessageName].PreArgs))
return

 end

 Msg("Warning: Unhandled usermessage '".. MessageName .. "'\n")

end
