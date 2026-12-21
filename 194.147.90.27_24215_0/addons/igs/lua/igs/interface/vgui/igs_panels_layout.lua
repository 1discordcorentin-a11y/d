-- oink.industries
-- lua source: addons/igs/lua/igs/interface/vgui/igs_panels_layout.lua



local PANEL={}

function PANEL:Init()
self.name="Untitled"
self.panels={}

self.current_line=1


end

function PANEL:SetName(sName)
if!sName then return end

 self.name=sName

 self.title=self.title||uigs.Create("DLabel",function(title)
title:SetSize(self:GetWide()- 10 - 10,30)
title:SetPos(10,10)
title:SetFont("igs.24")


self.last_y=10+30
 end,self)

self.title:SetText(self.name)

return self.title
end

function PANEL:GetLineWide(iLine)
local w=0
 for _,pan in ipairs(self.panels[iLine])do
 w=w+pan:GetWide()
end


 return w+(#self.panels[iLine]- 1)*10
end






function PANEL:GetCurrentLine()
return self.panels[self.current_line]
end


function PANEL:GetY()
local y=(#self.panels - 1)*(self.elements_tall+10)

return self.title&&(y+10+30)||y
end

function PANEL:Add(panel)
panel:SetParent(self)


self.elements_tall=self.elements_tall||panel:GetTall()

self.panels[self.current_line]=self.panels[self.current_line]||{}
table.insert(self.panels[self.current_line],panel)

local line_wide=self:GetLineWide(self.current_line)

local borders=!self.disabled_align&&(self:GetWide()- line_wide)/ 2
 local line_panels=self:GetCurrentLine()

for i,pan in ipairs(line_panels)do


 if i==1 then
 pan:SetPos(self.disabled_align&&10||borders,self:GetY())
else
 local x,y=line_panels[i - 1]:GetPos()
pan:SetPos(x+line_panels[i - 1]:GetWide()+10,y)
end
 end









 if line_wide+10+panel:GetWide()>self:GetWide()then





 self.current_line=self.current_line+1
 end

 self:PerformLayout()
end

function PANEL:PerformLayout()
self:SetHeight(self:GetY()+self.elements_tall)
end


function PANEL:DisableAlignment(bDisable)
self.disabled_align=bDisable
end


vgui.Register("igs_panels_layout",PANEL,"Panel")
