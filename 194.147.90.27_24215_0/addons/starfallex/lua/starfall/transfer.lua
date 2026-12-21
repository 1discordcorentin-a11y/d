-- oink.industries
-- lua source: addons/starfallex/lua/starfall/transfer.lua

local IsValid=FindMetaTable("Entity").IsValid
local IsWorld=FindMetaTable("Entity").IsWorld

function net.WriteReliableEntity(ent)
net.WriteUInt(ent:EntIndex(),16)
net.WriteUInt(ent:GetCreationID(),32)
end

function net.ReadReliableEntity(cb)
SF.WaitForEntity:add(net.ReadUInt(16),net.ReadUInt(32),cb)
end


function net.ReadStarfall(ply,callback)
local sfdata={}

local setup=SF.WaitForAllArgs(3,function(proc,owner,files)
if isentity(proc)then sfdata.proc=proc end
 if isentity(owner)then sfdata.owner=owner end
 if istable(files)then sfdata.files=files end

 if!proc then callback(false,sfdata,"Invalid starfall processor entity")return end
 if!owner then callback(false,sfdata,"Invalid starfall owner entity")return end
 if!files then callback(false,sfdata,"Error transferring files")return end
 callback(true,sfdata)
end)

do
 if net.ReadBool()then
 net.ReadReliableEntity(function(proc)setup(proc||false,nil,nil)end)
else
 setup(true,nil,nil)
end
 if net.ReadBool()then
 net.ReadReliableEntity(function(owner)setup(nil,owner||false,nil)end)
else
 setup(nil,true,nil)
end


 end
 sfdata.superuser=net.ReadBool()
sfdata.mainfile=net.ReadString()

net.ReadStream(ply,function(data)
if data==nil then setup(nil,nil,false)return end
 local ok,files=pcall(SF.DecompressFiles,data)
if!ok then setup(nil,nil,false)return end
 setup(nil,nil,files)
end)
end

function net.WriteStarfall(sfdata,callback,recipients)
if#sfdata.mainfile>255 then error("Main file name too large: "..#sfdata.mainfile .. " (max is 255)")end














 net.WriteBool(sfdata.superuser==true)
net.WriteString(sfdata.mainfile)

if sfdata.compressed then
 return net.WriteStream(sfdata.compressed,callback,true,recipients)
else
 local data=SF.CompressFiles(sfdata.files)
return net.WriteStream(data,callback,true,recipients)
end
end

function SF.CompressFiles(files)
local header=SF.StringStream()
header:writeInt32(0)
header:writeInt32(table.Count(files))
local filecodes={""}
for filename,code in pairs(files)do
 if#filename>255 then error("File name too large: "..#filename .. " (max is 255)")end
 header:writeInt32(#filename)
header:write(filename)
header:writeInt32(#code)
filecodes[#filecodes+1]=code
 end
 filecodes[1]=header:getString()
filecodes=table.concat(filecodes)
if#filecodes>64000000 then error("Too much file data!")end
 return util.Compress(filecodes)
end


function SF.DecompressFiles(data)
if data==""then return{}end
 data=util.Decompress(data,64000000)
if!data||#data<8 then error("Error decompressing starfall data!")end
 local buff=SF.StringStream(data,5)
local headers={}
for i=1,buff:readUInt32()do
 headers[#headers+1]={name=buff:read(buff:readUInt32()),size=buff:readUInt32()}
end
 local files={}
for k,v in ipairs(headers)do
 files[v.name]=buff:read(v.size)
end
 return files
end





















































































































do


 function SF.SendStarfall(msg,sfdata,callback)
net.Start(msg)
local ok,err=pcall(net.WriteStarfall,sfdata,callback)
if ok then net.SendToServer()else net.Abort()return err end
 end




 function SF.PushStarfall(sf,sfdata)
net.Start("starfall_upload_push")
net.WriteEntity(sf)
local ok,err=pcall(net.WriteStarfall,sfdata)
if ok then net.SendToServer()else net.Abort()return err end
 end


 function SF.SendError(chip,message,traceback)
local owner,is_blocked=chip.owner,false
 if IsValid(owner)then
 is_blocked=SF.BlockedUsers:contains(owner:SteamID())
end
 net.Start("starfall_error")
net.WriteUInt(chip:EntIndex(),16)
net.WriteString(string.sub(message,1,1024))
net.WriteString(string.sub(traceback,1,1024))
net.WriteBool(GetConVarNumber("sf_timebuffer_cl")>0&&!is_blocked)
net.SendToServer()
end

 net.Receive("starfall_error",function()
local chip,owner,client,mainfile,message,traceback,should_notify
 local callback=4

 local function doError()
callback=callback - 1
 if callback>0 then return end
 if chip&&owner&&client then
 hook.Run("StarfallError",chip,owner,client,mainfile,message,traceback,should_notify)
end
 end

 net.ReadReliableEntity(function(e)chip=e doError()end)
net.ReadReliableEntity(function(e)owner=e doError()end)
mainfile=net.ReadString()
message=net.ReadString()
traceback=net.ReadString()
net.ReadReliableEntity(function(e)client=e doError()end)
should_notify=net.ReadBool()
doError()
end)

net.Receive("starfall_upload",function()
local mainfile=net.ReadString()
if#mainfile==0 then mainfile=nil end
 SF.Editor.BuildIncludesTable(mainfile,
function(files,mainfile)
local err=SF.SendStarfall("starfall_upload",{files=files,mainfile=mainfile})
if err then
 SF.AddNotify(LocalPlayer(),"Failed to upload starfall: ".. err,"ERROR",7,"ERROR1")
end
 end,
function(err)
SF.SendStarfall("starfall_upload",{files={},mainfile=""})
SF.AddNotify(LocalPlayer(),err,"ERROR",7,"ERROR1")
end
)
end)
end
