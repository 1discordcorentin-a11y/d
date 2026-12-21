-- oink.industries
-- lua source: lua/includes/modules/concommand.lua

local AddConsoleCommand=AddConsoleCommand
local string=string
local Msg=Msg
local isfunction=isfunction
local type=type
local ErrorNoHaltWithStack=ErrorNoHaltWithStack






module("concommand")

local CommandList={}
local CompleteList={}





function GetTable()
return CommandList,CompleteList
end





function Add(name,func,completefunc,help,flags)
if!isfunction(func)then ErrorNoHaltWithStack("bad argument #2 to 'Add' (function expected, got ".. type(func).. ")",2)end
 if completefunc!=nil&&!isfunction(completefunc)then ErrorNoHaltWithStack("bad argument #3 to 'Add' (function expected, got ".. type(completefunc).. ")",2)end

 local LowerName=string.lower(name)
CommandList[ LowerName]=func
 CompleteList[ LowerName]=completefunc
 AddConsoleCommand(name,help,flags)
end





function Remove(name)
local LowerName=string.lower(name)
CommandList[ LowerName]=nil
 CompleteList[ LowerName]=nil
end





function Run(player,command,arguments,argumentsStr)

local LowerCommand=string.lower(command)

if CommandList[ LowerCommand]!=nil then
 CommandList[ LowerCommand](player,command,arguments,argumentsStr)
return true
 end

 Msg("Unknown command: ".. command .. "\n")

return false
end





function AutoComplete(command,argumentsStr,arguments)

local LowerCommand=string.lower(command)

if CompleteList[ LowerCommand]!=nil then
 return CompleteList[ LowerCommand](command,argumentsStr,arguments)
end

end
