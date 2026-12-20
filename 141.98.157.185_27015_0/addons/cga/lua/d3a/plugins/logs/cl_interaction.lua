-- oink.industries
-- lua source: addons/cga/lua/d3a/plugins/logs/cl_interaction.lua
local function InfoToString(info)
	local str = ""
	for k, v in pairs(info) do
		if istable(v) then continue end
		if k == "date" then continue end
		str = str .. k .. ": " .. v .. " "
	end
	return str
end

function Logs.InteractionMenu(id, data)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(math.Clamp(ScrW() * 0.75, 640, 1920), ScrH() * 0.85)
	fr:Center()
	fr:SetTitle("Interaction")
	local view_scene = vgui.Create("DButton", fr)
	view_scene:SetSize(fr:GetWide() * 0.5, 30)
	view_scene:SetPos(fr.btnClose.x - view_scene:GetWide(), 0)
	view_scene:SetText("View How Interaction Started (3D)")
	view_scene.DoClick = function()
		RunConsoleCommand("_scene", id)
		fr:Close()
	end
	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)
	scroll:SetPos(0, 30)
	local start_time
	for k, v in SortedPairsByMemberValue(data, "time", true) do
		if !start_time then start_time = v.time end
		local info = Logs.Types[v.event] || Logs.FindParentLogType(v.event)
		local pnl = Logs.CreateRow(k, v, info, scroll)
		scroll:AddItem(pnl)
	end
end
