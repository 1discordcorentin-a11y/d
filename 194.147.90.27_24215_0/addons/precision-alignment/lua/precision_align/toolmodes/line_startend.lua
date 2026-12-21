-- oink.industries
-- lua source: addons/precision-alignment/lua/precision_align/toolmodes/line_startend.lua
local MODE=PrecisionAlign.LineToolMode("Start / End (Alt)",2000)

function MODE:OnClick(Entity,Point,_,Shift,Alt)
if Shift then
 PrecisionAlign.SelectNextLine()
end


 if Alt then
 PrecisionAlign.Functions.set_line(PrecisionAlign.SelectedLine,nil,Point,nil,nil)
else
 PrecisionAlign.Functions.set_line(PrecisionAlign.SelectedLine,Point,nil,nil,nil)


if PrecisionAlign.Functions.construct_exists(PrecisionAlign.CONSTRUCT_LINE,PrecisionAlign.SelectedLine)&&PrecisionAlign.Lines[PrecisionAlign.SelectedLine].entity~=Entity then
 PrecisionAlign.Functions.attach_line(PrecisionAlign.SelectedLine,Entity)
end
 end
end
