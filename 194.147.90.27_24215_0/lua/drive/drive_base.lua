-- oink.industries
-- lua source: lua/drive/drive_base.lua

AddCSLuaFile()

drive.Register("drive_base",
{




Init=function(self,cmd)end,
SetupControls=function(self,cmd)end,
StartMove=function(self,mv,cmd)end,
Move=function(self,mv)end,
FinishMove=function(self,mv)end,
CalcView=function(self,view)end,











Stop=function(self)
self.StopDriving=true
 end,









CalcView_ThirdPerson=function(self,view,dist,hullsize,entityfilter)





local neworigin=view.origin - self.Player:EyeAngles():Forward()*dist


 if hullsize&&hullsize>0 then




 local tr=util.TraceHull({
start=view.origin,
endpos=neworigin,
mins=Vector(hullsize,hullsize,hullsize)*-1,
maxs=Vector(hullsize,hullsize,hullsize),
filter=entityfilter
})





if tr.Hit then
 neworigin=tr.HitPos
 end

 end




 view.origin=neworigin




 view.angles=self.Player:EyeAngles()

end

})
