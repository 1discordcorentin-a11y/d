-- oink.industries
-- lua source: lua/mediaplayer/services/browser.lua
















DEFINE_BASECLASS("mp_service_base")

SERVICE.Name="Browser Base"
SERVICE.Id="browser"
SERVICE.Abstract=true

 do

 function SERVICE:GetBrowser()
return self.Browser
 end

 function SERVICE:OnBrowserReady(browser)
local resolution=MediaPlayer.Resolution()
local w=resolution*16/ 9
 local h=resolution
 local mp=nil

 if IsValid(self.Entity)then

 local config=self.Entity:GetMediaPlayerConfig()
local entwidth=config.width||w
 local entheight=config.height||resolution
 w=resolution*(entwidth/ entheight)
mp=self.Entity:GetMediaPlayer()
end

 MediaPlayer.SetBrowserSize(browser,w,h,mp)


end

 function SERVICE:SetVolume(volume)

end

 function SERVICE:Volume(volume)
local origVolume=volume

 volume=BaseClass.Volume(self,volume)

if origVolume&&IsValid(self.Browser)then
 self:SetVolume(volume)
end

 return volume
 end

 function SERVICE:Play()

BaseClass.Play(self)

if self.Browser&&IsValid(self.Browser)then
 self:HookBrowserReady(self.Browser)
self:OnBrowserReady(self.Browser)
else

 self._promise=browserpool.get(function(panel)

if!panel then
 return
 end

 if self._promise then
 self._promise=nil
 end

 self.Browser=panel
 self:HookBrowserReady(panel)
self:OnBrowserReady(panel)

end)
end

 end

 function SERVICE:HookBrowserReady(browser)
if browser._mpReadyHooked then return end
 browser._mpReadyHooked=true

 local svc=self
 local origConsoleMessage=browser.ConsoleMessage

 function browser:ConsoleMessage(...)
local args={...}
local msg=args[1]

if isstring(msg)&&msg:StartWith("READY:")then
 if IsValid(svc.Entity)then
 local mp=svc.Entity:GetMediaPlayer()
if mp then
 mp._cachedVolume=nil
 end
 end
 end

 if origConsoleMessage then
 return origConsoleMessage(self,...)
end
 end
 end














 function SERVICE:DHTMLPrefetch(callback,opts)
local svc=self
 local timeout=opts.timeout||10
 local callbackFired=false
 local requestHostname=MediaPlayer.ChromeError
&&MediaPlayer.ChromeError.ExtractHostname(opts.url)

local function safeCallback(err)
if callbackFired then return end
 callbackFired=true
 callback(err)
end

 local panel=vgui.Create("DHTML")
panel:SetSize(500,500)
panel:SetAlpha(0)
panel:SetMouseInputEnabled(false)


local function onChromeError(responseText,errorCode)
svc:OnPrefetchError(responseText,safeCallback)
if IsValid(panel)then panel:Remove()end
 end

 function panel:ConsoleMessage(msg)
if callbackFired then return end

 if msg:StartWith("METADATA:")then
 local metadata=util.JSONToTable(string.sub(msg,10))
if!metadata then
 svc:OnPrefetchError("Failed to parse metadata JSON",safeCallback)
panel:Remove()
return
 end

 svc:OnPrefetchMetadata(metadata,safeCallback)
panel:Remove()
return
 end

 if msg:StartWith("ERROR:")then
 local errmsg=string.sub(msg,7)
svc:OnPrefetchError(errmsg,safeCallback)
panel:Remove()
return
 end

 if msg:StartWith("DEBUG:")then
 print(string.sub(msg,7))
return
 end


 if MediaPlayer.ChromeError then
 MediaPlayer.ChromeError.HandleConsoleMessage(msg,requestHostname,onChromeError)
end
 end

 function panel:OnDocumentReady(url)
if callbackFired then return end


 if MediaPlayer.ChromeError then
 local handled=MediaPlayer.ChromeError.HandleDocumentReady(panel,url,{
hostname=requestHostname,
onError=onChromeError,
})

if handled then return end
 end


 if IsValid(panel)&&MediaPlayer.ChromeError then
 panel:QueueJavascript(MediaPlayer.ChromeError.MONITOR_JS)
end


 if opts.js&&IsValid(panel)then
 panel:QueueJavascript(opts.js)
end
 end

 if opts.url then
 panel:OpenURL(opts.url)
elseif opts.html then
 panel:SetHTML(opts.html)
end


 local timerName="mp_prefetch_".. tostring(panel)
timer.Create(timerName,1,0,function()
if!IsValid(panel)||callbackFired then
 timer.Remove(timerName)
return
 end

 if MediaPlayer.ChromeError then
 panel:RunJavascript(MediaPlayer.ChromeError.HEARTBEAT_JS)
end
 end)


timer.Simple(timeout,function()
timer.Remove(timerName)

if IsValid(panel)then
 panel:Remove()
end

 if!callbackFired then
 if MediaPlayer.ChromeError then
 MediaPlayer.ChromeError.ShowError("Request timed out","TIMEOUT",requestHostname)
end
 svc:OnPrefetchError("Request timed out",safeCallback)
end
 end)

return panel
 end



 function SERVICE:OnPrefetchMetadata(metadata,callback)
self._metaTitle=metadata.title
 self._metaDuration=metadata.duration
 callback()
end



 function SERVICE:OnPrefetchError(errmsg,callback)
callback(errmsg)
end

 function SERVICE:Stop()
BaseClass.Stop(self)

if self._promise then
 self._promise:Cancel("Service has been stopped")
self._promise=nil
 end

 if self.Browser then
 browserpool.release(self.Browser)
self.Browser=nil
 end
 end

 local StartHtml=[[
	<!DOCTYPE html>
	<html>
	<head>
		<meta charset="utf-8">
		<title>Media Player</title>
		<style type="text/css">
		html, body {
			margin: 0;
			padding: 0;
			width: 100%;
			height: 100%;
			overflow: hidden;
		}

		* { box-sizing: border-box }

		body {
			background-color: #282828;
			color: #cecece;
		}
		</style>
	</head>
	<body>
	]]

local EndHtml=[[
	</body>
	</html>
	]]

function SERVICE.WrapHTML(html)
return table.concat({StartHtml,html,EndHtml})
end

 local JS_InjectScript=[[
(function () {
	var script = document.createElement('script');
	script.type = 'text/javascript';
	script.src = '%s';
	document.getElementsByTagName('head')[0].appendChild(script);
}());]]

function SERVICE:InjectScript(uri)
self.Browser:QueueJavascript(JS_InjectScript:format(uri))
end

 function SERVICE:OnMousePressed(x,y)
self.Browser:InjectMouseClick(x,y)
end

 local SCROLL_MULTIPLIER=-80
 function SERVICE:OnMouseWheeled(scrollDelta)
self.Browser:Scroll(scrollDelta*SCROLL_MULTIPLIER)
end





 local IsValid=IsValid
 local SetDrawColor=surface.SetDrawColor
 local DrawRect=surface.DrawRect
 local DrawHTMLPanel=MediaPlayerUtils.DrawHTMLPanel
 local SimpleText=draw.SimpleText
 local SetFont=surface.SetFont
 local GetTextSize=surface.GetTextSize
 local TEXT_ALIGN_CENTER=TEXT_ALIGN_CENTER
 local math_min=math.min
 local Matrix=Matrix
 local PushModelMatrix=cam.PushModelMatrix
 local PopModelMatrix=cam.PopModelMatrix
 local Vector=Vector

 local colorWarn=Color(255,200,60,255)
local colorText=Color(200,200,200,255)

local LinePadding=20
 local EdgePadding=40

 function SERVICE:Draw(w,h)

if IsValid(self.Browser)then
 SetDrawColor(0,0,0,255)
DrawRect(0,0,w,h)
DrawHTMLPanel(self.Browser,w,h)
elseif self._promise then

 SetDrawColor(0,0,0,255)
DrawRect(0,0,w,h)

local status=browserpool.status()
local title=MediaPlayer.L("mp.error.browser_limit_title")
local detail=string.format(
MediaPlayer.L("mp.error.browser_limit_detail"),
status.active,status.max
)
local note=MediaPlayer.L("mp.error.browser_limit_note")


SetFont("MediaTitle")
local tw1,th1=GetTextSize(title)
local tw2,th2=GetTextSize(detail)
local tw3,th3=GetTextSize(note)


local maxTextW=math.max(tw1,tw2,tw3)
local totalH=th1+LinePadding+th2+LinePadding+th3


 local availW=w - EdgePadding*2
 local availH=h - EdgePadding*2
 local scale=math_min(1,availW/ maxTextW,availH/ totalH)


local mat=Matrix()
mat:Translate(Vector(w/ 2,h/ 2,0))
mat:Scale(Vector(scale,scale,1))
mat:Translate(Vector(-w/ 2,-h/ 2,0))
PushModelMatrix(mat,true)


local startY=h/ 2 - totalH/ 2

 SimpleText(title,"MediaTitle",
w/ 2,startY+th1/ 2,colorWarn,
TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

SimpleText(detail,"MediaTitle",
w/ 2,startY+th1+LinePadding+th2/ 2,colorText,
TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

SimpleText(note,"MediaTitle",
w/ 2,startY+th1+LinePadding+th2+LinePadding+th3/ 2,colorText,
TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

PopModelMatrix()
end

 end

end
