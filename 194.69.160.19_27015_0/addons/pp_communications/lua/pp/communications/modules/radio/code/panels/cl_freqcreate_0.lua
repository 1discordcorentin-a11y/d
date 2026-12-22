-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/panels/cl_freqcreate.lua
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local B=PP.UI.Embedded
local PANEL={}
function PANEL:Init()
    local actor=aradio:GetCommandActor(LocalPlayer())
    self.PPForm=B.Credentials(self.main,{
        title=aradio.L("FreqChoice"),name=aradio.L("FreqID"),password=aradio.L("Password"),
        list=aradio.L("FreqList"),submit=aradio.L("FreqContinue")
    },function(field)
        local panel=vgui.Create("aradioFreqList",aradio.MainDerma)
        panel.EndSelection=function(_,value) if IsValid(field) then field:SetValue(value) end end
    end,function(name,password)
        if not IsValid(self) or not aradio:IsCommandActor(LocalPlayer(),actor) then return end
        local channel=aradio.Channels[name]
        if channel then
            if aradio.Config.RadioGroups[name] and not aradio.Config.RadioGroups[name][team.GetName(LocalPlayer():Team())] then
                aradio:Notif("Join_BadTeam") return
            elseif channel.hasPassword and not password then
                aradio:Notif("Join_MissingPassword") return
            end
        end
        if not name then aradio:Notif("ChannelNameInvalid") return
        elseif LocalPlayer().aradioChannelID then aradio:Notif("AlreadyInAChannel") return
        elseif #name>16 then aradio:Notif("ChannelTooLong") return
        elseif #name<2 then aradio:Notif("ChannelTooShort") return end
        password=isstring(password) and password or ''
        if #password>128 or not aradio:BeginCommand('aradio:ChannelUpdate',actor) then return end
        net.WriteBool(false)
        net.WriteString(name)
        net.WriteString(password)
        net.SendToServer()
    end)
    B.HideCursor(self)
end
vgui.Register("aradioFreqCreate",PANEL,"aradioSkeleton")

