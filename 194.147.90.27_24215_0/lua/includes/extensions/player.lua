-- oink.industries
-- lua source: lua/includes/extensions/player.lua

local meta=FindMetaTable("Player")
local entity=FindMetaTable("Entity")


if!meta then return end




function meta:__index(key)




local val=meta[key]
if val~=nil then return val end




 local entval=entity[key]
if entval~=nil then return entval end




 local tab=entity.GetTable(self)
if tab then
 return tab[ key]
end

 return nil

end

if!sql.TableExists("playerpdata")then

 sql.Query("CREATE TABLE IF NOT EXISTS playerpdata ( infoid TEXT NOT NULL PRIMARY KEY, value TEXT );")

end






function meta:DebugInfo()

Msg("Name: ".. self:Name().. "\n")
Msg("Pos: ".. tostring(self:GetPos()).. "\n")

end


meta.GetName=meta.Nick
meta.Name=meta.Nick





 do

 local SendConCommand=meta.ConCommand
 local CommandList=nil

 function meta:ConCommand(command,bSkipQueue)

if bSkipQueue||IsConCommandBlocked(command)then
 SendConCommand(self,command)
else
 CommandList=CommandList||{}
table.insert(CommandList,command)
end

 end

 local function SendQueuedConsoleCommands()

if!CommandList then return end

 local BytesSent=0

 for k,v in pairs(CommandList)do

 SendConCommand(LocalPlayer(),v)
CommandList[ k]=nil


 BytesSent=BytesSent+v:len()
if BytesSent>128 then
 break
 end

 end


 if table.IsEmpty(CommandList)then

 CommandList=nil

 end

 end

 hook.Add("Tick","SendQueuedConsoleCommands",SendQueuedConsoleCommands)

end





function meta:GetPData(name,default)


local key=Format("%s[%s]",self:SteamID64(),name)
local val=sql.QueryValue("SELECT value FROM playerpdata WHERE infoid = ".. SQLStr(key).. " LIMIT 1")
if val==nil then


 local oldkey=Format("%s[%s]",self:UniqueID(),name)
val=sql.QueryValue("SELECT value FROM playerpdata WHERE infoid = ".. SQLStr(oldkey).. " LIMIT 1")
if val==nil then return default end

 end

 return val

end





function meta:SetPData(name,value)


local oldkey=Format("%s[%s]",self:UniqueID(),name)
sql.Query("DELETE FROM playerpdata WHERE infoid = ".. SQLStr(oldkey))

local key=Format("%s[%s]",self:SteamID64(),name)
return sql.Query("REPLACE INTO playerpdata ( infoid, value ) VALUES ( ".. SQLStr(key).. ", ".. SQLStr(value).. " )")~=false

end





function meta:RemovePData(name)


local oldkey=Format("%s[%s]",self:UniqueID(),name)
local removed=sql.Query("DELETE FROM playerpdata WHERE infoid = ".. SQLStr(oldkey))~=false


 local key=Format("%s[%s]",self:SteamID64(),name)
local removed2=sql.Query("DELETE FROM playerpdata WHERE infoid = ".. SQLStr(key))~=false

 return removed||removed2

end




function meta:SwitchToDefaultWeapon()

local weapon=self:GetInfo("cl_defaultweapon")

if self:HasWeapon(weapon)then
 self:SelectWeapon(weapon)
end

end




function meta:AllowFlashlight(bAble)self.m_bFlashlight=bAble end
function meta:CanUseFlashlight()return self.m_bFlashlight==true end



function meta:SetupHands(spec_ply)

local oldhands=self:GetHands()
if IsValid(oldhands)then
 oldhands:Remove()
end

 local hands=ents.Create("gmod_hands")
if IsValid(hands)then
 hands:DoSetup(self,spec_ply)
hands:Spawn()
end

end















































function meta:IsFrozen()

return self:IsFlagSet(FL_FROZEN)

end





function meta:HasGodMode()

return self:IsFlagSet(FL_GODMODE)

end


function player.GetByAccountID(ID)
for _,pl in player.Iterator()do
 if pl:AccountID()==ID then
 return pl
 end
 end

 return false
end

function player.GetByUniqueID(ID)
for _,pl in player.Iterator()do
 if pl:UniqueID()==ID then
 return pl
 end
 end

 return false
end

function player.GetBySteamID(ID)
ID=string.upper(ID)

for _,pl in player.Iterator()do
 if pl:SteamID()==ID then
 return pl
 end
 end

 return false
end

function player.GetBySteamID64(ID)
for _,pl in player.Iterator()do
 if pl:SteamID64()==ID then
 return pl
 end
 end

 return false
end
