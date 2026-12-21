-- oink.industries
-- lua source: addons/starfallex/lua/starfall/editor/tabhandlers/tab_settings.lua
local TabHandler={
ControlName="sf_settings",
IsEditor=false,
DefaultTitle="Settings",
}
local PANEL={}





function TabHandler:Init()
end

function TabHandler:RegisterSettings()

end

function TabHandler:Cleanup()
end

function TabHandler:OnThemeChange()
end

local EMPTY_FUNC=function()end



function PANEL:Init()

local theme=SF.Editor.Themes.CurrentTheme
 local categories=SF.Editor.editor:GetSettings()


self:SetPaintBackground(true)
self:SetBackgroundColor(theme.background)


local leftMenu=vgui.Create("DListLayout",self)
leftMenu:Dock(LEFT)
leftMenu:SetWide(200)
leftMenu:DockPadding(5,5,5,5)
leftMenu:SetPaintBackground(true)
leftMenu:SetBackgroundColor(theme.line_highlight)
self.leftMenu=leftMenu


 local tabPanel=vgui.Create("DListLayout",self)
tabPanel:Dock(FILL)

local function selectCat(cat)
for name,data in pairs(categories)do
 data.panel:SetVisible(false)
data.button.backgroundCol=nil
 end
 categories[cat].panel:SetVisible(true)
end

 for name,data in SortedPairs(categories)do
 local data=categories[name]
local button=vgui.Create("StarfallButton")
button.PerformLayout=EMPTY_FUNC
 button:SetSize(200,40)
button:DockMargin(0,0,0,2)
button:SetText(name)
button:SetIcon(data.icon)
button:SetToolTip(data.description)
button.DoClick=function(self)
selectCat(name)
self.backgroundCol=SF.Editor.colors.med
 end

 data.button=button

 data.panel:SetParent(tabPanel)
data.panel:Dock(FILL)
data.panel:DockMargin(10,10,10,10)
data.panel:SetVisible(false)

leftMenu:Add(button)
end
 selectCat(next(categories))
leftMenu:PerformLayout()

end

function PANEL:OnThemeChange(theme)
self:SetPaintBackground(true)
self:SetBackgroundColor(theme.background)
self.leftMenu:SetPaintBackground(true)
self.leftMenu:SetBackgroundColor(theme.line_highlight)
end

function PANEL:OnFocusChanged(gained)

end

function PANEL:Validate(movecarret)

end

function PANEL:GetCode()
return ""
end



vgui.Register(TabHandler.ControlName,PANEL,"DPanel")
return TabHandler
