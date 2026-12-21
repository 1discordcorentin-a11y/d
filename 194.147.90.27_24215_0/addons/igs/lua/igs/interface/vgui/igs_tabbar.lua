-- oink.industries
-- lua source: addons/igs/lua/igs/interface/vgui/igs_tabbar.lua
local PANEL={}

local rndx=classicbox.rndx
local barTall=50
local btnWide=70

function PANEL:Init()
self.activity=uigs.Create("igs_multipanel",self)

self.tabBar=uigs.Create("Panel",self)
self.tabBar:SetTall(barTall)
self.tabBar.Paint=function(_,w,h)
surface.SetDrawColor(IGS.col.TAB_BAR)
surface.DrawRect(0,0,w,h)

surface.SetDrawColor(IGS.col.HARD_LINE)
surface.DrawLine(0,0,w,0)
end

 self.btnsPan=uigs.Create("DIconLayout",self.tabBar)
self.btnsPan.Paint=function()end

 self.Buttons={}
end

function PANEL:SetActiveTab(num)
for i,btn in ipairs(self.Buttons)do
 btn.Active=num==i
 end

 self.activity:SetActivePanel(num)
end

function PANEL:GetActiveTab()
return self.activity:GetActivePanel()
end

function PANEL:AddTab(sTitle,panel,sIcon,bActive)
local ID=self.activity:AddPanel(panel,bActive)

local button=uigs.Create("DButton",function(btn)
btn:SetSize(btnWide,50)
btn:SetText("")

btn:SetFont("igs.24")

btn.DoClick=function(s)
self:SetActiveTab(s.ID)
end






 btn.Paint=function(s,w,h)
if s.Active then
 surface.SetDrawColor(IGS.col.HIGHLIGHTING)
surface.SetTextColor(IGS.col.HIGHLIGHTING)
else
 surface.SetDrawColor(IGS.col.HIGHLIGHT_INACTIVE)
surface.SetTextColor(IGS.col.HIGHLIGHT_INACTIVE)
end

 if sIcon then
 surface.SetMaterial(Material(sIcon))
surface.DrawTexturedRect(w/ 2 - 32/ 2,3,32,32)
end

 if sTitle then
 surface.SetFont("igs.15")

local tw=surface.GetTextSize(sTitle)
surface.SetTextPos(w/ 2 - tw/ 2,32+3)

surface.DrawText(sTitle)
end
 end

 btn.ID=ID
 btn.Tab=panel
 btn.Active=bActive
 end)

function button:Name()
return sTitle
 end

 self.btnsPan:Add(button)
table.insert(self.Buttons,button)


self.btnsPan:SetSize(#self.Buttons*btnWide,barTall)
self.btnsPan:SetPos((self:GetWide()- self.btnsPan:GetWide())/ 2)


return button
end

function PANEL:PerformLayout()
self.tabBar:SetWide(self:GetWide())
self.tabBar:SetPos(0,self:GetTall()- self.tabBar:GetTall())

self.activity:SetSize(self.tabBar:GetWide(),self:GetTall()- barTall)
end

function PANEL:Paint(w,h)
rndx.Draw(0,0,0,w,h,IGS.col.ACTIVITY_BG)
end

vgui.Register("igs_tabbar",PANEL,"Panel")
