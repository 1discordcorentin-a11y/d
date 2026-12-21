-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/ulx/modules/sh/sh_pointshop.lua
function ulx.balance(calling_ply,target_ply)
calling_ply:ChatPrint("Баланс ".. target_ply:Nick().. ": ".. target_ply:GetPoints().. " поинта(ов)")
end

local balance=ulx.command("ClassicBox","ulx balance",ulx.balance,"!balance")
balance:addParam{type=ULib.cmds.PlayerArg,ULib.cmds.ignoreCanTarget}
balance:defaultAccess(ULib.ACCESS_ALL)
balance:help("Узнать баланс игрока(ов)")

function ulx.sendpoints(calling_ply,target_ply,points)
if!calling_ply:SendPoints(target_ply,points)then
 calling_ply:ChatPrint("У вас недостаточно поинтов, чтобы отправить их ".. target_ply:Nick())
else
 calling_ply:ChatPrint("Вы успешно отправили поинты ".. target_ply:Nick())
target_ply:ChatPrint(calling_ply:Nick().. " отправил вам ".. points .. " поинтов")
ulx.logSpawn(string.format("%s<%s> sent %i points to %s<%s>",calling_ply:Nick(),calling_ply:SteamID(),points,target_ply:Nick(),target_ply:SteamID()))
end
end

local sendpoints=ulx.command("ClassicBox","ulx sendpoints",ulx.sendpoints,"!sendpoints")
sendpoints:addParam{type=ULib.cmds.PlayerArg,target="!^",ULib.cmds.ignoreCanTarget}
sendpoints:addParam{type=ULib.cmds.NumArg,min=1,default=1,hint="Кол-во поинтов",ULib.cmds.round}
sendpoints:defaultAccess(ULib.ACCESS_ALL)
sendpoints:help("Отправить поинты игроку")

function ulx.sendpointsid(calling_ply,steamid,points)
steamid=steamid:upper()

if!ULib.isValidSteamID(steamid)then
 ULib.tsayError(calling_ply,"Invalid steamid.")
return
 end

 local target_ply=player.GetBySteamID(steamid)

if target_ply then
 if target_ply~=calling_ply then
 ulx.sendpoints(calling_ply,target_ply,points)
end

 return
 end

 if points>calling_ply:GetPoints()then calling_ply:ChatPrint("У вас недостаточно поинтов, чтобы отправить их ".. steamid)return end
 points=math.floor(math.max(points,0))

calling_ply:RemovePoints(points)
balancesystem.AddPoints(util.SteamIDTo64(steamid),points,true)

calling_ply:ChatPrint("Вы успешно отправили поинты ".. steamid)
ulx.logSpawn(string.format("%s<%s> sent %i points to %s",calling_ply:Nick(),calling_ply:SteamID(),points,steamid))
end

local sendpointsid=ulx.command("ClassicBox","ulx sendpointsid",ulx.sendpointsid,"!sendpointsid")
sendpointsid:addParam{type=ULib.cmds.StringArg,hint="steamid"}
sendpointsid:addParam{type=ULib.cmds.NumArg,min=1,default=1,hint="Кол-во поинтов",ULib.cmds.round}
sendpointsid:defaultAccess(ULib.ACCESS_ALL)
sendpointsid:help("Отправить поинты игроку (оффлайн)")





function ulx.coinflip(calling_ply,target_ply,points)
local amount=calling_ply.CoinflipPlayers&&calling_ply.CoinflipPlayers[target_ply]

if amount==points then
 calling_ply.CoinflipPlayers[target_ply]=nil
 timer.Remove("CoinflipRequest".. target_ply:UserID().. "_".. calling_ply:UserID())

if amount>calling_ply:GetPoints()||amount>target_ply:GetPoints()then
 calling_ply:ChatPrint("У вас или у вашего оппонента недостаточно поинтов для подброса монетки")
target_ply:ChatPrint("У вас или у вашего оппонента недостаточно поинтов для подброса монетки")
return
 end

 local caller_won=math.random(1,2)==1
 local winner=caller_won&&calling_ply||target_ply
 local loser=caller_won&&target_ply||calling_ply

 loser:RemovePoints(amount)
winner:AddPoints(amount)
hook.Run("PointShop_SendPoints",loser,winner,amount)

loser:ChatPrint("Вы проиграли ".. amount .. " поинтов")
winner:ChatPrint("Вы выиграли ".. amount .. " поинтов")

return
 end

 if target_ply.CoinflipPlayers&&target_ply.CoinflipPlayers[calling_ply]then calling_ply:ChatPrint("Вы уже отправили запрос на подброс монетки этому игроку")return end
 if points>calling_ply:GetPoints()||points>target_ply:GetPoints()then calling_ply:ChatPrint("У вас или у вашего оппонента недостаточно поинтов для подброса монетки")return end

 if calling_ply.CoinflipPlayers then
 calling_ply.CoinflipPlayers[target_ply]=nil
 timer.Remove("CoinflipRequest".. target_ply:UserID().. "_".. calling_ply:UserID())
end

 target_ply.CoinflipPlayers=target_ply.CoinflipPlayers||{}
target_ply.CoinflipPlayers[calling_ply]=points

 timer.Create("CoinflipRequest".. calling_ply:UserID().. "_".. target_ply:UserID(),30,1,function()
if target_ply:IsValid()&&target_ply.CoinflipPlayers[calling_ply]then
 target_ply.CoinflipPlayers[calling_ply]=nil

 if calling_ply:IsValid()then
 calling_ply:ChatPrint(target_ply:Nick().. " проигнорировал ваш запрос на подброс монетки")
end
 end
 end)

net.Start("PointShop_Request")
net.WriteString(calling_ply:Nick())
net.WriteString(calling_ply:SteamID())
net.WriteUInt(points,32)
net.WriteBool(true)
net.Send(target_ply)

calling_ply:ChatPrint("Вы отправили запрос на подброс монетки ".. target_ply:Nick())
end

local coinflip=ulx.command("ClassicBox","ulx coinflip",ulx.coinflip,"!coinflip")
coinflip:addParam{type=ULib.cmds.PlayerArg,target="!^",ULib.cmds.ignoreCanTarget}
coinflip:addParam{type=ULib.cmds.NumArg,min=1,default=1,hint="Кол-во поинтов",ULib.cmds.round}
coinflip:defaultAccess(ULib.ACCESS_ALL)
coinflip:help("Предлагает игроку подбросить монетку")

function ulx.requestpoints(calling_ply,target_ply,points)
target_ply:RequestPoints(calling_ply,points)
calling_ply:ChatPrint("Запрос отправлен")
end

local requestpoints=ulx.command("ClassicBox","ulx requestpoints",ulx.requestpoints,"!requestpoints")
requestpoints:addParam{type=ULib.cmds.PlayerArg,target="!^",ULib.cmds.ignoreCanTarget}
requestpoints:addParam{type=ULib.cmds.NumArg,min=1,default=1,hint="Кол-во поинтов",ULib.cmds.round}
requestpoints:defaultAccess(ULib.ACCESS_ALL)
requestpoints:help("Запросить поинты у игрока")

function ulx.setpoints(calling_ply,target_ply,points)
target_ply:SetPoints(points)
ulx.fancyLogAdmin(calling_ply,"#A set #i points for #T",points,target_ply)
end

local setpoints=ulx.command("ClassicBox","ulx setpoints",ulx.setpoints,"!setpoints")
setpoints:addParam{type=ULib.cmds.PlayerArg}
setpoints:addParam{type=ULib.cmds.NumArg,default=0,hint="Кол-во поинтов",ULib.cmds.round}
setpoints:defaultAccess(ULib.ACCESS_SUPERADMIN)
setpoints:help("Установить поинты игроку")

function ulx.setpointsid(calling_ply,steamid,points)
steamid=steamid:upper()

if!ULib.isValidSteamID(steamid)then
 ULib.tsayError(calling_ply,"Invalid steamid.")
return
 end

 balancesystem.SetPoints(util.SteamIDTo64(steamid),points)
ulx.fancyLogAdmin(calling_ply,"#A set #i points for #s",points,steamid)
end

local setpointsid=ulx.command("ClassicBox","ulx setpointsid",ulx.setpointsid,"!setpointsid")
setpointsid:addParam{type=ULib.cmds.StringArg,hint="steamid"}
setpointsid:addParam{type=ULib.cmds.NumArg,default=0,hint="Кол-во поинтов",ULib.cmds.round}
setpointsid:defaultAccess(ULib.ACCESS_SUPERADMIN)
setpointsid:help("Установить поинты игроку (оффлайн)")

function ulx.wipeplayerid(calling_ply,steamid)
steamid=steamid:upper()

if!ULib.isValidSteamID(steamid)then
 ULib.tsayError(calling_ply,"Invalid steamid.")
return
 end

 local steamid64=util.SteamIDTo64(steamid)
balancesystem.SetPoints(steamid64,0)

for id,item in pairs(balancesystem.GetItems())do
 balancesystem.RemoveItem(steamid64,id)
end

 ulx.fancyLogAdmin(calling_ply,"#A reset points and items for #s",steamid)
end

local wipeplayerid=ulx.command("ClassicBox","ulx wipeplayerid",ulx.wipeplayerid,"!wipeplayerid")
wipeplayerid:addParam{type=ULib.cmds.StringArg,hint="steamid"}
wipeplayerid:defaultAccess(ULib.ACCESS_SUPERADMIN)
wipeplayerid:help("Сбрасывает поинты и предметы игрока")
