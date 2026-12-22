-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/panels/cl_freqmenu.lua
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local B=PP.UI.Embedded
local PANEL={}
function PANEL:Init()
    local actor=aradio:GetCommandActor(LocalPlayer())
    local function voice(hear)
        if IsValid(self) and aradio:IsCommandActor(LocalPlayer(),actor) and aradio.NetCD(LocalPlayer(),"StateChange",.5) then aradio:ToggleVoiceState(hear,actor) end
    end
    local _,buttons=B.RadioHome(self.main,function()
        return {muted=aradio.stateMuted,deaf=aradio.stateHear}
    end,{micro=function() voice(false) end,audio=function() voice(true) end})
    self.PPButtons=buttons
    aradio.playerscrolllist=nil
    self.PaintOver=function() end
    B.HideCursor(self)
end
vgui.Register("aradioFreqMenu",PANEL,"aradioSkeleton")

