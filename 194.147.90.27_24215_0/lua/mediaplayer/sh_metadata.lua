-- oink.industries
-- lua source: lua/mediaplayer/sh_metadata.lua























MediaPlayer.Metadata={}





local TableStruct=[[
CREATE TABLE IF NOT EXISTS mediaplayer_metadata (
	id              VARCHAR(48) PRIMARY KEY,
	title           VARCHAR(128),
	duration        INTEGER NOT NULL DEFAULT 0,
	thumbnail       VARCHAR(512) NOT NULL DEFAULT '',
	extra           VARCHAR(2048),
	request_count   INTEGER NOT NULL DEFAULT 1,
	last_request    INTEGER NOT NULL DEFAULT 0,
	last_updated    INTEGER NOT NULL DEFAULT 0,
	expired         BOOLEAN NOT NULL DEFAULT 0
)]]





local MaxCacheAge=604800









function MediaPlayer.Metadata:Query(media)
local id=media:UniqueID()
if!id then return end

 local query="SELECT * FROM mediaplayer_metadata WHERE id = ?"
local results=sql.QueryTyped(query,id)

if MediaPlayer.DEBUG then
 print("MediaPlayer.Metadata.Query")
print(query)
end

 if results==false then
 ErrorNoHalt("MediaPlayer.Metadata.Query: SQL error: ".. tostring(sql.LastError()).. "\n")
return nil
 end

 local result=results[1]
if!result then return nil end


 if tonumber(result.expired)==1 then
 return nil
 end

 local lastUpdated=tonumber(result.last_updated)||0
 if os.time()- lastUpdated>MaxCacheAge then

 query="UPDATE mediaplayer_metadata SET expired = 1 WHERE id = ?"
local updateResult=sql.QueryTyped(query,id)

if updateResult==false then
 ErrorNoHalt("MediaPlayer.Metadata.Query: Failed to mark entry as expired: ".. tostring(sql.LastError()).. "\n")
end

 if MediaPlayer.DEBUG then
 print("MediaPlayer.Metadata.Query: Setting entry as expired")
print(query)
end

 return nil
 end

 return result
end







function MediaPlayer.Metadata:Save(media)
local id=media:UniqueID()
if!id then return end

 local query="SELECT expired FROM mediaplayer_metadata WHERE id = ?"
local results=sql.QueryTyped(query,id)

if results==false then
 ErrorNoHalt("MediaPlayer.Metadata.Save: Failed to check existing entry: ".. tostring(sql.LastError()).. "\n")
return false
 end

 local now=os.time()
local existing=results[1]

if existing then
 if MediaPlayer.DEBUG then
 print("MediaPlayer.Metadata.Save Results:")
PrintTable(results)
end

 if tonumber(existing.expired)==1 then

 local extra=(media._metadata&&media._metadata.extra)||{}
query=[[
UPDATE mediaplayer_metadata
SET request_count = request_count + 1,
	title = ?,
	duration = ?,
	extra = ?,
	last_request = ?,
	last_updated = ?,
	expired = 0
WHERE id = ?]]
results=sql.QueryTyped(
query,
media:Title(),
media:Duration()||0,
util.TableToJSON(extra),
now,
now,
id
)
else
 query=[[
UPDATE mediaplayer_metadata
SET request_count = request_count + 1, last_request = ?
WHERE id = ?]]
results=sql.QueryTyped(query,now,id)
end
 else

 local extra=(media._metadata&&media._metadata.extra)||{}
query=[[
INSERT INTO mediaplayer_metadata
	(id, title, duration, extra, last_request, last_updated)
VALUES (?, ?, ?, ?, ?, ?)]]
results=sql.QueryTyped(
query,
id,
media:Title(),
media:Duration()||0,
util.TableToJSON(extra),
now,
now
)
end

 if MediaPlayer.DEBUG then
 print("MediaPlayer.Metadata.Save")
print(query)
if istable(results)then
 PrintTable(results)
else
 print(results)
end
 end

 if results==false then
 ErrorNoHalt("MediaPlayer.Metadata.Save: There was an error executing the SQL query: ".. tostring(sql.LastError()).. "\n")
end

 return results
end


local createResult=sql.QueryTyped(TableStruct)
if createResult==false then
 ErrorNoHalt("MediaPlayer.Metadata: Failed to create metadata table: ".. tostring(sql.LastError()).. "\n")
end



local columns=sql.QueryTyped("PRAGMA table_info(mediaplayer_metadata)")
local hasThumbnail=false

if columns==false then
 ErrorNoHalt("MediaPlayer.Metadata: Failed to inspect metadata table: ".. tostring(sql.LastError()).. "\n")
elseif istable(columns)then
 for _,column in ipairs(columns)do
 if column.name=="thumbnail"then
 hasThumbnail=true
 break
 end
 end
end

if columns~=false&&!hasThumbnail then
 local migrationResult=sql.QueryTyped([[
ALTER TABLE mediaplayer_metadata
ADD COLUMN thumbnail VARCHAR(512) NOT NULL DEFAULT '']])

if migrationResult==false then
 ErrorNoHalt("MediaPlayer.Metadata: Failed to add legacy thumbnail column: ".. tostring(sql.LastError()).. "\n")
end
end
