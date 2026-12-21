-- oink.industries
-- lua source: lua/autorun/sh_gpaint.lua
GPaint=GPaint||{}

do

 GPaint.RT_SIZE=512
end


GPaint.MAX_STROKES=15


GPaint.COMMAND_SIZE=4


GPaint.MAX_WHITELIST_SIZE=4096


GPaint.SUBSCRIBE=0
GPaint.UNSUBSCRIBE=1
GPaint.CLEAR=2
GPaint.PEN_STROKES=3
GPaint.REQUEST_DATA=4
GPaint.SET_LOADING=5
GPaint.UPDATE_WHITELIST=6

CreateConVar(
"gpaint_max_render_distance",
"3000",
bit.bor(FCVAR_ARCHIVE,FCVAR_REPLICATED),
"How close players need to be to render screens.",
300,9999
)

function GPaint.PrintF(str,...)
MsgC(SERVER&&Color(0,0,255)||Color(182,0,206),"[GPaint] ",
Color(255,255,255),string.format(str,...),"\n")
end

function GPaint.IsGPaintScreen(ent)
return IsValid(ent)&&(ent:GetClass()=="ent_gpaint_base"||ent.Base=="ent_gpaint_base")
end

function GPaint.StartCommand(id,ent)
net.Start("gpaint.command",false)
net.WriteEntity(ent)
net.WriteUInt(id,GPaint.COMMAND_SIZE)
end

local WriteUInt=net.WriteUInt

function GPaint.WriteStrokes(strokes)
local count=math.min(#strokes,GPaint.MAX_STROKES)

WriteUInt(count,5)

for i=1,count do
 local s=strokes[i]


WriteUInt(s[1],10)
WriteUInt(s[2],10)


WriteUInt(s[3],10)
WriteUInt(s[4],10)


WriteUInt(s[5],8)


WriteUInt(s[6],8)
WriteUInt(s[7],8)
WriteUInt(s[8],8)
end
end

local ReadUInt=net.ReadUInt

function GPaint.ReadStrokes()
local count=math.min(ReadUInt(5),GPaint.MAX_STROKES)
if count<1 then return{}end

 local strokes={}

for i=1,count do
 strokes[i]={

ReadUInt(10),
ReadUInt(10),


ReadUInt(10),
ReadUInt(10),


ReadUInt(8),


ReadUInt(8),
ReadUInt(8),
ReadUInt(8)
}
end

 return strokes
end

function GPaint.WriteWhitelist(whitelist)

local data={}

for id,_ in pairs(whitelist)do
 data[#data+1]=id
 end

 data=util.Compress(util.TableToJSON(data))

WriteUInt(#data,16)
net.WriteData(data,#data)
end

function GPaint.ReadWhitelist(output)
local len=ReadUInt(16)

if len>GPaint.MAX_WHITELIST_SIZE then
 GPaint.PrintF("Tried to read whitelist data that was too big! (%d/%d)",len,GPaint.MAX_WHITELIST_SIZE)
return
 end

 local data=net.ReadData(len)

data=util.Decompress(data)
if!data then return end

 data=util.JSONToTable(data)
if!data then return end

 table.Empty(output)


for _,id in ipairs(data)do
 if type(id)=="string"then
 output[id]=true
 end
 end
end

















 do
 list.Set("ContentCategoryIcons","GPaint","materials/icon16/paintbrush.png")


include("gpaint/sh_stream.lua")


include("gpaint/cl_main.lua")
include("gpaint/cl_network.lua")
include("gpaint/cl_screen.lua")
include("gpaint/cl_menu.lua")
end
