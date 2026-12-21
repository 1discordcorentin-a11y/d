-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/player_extension.lua

local meta=FindMetaTable("Player")


if!meta then return end





function meta:CheckLimit(str)


if game.SinglePlayer()then return true end

 local c=cvars.Number("sbox_max".. str,0)
local count=self:GetCount(str)

local ret=hook.Run("PlayerCheckLimit",self,str,count,c)
if ret!=nil then

 return ret
 end

 if c<0 then return true end

 if count>c - 1 then

 return false
 end

 return true

end

local function CleanInvalidEntities(uid)
if!g_SBoxObjects[ uid]then return end

 for countType,entities in pairs(g_SBoxObjects[ uid])do
 for k,v in pairs(entities)do
 if!IsValid(v)then entities[ k]=nil end
 end


 if!next(entities)then g_SBoxObjects[ uid][ countType]=nil end
 end

 if!next(g_SBoxObjects[ uid])then g_SBoxObjects[ uid]=nil end
end

local function QueueUpdateCleanup(uid,countType)
timer.Create("SBoxCountUpdate_".. countType .. "_".. uid,0,1,function()
CleanInvalidEntities(uid)
end)
end

local function QueueUpdateCounts(ply,countType)



local key=ply:UniqueID()
timer.Create("SBoxCountUpdate_".. countType .. "_".. key,0,1,function()
if IsValid(ply)then ply:GetCount(countType)else CleanInvalidEntities(key)end
 end)
end

function meta:GetCount(str,minus)

do
 return self:GetNWInt("Count.".. str,0)
end
































end

function meta:AddCount(str,ent)
























end

function meta:GetTool(mode)

local wep=self:GetWeapon("gmod_tool")
if!IsValid(wep)||!wep.GetToolObject then return nil end

 local tool=wep:GetToolObject(mode)
if!tool then return nil end

 return tool

end
