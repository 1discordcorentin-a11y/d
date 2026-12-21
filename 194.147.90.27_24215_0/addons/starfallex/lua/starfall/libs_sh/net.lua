-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/net.lua

local net=net
local checkluatype=SF.CheckLuaType
local IsValid=FindMetaTable("Entity").IsValid

local StreamManager={
__index={
canWriteStream=function(self)
self:cleanupWriteStreams()
local active=table.Count(self.writeStreams)+table.Count(self.placeholders)
return active<16,active
 end,
addWriteStream=function(self,instance,str,nocompress)
local placeholder={placeholder=true}
self.placeholders[placeholder]={instance}

return function()
if self.placeholders[placeholder]then
 local recipients=SERVER&&(instance.data.net.netRecipients[1]&&instance.data.net.netRecipients||player.GetHumans())||nil
 local stream=net.WriteStream(str,function()end,nocompress,recipients)
if stream then
 self.writeStreams[stream]=self.placeholders[placeholder]
end
 self.placeholders[placeholder]=nil
 else
 net.WriteUInt(0,32)
end
 end
 end,
cleanupWriteStreams=function(self)
for stream in pairs(self.writeStreams)do
 if net.Stream.WriteStreams.queue[stream.identifier]~=stream then
 self.writeStreams[stream]=nil
 end
 end
 end,
cleanupPlaceholders=function(self,instance)
for stream,data in pairs(self.placeholders)do
 if data[1]==instance then
 self.writeStreams[stream]=nil
 end
 end
 end,
isWriting=function(self)
self:cleanupWriteStreams()
return!(table.IsEmpty(self.writeStreams)&&table.IsEmpty(self.placeholders))
end,
canReadStream=function(self)
return self.readStream==false
 end,
addReadStream=function(self,instance,stream)
self.readStream={instance,stream}
end,
cancelReadStream=function(self)
self.readStream[2]:Remove()
self.readStream=false
 end,
isReading=function(self)
return self.readStream~=false
 end,
deinitialize=function(self,instance)
if self.readStream&&self.readStream[1]==instance then
 self.readStream[2]:Remove()
self.readStream=false
 end
 for stream,v in pairs(self.writeStreams)do
 if v[1]==instance then
 stream:Remove()
self.writeStreams[stream]=nil
 end
 end
 for stream,v in pairs(self.placeholders)do
 if v[1]==instance then
 self.placeholders[stream]=nil
 end
 end
 end,
},
__call=function(t,ply)
return setmetatable({
ply=ply,
placeholders={},
writeStreams={},
readStream=false
},t)
end,
plyStreams=SF.EntityTable("playerStreams")
}
setmetatable(StreamManager,StreamManager)
getmetatable(StreamManager.plyStreams).__index=function(t,k)local r=StreamManager(k)t[k]=r return r end
SF.StreamManager=StreamManager

local netBurst=SF.BurstObject("net","net message",5,10,"Regen rate of net message burst in kB/sec.","The net message burst limit in kB.",1000*8)
SF.NetBurst=netBurst
local netMax=64000





net.Receive("SF_netmessage",function(len,ply)
local ent=net.ReadEntity()
if IsValid(ent)then
 local instance=ent.instance
 if instance&&instance.runScriptHook then
 local name=net.ReadString()
len=len - MAX_EDICT_BITS -(#name+1)*8

 instance.data.net.ply=ply
 local recv=instance.data.net.receives[name]
if recv then
 instance:runFunction(recv,len,instance.Types.Player.Wrap(ply))
else
 instance:runScriptHook("net",name,len,instance.Types.Player.Wrap(ply))
end
 instance.data.net.ply=nil

 end
 end
end)






SF.RegisterLibrary("net")


return function(instance)

local net_library=instance.Libraries.net
local ents_methods,ent_meta,ewrap,eunwrap=instance.Types.Entity.Methods,instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local col_meta,cwrap,cunwrap=instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap
local mtx_meta,mwrap,munwrap=instance.Types.VMatrix,instance.Types.VMatrix.Wrap,instance.Types.VMatrix.Unwrap

local vunwrap1
local netStarted=false
local netSize=0
local netData
local netReceives={}
local netRecipients={}
local plyStreams=StreamManager.plyStreams[instance.player]
instance.data.net={receives=netReceives,netRecipients=netRecipients}
instance:AddHook("initialize",function()
vunwrap1=vec_meta.QuickUnwrap1
end)
instance:AddHook("deinitialize",function()
plyStreams:deinitialize(instance)
end)

local write={
string=function(v)
if#v>netMax then SF.Throw("String is too large! (Should be less than "..netMax.."): "..#v,3)end
 netSize=netSize+(#v+1)*8
 netData[#netData+1]={net.WriteString,v}
end,
data=function(v,size)
if size>#v then SF.Throw("Invalid length "..size.." for input string of size "..(#v),3)end
 if size>netMax then SF.Throw("Data is too large! (Should be less than "..netMax.."): "..size,3)end
 netSize=netSize+size*8
 netData[#netData+1]={net.WriteData,v,size}
end,
int=function(v,size)
netSize=netSize+size
 netData[#netData+1]={net.WriteInt,v,size}
end,
uint=function(v,size)
netSize=netSize+size
 netData[#netData+1]={net.WriteUInt,v,size}
end,
uint64=function(v)
netSize=netSize+64
 netData[#netData+1]={net.WriteUInt64,v}
end,
float=function(v)
netSize=netSize+32
 netData[#netData+1]={net.WriteFloat,v}
end,
double=function(v)
netSize=netSize+64
 netData[#netData+1]={net.WriteDouble,v}
end,
bool=function(v)
netSize=netSize+1
 netData[#netData+1]={net.WriteBool,v}
end,
stream=function(v)
netSize=netSize+64
 netData[#netData+1]={v}
end,
}

local function net_reset()
netSize=0
 netData={}
netStarted=false
 plyStreams:cleanupPlaceholders(instance)
end

local function net_write(unreliable)
net.Start("SF_netmessage",unreliable)
net.WriteEntity(instance.entity)
for _,v in ipairs(netData)do
 v[1](unpack(v,2))
end
 net_reset()
end




function net_library.start(name)
if netStarted then SF.Throw("net message was already started",2)end
 checkluatype(name,TYPE_STRING)

netStarted=true
 netSize=8*8
 netData={}
plyStreams:cleanupPlaceholders(instance)

write.string(name)
end





function net_library.send(target,unreliable)
if unreliable~=nil then checkluatype(unreliable,TYPE_BOOL)end
 if!netStarted then SF.Throw("net message not started",2)end

 table.Empty(netRecipients)











if netSize>netMax then SF.Throw("Net message size is too large! (Should be less than "..netMax.."): "..netSize,2)end
 netBurst:use(instance.player,netSize)
local ok,err=pcall(net_write,unreliable)

if ok then






 do
 net.SendToServer()
end
 instance:checkCpu()
else
 net.Abort()
instance:checkCpu()
SF.Throw(tostring(err),2)
end
end



























net_library.abort=net_reset





function net_library.writeType(v)
if!netStarted then SF.Throw("net message not started",2)end

 local str=util.Compress(SF.TableToString({v},instance))
write.uint(#str,32)
write.data(str,#str)
return#str
end





function net_library.readType()
return SF.StringToTable(util.Decompress(net.ReadData(net.ReadUInt(32)),netMax),instance)[1]
end





function net_library.writeTable(t)
if!netStarted then SF.Throw("net message not started",2)end
 checkluatype(t,TYPE_TABLE)

local str=util.Compress(SF.TableToString(t,instance))
write.uint(#str,32)
write.data(str,#str)
return#str
end





function net_library.readTable()
return SF.StringToTable(util.Decompress(net.ReadData(net.ReadUInt(32)),netMax),instance)
end




function net_library.writeString(t)
if!netStarted then SF.Throw("net message not started",2)end
 checkluatype(t,TYPE_STRING)
write.string(t)
end




function net_library.readString()
return net.ReadString()
end





function net_library.writeData(t,n)
if!netStarted then SF.Throw("net message not started",2)end

 checkluatype(t,TYPE_STRING)
checkluatype(n,TYPE_NUMBER)

write.data(t,n)
end





function net_library.readData(n)
checkluatype(n,TYPE_NUMBER)
n=math.Clamp(n,0,netMax)
return net.ReadData(n)
end





function net_library.writeStream(str,compress)
if!netStarted then SF.Throw("net message not started",2)end
 checkluatype(str,TYPE_STRING)
if#str==0 then SF.Throw("String is empty!",2)end
 if#str>64e6 then SF.Throw("String is too long!",2)end

 if!plyStreams:canWriteStream()then SF.Throw("Too many active writeStreams!",2)end
 write.stream(plyStreams:addWriteStream(instance,str,compress==false))
end




function net_library.readStream(cb)
checkluatype(cb,TYPE_FUNCTION)
if plyStreams.readStream then SF.Throw("The previous stream must finish before reading another.",2)end

 local ply





 local ok,stream=pcall(net.ReadStream,ply,function(data)
plyStreams.readStream=false
 instance:runFunction(cb,data)
end)

if!(ok&&stream)then SF.Throw("net.ReadStream failed!",2)end

 plyStreams:addReadStream(instance,stream)
end



function net_library.cancelStream()
if!plyStreams.readStream then SF.Throw("Not currently reading a stream.",2)end
 plyStreams:cancelReadStream()
end




function net_library.getStreamProgress()
if!plyStreams.readStream then SF.Throw("Not currently reading a stream.",2)end
 return plyStreams.readStream[2]:GetProgress()
end





function net_library.writeInt(t,n)
if!netStarted then SF.Throw("net message not started",2)end
 checkluatype(t,TYPE_NUMBER)
checkluatype(n,TYPE_NUMBER)
n=math.floor(n)
if n<1||n>32 then SF.Throw("Invalid int size should be 1-32: "..n,2)end
 write.int(t,n)
end





function net_library.readInt(n)
checkluatype(n,TYPE_NUMBER)
n=math.floor(n)
if n<1||n>32 then SF.Throw("Invalid int size should be 1-32: "..n,2)end
 return net.ReadInt(n)
end





function net_library.writeUInt(t,n)
if!netStarted then SF.Throw("net message not started",2)end
 checkluatype(t,TYPE_NUMBER)
checkluatype(n,TYPE_NUMBER)
n=math.floor(n)
if n<1||n>32 then SF.Throw("Invalid int size should be 1-32: "..n,2)end
 write.uint(t,n)
end





function net_library.readUInt(n)
checkluatype(n,TYPE_NUMBER)
n=math.floor(n)
if n<1||n>32 then SF.Throw("Invalid int size (should be 1-32): "..n,2)end
 return net.ReadUInt(n)
end




function net_library.writeUInt64(t)
if!netStarted then SF.Throw("net message not started",2)end
 checkluatype(t,TYPE_STRING)
write.uint64(t)
end




function net_library.readUInt64()
return net.ReadUInt64()
end




function net_library.writeBit(t)
if!netStarted then SF.Throw("net message not started",2)end
 checkluatype(t,TYPE_NUMBER)
write.uint(t,1)
end




function net_library.readBit()
return net.ReadBit()
end




function net_library.writeBool(t)
if!netStarted then SF.Throw("net message not started",2)end
 checkluatype(t,TYPE_BOOL)
write.bool(t)
end




function net_library.readBool()
return net.ReadBool()
end




function net_library.writeDouble(t)
if!netStarted then SF.Throw("net message not started",2)end
 checkluatype(t,TYPE_NUMBER)
write.double(t)
end




function net_library.readDouble()
return net.ReadDouble()
end




function net_library.writeFloat(t)
if!netStarted then SF.Throw("net message not started",2)end
 checkluatype(t,TYPE_NUMBER)
write.float(t)
end




function net_library.readFloat()
return net.ReadFloat()
end




function net_library.writeAngle(t)
if!netStarted then SF.Throw("net message not started",2)end
 local x,y,z=t[1],t[2],t[3]
checkluatype(x,TYPE_NUMBER)checkluatype(y,TYPE_NUMBER)checkluatype(z,TYPE_NUMBER)
write.float(x)write.float(y)write.float(z)
end




function net_library.readAngle()
return awrap(Angle(net.ReadFloat(),net.ReadFloat(),net.ReadFloat()))
end




function net_library.writeVector(t)
if!netStarted then SF.Throw("net message not started",2)end
 local x,y,z=t[1],t[2],t[3]
checkluatype(x,TYPE_NUMBER)checkluatype(y,TYPE_NUMBER)checkluatype(z,TYPE_NUMBER)
write.float(x)write.float(y)write.float(z)
end




function net_library.readVector()
return vwrap(Vector(net.ReadFloat(),net.ReadFloat(),net.ReadFloat()))
end




function net_library.writeMatrix(t)
if!netStarted then SF.Throw("net message not started",2)end
 local vals={munwrap(t):Unpack()}
for i=1,16 do
 write.float(vals[i])
end
end




function net_library.readMatrix()
local m=Matrix()
m:SetUnpacked(net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat())
return mwrap(m)
end




function net_library.writeColor(t)
if!netStarted then SF.Throw("net message not started",2)end
 local r,g,b,a=t.r,t.g,t.b,t.a
 checkluatype(r,TYPE_NUMBER)checkluatype(g,TYPE_NUMBER)checkluatype(b,TYPE_NUMBER)checkluatype(a,TYPE_NUMBER)
write.uint(r,8)write.uint(g,8)write.uint(b,8)write.uint(a,8)
end




function net_library.readColor()
return setmetatable({net.ReadUInt(8),net.ReadUInt(8),net.ReadUInt(8),net.ReadUInt(8)},col_meta)
end




function net_library.writeEntity(t)
if!netStarted then SF.Throw("net message not started",2)end
 local ent=eunwrap(t)
write.uint(ent:EntIndex(),16)
write.uint(ent:GetCreationID(),32)
end





function net_library.readEntity(callback)
local index=net.ReadUInt(16)
local creationindex=net.ReadUInt(32)
if callback~=nil&&CLIENT then
 checkluatype(callback,TYPE_FUNCTION)
if!SF.WaitForEntity:checkCount(128)then SF.Throw("Too many callbacks for entity index!: "..index,2)end
 SF.WaitForEntity:add(index,creationindex,function(ent)
if ent~=nil then ent=instance.WrapObject(ent)end
 instance:runFunction(callback,ent)
end)
else
 return instance.WrapObject(Entity(index))
end
end





function net_library.receive(name,func)
checkluatype(name,TYPE_STRING)
if func~=nil then checkluatype(func,TYPE_FUNCTION)end
 netReceives[name]=func
end



function net_library.getBytesLeft()
return math.floor((netBurst:check(instance.player)- netSize)/8)
end



function net_library.getBitsLeft()
return math.floor(netBurst:check(instance.player)- netSize)
end




function net_library.isStreaming()
return plyStreams:isReading(),plyStreams:isWriting()
end



function net_library.canReadStream()
return plyStreams:canReadStream()
end




function net_library.canWriteStream()
return plyStreams:canWriteStream()
end

end
