-- oink.industries
-- lua source: addons/cga/lua/d3a/client/cl_motd.lua
local fr
local LAST_PAGE = "Rules"

local function AddTab(menu, name)
    local panel = vgui.Create("DPanel", menu)
	panel.m_bBackground = false
	menu:AddPage(name, panel)
	return panel
end

local start_time

function D3A.OpenMoTD(jail_time)
	if (D3A.Config.MoTD == nil) or (D3A.Config.MoTD == "") or IsValid(fr) then return end

	fr = vgui.Create("dank_ui.frame")
	fr:SetTitle((jail_time and ("Jailed: " .. math.Round((jail_time * 60) - (CurTime() - start_time))) .. " Seconds") or "Welcome!")
	fr:SetSize(ScrW() * 0.9, ScrH() * 0.9)
	fr:Center()
	fr:MakePopup()
	fr:SetSkin("dank_ui")

	local menu = vgui.Create("dank_ui.menu", fr)
	menu:SetPos(0, 29)
	menu:SetSize(fr:GetWide(), fr:GetTall() - 29)
	menu:SetLastPage(LAST_PAGE)
	menu.OnNewPage = function(self, title)
		LAST_PAGE = title
	end
	local tab = AddTab(menu, "Rules")
	local html = vgui.Create("HTML", tab)
	html:SetSize(tab:GetWide() - 2, tab:GetTall() - 2)
	html:SetPos(1, 1)
	html:OpenURL(D3A.Config.MoTD)

	menu:AddButton("Workshop", function() gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=2947244898") end)
	menu:AddButton("Discord", function() gui.OpenURL("https://discord.gg/rkuS7Bj") end)
	menu:AddButton("Forums", function() gui.OpenURL("https://cloud-gaming.co.uk/") end)
	menu:AddButton("Wiki", function() gui.OpenURL("https://wiki.cloud-gaming.co.uk/") end)
	menu:AddButton("Help", function() gui.OpenURL("https://cloud-gaming.co.uk/forum/index.php?/topic/15584-help/") end)
	menu:AddButton("Steam", function() gui.OpenURL("https://steamcommunity.com/groups/cloudgamingeu") end)
	menu:AddButton("Buy Tokens", function() gui.OpenURL("https://cloud-gaming.co.uk/darkrp/store.php") end)
	if (!jail_time) then
		menu:AddButton("Close", function() fr:Close() end)
	end

	if (jail_time) then
		fr:ShowCloseButton(false)
		timer.Create("MotdJail", 1, 0, function()
			if IsValid(fr) then
				fr:SetTitle("Jailed: " .. math.Round((jail_time * 60) - (CurTime() - start_time)) .. " Seconds")
			else
				timer.Remove("MotdJail")
			end
		end)
	end
end

net.Receive("CGA.JailMotd", function()
	local time = net.ReadUInt(7)
	start_time = CurTime()
	D3A.OpenMoTD(time)
end)

function D3A.CloseMoTD()
	if (IsValid(fr)) then fr:Remove() end
end
hook.Add("InitPostEntity", "D3A.OpenMoTD.InitPostEntity", D3A.OpenMoTD)
