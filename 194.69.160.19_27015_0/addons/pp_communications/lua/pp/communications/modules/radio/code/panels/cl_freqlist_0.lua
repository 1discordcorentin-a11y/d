-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/panels/cl_freqlist.lua
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local B=PP.UI.Embedded
local PANEL={}
function PANEL:Init()
    self:ToggleBack(true)
    local open,restricted={},{}
    local teamName=team.GetName(LocalPlayer():Team())
    for id,channel in pairs(aradio.Channels) do
        local group=aradio.Config.RadioGroups[id]
        if not group then
            open[#open+1]={id=id,label=id,locked=channel.password==true}
        elseif group[teamName] then
            restricted[#restricted+1]={id=id,label=id,locked=true}
        end
    end
    local function byName(a,b) return a.label<b.label end
    table.sort(open,byName) table.sort(restricted,byName)
    self.PPList,self.PPButtons=B.Choices(self.main,{
        {label=aradio.L("Available"),items=open},{label=aradio.L("Restrained"),items=restricted}
    },function(id)
        if self.EndSelection then self:EndSelection(id) end
        self.back:DoClick()
    end)
    B.HideCursor(self)
end
vgui.Register("aradioFreqList",PANEL,"aradioSkeleton")

