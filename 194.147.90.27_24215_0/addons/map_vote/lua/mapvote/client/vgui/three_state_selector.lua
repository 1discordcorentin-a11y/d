-- oink.industries
-- lua source: addons/map_vote/lua/mapvote/client/vgui/three_state_selector.lua

local PANEL={}
function PANEL:Init()
self.state=0

 self.on=self:newStateButton("Включить",1,MapVote.style.colorGreen)
self.off=self:newStateButton("Отключить",-1,MapVote.style.colorRed)
self.clear=self:newStateButton("Сбросить",0)
end


function PANEL:newStateButton(name,state,selectedColor)
local button=vgui.Create("DButton",self)
button:SetText(name)
button:SetFont("CBFont")
button:SetTextColor(MapVote.style.colorTextPrimary)
button:Dock(TOP)
button:DockMargin(1,1,1,1)

button.DoClick=function()
self.state=state
 self:OnStateChange(self.state)
end
 button.Paint=function(_,w,h)
if self.state~=0&&self.state==state then
 draw.RoundedBox(3,0,0,w,h,selectedColor)
return
 end
 draw.RoundedBox(3,0,0,w,h,MapVote.style.colorSecondaryFG)
end

 return button
end

function PANEL:SetState(state)
self.state=state
end

function PANEL:OnStateChange(_)

end

function PANEL:GetButtonsHeight()
return self.on:GetTall()*3+8
end

function PANEL:Paint(w,h)
draw.RoundedBox(3,0,0,w,h,MapVote.style.colorSecondaryBG)
end

vgui.Register("MapVote_3StateSelect",PANEL,"Panel")
