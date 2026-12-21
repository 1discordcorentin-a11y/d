-- oink.industries
-- lua source: addons/map_vote/lua/mapvote/shared/modules/netmiddleware.lua
MapVote.Net=MapVote.Net||{}

function MapVote.newRateLimitBucket(capacity,rate)
local bucket={
capacity=capacity,
rate=rate,
tokens=capacity,
last=SysTime()
}

function bucket:consume(amount)
local now=SysTime()
local delta=now - self.last

 self.last=now
 self.tokens=math.min(self.tokens+delta*self.rate,self.capacity)

if self.tokens<amount then
 return false
 end

 self.tokens=self.tokens - amount
 return true
 end

 return bucket
end

function MapVote.Net.receiveWithMiddleware(name,cb,...)
for _,v in pairs({...})do
 cb=v(cb)
end

 net.Receive(name,cb)
end

MapVote.Net._rateLimitBuckets=MapVote.Net._rateLimitBuckets||{}

function MapVote.Net.rateLimit(name,capacity,rate)
return function(cb)
return function(n,ply)
if!IsValid(ply)then return end

 local identifier=ply:SteamID().. name
 local bucket=MapVote.Net._rateLimitBuckets[identifier]
if!bucket then
 bucket=MapVote.newRateLimitBucket(capacity,rate)
MapVote.Net._rateLimitBuckets[identifier]=bucket
 ply:CallOnRemove(identifier .. "_cleanup",function()
MapVote.Net._rateLimitBuckets[identifier]=nil
 end)
end

 if!bucket:consume(1)then


 return
 end
 cb(n,ply)
end
 end
end

function MapVote.Net.requirePermission(perm)
return function(cb)
return function(n,ply)
if!CAMI then
 if!ply:IsSuperAdmin()then return end
 return cb(n,ply)
end

 CAMI.PlayerHasAccess(ply,perm,function(b)
if!b then return end
 cb(n,ply)
end)
end
 end
end
