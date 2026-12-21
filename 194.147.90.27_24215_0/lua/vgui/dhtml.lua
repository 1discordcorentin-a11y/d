-- oink.industries
-- lua source: lua/vgui/dhtml.lua

local PANEL={}

AccessorFunc(PANEL,"m_bScrollbars","Scrollbars",FORCE_BOOL)
AccessorFunc(PANEL,"m_bAllowLua","AllowLua",FORCE_BOOL)

function PANEL:Init()

self:SetScrollbars(true)
self:SetAllowLua(false)

self.JS={}
self.Callbacks={}

if self:GetClassName()!="HtmlPanel"then

 self:AddFunction("console","log",function(param)self:ConsoleMessage(param)end)
end

end

function PANEL:Think()

if self.JS&&!self:IsLoading()then

 for k,v in pairs(self.JS)do

 self:RunJavascript(v)

end

 self.JS=nil

 end

end

function PANEL:Paint()

if self:IsLoading()then
 return true
 end

end

function PANEL:QueueJavascript(js)




if!self.JS&&!self:IsLoading()then
 return self:RunJavascript(js)
end

 self.JS=self.JS||{}

table.insert(self.JS,js)
self:Think()

end

function PANEL:Call(js)
self:QueueJavascript(js)
end

function PANEL:ConsoleMessage(msg,file,line,severity)

if!isstring(msg)then msg="*js variable*"end




 if isstring(file)&&isnumber(line)then

 if#file>64 then
 local urlParamPos=string.find(file,"?",0,true)
if urlParamPos then
 file=string.sub(file,1,32).. "...".. string.sub(file,urlParamPos - 32,urlParamPos - 1)
else
 file=string.sub(file,1,32).. "...".. string.sub(file,-32)
end
 end

 MsgC(Color(255,160,255),"[HTML] ")
if severity=="debug"then
 MsgC(Color(160,160,160,255),"[Debug] ")
elseif severity=="warn"then
 MsgC(Color(255,255,90,255),"[Warn]  ")
elseif severity=="error"then
 MsgC(Color(255,90,90,255),"[Error] ")
end

 MsgC(Color(210,210,210),file,":",line,": ")
MsgC(Color(255,255,255),msg,"\n")
return

 end




 if self.m_bAllowLua&&msg:StartsWith("RUNLUA:")then

 local strLua=msg:sub(8)

SELF=self
 RunString(strLua)
SELF=nil
 return

 end




 MsgC(Color(255,160,255),"[HTML] ")
MsgC(Color(255,255,255),msg,"\n")

end




function PANEL:OnCallback(obj,func,args)




local f=self.Callbacks[ obj .. ".".. func]

if f then
 return f(unpack(args))
end

end




function PANEL:AddFunction(obj,funcname,func)




if!self.Callbacks[ obj]then
 self:NewObject(obj)
self.Callbacks[ obj]=true
 end




 self:NewObjectCallback(obj,funcname)




self.Callbacks[ obj .. ".".. funcname]=func

end




function PANEL:OnBeginLoadingDocument(url)
end




function PANEL:OnFinishLoadingDocument(url)
end




function PANEL:OnDocumentReady(url)
end




function PANEL:OnChildViewCreated(sourceURL,targetURL,isPopup)
end




function PANEL:OnChangeTitle(title)
end




function PANEL:OnChangeTargetURL(url)
end

derma.DefineControl("DHTML","A shape",PANEL,"HTML")
