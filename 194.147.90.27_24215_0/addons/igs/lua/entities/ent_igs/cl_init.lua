-- oink.industries
-- lua source: addons/igs/lua/entities/ent_igs/cl_init.lua
IGS.sh("shared.lua")

local LOWER_TEXT=Color(20,150,200)

local font="igs.40"
local function drawSide(pos,ang,t1,t2)
cam.Start3D2D(pos,ang,.1)
draw.SimpleTextOutlined(t1,font,0,-385,color_white,TEXT_ALIGN_CENTER,nil,1,color_black)
draw.SimpleTextOutlined(t2,font,0,-350,LOWER_TEXT,TEXT_ALIGN_CENTER,nil,1,color_black)
cam.End3D2D()
end





local ang=Angle(0,0,90)
function ENT:Draw()
ang.y=-180*math.Remap(CurTime()%3,0,3,0,1)

self:DrawModel()

local pos=self:GetPos()

local ITEM=IGS.GetItemByUID(self:GetUID())
local t1=ITEM:Name()
local t2="Действует ".. IGS.TermToStr(ITEM:Term())

drawSide(pos,ang,t1,t2)
ang:RotateAroundAxis(ang:Right(),180)
drawSide(pos,ang,t1,t2)
end
