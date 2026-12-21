-- oink.industries
-- lua source: lua/mediaplayer/players/base/net.lua
















local net=net
local CeilPower2=MediaPlayerUtils.CeilPower2

local EOT="\4"

MEDIAPLAYER.net={}
local mpnet=MEDIAPLAYER.net

function mpnet.ReadDuration()
return net.ReadUInt(16)
end

function mpnet.WriteDuration(seconds)
net.WriteUInt(seconds,16)
end

function mpnet.ReadMedia()
local uid=net.ReadString()

if uid==EOT then
 return nil
 end

 local url=net.ReadString()
local metadata=net.ReadTable()
local ownerName=net.ReadString()
local ownerSteamId=net.ReadString()


if!url||url==""||#url>2048 then
 ErrorNoHalt("MediaPlayer: Invalid URL received from network\n")
return nil
 end


 local media=MediaPlayer.GetMediaForUrl(url,true)

if!media then
 ErrorNoHalt("MediaPlayer: Failed to create media for URL: ".. url .. "\n")
return nil
 end


 if!media.UniqueID||!media.Url then
 ErrorNoHalt("MediaPlayer: Invalid media object created for URL: ".. url .. "\n")
return nil
 end


 media._id=uid

 media:SetMetadata(metadata,true)
media._OwnerName=ownerName||"Unknown"
media._OwnerSteamID=ownerSteamId||""

return media
end

function mpnet.WriteMedia(media)
if media then
 net.WriteString(media:UniqueID())
net.WriteString(media:Url())
net.WriteTable(media._metadata||{})
net.WriteString(media:OwnerName())
net.WriteString(media:OwnerSteamID())
else
 net.WriteString(EOT)
end
end

local StateBits=CeilPower2(NUM_MP_STATE)/ 2

function mpnet.ReadPlayerState()
return net.ReadUInt(StateBits)
end

function mpnet.WritePlayerState(state)
net.WriteUInt(state,StateBits)
end




local TIME_OFFSET_THRESHOLD=2




local function correctTime(time,serverTime)
local curTime=RealTime()
local diffTime=os.difftime(serverTime,curTime)

if math.abs(diffTime)>TIME_OFFSET_THRESHOLD then
 return time - diffTime
 else
 return time
 end
end

function mpnet.ReadTime()
local time=net.ReadInt(32)
local sync=net.ReadBit()==1

 if sync then
 local serverTime=net.ReadInt(32)
return correctTime(time,serverTime)
else
 return time
 end
end







function mpnet.WriteTime(time,sync)
if sync==nil then sync=true end
 sync=tobool(sync)

net.WriteInt(time,32)
net.WriteBit(sync)

if sync then


 net.WriteInt(RealTime(),32)
end
end




function mpnet.ReadVote()
return net.ReadInt(9)
end




function mpnet.WriteVote(value)
net.WriteInt(value,9)
end
