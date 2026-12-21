-- oink.industries
-- lua source: lua/weapons/weapon_crappycamera.lua
AddCSLuaFile()

SWEP.PrintName="Видеокамера"
SWEP.Instructions="ЛКМ: Начать запись\nПКМ: Приближение\nR: Открыть настройки\nE + R: Сбросить приближение"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.WorldModel="models/dav0r/camera.mdl"
SWEP.ViewModel="models/dav0r/camera.mdl"
SWEP.ViewModelFOV=55
SWEP.UseHands=false

SWEP.Primary.Ammo="none"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1

SWEP.Secondary.Ammo="none"
SWEP.Secondary.Automatic=false
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1

function SWEP:Initialize()
self:SetHoldType("rpg")
end

function SWEP:SetupDataTables()
self:NetworkVar("Float",0,"Zoom")




end

function SWEP:PrimaryAttack()
if CLIENT&&IsFirstTimePredicted()then
 self:Record()
end
end

function SWEP:SecondaryAttack()

end

function SWEP:Think()
local owner=self:GetOwner()
if CLIENT&&owner~=LocalPlayer()then return end

 local cmd=owner:GetCurrentCommand()
if!cmd:KeyDown(IN_ATTACK2)then return end

 self:SetZoom(math.Clamp(self:GetZoom()+cmd:GetMouseY()*FrameTime()*6.6,10,100))
end

function SWEP:TranslateFOV()
return self:GetZoom()
end

function SWEP:Reload()
local owner=self:GetOwner()

if owner:KeyDown(IN_USE)then
 self:SetZoom(owner:GetInfoNum("fov_desired",75))
return
 end

 if CLIENT&&IsFirstTimePredicted()&&owner:KeyPressed(IN_RELOAD)then
 self:OpenMenu()
end
end



function SWEP:AdjustMouseSensitivity()
if self:GetOwner():KeyDown(IN_ATTACK2)then return 1 end
 return self:GetZoom()/ 80
end

function SWEP:FreezeMovement()
local owner=self:GetOwner()
if owner:KeyDown(IN_ATTACK2)||owner:KeyReleased(IN_ATTACK2)then return true end

 return false
end

function SWEP:DrawWorldModel()
local ply=self:GetOwner()

if ply:IsValid()then
 local attachment_id=ply:LookupAttachment("anim_attachment_RH")

if attachment_id>0 then
 local attachment=ply:GetAttachment(attachment_id)

if attachment then
 local ang=attachment.Ang
 self:SetPos(attachment.Pos+ang:Up()*10+ang:Right()+ang:Forward()*2)
self:SetAngles(ang)
self:SetupBones()
end
 end
 end

 self:DrawModel()
end

function SWEP:GetViewModelPosition(pos,ang)
pos:Add(16*ang:Right())
pos:Add(30*ang:Forward())
pos:Add(-6*ang:Up())

return pos,ang
end

local videowriter,videoname,errormsg=nil,nil,nil
local fps=CreateClientConVar("crappycamera_fps","24",nil,nil,nil,1,60)
local bitrate=CreateClientConVar("crappycamera_bitrate","30",nil,nil,nil,1,65536)
local width=CreateClientConVar("crappycamera_width","480",nil,nil,nil,60,1920)
local dsp=CreateClientConVar("crappycamera_dsp","38",nil,nil,nil,0,59)

function SWEP:OpenMenu()
local settingsframe=vgui.Create("DFrame")
settingsframe:SetTitle("Настройки камеры")
settingsframe:SetSize(320,240)
settingsframe:MakePopup()
settingsframe:Center()

local contentframe=vgui.Create("DScrollPanel",settingsframe)
contentframe:Dock(FILL)

function contentframe:Paint(w,h)
draw.RoundedBox(4,0,0,w,h,color_white)
end

 local cpanel=vgui.Create("ControlPanel",contentframe)
cpanel:ToolPresets("crappycamera_presets",{crappycamera_fps=24,crappycamera_bitrate=30,crappycamera_width=480,crappycamera_dsp=38})
cpanel:SetLabel("Настройки камеры")

local quality=cpanel:ComboBox("Качество","crappycamera_width")
quality:SetSortItems(false)
quality:AddChoice("60px",60)
quality:AddChoice("120px",120)
quality:AddChoice("180px",180)
quality:AddChoice("240px",240)
quality:AddChoice("360px",360)
quality:AddChoice("480px",480,true)
quality:AddChoice("640px",640)
quality:AddChoice("720px",720)
quality:AddChoice("960px",960)
quality:AddChoice("1080px",1080)
quality:AddChoice("1280px",1280)
quality:AddChoice("1440px",1440)
quality:AddChoice("1920px",1920)

for k,v in ipairs(quality.Data)do
 if v==width:GetInt()then
 quality:ChooseOptionID(k)
break
 end
 end

 local sounds=cpanel:ComboBox("Звук","crappycamera_dsp")
sounds:SetSortItems(false)
sounds:AddChoice("Обычный",0)
sounds:AddChoice("Чистый",1)
sounds:AddChoice("Ужасный",38,true)
sounds:AddChoice("Странный",26)
sounds:AddChoice("Странный (альт.)",47)
sounds:AddChoice("Крошечный динамик",56)
sounds:AddChoice("Маленький динамик",58)
sounds:AddChoice("Средний динамик",55)
sounds:AddChoice("Большой динамик",57)

for k,v in ipairs(sounds.Data)do
 if v==dsp:GetInt()then
 sounds:ChooseOptionID(k)
break
 end
 end

 cpanel:NumSlider("FPS","crappycamera_fps",1,60,0)
cpanel:NumSlider("Битрейт","crappycamera_bitrate",1,65536,0)
cpanel:Dock(FILL)
end

local function CameraAction()
if!videowriter then
 local videowidth=math.min(width:GetInt(),ScrW())
videoname="crappycamera_".. util.DateStamp()

videowriter,errormsg=video.Record({
name=videoname,
container="webm",
video="vp8",
audio="vorbis",
quality=0,
bitrate=bitrate:GetInt(),
width=videowidth,
height=videowidth*(ScrH()/ ScrW()),
fps=fps:GetInt(),
lockfps=false
})

if!videowriter then
 chat.AddText(Color(255,0,0),"Произошла ошибка! Запись не запущена (".. errormsg .. ")")
surface.PlaySound("buttons/button10.wav")
return
 end

 videowriter:SetRecordSound(true)

hook.Add("PreDrawHUD","CrappyCamera",function()
local localplayer=LocalPlayer()

if localplayer:HasWeapon("weapon_crappycamera")then
 localplayer:SetDSP(dsp:GetInt(),true)
videowriter:AddFrame(FrameTime(),true)
else
 CameraAction()
end
 end)

chat.AddText(Color(0,255,0),"Запись запущена!")
else
 hook.Remove("PreDrawHUD","CrappyCamera")
LocalPlayer():SetDSP(1,true)

chat.AddText(Color(255,0,0),"Запись остановлена.")
chat.AddText(Color(255,0,0),"Вы сможете найти ее по пути: garrysmod/videos/".. videoname)

videowriter:Finish()
videowriter=nil
 videoname=nil
 errormsg=nil
 end
end

function SWEP:Record()
CameraAction()
end

function SWEP:ShouldDrawViewModel()
return videowriter==nil
end
