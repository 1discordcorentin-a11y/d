-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/balancesystem/client/cl_pointsfunctions.lua

local PLAYER=FindMetaTable("Player")

function PLAYER:GetPoints(amount)
return self:GetCBInt("PointShop_Balance",0)
end


local ignore={}
local active_request

net.Receive("PointShop_Request",function()
if active_request then
 return
 end

 local nick=net.ReadString()
local steamid=net.ReadString()

if ignore[steamid]then
 return
 end

 local amount=net.ReadUInt(32)
local is_coinflip=net.ReadBool()
active_request=true

 classicbox.Query(
string.format(is_coinflip&&"%s(%s) предлагает вам подбросить монетку на %i поинтов"||" %s(%s) запрашивает у вас %i поинтов",nick,steamid,amount),
is_coinflip&&"Подброс монетки"||"Запрос поинтов",
is_coinflip&&"Согласиться"||"Отправить",
function()
RunConsoleCommand("ulx",is_coinflip&&"coinflip"||"sendpoints","$".. steamid,amount)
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
