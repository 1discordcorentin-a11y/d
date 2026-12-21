-- oink.industries
-- lua source: lua/mediaplayer/cl_screen.lua




















local MAX_SCREEN_DISTANCE=1000

local function getScreenPos(ent,aimVector)
if!ent.GetMediaPlayerPosition then return end
 local w,h,pos,ang=ent:GetMediaPlayerPosition()
if!pos then return end
 local eyePos=LocalPlayer():EyePos()

if pos:Distance(eyePos)>MAX_SCREEN_DISTANCE then
 return
 end

 local screenNormal=ang:Up()

if screenNormal:Dot(aimVector)>0 then
 return
 end

 local hitPos=util.IntersectRayWithPlane(
eyePos,
aimVector,
pos,
screenNormal
)

if!hitPos then
 return
 end

 if MediaPlayer.DEBUG then
 debugoverlay.Cross(hitPos,1,60)
end

 local localPos=WorldToLocal(pos,ang,hitPos,ang)
local x,y=-localPos.x,localPos.y

 if(x<0||x>w)||(y<0||y>h)then
 return
 end

 return x/ w,y/ h
end

function MediaPlayer.DispatchScreenTrace(func,aimVector)
if!isfunction(func)then return end
 if!aimVector then
 aimVector=LocalPlayer():GetAimVector()
end

 for name,mp in pairs(MediaPlayer.List)do
 local ent=mp.Entity
 if IsValid(mp)&&IsValid(ent)&&!ent:IsDormant()then
 local x,y=getScreenPos(ent,aimVector)
if x&&y then
 func(mp,x,y)
end
 end
 end
end

local function mpMouseReleased(mp,x,y)
mp:OnMousePressed(x,y)
end

local function mousePressed(mouseCode,aimVector)
if mouseCode~=MOUSE_LEFT then
 return
 end

 MediaPlayer.DispatchScreenTrace(mpMouseReleased,aimVector)
end
hook.Add("GUIMouseReleased","MediaPlayer.ScreenIntersect",mousePressed)






local mouseScroll=MediaPlayerUtils.Throttle(function(dt)
MediaPlayer.DispatchScreenTrace(function(mp)
mp:OnMouseWheeled(dt)
end)
end,0.01,{trailing=false})

hook.Add("ContextMenuCreated","MediaPlayer.Scroll",function(contextMenu)
if contextMenu.OnMouseWheeled then return end
 contextMenu.OnMouseWheeled=function(panel,scrollDelta)
mouseScroll(scrollDelta)
end
end)






local function isAimingAtScreen()
local aimVector=LocalPlayer():GetAimVector()
for name,mp in pairs(MediaPlayer.List)do
 local ent=mp.Entity
 if IsValid(mp)&&IsValid(ent)&&!ent:IsDormant()then
 local x,y=getScreenPos(ent,aimVector)
if x then
 return true
 end
 end
 end
end

local function preventWorldClicker()
local ply=LocalPlayer()

if!ply:IsWorldClicking()then return end

 local ent=ply:GetEyeTrace().Entity
 if!(IsValid(ent)&&ent.IsMediaPlayerEntity)then return end

 if isAimingAtScreen()then
 return true
 end
end
hook.Add("PreventScreenClicks","MediaPlayer.PreventWorldClicker",preventWorldClicker)
