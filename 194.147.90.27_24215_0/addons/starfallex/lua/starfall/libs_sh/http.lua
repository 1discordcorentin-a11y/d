-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/http.lua

local checkluatype=SF.CheckLuaType
local registerprivilege=SF.Permissions.registerPrivilege

local permission_level=SERVER&&1||3
registerprivilege("http.get","HTTP Get method","Allows the user to request html data",{client={},urlwhitelist={default=permission_level}})
registerprivilege("http.post","HTTP Post method","Allows the user to post html data",{client={default=1},urlwhitelist={default=permission_level}})
registerprivilege("http.request","HTTP Request method","Allows the user to send HTTP requests of any type",{client={default=1},urlwhitelist={default=permission_level}})

local requests=SF.LimitObject("http_requests","http request",3,"The number of concurrent http requests via Starfall")





SF.RegisterLibrary("http")

local headerWhitelist=SF.StringRestrictor(false)

for _,v in ipairs{"accept","accept-language","accept-encoding","authorization","content-type","content-length","x-goog-api-key","x-api-key","anthropic-version"}do
 headerWhitelist:addWhitelistEntry(string.PatternSafe(v))
end

return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local http_library=instance.Libraries.http


local function runCallback(callback)
return function(a,b,c,d)
requests:free(instance.player,1)
if callback then
 if istable(c)then
 local newc={}
for k,v in pairs(c)do if headerWhitelist:check(string.lower(k))then newc[k]=v end end
 c=newc
 end
 instance:runFunction(callback,a,b,c,d)
end
 end
end



function http_library.canRequest()
return requests:check(instance.player)>0
end



function http_library.getActiveRequests()
return requests.max-requests:check(instance.player)
end



function http_library.getMaximumRequests()
return requests.max
end






function http_library.get(url,callbackSuccess,callbackFail,headers)
checkluatype(url,TYPE_STRING)
checkpermission(instance,url,"http.get")

checkluatype(callbackSuccess,TYPE_FUNCTION)
if callbackFail~=nil then checkluatype(callbackFail,TYPE_FUNCTION)end
 if headers~=nil then
 checkluatype(headers,TYPE_TABLE)
for k,v in pairs(headers)do
 if!isstring(k)||!isstring(v)then
 SF.Throw("Headers can only contain string keys and string values",2)
end
 if!headerWhitelist:check(string.lower(k))then
 SF.Throw("Header "..k.." is not whitelisted!",2)
end
 end
 end

 requests:use(instance.player,1)

do SF.HTTPNotify(instance.player,url)end
 http.Fetch(url,runCallback(callbackSuccess),runCallback(callbackFail),headers)
end







function http_library.post(url,payload,callbackSuccess,callbackFail,headers)
checkluatype(url,TYPE_STRING)
checkpermission(instance,url,"http.post")

local request={
url=url,
method="POST"
}

if payload~=nil then
 local payloadType=TypeID(payload)

if payloadType==TYPE_TABLE then
 for k,v in pairs(payload)do
 if!isstring(k)||!isstring(v)then
 SF.Throw("Post parameters can only contain string keys and string values",2)
end
 end

 request.parameters=payload
 elseif payloadType==TYPE_STRING then
 request.body=payload
 else
 SF.ThrowTypeError("table or string",SF.GetType(payload),2)
end
 end

 if headers~=nil then
 checkluatype(headers,TYPE_TABLE)

for k,v in pairs(headers)do
 if!isstring(k)||!isstring(v)then
 SF.Throw("Headers can only contain string keys and string values",2)
end

 local k_low=string.lower(k)
if!headerWhitelist:check(k_low)then
 SF.Throw("Header "..k.." is not whitelisted!",2)
end

 if k_low=="content-type"then
 request.type=v
 headers[k]=nil
 end
 end

 request.headers=headers
 end

 if callbackSuccess~=nil then checkluatype(callbackSuccess,TYPE_FUNCTION)end
 if callbackFail~=nil then checkluatype(callbackFail,TYPE_FUNCTION)end

 request.success=function(code,body,headers)
local callback=runCallback(callbackSuccess)
callback(body,#body,headers,code)
end
 request.failed=runCallback(callbackFail)

requests:use(instance.player,1)

do SF.HTTPNotify(instance.player,url)end
 HTTP(request)
end

local VALID_METHODS={
GET=true,
POST=true,
HEAD=true,
PUT=true,
DELETE=true,
PATCH=true,
OPTIONS=true
}











function http_library.request(url,method,success,failed,body,parameters,type,headers,timeout)
checkluatype(url,TYPE_STRING)
checkpermission(instance,url,"http.request")

checkluatype(method,TYPE_STRING)

if!VALID_METHODS[method]then
 SF.Throw("Invalid http method",2)
end

 local request={
url=url,
method=method
}

if type~=nil then
 checkluatype(type,TYPE_STRING)
request.type=type
 end

 if timeout~=nil then
 checkluatype(timeout,TYPE_NUMBER)
request.timeout=math.Clamp(timeout,0.1,300)
end

 if body~=nil then
 checkluatype(body,TYPE_STRING)
request.body=body
 end

 if parameters~=nil then
 checkluatype(parameters,TYPE_TABLE)
request.parameters={}

for k,v in pairs(parameters)do
 if!isstring(k)||!isstring(v)then
 SF.Throw("Request parameters can only contain string keys and string values",2)
end
 request.parameters[k]=v
 end
 end

 if headers~=nil then
 checkluatype(headers,TYPE_TABLE)
request.headers={}

for k,v in pairs(headers)do
 if!isstring(k)||!isstring(v)then
 SF.Throw("Headers can only contain string keys and string values",2)
end

 local k_low=string.lower(k)
if!headerWhitelist:check(k_low)then
 SF.Throw("Header "..k.." is not whitelisted!",2)
end

 if k_low=="content-type"then
 if request.type==nil then
 request.type=v
 end
 else
 request.headers[k]=v
 end
 end
 end

 if success~=nil then checkluatype(success,TYPE_FUNCTION)end
 if failed~=nil then checkluatype(failed,TYPE_FUNCTION)end

 request.success=runCallback(success)
request.failed=runCallback(failed)

requests:use(instance.player,1)

do SF.HTTPNotify(instance.player,request.url)end
 HTTP(request)
end






function http_library.base64Encode(data)
checkluatype(data,TYPE_STRING)
if#data>64e6 then SF.Throw("String exceeds length limit!",2)end
 local ret=string.gsub(util.Base64Encode(data),"\n","")
instance:checkCpu()
return ret
end






http_library.base64Decode=util.Base64Decode




function http_library.urlEncode(data)
checkluatype(data,TYPE_STRING)
if#data>64e3 then SF.Throw("String exceeds length limit!",2)end
 data=string.gsub(data,"[^%w_~%.%-%(%)!%*]",function(char)
return string.format("%%%02X",string.byte(char))
end)
return data
end




function http_library.urlDecode(data)
checkluatype(data,TYPE_STRING)
if#data>64e3 then SF.Throw("String exceeds length limit!",2)end
 data=string.gsub(data,"%%(..)",function(char)
char=tonumber(char,16)
if char==nil||char<0||char>255 then error("Invalid '%' value found: "..char)end
 return string.char(char)
end)
return data
end




function http_library.urlGoogleDriveToRaw(url)
checkluatype(url,TYPE_STRING)
if#url>64e3 then SF.Throw("String exceeds length limit!",2)end
 local id=string.match(url,"https://drive%.google%.com/file/d/([^/]+)/view")||SF.Throw("Failed to parse Google Drive link!",2)
return "https://drive.google.com/uc?export=download&id="..id
end




function http_library.urlDropboxToRaw(url)
checkluatype(url,TYPE_STRING)
if#url>64e3 then SF.Throw("String exceeds length limit!",2)end
 local rawUrl,_=string.gsub(url,"www%.dropbox%.com","dl%.dropboxusercontent%.com")
return rawUrl
end




function http_library.urlGithubToRaw(url)
checkluatype(url,TYPE_STRING)
if#url>64e3 then SF.Throw("String exceeds length limit!",2)end



 local rawUrl,_=string.gsub(url,"https://github%.com/","https://raw.githubusercontent.com/")
rawUrl=string.gsub(rawUrl,"/blob/","/",1)
rawUrl=string.gsub(rawUrl,"/tree/","/",1)

return rawUrl
end

end
