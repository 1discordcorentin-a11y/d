-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/spawnmenu/creationmenu.lua

include("creationmenu/manifest.lua")

local PANEL={}

function PANEL:Init()

self.CreationTabs={}

self:SetFadeTime(0)
self:Populate()

end

function PANEL:GetCreationTab(id)

return self.CreationTabs[ id]

end

function PANEL:GetCreationTabs()

return self.CreationTabs

end

function PANEL:Populate()

local tabs=spawnmenu.GetCreationTabs()

for k,v in SortedPairsByMemberValue(tabs,"Order")do






 local pnl=vgui.Create("Panel")

local tab=self:AddSheet(k,pnl,v.Icon,nil,nil,v.Tooltip)
self.CreationTabs[ k]=tab




 timer.Simple(0,function()
if!IsValid(pnl)then return end
 local childpnl=v.Function()
childpnl:SetParent(pnl)
childpnl:Dock(FILL)

self.CreationTabs[ k].ContentPanel=childpnl
 end)

end

end

vgui.Register("CreationMenu",PANEL,"DPropertySheet")
