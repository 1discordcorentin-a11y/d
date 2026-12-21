-- oink.industries
-- lua source: lua/includes/modules/http.lua

local HTTP=HTTP




module("http")










function Fetch(url,onsuccess,onfailure,header)

local request={
url=url,
method="get",
headers=header||{},

success=function(code,body,headers)

if!onsuccess then return end

 onsuccess(body,body:len(),headers,code)

end,

failed=function(err)

if!onfailure then return end

 onfailure(err)

end
}

local success=HTTP(request)
if!success&&onfailure then onfailure("HTTP failed")end

end

function Post(url,params,onsuccess,onfailure,header)

local request={
url=url,
method="post",
parameters=params,
headers=header||{},

success=function(code,body,headers)

if!onsuccess then return end

 onsuccess(body,body:len(),headers,code)

end,

failed=function(err)

if!onfailure then return end

 onfailure(err)

end
}

local success=HTTP(request)
if!success&&onfailure then onfailure("HTTP failed")end

end
