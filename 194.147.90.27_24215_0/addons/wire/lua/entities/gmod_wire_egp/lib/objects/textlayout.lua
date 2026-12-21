-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_egp/lib/objects/textlayout.lua

local Obj=E2Lib.EGP.ObjectInherit("TextLayout","Text")
Obj.h=512
Obj.w=512
Obj.CanTopLeft=true

local base=Obj.BaseClass

local cam_PushModelMatrix
local cam_PopModelMatrix
local mat
local matAng

 do

 cam_PushModelMatrix=cam.PushModelMatrix
 cam_PopModelMatrix=cam.PopModelMatrix
 mat=Matrix()
matAng=Angle(0,0,0)
end

function Obj:Draw(ent,drawMat)
if self.text&&#self.text>0 then
 surface.SetTextColor(self.r,self.g,self.b,self.a)

local font=EGP.CreateFont(self.font,self.size)
surface.SetFont(font)






if!self.layouter then self.layouter=MakeTextScreenLayouter()end

 local w,h=self.w,self.h
 local x,y=self.x - w/ 2,self.y - h/ 2

 if self.angle==0 then
 self.layouter:DrawText(self.text,x,y,w,h,self.halign,self.valign)
else
 mat:Set(drawMat)

mat:Translate(Vector(x,y,0))

matAng.y=-self.angle
 mat:Rotate(matAng)

cam_PushModelMatrix(mat,true)
self.layouter:DrawText(self.text,0,0,w,h,self.halign,self.valign)
cam_PopModelMatrix()
end




























 end
end
Obj.Transmit=function(self,ent,ply)
EGP.SendSize(self)
base.Transmit(self,ent,ply)
end
Obj.Receive=function(self)
local tbl={}
EGP.ReceiveSize(tbl)
return table.Merge(tbl,base.Receive(self))
end
Obj.DataStreamInfo=function(self)
return table.Merge({w=self.w,h=self.h},base.DataStreamInfo(self))
end
