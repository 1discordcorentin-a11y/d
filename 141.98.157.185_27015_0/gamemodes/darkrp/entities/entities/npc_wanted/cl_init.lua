-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_wanted/cl_init.lua
include( 'shared.lua' )

net.Receive("Wanted.Remover", function()
	local ent = net.ReadEntity()

	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(500, 175)
	frame:Center()
	frame:SetTitle("Wanted Status")
	local lbl = DankUI.CreateLabel(frame, "My names Gareth. My wife works within the PD.\nI can remove your wanted status.\nI want £25k upfront and you will need to collect a package for me.\nThis isn't an easy job. I suggest you arm yourself.", "cg.font.20")
	lbl:SetPos(5, 35)
	local accept = vgui.Create("DButton", frame)
	accept:SetText("Accept (£25k)")
	accept:SetSize(frame:GetWide() / 2 - 7.5, 40)
	accept:SetPos(frame:GetWide() - accept:GetWide() - 5, frame:GetTall() - 45)
	accept.DoClick = function()
		if LocalPlayer():canAfford(25000) then
			net.Start("Wanted.Remover")
				net.WriteEntity(ent)
			net.SendToServer()
		else
			DarkRP.NotifyWithID("You cannot afford this.")
		end
		frame:Close()
	end
	local decline = vgui.Create("DButton", frame)
	decline:SetSize(accept:GetSize())
	decline:SetPos(accept.x - accept:GetWide() - 5, accept.y)
	decline:SetText("Decline")
end)
