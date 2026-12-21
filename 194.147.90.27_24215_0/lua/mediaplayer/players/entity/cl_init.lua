-- oink.industries
-- lua source: lua/mediaplayer/players/entity/cl_init.lua
















include "shared.lua"

DEFINE_BASECLASS("mp_base")

local print=print
local IsValid=IsValid
local cam=cam
local Start3D2D=cam.Start3D2D
local End3D2D=cam.End3D2D
local RealTime=RealTime
local LocalPlayer=LocalPlayer
local CursorVisible=vgui.CursorVisible


local MAX_DRAW_DISTANCE_SQR=2500*2500


local InfoDisplayTime=3
local InfoFadeTime=1

function MEDIAPLAYER:NetReadUpdate()
local entIndex=net.ReadUInt(16)
local ent=Entity(entIndex)
local mpEnt=self.Entity

 if MediaPlayer.DEBUG then
 print("MEDIAPLAYER.NetReadUpdate[entity]: ",ent,entIndex)
end

 if ent~=mpEnt then
 if IsValid(ent)&&ent~=NULL then
 ent:InstallMediaPlayer(self)
else

 self._EntIndex=entIndex
 end
 end
end

local RenderScale=0.1
local InfoScale=1/ 17

function MEDIAPLAYER:GetOrientation()
local ent=self.Entity

 if ent then
 return ent:GetMediaPlayerPosition()
end

 return nil
end




function MEDIAPLAYER:DrawIdlescreen(w,h)
local browser=MediaPlayer.GetIdlescreen()

if IsValid(browser)then
 self:DrawHTML(browser,w,h)
end
end

local BaseInfoHeight=60

function MEDIAPLAYER:Draw(bDrawingDepth,bDrawingSkybox)

local ent=self.Entity



 if self._isFullscreen then
 if self._hudPaintFired then

 self._hudPaintFired=false
 return
 end

 end

 if!IsValid(ent)||
(ent.IsDormant&&ent:IsDormant())then
 return
 end


 if LocalPlayer():EyePos():DistToSqr(ent:GetPos())>MAX_DRAW_DISTANCE_SQR then
 return
 end

 local media=self:GetMedia()
local w,h,pos,ang=self:GetOrientation()
if!w then return end


 local rw,rh=w/ RenderScale,h/ RenderScale

 if IsValid(media)then


 if media.Draw then
 Start3D2D(pos,ang,RenderScale)
media:Draw(rw,rh)
End3D2D()
else
 Start3D2D(pos,ang,RenderScale)
draw.SimpleText(MediaPlayer.L("mp.ui.unsupported_media"),"DermaDefault",rw/ 2,rh/ 2,color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
End3D2D()
end


 local elapsed=RealTime()- self._LastMediaUpdate
 if CursorVisible()||elapsed<=InfoDisplayTime+InfoFadeTime then

 local scale=InfoScale*(h/ BaseInfoHeight)


Start3D2D(pos,ang,scale)
local iw,ih=w/ scale,h/ scale
 self:DrawMediaInfo(media,iw,ih)
End3D2D()
end

 else

 Start3D2D(pos,ang,RenderScale)
self:DrawIdlescreen(rw,rh)
End3D2D()

end

end

function MEDIAPLAYER:SetMedia(media)
if media then


 media.Entity=self:GetEntity()
end

 BaseClass.SetMedia(self,media)
end




function MEDIAPLAYER:OnMousePressed(x,y)
local media=self:GetMedia()
if media&&media:IsMouseInputEnabled()then
 media:OnMousePressed(x,y)
end
end

function MEDIAPLAYER:OnMouseWheeled(scrollDelta)
local media=self:GetMedia()
if media&&media:IsMouseInputEnabled()then
 media:OnMouseWheeled(scrollDelta)
end
end
