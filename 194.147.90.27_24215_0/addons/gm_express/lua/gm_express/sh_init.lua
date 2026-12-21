-- oink.industries
-- lua source: addons/gm_express/lua/gm_express/sh_init.lua
AddCSLuaFile()

require("sfs")






express={}
express._receivers={}
express._protocol="http"
express._maxRetries=35
express._awaitingProof={}
express._preDlReceivers={}
express._maxDataSize=100*1024*1024
express._jsonHeaders={
["Accept"]="application/json",
["Content-Type"]="application/json"
}
express._bytesHeaders={
["Accept"]="application/octet-stream"
}



function express.ClearReceiver(message)
message=string.lower(message)
express._receivers[message]=nil
end



function express.ReceivePreDl(message,preDl)
message=string.lower(message)
express._preDlReceivers[message]=preDl
end



function express:Put(data,cb)
local success=function(code,body)
if!express._checkResponseCode(code)then
 return
 end

 local response=util.JSONToTable(body)
assert(response,"Invalid JSON")
assert(response.id,"No ID returned")

cb(response.id)
end

 self.HTTP({
method="POST",
url=self:makeAccessURL("write"),
body=data,
success=success,
headers={
["Accept"]="application/json"
},
type="application/octet-stream",
timeout=CLIENT&&240||60
})
end



function express:Call(message,ply,data)
local cb=self:_getReceiver(message)
if!cb then return end

 do return cb(data)end

end



function express:CallPreDownload(message,ply,id,size,needsProof)
local cb=self:_getPreDlReceiver(message)
if!cb then return end

 do return cb(message,id,size,needsProof)end

end



function express.OnMessage(_,ply)
local message=net.ReadString()
if!express:_getReceiver(message)then
 error("Express: Received a message that has no listener! (".. message .. ")")
end

 local id=net.ReadString()
local needsProof=net.ReadBool()

local function makeRequest(size)
if size then
 local check=express:CallPreDownload(message,ply,id,size,needsProof)
if check==false then return end
 end

 express:_get(id,function(data,hash)

express:Call(message,ply,data)

if!needsProof then return end

 net.Start("express_proof")
net.WriteString(hash)
express.shSend(ply)
end)
end

 if express:_getPreDlReceiver(message)then



 do

 local size=net.ReadUInt(27)
return makeRequest(size)
end
 end

 makeRequest()
end


function express.OnProof(_,ply)

local prefix=ply&&ply:SteamID64().. "-"||""
local hash=prefix .. net.ReadString()


local cb=express._awaitingProof[hash]
if!cb then return end

 ProtectedCall(cb,ply)
express._awaitingProof[hash]=nil
end


function express.HTTP(tbl)
return(express.HTTP_Override||_G.HTTP)(tbl)
end


net.Receive("express",express.OnMessage)
net.Receive("express_proof",express.OnProof)

include("sh_helpers.lua")




do
 include("cl_init.lua")
end

do
 local loaded=false
 local function alertLoad()
loaded=true
 hook.Run("ExpressLoaded")
end


 hook.Add("CreateTeams","ExpressLoaded",alertLoad)


hook.Add("Think","ExpressLoadedBackup",function()
hook.Remove("Think","ExpressLoadedBackup")
if loaded then return end

 alertLoad()
end)
end
