-- oink.industries
-- lua source: addons/map_vote/lua/mapvote/client/modules/thumb_downloader.lua
local ThumbDownloader=MapVote.ThumbDownloader||{
workshopIDLookup={},
mapsToDownload={},

urlOverrides={},
searchPaths={
"materials/mapvote/thumb_overrides/",
"maps/thumb",
"maps/thumb/",
"maps/",
"data/mapvote/thumb_cache/",
},
noIcon="maps/thumb/noicon.png",
thumbFilePathCache={},
materialCache={},
}


MapVote.ThumbDownloader=ThumbDownloader


net.Receive("MapVote_WorkshopIDTable",function()
ThumbDownloader.workshopIDLookup=net.ReadTable()
print(string.format("MapVote: Received %s workshop IDs",table.Count(ThumbDownloader.workshopIDLookup)))
ThumbDownloader:DownloadAll()
end)

function ThumbDownloader:getMapThumbnailFilePath(name)
if self.thumbFilePathCache[name]then
 return self.thumbFilePathCache[name]
end

 for _,path in ipairs(self.searchPaths)do

 local thumbs=file.Find(path .. "*","GAME")
for _,thumb in ipairs(thumbs)do
 local extensionName=string.sub(thumb,-3,-1)
if extensionName=="png"||extensionName=="jpg"then
 local mapName=string.sub(thumb,1,-5)
self.thumbFilePathCache[mapName]=path .. thumb
 end
 end
 end

 return self.thumbFilePathCache[name]
end

function ThumbDownloader:getFallbackMaterial(map)
local filePath=self:getMapThumbnailFilePath(map)
if filePath then
 return Material(filePath)
end

 return Material(self.noIcon)
end



function ThumbDownloader:QueueDownload(map,callback)
local cached=self.materialCache[map]
if cached then
 callback(cached)
return
 end

 print("MapVote: Queued map thumb for download",map)
table.insert(self.mapsToDownload,{map=map,callback=callback})
end



function ThumbDownloader:SetURLOverride(map,url)
self.urlOverrides[map]=url
end

function ThumbDownloader:RequestWorkshopIDs()
if#self.mapsToDownload==0 then return end

 local mapsNeedingIDs={}
for _,mapData in pairs(self.mapsToDownload)do
 local map=mapData.map
 if!self.urlOverrides[map]then
 table.insert(mapsNeedingIDs,map)
end
 end

 MapVote.Net.requestWorskhopIDs(mapsNeedingIDs)
end

function ThumbDownloader:DownloadAll()
print("MapVote: Downloading all queued map thumbs")

for _,mapData in pairs(self.mapsToDownload)do
 local map=mapData.map
 local callback=function(material)
if!material then
 material=self:getFallbackMaterial(map)
else
 self.materialCache[map]=material
 end
 mapData.callback(material)
end

 local wsid=self.workshopIDLookup[map]
if self.urlOverrides[map]then
 self:DownloadThumbnailURL(map,self.urlOverrides[map],callback)
elseif wsid then
 self:DownloadThumbnailSteam(wsid,callback)
else
 callback(nil)
end
 end
 self.mapsToDownload={}
end

function ThumbDownloader:DownloadThumbnailSteam(wsid,callback)
steamworks.FileInfo(wsid,function(result)
if!result||!result.previewid then
 callback(nil)
return
 end


 local path="cache/workshop/".. result.previewid .. ".cache"
if file.Exists(path,"MOD")then
 callback(AddonMaterial(path))
return
 end


 steamworks.Download(result.previewid,false,function(filePath)
if!filePath then
 callback(nil)
return
 end

 callback(AddonMaterial(filePath))
end)
end)
end

function ThumbDownloader:DownloadThumbnailURL(name,url,callback)
file.CreateDir("mapvote/thumb_cache")
local request={
failed=function(err)
print("MapVote: Failed to download map thumb",err)
callback(nil)
end,
success=function(code,body,headers)
if code<200||code>299 then
 print("MapVote: Failed to download map thumb, status code: ",code)
callback(nil)
return
 end
 local ext=".png"
if headers["Content-Type"]=="image/jpeg"then
 ext=".jpg"
end

 local filepath="mapvote/thumb_cache/".. name .. ext
 print("MapVote: Downloaded map thumb",name,filepath)
file.Write(filepath,body)

callback(Material("data/".. filepath))
end,
method="GET",
url=url,
headers={},
timeout=5,
}
HTTP(request)
end
