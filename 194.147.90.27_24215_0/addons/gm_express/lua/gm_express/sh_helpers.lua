-- oink.industries
-- lua source: addons/gm_express/lua/gm_express/sh_helpers.lua
AddCSLuaFile()
express.version=1
express.revision=1
express._putCache={}
express._maxCacheTime=60*5
express._waitingForAccess={}






























express.downloadChunkSize=CreateConVar(
"express_download_chunk_size",tostring(12*1024*1024),FCVAR_ARCHIVE,
"The size (in bytes) of each chunk downloaded from the Express server",1
)
express.maxAttempts=CreateConVar(
"express_download_max_attempts",tostring(12),FCVAR_ARCHIVE,
"How many times to retry downloading a file before giving up",0
)
express.retryDelay=CreateConVar(
"express_download_retry_delay",tostring(0.125),FCVAR_ARCHIVE,
"The duration in seconds to wait between each download retry",0
)
express.timeout=CreateConVar(
"express_timeout",tostring(CLIENT&&280||60),FCVAR_ARCHIVE,
"The timeout in seconds for Express HTTP requests. (Flaky/slow connections should set this higher)",1
)
express.useRanges=CreateConVar(
"express_use_ranges",tostring(1),FCVAR_ARCHIVE+FCVAR_REPLICATED,
"Whether or not to request data in Ranges. (Improves stability for bad internets, might avoid some bugs, could slow things down)",0,1
)


function express.shSend(target)
do
 net.SendToServer()


end
end



function express:getDomain(for_client)









return self._clientDomain
end



function express:makeBaseURL()
local protocol=self._protocol
 local domain=self:getDomain()
return string.format("%s://%s/v%d",protocol,domain,self.version)
end



function express:makeAccessURL(action,...)
local url=self:makeBaseURL()
local args={action,self.access,...}

return url .. "/".. table.concat(args,"/")
end

function express.parseContentRange(header)
local pattern="bytes (%d+)-(%d+)/(%d+)"
local rangeStart,rangeEnd,fullSize=header:match(pattern)
return tonumber(rangeStart),tonumber(rangeEnd),tonumber(fullSize)
end



function express:SetAccess(access,clientAccess,clientDomain)
self.access=access
 self._clientAccess=clientAccess

 do

 if self._clientDomain then
 self._putCache={}
end

 self._clientDomain=clientDomain
 end

 local waiting=self._waitingForAccess
 for _,callback in ipairs(waiting)do
 callback()
end

 self._waitingForAccess={}
end

function express.HandleReceivedData(body,id,cb)
if string.StartsWith(body,"<raw>")then

 body=string.sub(body,6)
local hash=util.SHA1(body)
return cb(body,hash)
else
 local hash=util.SHA1(body)
local decodedData,err=sfs.decode(body)

if!decodedData then
 error(string.format("Express: Received data is nil! Error: %s, Body: %s",err,body))
end

 return cb(decodedData,hash)
end
end

function express:Get(id,cb)
local url=self:makeAccessURL("read",id)

local attempts=0
 local rangeStart=0
 local rangeEnd=self.downloadChunkSize:GetInt()

local fullBody=""
local headers=table.Copy(self._bytesHeaders)

local makeRequest
 local function success(code,body,responseHeaders)


if!express._checkResponseCode(code)then
 return
 end

 if attempts>0 then

 end


 attempts=0
 fullBody=fullBody .. body


 if code==206 then

 local _,_,fullSize=self.parseContentRange(responseHeaders["Content-Range"]||responseHeaders["content-range"])

if#fullBody==fullSize then
 return express.HandleReceivedData(fullBody,id,cb)
end

 rangeStart=rangeEnd+1
 rangeEnd=rangeStart+self.downloadChunkSize:GetInt()
return makeRequest()
end



 return express.HandleReceivedData(fullBody,id,cb)
end

 local function failure(reason)
local shouldHalt=hook.Run("Express_GetFailed",url,reason,attempts,id,cb)
if shouldHalt==true then return end


 if reason=="unsuccessful"then

 attempts=attempts+1
 makeRequest()
end
 end

 makeRequest=function()
if express.useRanges:GetBool()then


 headers.Range=string.format("bytes=%d-%d, 0-1",rangeStart,rangeEnd)
end


 express.HTTP({
method="GET",
url=url,
headers=headers,
success=success,
failed=failure,
timeout=self:_getTimeout()
})
end

 makeRequest()
end


function express:_get(id,cb)
if self.access then
 return self:Get(id,cb)
end

 table.insert(self._waitingForAccess,function()
self:Get(id,cb)
end)
end


function express.processSendData(data)
local processed=""

if istable(data)then

 local serialized,err=sfs.encode(data)
if!serialized then
 err=err||"unknown error"

local message="Express: Failed to encode table data! (".. err .. ")"
error(message)
end

 processed=serialized
 elseif isstring(data)then

 processed="<raw>".. data
 else
 error("Express: Invalid data type '".. type(data).. "'! (expected string or table)")
end

 local hash=util.SHA1(processed)
local size=string.len(processed)

if size>express._maxDataSize then
 error("Express: Data too large (".. size .. " bytes)")
end

 return{
data=processed,
hash=hash,
size=size
}
end




function express:_put(struct,cb)
local size=struct.size
 local hash=struct.hash

 local now=os.time()
local cached=self._putCache[hash]

if cached then
 if cached.complete then
 local cachedAt=cached.cachedAt

 if now<=(cachedAt+self._maxCacheTime)then
 local cachedSize=cached.size
 local niceSize=string.NiceSize(cachedSize)



timer.Simple(0,function()
cb(cached.id,hash,cachedSize)
end)

return
 end
 else
 table.insert(cached.waiting,cb)
return
 end
 end

 local waiting={}
local cacheItem={
size=size,
waiting=waiting,
complete=false,
cachedAt=now
}
self._putCache[hash]=cacheItem

 local function onComplete(id)
cacheItem.id=id
 cacheItem.complete=true

 local count=#waiting
 for _=1,count do
 table.remove(waiting)(id,hash,size)
end

 cb(id,hash,size)
end

 if self.access then
 return self:Put(struct.data,onComplete)
end

 table.insert(self._waitingForAccess,function()
self:Put(struct.data,onComplete)
end)
end



function express:_putCallback(message,plys,onProof)
return function(id,hash,size)
assert(id)
assert(hash)
assert(size)

if onProof then
 self:SetExpected(hash,onProof,plys)
end

 net.Start("express")

net.WriteString(message)
net.WriteString(id)
net.WriteBool(onProof~=nil)





express.shSend(plys)
end
end


function express:_send(message,data,plys,onProof)
if!isstring(message)then
 error("Express: Invalid message type '".. type(message).. "'!",2)
end

 if!(istable(data)||isstring(data))then
 error("Express: Invalid data type '".. type(data).. "'!",2)
end







 if onProof&&!isfunction(onProof)then
 error("Express: Invalid proof callback type '".. type(onProof).. "'!",2)
end

 local processed=express.processSendData(data)
local size=processed.size

 if size>express._maxDataSize then
 error("Express: Data too large (".. size .. " bytes)")
end

 self:_put(processed,self:_putCallback(message,plys,onProof))
end



function express:_setReceiver(message,cb)
message=string.lower(message)
self._receivers[message]=cb
end



function express:_getReceiver(message)
message=string.lower(message)
return self._receivers[message]
end



function express:_getPreDlReceiver(message)
message=string.lower(message)
return self._preDlReceivers[message]
end



function express:_getTimeout()
return self.timeout:GetFloat()
end



function express._checkResponseCode(code)
return code>=200&&code<300
end

hook.Add("ExpressLoaded","Express_HTTPInit",function()
timer.Create("Express_CacheCleaner",express._maxCacheTime,0,function()
local now=os.time()
local cache=express._putCache

 for hash,entry in pairs(cache)do
 if entry.complete then
 if now>(entry.cachedAt+express._maxCacheTime)then
 cache[hash]=nil
 end
 end
 end
 end)

hook.Add("Tick","Express_RevisionCheck",function()
hook.Remove("Tick","Express_RevisionCheck")

end)
end)
