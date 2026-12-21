-- oink.industries
-- lua source: addons/ulx/lua/ulx/cl_lib.lua
ulx.common_kick_reasons=ulx.common_kick_reasons||{}
function ulx.populateKickReasons(reasons)
table.Empty(ulx.common_kick_reasons)
table.Merge(ulx.common_kick_reasons,reasons)
end

ulx.maps=ulx.maps||{}
function ulx.populateClMaps(maps)
table.Empty(ulx.maps)
table.Merge(ulx.maps,maps)
end

ulx.gamemodes=ulx.gamemodes||{}
function ulx.populateClGamemodes(gamemodes)
table.Empty(ulx.gamemodes)
table.Merge(ulx.gamemodes,gamemodes)
end

ulx.votemaps=ulx.votemaps||{}
function ulx.populateClVotemaps(votemaps)
table.Empty(ulx.votemaps)
table.Merge(ulx.votemaps,votemaps)
end

function ulx.soundComplete(ply,args)
local targs=string.Trim(args)
local soundList={}

local relpath=targs:GetPathFromFilename()
local sounds=file.Find("sound/".. relpath .. "*","GAME")
for _,sound in ipairs(sounds)do
 if targs:len()==0||(relpath .. sound):sub(1,targs:len())==targs then
 table.insert(soundList,relpath .. sound)
end
 end

 return soundList
end

function ulx.blindUser(bool,amt)
if bool then
 local function blind()
draw.RoundedBox(0,0,0,ScrW(),ScrH(),Color(255,255,255,amt))
end
 hook.Add("HUDPaint","ulx_blind",blind)
else
 hook.Remove("HUDPaint","ulx_blind")
end
end



net.Receive("ulx_blind",function(ln)
local bool=net.ReadBool()
local amt=net.ReadInt(16)
ulx.blindUser(bool,amt)
end)

local curVote

local function optionsDraw()
if!curVote then return end

 local title=curVote.title
 local options=curVote.options
 local endtime=curVote.endtime

 if CurTime()>endtime then return end

 surface.SetFont("Default")
local w,h=surface.GetTextSize(title)
w=math.max(200,w)
local totalh=h*12+20
 draw.RoundedBox(8,10,ScrH()*0.4 - 10,w+20,totalh,Color(44,44,44,200))

optiontxt=""
for i=1,10 do
 if options[ i]&&options[ i]~=""then
 optiontxt=optiontxt .. math.modf(i,10).. ". ".. options[ i]
end
 optiontxt=optiontxt .. "\n"
end
 draw.DrawText(title .. "\n\n".. optiontxt,"Default",20,ScrH()*0.4,Color(255,255,255,255),TEXT_ALIGN_LEFT)
end


net.Receive("ulx_vote",function(ln)
local title=net.ReadString()
local timeout=net.ReadInt(16)
local options=net.ReadTable()

local function callback(id)
if id==0 then id=10 end

 if!options[ id]then
 return
 end

 RunConsoleCommand("ulx_vote",id)
curVote=nil
 return true
 end
 LocalPlayer():AddPlayerOption(title,timeout,callback,optionsDraw)

curVote={title=title,options=options,endtime=CurTime()+timeout}

end)



language.Add("Undone_ulx_ent","Undone ulx ent command")
