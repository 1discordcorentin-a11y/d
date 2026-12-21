-- oink.industries
-- lua source: lua/mediaplayer/sh_mediaplayer.lua

























MediaPlayer.Type={}

local setmetatable=setmetatable
local pairs=pairs
local pcall=pcall
local tostring=tostring
local ErrorNoHalt=ErrorNoHalt
local Msg=Msg
local print=print
local next=next
local timer=timer
local table_insert=table.insert

local function setBaseClass(name,tbl)
local classname="mp_".. name

 if MediaPlayer.Type[name]~=nil then
 if MediaPlayer.DEBUG then
 Msg("Media player type '".. name .. "' is already registered. ")
Msg("Clearing baseclass...\n")
end



 local _,BaseClassTable=debug.getupvalue(baseclass.Get,1)
BaseClassTable[classname]=nil
 end

 baseclass.Set(classname,tbl)
end






function MediaPlayer.Register(tbl)

local name=tbl.Name

 if!name then
 ErrorNoHalt("MediaPlayer.Register - Must include name property\n")
debug.Trace()
return
 end

 name=name:lower()
tbl.Name=name
 tbl.__index=tbl


 local base=tbl.Base||"base"
if base&&name~="base"then
 base=base:lower()

if!MediaPlayer.Type[base]then
 ErrorNoHalt("MediaPlayer.Register - Invalid base name: ".. base .. "\n")
debug.Trace()
return
 end

 base=MediaPlayer.Type[base]

setmetatable(tbl,{
__index=base,
__tostring=base.__tostring
})
end


 setBaseClass(name,tbl)


MediaPlayer.Type[name]=tbl

 if MediaPlayer.DEBUG then
 Msg("MediaPlayer.Register\t".. name .. "\n")
end

end

function MediaPlayer.IsValidType(type)
return MediaPlayer.Type[type]~=nil
end


do
 local path="players/"
local players={
"base",
"entity",
"spatial",
"mimic"
}

for _,player in ipairs(players)do
 local clfile=path .. player .. "/cl_init.lua"
local svfile=path .. player .. "/init.lua"

MEDIAPLAYER={}




do
 include(clfile)
end

 MediaPlayer.Register(MEDIAPLAYER)
MEDIAPLAYER=nil
 end
end






MediaPlayer.List=MediaPlayer.List||{}
MediaPlayer._count=MediaPlayer._count||0








function MediaPlayer.Create(id,type)

local PlayerType=MediaPlayer.Type[type]
PlayerType=PlayerType||MediaPlayer.Type.base


 local mp=setmetatable({},{__index=PlayerType})


if id then
 mp.id=id



 else
 mp.id=-1
 end

 mp:Init()


MediaPlayer.List[mp.id]=mp


 StartThinkTimer()

if MediaPlayer.DEBUG then
 print("Created Media Player",mp,mp.Name,type)
end

 return mp
end






function MediaPlayer.Destroy(mp)
MediaPlayer.List[mp.id]=nil


 if next(MediaPlayer.List)==nil then
 StopThinkTimer()
end

 if MediaPlayer.DEBUG then
 print("Destroyed Media Player '".. tostring(mp.id).. "'")
end
end







function MediaPlayer.GetById(id)
local mp=MediaPlayer.List[id]
if mp then
 return mp
 else


 for _,mp in pairs(MediaPlayer.List)do
 if mp:GetId()==id then
 return mp
 end
 end
 end
end






function MediaPlayer.GetAll()
local tbl={}

for _,mp in pairs(MediaPlayer.List)do
 table_insert(tbl,mp)
end

 return tbl
end






function MediaPlayer.GetByObject(obj)
local mp=nil

 if isentity(obj)then
 if obj.IsMediaPlayerEntity then
 mp=obj:GetMediaPlayer()
else


 for _,child in ipairs(obj:GetChildren())do
 if child.IsMediaPlayerEntity then
 mp=child:GetMediaPlayer()
if mp then break end
 end
 end
 end
 elseif istable(obj)&&obj.IsMediaPlayer then
 mp=obj
 elseif isstring(obj)then
 mp=MediaPlayer.GetById(obj)
end

 return mp
end






MediaPlayer.ThinkInterval=0.2

local MAX_RECREATE_ATTEMPTS=3
local RECREATE_COOLDOWN=30

local function RecreateMediaPlayer(mp)
local attempts=mp._recreateAttempts||0
 local lastError=mp._lastRecreateTime||0


 if(RealTime()- lastError)>RECREATE_COOLDOWN then
 attempts=0
 end

 attempts=attempts+1

 if attempts>MAX_RECREATE_ATTEMPTS then
 ErrorNoHalt("MediaPlayer '".. tostring(mp:GetId()).. "' exceeded max recreation attempts, removing.\n")
mp:Remove()
return
 end


 local snapshot,listeners
 local snapshotOk=pcall(function()
snapshot=mp:GetSnapshot()



end)

if!snapshotOk then
 ErrorNoHalt("MediaPlayer '".. tostring(mp:GetId()).. "' failed to snapshot, removing.\n")
mp:Remove()
return
 end

 local mpId=mp:GetId()
local mpType=mp:GetType()
local ent=mp.GetEntity&&mp:GetEntity()

mp:Remove()



local newMp
 if IsValid(ent)then
 ent:InstallMediaPlayer(mpType)
newMp=ent._mp
 else
 newMp=MediaPlayer.Create(mpId,mpType)
end

 if newMp then
 newMp._recreateAttempts=attempts
 newMp._lastRecreateTime=RealTime()

if snapshot then
 local restoreOk,restoreErr=pcall(newMp.RestoreSnapshot,newMp,snapshot)
if!restoreOk then
 ErrorNoHalt("MediaPlayer '".. tostring(mpId).. "' failed to restore snapshot: ".. tostring(restoreErr).. "\n")
end
 end





 ErrorNoHalt("MediaPlayer '".. tostring(mpId).. "' recreated (attempt ".. attempts .. "/".. MAX_RECREATE_ATTEMPTS .. ")\n")
end
end

local function MediaPlayerThink()
local toRecreate=nil

 for id,mp in pairs(MediaPlayer.List)do
 local succ,err=pcall(mp.Think,mp)
if!succ then
 ErrorNoHalt(err .. "\n")
toRecreate=toRecreate||{}
toRecreate[#toRecreate+1]=mp
 end
 end

 if toRecreate then
 for _,mp in ipairs(toRecreate)do
 RecreateMediaPlayer(mp)
end
 end
end

function StartThinkTimer()
if!timer.Exists("MediaPlayerThink")then
 timer.Create("MediaPlayerThink",MediaPlayer.ThinkInterval,0,MediaPlayerThink)
end
end

function StopThinkTimer()
if timer.Exists("MediaPlayerThink")then
 timer.Remove("MediaPlayerThink")
end
end


if next(MediaPlayer.List)~=nil then
 StartThinkTimer()
else
 StopThinkTimer()
end
