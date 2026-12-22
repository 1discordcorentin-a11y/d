-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/_core/cl_ui.lua
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local B=PP.UI.Embedded
local p=FindMetaTable("Panel")
function p:aradio_RemoveCursor() B.HideCursor(self) end
function p:ARadio_AskTextEntry(text,maximum)
    return B.EditValue(self,text,maximum,nil,function(value)
        self:SetText(value)
        if self.textChange then self:textChange(value) end
        if self.textEnd then self:textEnd(value,value) end
    end)
end

function aradio:Notif(str)
	local last_pnl = aradio.MainDerma
	if !last_pnl or !IsValid(last_pnl) then return end

	for i=1, 5 do
		local childs = last_pnl:GetChildren()
		local found = false

		for k, v in ipairs(childs) do
			if v.isRadioContainer then
				last_pnl = v
				found = true
				continue
			end
		end

		if !found then break end
	end

	last_pnl:aradio_Alert(str)
end

net.Receive("aradio:Notif", function()
	aradio:Notif(net.ReadString())
end)

function aradio:ResetDerma()
	if IsValid(aradio.MainDerma) then
		local oldpnl = aradio.MainDerma
		aradio.MainDerma = vgui.Create("aradioFreqMenu")
		aradio.MainDerma:SetPos((ScrW() - 640)*0.1, 100)

		oldpnl:Remove()
	end
end

hook.Add("HUDPaint","aradio:HUD",function()
    local ply=LocalPlayer()
    if not IsValid(ply) or not PPGM.RadioPolicy:IsRadioPlayer(ply) then return end
    if PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(ply) then return end
    local channel=ply.aradioChannelID
    local transmitting=channel~=nil and ply:IsSpeaking()
        and aradio.CanHearTransmission and aradio.CanHearTransmission(ply)
    PP.UI.HUD.RadioStatus(aradio.stateMuted,aradio.stateHear,aradio.Config.HUDHeight,
        channel, aradio.noSignal or not PPGM.RadioPolicy:Online(ply), transmitting)
end)
hook.Remove("Think","aradio:VoiceKeys")

