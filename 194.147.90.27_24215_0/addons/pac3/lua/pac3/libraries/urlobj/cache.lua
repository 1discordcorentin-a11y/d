-- oink.industries
-- lua source: addons/pac3/lua/pac3/libraries/urlobj/cache.lua
local crypto=include("pac3/libraries/urlobj/crypto.lua")

local CACHE={}

local function CreateCache(cacheId)
local cache={}
setmetatable(cache,{__index=CACHE})

cache:Initialize(cacheId)

return cache
end

function CACHE:Initialize(cacheId)
self.Version=3

 self.Path="pac3_cache/".. string.lower(cacheId)

file.CreateDir(self.Path)
end

function CACHE:AddItem(itemId,data)
local hash=self:GetItemIdHash(itemId)
local path=self.Path .. "/".. hash .. ".txt"
local key=self:GetItemIdEncryptionKey(itemId)


local f=file.Open(path,"wb","DATA")
if!f then return end
 f:WriteLong(self.Version)


local compressedItemId=util.Compress(itemId)
local entryItemId=crypto.EncryptString(compressedItemId,key)
f:WriteLong(#entryItemId)
f:Write(entryItemId,#entryItemId)


local compressedData=util.Compress(data)
data=crypto.EncryptString(compressedData,key)
f:WriteLong(#data)
f:Write(data,#data)

f:Close()
end

function CACHE:Clear()
for _,fileName in ipairs(file.Find(self.Path .. "/*","DATA"))do
 file.Delete(self.Path .. "/".. fileName)
end
end

function CACHE:ClearBefore(time)
for _,fileName in ipairs(file.Find(self.Path .. "/*","DATA"))do
 if file.Time(self.Path .. "/".. fileName,"DATA")<time then
 file.Delete(self.Path .. "/".. fileName)
end
 end
end

function CACHE:ContainsItem(itemId)
return self:GetItem(itemId)~=nil
end

function CACHE:GetItem(itemId)
local hash=self:GetItemIdHash(itemId)
local path=self.Path .. "/".. hash .. ".txt"

if!file.Exists(path,"DATA")then return nil end

 local f=file.Open(path,"rb","DATA")
if!f then return nil end

 local key=self:GetItemIdEncryptionKey(itemId)


local version=f:ReadLong()
if version~=self.Version then
 f:Close()
return nil
 end


 local entryItemIdLength=f:ReadLong()
local entryItemId=crypto.DecryptString(f:Read(entryItemIdLength),key)
entryItemId=util.Decompress(entryItemId)

if itemId~=entryItemId then
 f:Close()
return nil
 end


 local dataLength=f:ReadLong()
local data=f:Read(dataLength,key)

f:Close()

data=crypto.DecryptString(data,key)
data=util.Decompress(data)

return data
end

function CACHE:GetItemIdEncryptionKey(itemId)
return crypto.GenerateKey(string.reverse(itemId))
end

function CACHE:GetItemIdHash(itemId)
return string.format("%08x",tonumber(util.CRC(itemId)))
end

return CreateCache
