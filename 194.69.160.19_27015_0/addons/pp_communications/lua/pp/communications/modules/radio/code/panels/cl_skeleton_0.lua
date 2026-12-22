-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/panels/cl_skeleton.lua
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local B=PP.UI.Embedded
local PANEL={}
function PANEL:Init()
    self.isRadioContainer=true
    B.InitializeScreen(self,function() return aradio.noSignal end)
end
function PANEL:ToggleBack(visible) B.ToggleBack(self,visible) end
function PANEL:Paint(w,h) B.Background(self,w,h) end
function PANEL:aradio_Alert(str)
    if not str or IsValid(self.alarmPanel) then return end
    self.alarmPanel=vgui.Create("aradioAlert",self)
    self.alarmPanel:SetText(aradio.Lang[str] and aradio.L(str) or str)
end
vgui.Register("aradioSkeleton",PANEL,"DPanel")

