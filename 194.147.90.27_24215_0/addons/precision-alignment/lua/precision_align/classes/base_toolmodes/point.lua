-- oink.industries
-- lua source: addons/precision-alignment/lua/precision_align/classes/base_toolmodes/point.lua
PrecisionAlign.PointToolMode=PrecisionAlign.Class(PrecisionAlign.ToolMode)
function PrecisionAlign.PointToolMode:__new(Name,SortIndex)
PrecisionAlign.ToolMode.__new(self,PrecisionAlign.CONSTRUCT_POINT,Name,SortIndex)
end

local PA=PrecisionAlign.PA
function PrecisionAlign.SelectNextPoint()
if!PrecisionAlign.Functions.construct_exists(PrecisionAlign.CONSTRUCT_POINT,PrecisionAlign.SelectedPoint)then
 return false
 end

 local NextPoint=nil
 if GetConVar(PrecisionAlign.PA_ .. "shiftclick_overwrite"):GetBool()then

 if PrecisionAlign.SelectedPoint<PrecisionAlign.MAX_CONSTRUCTS then
 NextPoint=PrecisionAlign.SelectedPoint+1
 end
 else

 for i=PrecisionAlign.SelectedPoint+1,PrecisionAlign.MAX_CONSTRUCTS do
 if!PrecisionAlign.Functions.construct_exists(PrecisionAlign.CONSTRUCT_POINT,i)then
 NextPoint=i
 break
 end
 end
 end

 if!NextPoint then
 return false
 end

 PrecisionAlign.SelectedPoint=NextPoint
 local dlist_points=controlpanel.Get(PA).point_window.list_primarypoint
 dlist_points:ClearSelection()
dlist_points:SelectItem(dlist_points:GetLine(PrecisionAlign.SelectedPoint))
return true
end

function PrecisionAlign.PointToolMode:OnClick(Entity,Point,_,Shift,Alt)
if Shift then
 PrecisionAlign.SelectNextPoint()
end

 PrecisionAlign.Functions.set_point(PrecisionAlign.SelectedPoint,Point)

if Alt then
 if PrecisionAlign.ActiveEnt then
 PrecisionAlign.Functions.attach_point(PrecisionAlign.SelectedPoint,PrecisionAlign.ActiveEnt)
elseif PrecisionAlign.Points[PrecisionAlign.SelectedPoint].entity then
 PrecisionAlign.Functions.attach_point(PrecisionAlign.SelectedPoint,nil)
end
 elseif PrecisionAlign.Points[PrecisionAlign.SelectedPoint].entity~=Entity then
 PrecisionAlign.Functions.attach_point(PrecisionAlign.SelectedPoint,Entity)
end
end
