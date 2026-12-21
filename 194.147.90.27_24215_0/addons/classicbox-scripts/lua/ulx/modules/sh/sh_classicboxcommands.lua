-- oink.industries
-- lua source: addons/classicbox-scripts/lua/ulx/modules/sh/sh_classicboxcommands.lua
































do
 net.Receive("classicbox_eventwin",function()
for i=1,net.ReadUInt(MAX_PLAYER_BITS)do
 local ply=net.ReadPlayer()
if!IsValid(ply)then continue end

 if ply==LocalPlayer()then
 ply:EmitSound("classicevent_win.mp3")
end

 local pos=ply:GetPos()+Vector(0,0,64)
local emmiter=ParticleEmitter(pos)

for i=0,250 do
 local effect=emmiter:Add("effects/spark",pos)
effect:SetAirResistance(100)
effect:SetColor(math.random(10,250),math.random(10,250),math.random(10,250))
effect:SetDieTime(7)
effect:SetEndAlpha(0)
effect:SetStartSize(math.Rand(3,6))
effect:SetEndSize(0)
effect:SetGravity(Vector(0,0,-5))
effect:SetRoll(math.Rand(0,360))
effect:SetRollDelta(math.Rand(-7,7))
effect:SetVelocity(VectorRand(-256,256))
end

 emmiter:Finish()
end
 end)

express.Receive("download_ulxlogs",function(data)
file.CreateDir("classicbox_logs")
file.Write("classicbox_logs/".. data[1],data[2])
end)
end








local stopsound=ulx.command("Fun","ulx stopsound",ulx.stopsound,"!stopsound")
stopsound:defaultAccess(ULib.ACCESS_ADMIN)
stopsound:help("Stops all sounds")








local cleardecals=ulx.command("Fun","ulx cleardecals",ulx.cleardecals,"!cleardecals")
cleardecals:defaultAccess(ULib.ACCESS_ADMIN)
cleardecals:help("Clears all decals")























local checkropes=ulx.command("Utility","ulx checkropes",ulx.checkropes,"!checkropes")
checkropes:defaultAccess(ULib.ACCESS_ALL)
checkropes:help("Checks all ropes")





















local downloadlogs=ulx.command("Utility","ulx downloadlogs",ulx.downloadlogs,"!downloadlogs")
downloadlogs:addParam{type=ULib.cmds.BoolArg,hint="For the whole week?"}
downloadlogs:defaultAccess(ULib.ACCESS_ADMIN)
downloadlogs:help("Downloads logs for the last day or week")
















































local screengrab=ulx.command("Utility","ulx screengrab",ulx.screengrab,"!screengrab")
screengrab:addParam{type=ULib.cmds.PlayerArg}
screengrab:addParam{type=ULib.cmds.NumArg,min=1,max=100,default=50,hint="quality",ULib.cmds.round}
screengrab:defaultAccess(ULib.ACCESS_ADMIN)
screengrab:help("Receives other players' screens")




























local requestgoto=ulx.command("ClassicBox","ulx requestgoto",ulx.requestgoto,"!requestgoto")
requestgoto:addParam{type=ULib.cmds.PlayerArg,target="!^",ULib.cmds.ignoreCanTarget}
requestgoto:defaultAccess(ULib.ACCESS_ALL)
requestgoto:help("Запросить телепортацию к игроку")
















do
 local ignore={}
local active_request

 net.Receive("clasicbox_gotorequest",function()
if active_request then
 return
 end

 local nick=net.ReadString()
local steamid=net.ReadString()

if ignore[steamid]then
 return
 end

 classicbox.Query(
string.format("%s(%s) хочет телепортироваться к вам",nick,steamid),
"Запрос на телепортацию",
"Принять",
function()
RunConsoleCommand("ulx","acceptgoto","$".. steamid)
active_request=nil
 end,
"Игнорировать игрока",
function()
ignore[steamid]=true
 active_request=nil
 end,
"Отказать",
function()
active_request=nil
 end,
{1}
)
end)
end

local acceptgoto=ulx.command("ClassicBox","ulx acceptgoto",ulx.acceptgoto,"!acceptgoto")
acceptgoto:addParam{type=ULib.cmds.PlayerArg,target="!^",ULib.cmds.ignoreCanTarget}
acceptgoto:defaultAccess(ULib.ACCESS_ALL)
acceptgoto:help("Принять запрос на телепортацию")

local function FormatBan(admin,banname,steamid,unban,time,reason)
if unban then
 ulx.fancyLogAdmin(admin,"#A unbanned ".. banname .. " for #s",steamid)
else
 local time_string="for #s"
if time==0 then time_string="permanently"end

 local ban="#A banned ".. banname .. " for #s "
ban=ban .. time_string

 if reason&&#reason>0 then
 ban=ban .. " (#4s)"
end

 ulx.fancyLogAdmin(admin,ban,steamid,time==0&&reason||ULib.secondsToStringTime(time),reason)
end
end












































local pacban=ulx.command("Utility","ulx pacban",ulx.pacban,"!pacban")
pacban:addParam{type=ULib.cmds.StringArg,hint="steamid"}
pacban:addParam{type=ULib.cmds.NumArg,hint="seconds, 0 for perma",ULib.cmds.optional,ULib.cmds.allowTimeString,min=0}
pacban:addParam{type=ULib.cmds.StringArg,hint="reason"}
pacban:addParam{type=ULib.cmds.BoolArg,invisible=true}
pacban:defaultAccess(ULib.ACCESS_ADMIN)
pacban:setOpposite("ulx unpacban",{_,_,_,_,true},"!unpacban")
pacban:help("Blocks PAC3/Outfitter for specific players")

local function CheckBan(ply)
if IsValid(ply)then
 local time=ply:GetCBInt("ULX_ChipBan")

if time==-1 then
 return false,"Вам навсегда заблокирован доступ к чипам"
end

 if time>os.time()then
 return false,"Вам заблокирован доступ к чипам до ".. os.date("%d/%m/%y %X",time)
else




 end
 end
end


















hook.Add("StarfallCanCompile","ULX_ChipBan",function(code,mainfile,ply)
return CheckBan(ply)
end)

































local chipban=ulx.command("Utility","ulx chipban",ulx.chipban,"!chipban")
chipban:addParam{type=ULib.cmds.StringArg,hint="steamid"}
chipban:addParam{type=ULib.cmds.NumArg,hint="seconds, 0 for perma",ULib.cmds.optional,ULib.cmds.allowTimeString,min=0}
chipban:addParam{type=ULib.cmds.StringArg,hint="reason"}
chipban:addParam{type=ULib.cmds.BoolArg,invisible=true}
chipban:defaultAccess(ULib.ACCESS_ADMIN)
chipban:setOpposite("ulx unchipban",{_,_,_,_,true},"!unchipban")
chipban:help("Blocks E2/Starfall for specific players")













local warn=ulx.command("Utility","ulx warn",ulx.warn,"!warn")
warn:addParam{type=ULib.cmds.StringArg,hint="steamid"}
warn:addParam{type=ULib.cmds.StringArg,hint="reason"}
warn:defaultAccess(ULib.ACCESS_ADMIN)
warn:help("Warns the player")





































local eventplayed=ulx.command("Utility","ulx eventplayed",ulx.eventplayed,"!eventplayed")
eventplayed:addParam{type=ULib.cmds.PlayersArg}
eventplayed:addParam{type=ULib.cmds.BoolArg,hint="Winner?"}
eventplayed:defaultAccess(ULib.ACCESS_ADMIN)
eventplayed:help("Marks players as players/winners in an event")


















local cleanupmap=ulx.command("Utility","ulx cleanupmap",ulx.cleanupmap,"!cleanupmap")
cleanupmap:addParam{type=ULib.cmds.NumArg,min=-1,max=300,default=60,hint="timer until cleanup (-1 to cancel)"}
cleanupmap:defaultAccess(ULib.ACCESS_ADMIN)
cleanupmap:help("Cleanup the map with timer")








local restartmap=ulx.command("Utility","ulx restartmap",ulx.restartmap,"!restartmap")
restartmap:addParam{type=ULib.cmds.NumArg,min=30,max=300,default=60,hint="timer until restart"}
restartmap:defaultAccess(ULib.ACCESS_ADMIN)
restartmap:help("Restart the map with timer")








local restartserver=ulx.command("Utility","ulx restartserver",ulx.restartserver,"!restartserver")
restartserver:addParam{type=ULib.cmds.NumArg,min=30,max=300,default=60,hint="timer until restart"}
restartserver:defaultAccess(ULib.ACCESS_ADMIN)
restartserver:help("Fully restarts server by killing its process")


























local freezeprops=ulx.command("Utility","ulx freezeprops",ulx.freezeprops,"!freezeprops")
freezeprops:addParam{type=ULib.cmds.PlayersArg}
freezeprops:addParam{type=ULib.cmds.BoolArg,hint="Ghost entities?"}
freezeprops:defaultAccess(ULib.ACCESS_ADMIN)
freezeprops:help("Freezes the entities of specific players")


























local e2tracker=ulx.command("Utility","ulx e2tracker",ulx.e2tracker,"!e2tracker")
e2tracker:defaultAccess(ULib.ACCESS_ALL)
e2tracker:help("Open E2 tracker menu")







local playerstracker=ulx.command("Utility","ulx playerstracker",ulx.playerstracker,"!playerstracker")
playerstracker:defaultAccess(ULib.ACCESS_ADMIN)
playerstracker:help("Open players tracker menu")































local resetcustomization=ulx.command("Utility","ulx resetcustomization",ulx.resetcustomization,"!resetcustomization")
resetcustomization:addParam{type=ULib.cmds.PlayersArg}
resetcustomization:addParam{type=ULib.cmds.BoolArg,hint="Reset nick?"}
resetcustomization:addParam{type=ULib.cmds.BoolArg,hint="Reset description?"}
resetcustomization:addParam{type=ULib.cmds.BoolArg,hint="Reset background?"}
resetcustomization:defaultAccess(ULib.ACCESS_ADMIN)
resetcustomization:help("Resets custom nicknames, escriptions and backgrounds")







local motd=ulx.command("Menus","ulx motd",ulx.motd,"!motd")
motd:defaultAccess(ULib.ACCESS_ALL)
motd:help("Opens the server motd.")







local wiki=ulx.command("Menus","ulx wiki",ulx.wiki,"!wiki")
wiki:defaultAccess(ULib.ACCESS_ALL)
wiki:help("Opens the server wiki.")







local donate=ulx.command("Menus","ulx donate",ulx.donate,"!donate")
donate:defaultAccess(ULib.ACCESS_ALL)
donate:help("Opens the server support menu.")







local discord=ulx.command("Menus","ulx discord",ulx.discord,"!discord")
discord:defaultAccess(ULib.ACCESS_ALL)
discord:help("Opens the server discord.")







local site=ulx.command("Menus","ulx site",ulx.site,"!site")
site:defaultAccess(ULib.ACCESS_ALL)
site:help("Opens the server site.")















local roll=ulx.command("Chat","ulx roll",ulx.roll,"!roll")
roll:addParam{type=ULib.cmds.NumArg,min=1,max=100,default=100,hint="max",ULib.cmds.round}
roll:defaultAccess(ULib.ACCESS_ALL)
roll:help("Rolls a random number.")
