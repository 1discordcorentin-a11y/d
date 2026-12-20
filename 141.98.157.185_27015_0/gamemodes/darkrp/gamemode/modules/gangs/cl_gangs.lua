-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/cl_gangs.lua
local LAST_PAGE = "Home"

Gangs.Menu = Gangs.Menu or {}

local OpenMenu = nil

local function CreateNewGangPage(frame)
	local label = vgui.Create("DLabel", frame)
	label:SetText("Enter the desired name of your new gang.")
	label:SetFont("dank_ui.small")
	label:SizeToContents()
	label:SetPos(frame:GetWide() / 2 - label:GetWide() / 2, 40)
	
	local name = vgui.Create( "DTextEntry", frame )
	name:SetSize(frame:GetWide() * 0.8, 25)
	name:SetPos(frame:GetWide() / 2 - name:GetWide() / 2, label.y + label:GetTall() + 5)
	
	local buy = vgui.Create( "DButton", frame )
	buy:SetText("Create gang ("..DarkRP.formatMoney(Gangs.Config.CreationCost)..")")
	buy:SetSize(frame:GetWide() * 0.8, 35)
	buy:SetPos(frame:GetWide() / 2 - buy:GetWide() / 2, name.y + name:GetTall() + 5)
	buy.DoClick = function()
		if LocalPlayer():canAfford(Gangs.Config.CreationCost) then
			if Gangs.IsValidName(string.Trim(name:GetValue())) then
				RunConsoleCommand("gw_create_gang", name:GetValue())
			elseif Cloud.ContainsBadWord(string.Trim(name:GetValue())) then
				Gangs.Notify("That gang name is not allowed.")
			else
				Gangs.Notify("Your gang name must be numbers and letters only.")
			end
			frame:Close()
			timer.Simple(1.1, function()
				OpenMenu()
			end)
		else
			Gangs.Term("cannot_afford")
		end
	end
end

local function GangMenu()
	local w, h = math.Clamp(ScrW() * 0.7, 720, 1920), ScrH() * 0.85

	if !LocalPlayer():GetGang() then
		local frame = vgui.Create("dank_ui.frame")
		frame:SetSize(400, 150)
		frame:SetTitle("Gang Creation")
		frame:Center()
		frame.Title = "Gang Creation"
		CreateNewGangPage(frame)
	else
		local menu = vgui.Create("dank_ui.top_menu")
		menu:SetSize(w, h)
		menu:Center()
		menu:MakePopup()
		menu:SetTitle("Gang Menu")
		menu:SetGradientColor(Gangs.GetUIColor(LocalPlayer():GetGang()))
		menu:SetLastPage(LAST_PAGE)
	menu.OnKeyCodePressed = function(self, key)
		if key == KEY_F4 then
			menu:Close()
		end
	end
		menu.OnNewPage = function(self, title)
			LAST_PAGE = title
			if title == "Rivals" and Gangs.Rivals and Gangs.Rivals.RequestListFromServer then
				Gangs.Rivals.RequestListFromServer()
			end
		end
		local panel = vgui.Create("DPanel", menu)
		menu:AddPage("Home", panel)
		Gangs.CreateHomePage(menu, panel)

		local panel = vgui.Create("DPanel", menu)
		menu:AddPage("Bank", panel)
		if Gangs.CreateBankPage then
			Gangs.CreateBankPage(menu, panel)
		end

		local panel = vgui.Create("DPanel", menu)
		menu:AddPage("Members", panel)
		Gangs.CreateMembersPage(panel)

		local panel = vgui.Create("DPanel", menu)
		menu:AddPage("Ranks", panel)
		Gangs.CreateRanksPage(panel)

		local panel = vgui.Create("DPanel", menu)
		menu:AddPage("Levels", panel)
		Gangs.CreateLevelsPage(menu, panel)

		local panel = vgui.Create("DPanel", menu)
		menu:AddPage("Store", panel)
		Gangs.CreateStorePage(frame, panel)

		local panel = vgui.Create("DPanel", menu)
		menu:AddPage("Leaderboard", panel)
		Gangs.CreateLeaderboardPage(frame, panel)

		local panel = vgui.Create("DPanel", menu)
		menu:AddPage("Rivals", panel)
		Gangs.CreateRivalsPage(menu, panel)

		menu:AddDeferredPage("Recruitment", function(panel)
			Gangs.CreateRecruitmentPage(frame, panel)
		end)

		menu:AddExitButton()

		if LAST_PAGE == "Rivals" and Gangs.Rivals and Gangs.Rivals.RequestListFromServer then
			timer.Simple(0, function()
				if not IsValid(menu) then return end
				Gangs.Rivals.RequestListFromServer()
			end)
		end
	end
end
OpenMenu = GangMenu

net.Receive("Gangs.Menu", function()
	GangMenu()
end)

-- First-person toolgun: gold viewmodel when gang owns the unlock (world model is set on server).
hook.Add("PreDrawViewModel", "Gangs.GoldToolgunVM", function(vm, ply, wep)
	if ply ~= LocalPlayer() then return end
	if not IsValid(vm) then return end

	-- Viewmodel entity is shared/predicted - if we die while holding the toolgun,
	-- the material can persist and "leak" onto other weapons after respawn.
	if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" then
		vm:SetMaterial("")
		vm:SetColor(color_white)
		return
	end

	local gang = LocalPlayer():GetGang()
	local gold = gang and gang ~= "" and Gangs.Cache.HasItem(gang, "gold_gmod_tool")
	if gold then
		vm:SetMaterial("models/shiny")
		vm:SetColor(Color(255, 215, 0, 255))
	else
		vm:SetMaterial("")
		vm:SetColor(color_white)
	end
end)

-- If we switch away from the toolgun into a weapon that doesn't redraw/reset the VM,
-- the shared predicted viewmodel can keep the gold tint. Force a reset on switch-away.
hook.Add("PlayerSwitchWeapon", "Gangs.GoldToolgunVM.Reset", function(ply, old, new)
	if ply ~= LocalPlayer() then return end
	if not IsValid(old) or old:GetClass() ~= "gmod_tool" then return end
	if IsValid(new) and new:GetClass() == "gmod_tool" then return end

	local vm = ply:GetViewModel()
	if not IsValid(vm) then return end

	vm:SetMaterial("")
	vm:SetColor(color_white)
end)

net.Receive("Gangs.Invite", function()
    local gang = net.ReadString()
    local frame = vgui.Create("dank_ui.frame")
    frame.NoPopUp = true
    frame:SetSize(350, 70)
    frame:SetTitle("Gang Invite ["..gang.."]")
    local join = vgui.Create("DButton", frame)
    join:SetSize(frame:GetWide() / 2, frame:GetTall() - 29)
    join:SetPos(0, 29)
    join:SetText("Accept")
    join.DoClick = function()
        RunConsoleCommand("gw_join_gang", gang)
        frame:Close()
    end
    local decline = vgui.Create("DButton", frame)
    decline:SetSize(frame:GetWide() / 2 + 1, frame:GetTall() - 29)
    decline:SetPos(join:GetWide() - 1, 29)
    decline:SetText("Decline")
    decline.DoClick = function()
        frame:Close()
    end
    timer.Simple(59, function()
        if IsValid(frame) then
            frame:Remove()
        end
    end)
end)
