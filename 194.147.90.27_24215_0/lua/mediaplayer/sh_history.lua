-- oink.industries
-- lua source: lua/mediaplayer/sh_history.lua




















MediaPlayer.History={}





local TableStruct=[[
CREATE TABLE IF NOT EXISTS mediaplayer_history (
	id              INTEGER PRIMARY KEY AUTOINCREMENT,
	mediaid         VARCHAR(48),
	url             VARCHAR(512),
	player_name     VARCHAR(32),
	steamid         VARCHAR(32),
	time            DATETIME DEFAULT CURRENT_TIMESTAMP
)]]





local DefaultResultLimit=100







function MediaPlayer.History:LogRequest(media)
local id=media:UniqueID()
if!id then return end

 local ply=media:GetOwner()
if!IsValid(ply)then return end

 local query=[[
INSERT INTO mediaplayer_history
	(mediaid, url, player_name, steamid)
VALUES (?, ?, ?, ?)]]
local result=sql.QueryTyped(
query,
id,
media:Url(),
ply:Nick(),
ply:SteamID64()||"-1"
)

if MediaPlayer.DEBUG then
 print("MediaPlayer.History.LogRequest")
print(query)
if istable(result)then
 PrintTable(result)
else
 print(result)
end
 end

 if result==false then
 ErrorNoHalt("MediaPlayer.History.LogRequest: SQL error: ".. tostring(sql.LastError()).. "\n")
end

 return result
end

function MediaPlayer.History:GetRequestsByPlayer(ply,limit)
if!isnumber(limit)then
 limit=DefaultResultLimit
 else
 limit=math.floor(limit)
end

 local query=[[
SELECT
	H.*,
	M.title,
	COALESCE(M.thumbnail, '') AS thumbnail,
	M.duration
FROM mediaplayer_history AS H
JOIN mediaplayer_metadata AS M
	ON M.id = H.mediaid
WHERE H.steamid = ?
LIMIT ?]]
local result=sql.QueryTyped(query,ply:SteamID64()||"-1",limit)

if MediaPlayer.DEBUG then
 print("MediaPlayer.History.GetRequestsByPlayer",ply,limit)
print(query)
if istable(result)then
 PrintTable(result)
else
 print(result)
end
 end

 if result==false then
 ErrorNoHalt("MediaPlayer.History.GetRequestsByPlayer: SQL error: ".. tostring(sql.LastError()).. "\n")
end

 return result
end


local createResult=sql.QueryTyped(TableStruct)
if createResult==false then
 ErrorNoHalt("MediaPlayer.History: Failed to create history table: ".. tostring(sql.LastError()).. "\n")
end
