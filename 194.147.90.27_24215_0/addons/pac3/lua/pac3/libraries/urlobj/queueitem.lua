-- oink.industries
-- lua source: addons/pac3/lua/pac3/libraries/urlobj/queueitem.lua
local urlobj=_G.pac_urlobj

local TIMEOUT_VALUE=CreateConVar('pac_objdl_timeout','15',{FCVAR_ARCHIVE},'OBJ download timeout in seconds')
local CACHE_OBJS=CreateConVar('pac_obj_cache','1',{FCVAR_ARCHIVE},'DEBUG: Cache Object files on disk. Disables disk cache access (like cache does not exist in code)')
local QUEUEITEM={}





local function CreateQueueItem(url)
local queueItem={}
setmetatable(queueItem,{__index=QUEUEITEM})

queueItem:Initialize(url)

return queueItem
end

function QUEUEITEM:Initialize(url)
self.Url=url
 self.Data=nil
 self.UsingCachedData=false


 self.CacheDecodeFinished=false


 self.DownloadAttemptCount=0
 self.DownloadTimeoutTime=0
 self.Downloading=false
 self.DownloadFinished=false


 self.Status=nil
 self.Finished=false


 self.Model=nil


 self.GenerateNormals=false


 self.CallbackSet={}
self.DownloadCallbackSet={}
self.StatusCallbackSet={}
end

function QUEUEITEM:GetUrl()
return self.Url
end


function QUEUEITEM:BeginCacheRetrieval()
if!CACHE_OBJS:GetBool()then return end
 self.Data=urlobj.DataCache:GetItem(self.Url)
if!self.Data then return end

 self.Model=urlobj.CreateModelFromObjData(self.Data,self.GenerateNormals,
function(finished,statusMessage)
if self:IsFinished()then return end
 if self.DownloadFinished&&!self.UsingCachedData then return end

 if finished&&!self.DownloadFinished then
 self:SetStatus("")
else
 self:SetStatus("Cached model: ".. statusMessage)
end

 if self.DownloadFinished&&self.UsingCachedData then
 self:SetFinished(finished)
end

 if finished then
 self.CacheDecodeFinished=true
 end
 end
)

self:DispatchCallbacks(self.Model)
end

function QUEUEITEM:IsCacheDecodeFinished()
return self.CacheDecodeFinished
end


function QUEUEITEM:AbortDownload()
self.Downloading=false

 self:SetStatus("Download aborted")
end

function QUEUEITEM:BeginDownload()
if self:IsDownloading()then return end

 self:SetStatus("Downloading")

self.Downloading=true
 self.DownloadTimeoutTime=pac.RealTime+TIMEOUT_VALUE:GetFloat()
self.DownloadAttemptCount=self.DownloadAttemptCount+1

 local function success(data)
if!self.Downloading then return end
 self.Downloading=false
 self.DownloadFinished=true

 pac.dprint("downloaded model %q %s",self.Url,string.NiceSize(#data))
pac.dprint("%s",data)

self:DispatchDownloadCallbacks()
self:ClearDownloadCallbacks()

self.UsingCachedData=self.Data==data

 if self.UsingCachedData then
 if self.CacheDecodeFinished then
 self:SetFinished(true)
end
 else
 self.Data=data

 if CACHE_OBJS:GetBool()then
 urlobj.DataCache:AddItem(self.Url,self.Data)
end

 self.Model=urlobj.CreateModelFromObjData(self.Data,self.GenerateNormals,
function(finished,statusMessage)
self:SetStatus(statusMessage)
self:SetFinished(finished)

if self:IsFinished()then
 self:ClearStatusCallbacks()
end
 end
)
end

 self:DispatchCallbacks(self.Model)
self:ClearCallbacks()
end

 local function failure(err,fatal)

if fatal then
 self.DownloadAttemptCount=100
 end

 self.DownloadTimeoutTime=0
 self:SetStatus("Failed - ".. err)
end

 pac.HTTPGet(self.Url,success,failure)
end

function QUEUEITEM:GetDownloadAttemptCount()
return self.DownloadAttemptCount
end

function QUEUEITEM:IsDownloading()
return self.Downloading
end

function QUEUEITEM:HasDownloadTimedOut()
return self:IsDownloading()&&pac.RealTime>self.DownloadTimeoutTime
end


function QUEUEITEM:GetStatus()
return self.Status
end

function QUEUEITEM:IsFinished()
return self.Finished
end

function QUEUEITEM:SetStatus(status)
if self.Status==status then return self end

 self.Status=status

 self:DispatchStatusCallbacks(self.Finished,self.Status)

return self
end

function QUEUEITEM:SetFinished(finished)
if self.Finished==finished then return self end

 self.Finished=finished

 self:DispatchStatusCallbacks(self.Finished,self.Status)

return self
end


function QUEUEITEM:GetModel()
return self.Model
end


function QUEUEITEM:AddCallback(callback)
self.CallbackSet[callback]=true

 if self.Model then
 callback(self.Model)
end
end

function QUEUEITEM:AddDownloadCallback(downloadCallback)
self.DownloadCallbackSet[downloadCallback]=true
end

function QUEUEITEM:AddStatusCallback(statusCallback)
self.StatusCallbackSet[statusCallback]=true

 statusCallback(self.Finished,self.Status)
end

function QUEUEITEM:ClearCallbacks()
self.CallbackSet={}
end

function QUEUEITEM:ClearDownloadCallbacks()
self.DownloadCallbackSet={}
end

function QUEUEITEM:ClearStatusCallbacks()
self.StatusCallbackSet={}
end

function QUEUEITEM:DispatchCallbacks(...)
for callback,_ in pairs(self.CallbackSet)do
 callback(...)
end
end

function QUEUEITEM:DispatchDownloadCallbacks(...)
for downloadCallback,_ in pairs(self.DownloadCallbackSet)do
 downloadCallback(...)
end
end

function QUEUEITEM:DispatchStatusCallbacks(...)
for statusCallback,_ in pairs(self.StatusCallbackSet)do
 statusCallback(...)
end
end

return CreateQueueItem
