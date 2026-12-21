-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/spawnmenu/toolmenu.lua

include("toolpanel.lua")

local PANEL={}




function PANEL:Init()

self.ToolPanels={}

self:LoadTools()

self:SetFadeTime(0)

end




function PANEL:LoadTools()

local tools=spawnmenu.GetTools()

for strName,pTable in pairs(tools)do

 self:AddToolPanel(strName,pTable)

end

end




function PANEL:AddToolPanel(Name,ToolTable)




local Panel=vgui.Create("ToolPanel")
Panel:SetTabID(Name)
Panel:LoadToolsFromTable(ToolTable.Items)
Panel.PropertySheet=self
 Panel.PropertySheetTab=self:AddSheet(ToolTable.Label,Panel,ToolTable.Icon).Tab

 self.ToolPanels[ Name]=Panel

end




function PANEL:Paint(w,h)

DPropertySheet.Paint(self,w,h)

end




function PANEL:GetToolPanel(id)

return self.ToolPanels[ id]

end

vgui.Register("ToolMenu",PANEL,"DPropertySheet")
