-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/carry/cl_carry.lua
local next_send
local red = Color(100, 50, 50)
function Carry.ShowHint(k)
	if Carry.CanPickUp(LocalPlayer(), k) && !k:GetCarried() then
		draw.SimpleTextOutlined("[G] To Pick Up", "Trebuchet24", ScrW() / 2, ScrH() / 1.9, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
		if !LocalPlayer():IsTyping() && input.IsKeyDown(KEY_G) && (!next_send || next_send < CurTime()) then
			net.Start("Carry")
				net.WriteBit(1)
				net.WriteEntity(k)
			net.SendToServer()
			next_send = CurTime() + 1.25
		end
		return true
	elseif k.IsLocker && LocalPlayer():isCP() && k:GetColor() == red then
		local key = input.LookupBinding("+use") or "use"
		draw.SimpleTextOutlined("["..key:upper().."] To Return", "Trebuchet24", ScrW() / 2, ScrH() / 1.9, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
		return true
	end
end

hook.Add("HUDPaint", "Carry", function()
	if LocalPlayer():GetNetVar("carrying") then
		draw.SimpleTextOutlined("[G] To Drop", "Trebuchet24", ScrW() / 2, ScrH() / 1.9, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
		if !LocalPlayer():IsTyping() && input.IsKeyDown(KEY_G) && (!next_send || next_send < CurTime()) then
			net.Start("Carry")
				net.WriteBit(0)
			net.SendToServer()
			next_send = CurTime() + 0.75
		end
	end
end)
