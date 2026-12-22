-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/panels/cl_alert.lua
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local B=PP.UI.Embedded
local PANEL={}
function PANEL:Init() B.Alert(self,aradio.L("UnauthAction"),aradio.L("Understood")) end
function PANEL:SetText(text) self.subtxt:SetText(text or "") end
vgui.Register("aradioAlert",PANEL,"DPanel")

