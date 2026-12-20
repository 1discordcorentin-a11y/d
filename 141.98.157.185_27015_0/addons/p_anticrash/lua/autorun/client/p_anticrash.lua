-- oink.industries
-- lua source: addons/p_anticrash/lua/autorun/client/p_anticrash.lua
--
-- Made by http://steamcommunity.com/id/aStonedPenguin
--

local color_white	= Color(255,255,255)
local color_red 	= Color(255,0,0)
local color_black 	= Color(0,0,0)

local NextReTry = false
local IsCrashed = false
local ReconnectTime = 0
local Crash_Frame

surface.CreateFont ('AntiCrash.Font', {
	font = 'Roboto',
	size = 30,
	weight = 300
})


local function StartAutoconect()
	LocalPlayer():ChatPrint('Hold on a second...') 
	LocalPlayer():ChatPrint('Something might of gone wrong, or this could be a restart.')

	ReconnectTime = CurTime() + 42

	if IsValid(Crash_Frame) then Crash_Frame:Remove() end

	Crash_Frame = vgui.Create('DFrame')
	Crash_Frame:SetSize(500, 125)
	Crash_Frame:Center()
	Crash_Frame:SetTitle('')
	Crash_Frame:ShowCloseButton(false)
	Crash_Frame.btnMinim:SetVisible(false)
	Crash_Frame.btnMaxim:SetVisible(false)
	function Crash_Frame:Paint(w, h)
		local delta = ReconnectTime - CurTime()
		surface.SetDrawColor(50, 50, 50, 254)
		surface.DrawRect(0,0, w, h)
		surface.SetDrawColor(0, 102, 153, 253) 
		surface.DrawOutlinedRect(0,0,w,h)

		draw.SimpleText('Do not discconect! The issue may pass.', 'AntiCrash.Font', w/2, 25, color_white, TEXT_ALIGN_CENTER)
		draw.SimpleText("Reconnect in: " .. math.ceil(delta), 'AntiCrash.Font', w*0.5, 65, delta % 1 < 0.2 and color_red or color_white, TEXT_ALIGN_CENTER)
	end
end

net.Receive('_AntiCrash', function()
	NextReTry = CurTime() + 6
	IsCrashed = false
	if IsValid(Crash_Frame) then
		Crash_Frame:Remove()
	end
end)

timer.Simple(15, function()
	hook.Add('Think', 'AntiCrash.Think', function()
		if NextReTry and not IsCrashed then
			if NextReTry < CurTime() then
				IsCrashed = true
				StartAutoconect()
			end
		end
		if IsCrashed then
			if ReconnectTime <= CurTime() then
				RunConsoleCommand('retry')
			end 
		end
	end)
end)
