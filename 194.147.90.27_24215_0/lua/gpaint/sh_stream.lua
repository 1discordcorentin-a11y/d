-- oink.industries
-- lua source: lua/gpaint/sh_stream.lua












GPaint.MAX_METADATA_SIZE=4096


GPaint.MAX_STREAM_SIZE=262144


GPaint.CHUNK_SIZE=49152


GPaint.MAX_CHUNKS=16


GPaint.CHUNK_TIMEOUT=10


GPaint.RESPONSE_DENIED=0
GPaint.RESPONSE_NEXT_CHUNK=1
GPaint.RESPONSE_BAD_REQUEST=2



GPaint.writeQueue=GPaint.writeQueue||{}



GPaint.readQueue=GPaint.readQueue||{}

local writeQueue=GPaint.writeQueue
local readQueue=GPaint.readQueue














 do
 function GPaint.IsSendingStream()
return writeQueue["server"]~=nil
 end

 function GPaint.IsReceivingStream()
return readQueue["server"]~=nil
 end
end

local Compress=util.Compress
local ToJSON=util.TableToJSON











function GPaint.Transfer(data,metadata,callback,target)
assert(type(data)=="string","Stream data must be a string!")
assert(type(metadata)=="table","Stream metadata must be a table!")
assert(type(callback)=="function","Stream callback must be a function!")





local ws={
callback=callback,
target=target,
lastChunk=0
}


ws.metadata=Compress(ToJSON(metadata,false))
ws.metadataBytes=#ws.metadata

 if ws.metadataBytes>GPaint.MAX_METADATA_SIZE then
 callback("metadata_too_big")
return
 end


 ws.data=Compress(data)

if#ws.data>GPaint.MAX_STREAM_SIZE then
 callback("data_too_big")
return
 end


 local playerId=SERVER&&target:SteamID()||"server"
local queue=writeQueue[playerId]

if!queue then

 writeQueue[playerId]={}
queue=writeQueue[playerId]
end

 queue[#queue+1]=ws

 if!timer.Exists("GPaint.ProcessQueue")then
 timer.Create("GPaint.ProcessQueue",0.05,0,GPaint._ProcessQueue)
end
end

local RealTime=RealTime



local function ProcessWriteStream(ws)
if ws.aborted then return true end


 if ws.chunkTimeout then

 if RealTime()>ws.chunkTimeout then
 ws.callback("timeout")
return true
 end

 return false
 end







 local chunk=ws.lastChunk+1

 if chunk>ws.chunkCount then
 ws.callback()
return true
 end

 ws.lastChunk=chunk
 ws.chunkTimeout=RealTime()+GPaint.CHUNK_TIMEOUT

 net.Start("gpaint.stream_chunk",false)


net.WriteUInt(chunk,6)
net.WriteUInt(ws.chunkSizes[chunk],16)
net.WriteData(ws.chunks[chunk])


if chunk==1 then
 net.WriteUInt(ws.chunkCount,6)
net.WriteUInt(ws.metadataBytes,16)
net.WriteData(ws.metadata)
end



 do
 net.SendToServer()
end

 return false
end



local function ProcessWriteQueue(queue)
if#queue==0 then return false end

 local ws=queue[1]

if ws.ready then
 if ProcessWriteStream(ws)then

 table.remove(queue,1)
end

 return#queue>0
 end

 local CHUNK_SIZE=GPaint.CHUNK_SIZE


 ws.chunks={}
ws.chunkSizes={}
ws.chunkCount=math.ceil(string.len(ws.data)/ CHUNK_SIZE)

for i=1,ws.chunkCount do
 ws.chunks[i]=string.sub(ws.data,(i - 1)*CHUNK_SIZE+1,i*CHUNK_SIZE)
ws.chunkSizes[i]=string.len(ws.chunks[i])
end

 ws.data=nil
 ws.ready=true

 return true
end

GPaint._ProcessQueue=function()
local allDone=true

 for playerId,queue in pairs(writeQueue)do
 if ProcessWriteQueue(queue)then
 allDone=false
 else
 writeQueue[playerId]=nil
 end
 end

 if allDone then
 timer.Remove("GPaint.ProcessQueue")
end
end

net.Receive("gpaint.stream_response",function(_,ply)
local response=net.ReadUInt(3)
local playerId=SERVER&&ply:SteamID()||"server"
local queue=writeQueue[playerId]

if!queue then
 GPaint.PrintF("Received stream response while no streams was active for %s",playerId)
return
 end

 local ws=queue[1]

if!ws||!ws.ready||!ws.chunkTimeout then
 GPaint.PrintF("Received stream response while we were not waiting one from %s",playerId)
return
 end

 if response==GPaint.RESPONSE_DENIED then
 ws.callback("denied")
ws.aborted=true

 elseif response==GPaint.RESPONSE_NEXT_CHUNK then
 ws.chunkTimeout=nil

 elseif response==GPaint.RESPONSE_BAD_REQUEST then
 ws.callback("bad_request")
ws.aborted=true
 end
end)

local function SendResponse(response,ply)
net.Start("gpaint.stream_response",false)
net.WriteUInt(response,3)



do
 net.SendToServer()
end
end

local Decompress=util.Decompress
local ToTable=util.JSONToTable

net.Receive("gpaint.stream_chunk",function(_,ply)

local chunkIndex=net.ReadUInt(6)
local chunkBytes=net.ReadUInt(16)

if chunkBytes>GPaint.CHUNK_SIZE then
 GPaint.PrintF("Tried to read stream chunk that was too big! (%d/%d)",chunkBytes,GPaint.CHUNK_SIZE)
return
 end

 local chunkData=net.ReadData(chunkBytes)
local playerId=SERVER&&ply:SteamID()||"server"
local rs=readQueue[playerId]

if!rs then

 if chunkIndex~=1 then
 GPaint.PrintF("Received stream chunk #%d without the previous chunk(s) from %s",chunkIndex,playerId)
SendResponse(GPaint.RESPONSE_BAD_REQUEST,ply)

return
 end


 local chunkCount=net.ReadUInt(6)

if chunkCount>GPaint.MAX_CHUNKS then
 GPaint.PrintF("Tried to read stream that had too many chunks! (%d/%d)",chunkCount,GPaint.MAX_CHUNKS)
SendResponse(GPaint.RESPONSE_BAD_REQUEST,ply)

return
 end


 local metadataBytes=net.ReadUInt(16)

if metadataBytes>GPaint.MAX_METADATA_SIZE then
 GPaint.PrintF("Tried to read stream metadata that was too big! (%d/%d)",metadataBytes,GPaint.MAX_METADATA_SIZE)
SendResponse(GPaint.RESPONSE_BAD_REQUEST,ply)

return
 end

 local metadata=net.ReadData(metadataBytes)

metadata=Decompress(metadata)

if!metadata then
 GPaint.PrintF("Unable to decompress stream metadata!")
SendResponse(GPaint.RESPONSE_BAD_REQUEST,ply)

return
 end

 metadata=ToTable(metadata)

if!metadata then
 GPaint.PrintF("Unable to parse stream metadata!")
SendResponse(GPaint.RESPONSE_BAD_REQUEST,ply)

return
 end


 local accept=hook.Run("GPaint_AllowStream",metadata,ply)

if accept~=true then
 SendResponse(GPaint.RESPONSE_DENIED,ply)

return
 end


 rs={
metadata=metadata,
chunkCount=chunkCount,
lastChunk=0,
chunks={}
}

readQueue[playerId]=rs
 end


 local expectedChunk=rs.lastChunk+1

 if expectedChunk~=chunkIndex then
 readQueue[playerId]=nil

 GPaint.PrintF("Received out-of-order chunk (expected #%d, got #%d)",expectedChunk,chunkIndex)
SendResponse(GPaint.RESPONSE_BAD_REQUEST,ply)

return
 end

 rs.lastChunk=chunkIndex
 rs.chunks[chunkIndex]=chunkData

 if chunkIndex==rs.chunkCount then

 local data=Decompress(table.concat(rs.chunks))
hook.Run("GPaint_StreamCompleted",rs.metadata,data,ply)

readQueue[playerId]=nil
 end

 SendResponse(GPaint.RESPONSE_NEXT_CHUNK,ply)
end)
