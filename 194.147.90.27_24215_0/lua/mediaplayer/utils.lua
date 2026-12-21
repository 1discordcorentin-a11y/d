-- oink.industries
-- lua source: lua/mediaplayer/utils.lua


















local math=math
local urllib=url
local ceil=math.ceil
local floor=math.floor
local Round=math.Round
local log=math.log
local pow=math.pow
local format=string.format
local tostring=tostring
local IsValid=IsValid


local utils={}




function utils.CeilPower2(n)
return pow(2,ceil(log(n)/ log(2)))
end








function utils.TableLookup(tbl,key)
local fragments=string.Split(key,'.')
local value=tbl

 for _,fragment in ipairs(fragments)do
 value=value[fragment]

if!value then
 return nil
 end
 end

 return value
end





function utils.FormatSeconds(sec)
sec=Round(sec)

local hours=floor(sec/ 3600)
local minutes=floor((sec%3600)/ 60)
local seconds=sec%60

 if hours>0 then
 return format("%d:%02d:%02d",hours,minutes,seconds)
else
 return format("%02d:%02d",minutes,seconds)
end
end


function utils.Shuffle(list)

local indices={}
for i=1,#list do
 indices[#indices+1]=i
 end


 local shuffled={}
for i=1,#list do

 local index=math.random(#indices)


local value=list[indices[index]]


table.remove(indices,index)


shuffled[#shuffled+1]=value
 end

 return shuffled
end

function utils.Retry(func,success,error,maxAttempts)

maxAttempts=maxAttempts||3
 local attempts=1

 local function callback(value)
if value then
 success(value)
elseif attempts<maxAttempts then
 attempts=attempts+1
 func(callback)
else
 error()
end
 end

 func(callback)

end

local function setTimeout(func,wait)
local timerID=tostring(func)
timer.Create(timerID,wait,1,func)
timer.Start(timerID)
return timerID
end

local function clearTimeout(timerID)
if timer.Exists(timerID)then
 timer.Remove(timerID)
end
end


function utils.Throttle(func,wait,options)
wait=wait||1
 options=options||{}

local timeout,args,result
 local previous

 local function later()
previous=(options.leading==false)&&0||RealTime()
timeout=nil
 result=func(unpack(args))
if!timeout then
 args=nil
 end
 end

 local function throttled(...)
local now=RealTime()
if!previous then
 previous=now
 end

 local remaining=wait -(now - previous)

args={...}

if remaining<=0||remaining>wait then
 if timeout then
 clearTimeout(timeout)
timeout=nil
 end

 previous=now
 result=func(unpack(args))

if!timeout then
 args=nil
 end
 elseif!timeout&&options.trailing~=false then
 timeout=setTimeout(later,remaining)
end

 return result
 end

 return throttled
end

 do

 local CeilPower2=utils.CeilPower2
 local SetDrawColor=surface.SetDrawColor
 local SetMaterial=surface.SetMaterial
 local DrawTexturedRect=surface.DrawTexturedRect
 local DrawRect=surface.DrawRect

 local color_white=color_white
 local RealTime=RealTime

 local HTML_TEX_INTERVAL=1/ 30

 function utils.DrawHTMLPanel(panel,w,h)
if!(IsValid(panel)&&w&&h)then return end


 local now=RealTime()
if!panel._mp_nextTexUpdate||now>=panel._mp_nextTexUpdate then
 panel:UpdateHTMLTexture()
panel._mp_nextTexUpdate=now+HTML_TEX_INTERVAL
 end

 local pw,ph=panel:GetSize()


w=w/ pw
 h=h/ ph


 pw=CeilPower2(pw)
ph=CeilPower2(ph)

SetDrawColor(color_white)

local mat=panel:GetHTMLMaterial()

if mat then
 SetMaterial(mat)
DrawTexturedRect(0,0,w*pw,h*ph)
else
 DrawRect(0,0,w*pw,h*ph)
end
 end

 function utils.ParseHHMMSS(time)
local tbl={}


for fragment,_ in string.gmatch(time,":?(%d+)")do
 table.insert(tbl,1,tonumber(fragment)||0)
end

 if#tbl==0 then
 return nil
 end

 local seconds=0

 for i=1,#tbl do
 seconds=seconds+tbl[i]*math.max(60^(i-1),1)
end

 return seconds
 end





 function utils.LoadStreamChannel(uri,options,callback)
local isLocalFile=false








 if(system.IsWindows()&&uri:find("^%w:/"))||
(!system.IsWindows()&&uri:find("^/[^/]"))then
 isLocalFile=true

 local success,decoded=pcall(urllib.unescape,uri)
if success then
 uri=decoded
 end
 end

 local playFunc=isLocalFile&&sound.PlayFile||sound.PlayURL
 playFunc(uri,options||"noplay",function(channel)
if IsValid(channel)then
 callback(channel)
else
 callback(nil)
end
 end)
end




 do

 local ErrorCodes={
[1]="The user canceled the media.",
[2]="A network error occurred while fetching the media.",
[3]="An error occurred while decoding the media.",
[4]="The media source is not supported.",
[5]="An unknown error occurred.",
}

local HTML_Code=[[
			<html><body> <video id="video" src="{@VideoSrc}" preload="metadata"></video>
				<script>
					const video = document.querySelector('video');
					video.onloadedmetadata  = function() { console.log("DURATION:" + video.duration)};
					video.onerror = function() { console.log("ERROR:" + video.error.code ) };
				</script>
			</body></html>
		]]

function utils.GatherVideoDuration(uri,callback)

local panel=vgui.Create("HTML")
panel:SetSize(100,100)
panel:SetAlpha(0)
panel:SetMouseInputEnabled(false)

function panel:ConsoleMessage(msg)
if MediaPlayer.DEBUG then
 print("MediaPlayer Gathering: ",msg)
end

 if msg:StartWith("DURATION:")then
 local str_duration=string.sub(msg,10)

local duration
 if str_duration=="Infinity"then
 duration=math.huge
 else
 local num=tonumber(str_duration)
if!num then
 callback(false,"Invalid duration: ".. str_duration)
panel:Remove()
return
 end
 duration=math.ceil(num)
end

 callback(true,duration)
panel:Remove()
end

 if msg:StartWith("ERROR:")then
 local code=tonumber(string.sub(msg,7))
local err=ErrorCodes[code]||ErrorCodes[5]

callback(false,err)
panel:Remove()
end
 end

 panel:SetHTML(HTML_Code:Replace("{@VideoSrc}",uri))
end
 end

end

_G.MediaPlayerUtils=utils
