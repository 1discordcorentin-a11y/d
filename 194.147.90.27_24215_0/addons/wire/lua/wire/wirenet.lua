-- oink.industries
-- lua source: addons/wire/lua/wire/wirenet.lua





local Net=WireLib.Net||{}
WireLib.Net=Net


Net.Trivial={}
local SIZE=10

local registered_handlers={}

local update_handlers

local function msg_handler(len,ply)
local handler=registered_handlers[net.ReadUInt(SIZE)]
if handler then
 handler(len,ply)
else
 error("WireLib.Net.Trivial tried to receive message that is not registered.")
end
end

net.Receive("wirelib_net_message",msg_handler)


























































































































do
 update_handlers=function(name,callback)
local handler_idx=registered_handlers[name]
if!handler_idx then
 registered_handlers[name]=callback
 else
 registered_handlers[handler_idx]=callback
 end
 end

 local function stripstrings(begin,last,lens,str)
local lenIndex,lastIndex=1,1
 for i=begin,last do
 local len=lens[lenIndex]
local name=string.sub(str,lastIndex,lastIndex+len - 1)
registered_handlers[i]=registered_handlers[name]
registered_handlers[name]=i
 lenIndex=lenIndex+1
 lastIndex=lastIndex+len
 end
 end

 local function internal_update()
local begin=net.ReadUInt(SIZE)
local last=net.ReadUInt(SIZE)

local lens={}

for i=1,last - begin+1 do
 lens[i]=net.ReadUInt(8)
end

 if net.ReadBool()then
 net.ReadStream(nil,function(data)
stripstrings(begin,last,lens,data)
end)
else
 stripstrings(begin,last,lens,util.Decompress(net.ReadData(net.ReadUInt(12))))
end
 end

 registered_handlers[0]=internal_update





 function Net.Trivial.Start(name,unreliable)
name=name:lower()
local idx=registered_handlers[name]
if!idx then
 error("WireLib.Net.Trivial trying to send message on client that isn't registered.")
end
 net.Start("wirelib_net_message",unreliable)
net.WriteUInt(idx,SIZE)
end
end





function Net.Trivial.Receive(name,callback)
update_handlers(name:lower(),callback)
end

Net.Receivers=registered_handlers
