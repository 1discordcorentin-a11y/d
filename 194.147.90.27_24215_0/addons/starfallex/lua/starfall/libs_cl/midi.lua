-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/midi.lua
if!SF.Require("midi")then return function()end end

local checkluatype=SF.CheckLuaType









SF.RegisterLibrary("midi")

return function(instance)

if LocalPlayer()~=instance.player then return end

local midi_library=instance.Libraries.midi



instance:AddHook("deinitialize",function()
midi_library.closeAllPorts()
end)




















SF.hookAdd("MIDI","midi")




function midi_library.openPort(port)
checkluatype(port,TYPE_NUMBER)
if midi_library.isPortOpen(port)then
 SF.Throw("This port is already open!")
end
 return midi.Open(port)
end




function midi_library.isPortOpen(port)
checkluatype(port,TYPE_NUMBER)
return midi.IsOpened(port)
end


function midi_library.closeAllPorts()
for k,v in pairs(midi_library.getPorts())do
 if!midi_library.isPortOpen(k)then continue end
 midi_library.closePort(k)
end
end





midi_library.getPorts=midi.GetPorts






midi_library.closePort=midi.Close






midi_library.getCode=midi.GetCommandCode






midi_library.getChannel=midi.GetCommandChannel






midi_library.getName=midi.GetCommandName

end
