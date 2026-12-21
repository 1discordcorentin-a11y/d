-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_egp/lib/objects/line.lua

local Obj=E2Lib.EGP.NewObject("Line")
Obj.material=nil
Obj.filtering=nil
Obj.x2=0
Obj.y2=0
Obj.size=1
Obj.verticesindex={{"x","y"},{"x2","y2"}}

local clamp=math.Clamp

Obj.Draw=function(self)
if self.a>0 then
 surface.SetDrawColor(self.r,self.g,self.b,self.a)
EGP:DrawLine(self.x,self.y,self.x2,self.y2,self.size)
end
end
Obj.Transmit=function(self)
EGP.SendPosAng(self)
net.WriteInt(self.x2,16)
net.WriteInt(self.y2,16)
net.WriteInt(self.size,16)
net.WriteInt(self.parent,16)
EGP:SendColor(self)
end
Obj.Receive=function(self)
local tbl={}
EGP.ReceivePosAng(tbl)
tbl.x2=net.ReadInt(16)
tbl.y2=net.ReadInt(16)
tbl.size=net.ReadInt(16)
tbl.parent=net.ReadInt(16)
EGP:ReceiveColor(tbl,self)
return tbl
end
Obj.DataStreamInfo=function(self)
return{x=self.x,y=self.y,x2=self.x2,y2=self.y2,angle=self.angle,r=self.r,g=self.g,b=self.b,a=self.a,size=self.size,parent=self.parent}
end

function Obj:EditObject(args)
local ret=false
 if args.x||args.y||args.angle||args.x2||args.y2 then
 ret=self:SetPos(args.x||self.x,args.y||self.y,args.angle||self.angle,args.x2||self.x2,args.y2||self.y2)
args.x=nil
 args.x2=nil
 args.y=nil
 args.y2=nil
 args.angle=nil
 if args._x then args._x,args._x2,args._y,args._y2,args._angle=nil,nil,nil,nil,nil end
 end
 for k,v in pairs(args)do
 if self[k]~=nil&&self[k]~=v then
 self[k]=v
 ret=true
 end
 end
 return ret
end

function Obj:SetPos(x,y,angle,x2,y2)
local sx,sx2,sy,sy2,sa=self.x,self.x2,self.y,self.y2,self.angle
 if!x then x=sx end
 if!y then y=sy end
 if!angle then angle=sa else angle=angle%360 end
 if sx==x&&sy==y&&sa==angle&&sx2==x2&&sy2==y2 then return false end

 x=clamp(x,-32768,32767)
y=clamp(y,-32768,32767)

local vec
 if!(x2||y2)then
 x2=x2||sx2
 y2=y2||sy2
 vec=LocalToWorld(Vector(sx2 - sx,sy2 - sy,0),angle_zero,Vector(x,y,0),Angle(0,sa - angle,0))
self.x2,self.y2=vec.x,vec.y
 else
 self.x2,self.y2=x2,y2
 end

 self.x,self.y,self.angle=x,y,angle


 return true
end

return Obj
