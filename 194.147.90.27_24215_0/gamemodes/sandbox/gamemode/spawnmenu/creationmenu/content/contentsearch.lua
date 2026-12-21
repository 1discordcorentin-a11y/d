-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/spawnmenu/creationmenu/content/contentsearch.lua

AddCSLuaFile()

PANEL.Base="Panel"

function PANEL:Init()

self.CurrentSearch=""
self.OldResults=-1
 self.RebuildResults=false

 self:Dock(TOP)
self:SetHeight(20)
self:DockMargin(0,0,0,3)

self.Search=self:Add("DTextEntry")
self.Search:Dock(FILL)
self.Search:SetPlaceholderText("#spawnmenu.search")

self.Search.OnEnter=function()self:RefreshResults()end
 self.Search.OnFocusChanged=function(_,b)if b then self.ContentPanel:SwitchPanel(self.PropPanel)end end
 self.Search:SetTooltip("#spawnmenu.enter_search")

local btn=self.Search:Add("DImageButton")

btn:SetImage("icon16/magnifier.png")
btn:SetText("")
btn:Dock(RIGHT)
btn:DockMargin(4,2,4,2)
btn:SetSize(16,16)
btn:SetTooltip("#spawnmenu.press_search")
btn.DoClick=function()
self:RefreshResults()
end

 self.Search.OnKeyCode=function(p,code)

if code==KEY_F1 then hook.Run("OnSpawnMenuClose")end
 if code==KEY_ESCAPE then hook.Run("OnSpawnMenuClose")end

 end

 self.PropPanel=vgui.Create("ContentContainer",self)
self.PropPanel:SetVisible(false)
self.PropPanel:SetTriggerSpawnlistChange(false)


local Header=self:Add("ContentHeader")
Header:SetText("#spawnmenu.enter_search")
self.PropPanel:Add(Header)

end

function PANEL:Paint()



if self.RebuildResults then
 self.RebuildResults=false
 self:RefreshResults(self.CurrentSearch)
end
end

function PANEL:SetSearchType(stype,hookname)
self.m_strSearchType=stype
 hook.Add(hookname,"AddSearchContent_".. hookname,function(pnlContent,tree,node)
self.ContentPanel=pnlContent
 end)
hook.Add("SearchUpdate","SearchUpdate_".. hookname,function()
if!g_SpawnMenu:IsVisible()then self.RebuildResults=true return end
 self:RefreshResults(self.CurrentSearch)
end)


if hookname!="PopulateContent"then return end

 g_SpawnMenu.SearchPropPanel=self.PropPanel
 hook.Add("StartSearch","StartSearch",function()

if g_SpawnMenu:IsVisible()then return hook.Run("OnSpawnMenuClose")end

 if gui.IsGameUIVisible()then return end

 hook.Run("OnSpawnMenuOpen")
hook.Run("OnTextEntryGetFocus",self.Search)

self.Search:RequestFocus()
self.Search:SetText("")





timer.Simple(0.1,function()g_SpawnMenu:SetHangOpen(false)end)

self.ContentPanel:SwitchPanel(self.PropPanel)

end)
end

function PANEL:RefreshResults(str)

if!str then
 self.CurrentSearch=self.Search:GetText()
str=self.CurrentSearch
 self.OldResults=-1
 else

 if self.ContentPanel.SelectedPanel!=self.PropPanel then
 return
 end
 end

 if!str||str==""then return end

 local results=search.GetResults(str,self.m_strSearchType,GetConVarNumber("sbox_search_maxresults"))
for id,result in ipairs(results)do
 if!IsValid(result.icon)then ErrorNoHalt("Failed to create icon for "..(result.words&&isstring(result.words[ 1])&&result.words[ 1]||result.text).. "\n")continue end
 result.icon:SetParent(vgui.GetWorldPanel())
end


 if self.OldResults==#results then
 for id,result in ipairs(results)do
 if IsValid(result.icon)then result.icon:Remove()end
 end
 return
 end
 self.OldResults=#results

 self.PropPanel:Clear()

local Header=self:Add("ContentHeader")
Header:SetText(#results .. " Results for \"".. str .. "\"")
self.PropPanel:Add(Header)

for k,v in ipairs(results)do
 self:AddSearchResult(v.text,v.func,v.icon)
end

 self.PropPanel:SetParent(self.ContentPanel)
self.ContentPanel:SwitchPanel(self.PropPanel)

end

function PANEL:AddSearchResult(text,func,icon)

if!IsValid(icon)then return end

 icon:SetParent(self.PropPanel)
self.PropPanel:Add(icon)

end
