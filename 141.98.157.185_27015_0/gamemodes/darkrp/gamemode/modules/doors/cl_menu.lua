-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/doors/cl_menu.lua
local AdminMenu
local fr
local ent
local doorOptions = {
	{
		Name 	= 'Sell',
		DoClick = function()
			RunConsoleCommand("say", "/selldoor")
			fr:Close()
		end,
	},
	{
		Name 	= 'Add Co-Owner',
		Check 	= function()
			return (player.GetCount() > 1)
		end,
		DoClick = function()
			local entry = vgui.Create("dank_ui.entry")
			entry:PlayerAutoComplete()
			entry:SetQuestion("Add a player to your door.")
			entry.OnClose = function()
				fr:SetVisible(true)
			end
			entry.OnYes = function(s, v)
				fr:SetVisible(true)
				if isstring(v) then
					DarkRP.Notify("Please select a player from the drop down list.", NOTIFY_ERROR)
					return
				end
				RunConsoleCommand("say", "/addowner " .. v:SteamID())
			end
			fr:SetVisible(false)
		end,
	},
	{
		Name 	= 'Remove Co-Owner',
		Check 	= function()
			return (ent:DoorGetCoOwners() ~= nil) and (#ent:DoorGetCoOwners() > 0)
		end,
		DoClick = function()
			local entry = vgui.Create("dank_ui.entry")
			entry:PlayerAutoComplete(ent:DoorGetCoOwners())
			entry:SetQuestion("Remove a player from your door.")
			entry.OnClose = function()
				fr:SetVisible(true)
			end
			entry.OnYes = function(s, v)
				if isstring(v) then
					DarkRP.Notify("Please select a player from the drop down list.", NOTIFY_ERROR)
					return
				end
				RunConsoleCommand("say", "/removeowner " .. v:SteamID())
				fr:SetVisible(true)
			end
			fr:SetVisible(false)
		end,
	},
	{
		Name 	= 'Toggle gang door',
		Check 	= function()
			return (player.GetCount() > 1) and (LocalPlayer():GetGang() ~= nil)
		end,
		DoClick = function()
			RunConsoleCommand("say", "/setgangdoor")
		end,
	},
	{
		Name 	= 'Add gang to door',
		Check 	= function()
			return ent:DoorGangOwned() and (LocalPlayer():GetGang() ~= nil) and (ent:DoorGetExtraGang() == nil)
		end,
		DoClick = function()
			local m = DermaMenu()
			for id, name in SortedPairsByValue(Gangs.Cache.GetNames()) do
				if name ~= LocalPlayer():GetGang() then
					m:AddOption(name, function()
						RunConsoleCommand("say", "/setdoorgang " .. name)
					end)
				end
			end
			m:Open()
		end,
	},
	{
		Name 	= 'Remove gang from door',
		Check 	= function()
			return ent:DoorGangOwned() and (ent:DoorGetExtraGang() ~= nil)
		end,
		DoClick = function()
			RunConsoleCommand("say", "/setdoorgang")
		end,
	},
	{
		Name 	= 'Admin options',
		Check 	= function()
			return LocalPlayer():IsSuperAdmin()
		end,
		DoClick = function(self)
			fr:Close()
			AdminMenu()
		end,
	},
}

local function DoorMenu()
	if IsValid(fr) then fr:Close() end
	ent = LocalPlayer():GetEyeTrace().Entity
	if IsValid(ent) and ent:IsDoor() and ent:DoorOwnedBy(LocalPlayer()) and (ent:GetPos():DistToSqr(LocalPlayer():GetPos()) < 13225) then
		fr = vgui.Create("dank_ui.frame")
		fr:SetTitle("Door Options")
		fr:Center()
		fr.Think = function(self)
			ent = LocalPlayer():GetEyeTrace().Entity
			if not IsValid(ent) or (ent:GetPos():DistToSqr(LocalPlayer():GetPos()) > 13225) then
				fr:Close()
			end
		end

		local count = -1
		local x, y = 0, 29
		for k, v in ipairs(doorOptions) do
			if (v.Check == nil) or (v.Check(ent) == true) then
				count = count + 1
				fr:SetSize(ScrW() * .125, ((count + 1) * 49) + (y + 1))
				fr:Center()
				local btn = vgui.Create("DButton", fr)
				btn:SetPos(x, (count * 49) + y)
				btn:SetSize(fr:GetWide(), 50)
				btn:SetText(v.Name)
				btn.DoClick = v.DoClick
			end
		end
	elseif IsValid(ent) and ent:IsDoor() and (ent:GetPos():DistToSqr(LocalPlayer():GetPos()) < 13225) and ent:DoorIsOwnable() then
		RunConsoleCommand("say", "/buydoor")
	end

	if LocalPlayer():IsSuperAdmin() and IsValid(ent) and ent:IsDoor() and (ent:GetPos():DistToSqr(LocalPlayer():GetPos()) < 13225) and !ent:DoorOwnedBy(LocalPlayer()) then
		AdminMenu()
	end
end
net.Receive("DarkRP.KeysMenu", DoorMenu)
GM.ShowTeam = DoorMenu

local adminOptions = {
	{
		Name 	= 'Toggle Ownable',
		DoClick = function()
			RunConsoleCommand("say", "/toggleownable")
		end,
	},
	{
		Name 	= 'Set Team Own',
		DoClick = function()
			local m = DermaMenu()
			for k, v in pairs(RPExtraTeams) do
				m:AddOption(v.name, function()
					RunConsoleCommand("say", "/setdoorteam " .. k)
				end)
			end
			m:Open()
		end,
	},
	{
		Name 	= 'Set Group Own',
		DoClick = function()
			local m = DermaMenu()
			for k, v in pairs(DarkRP.DoorGroups) do
				m:AddOption(DarkRP.DoorGroupIDToName[k], function()
					RunConsoleCommand("say", "/setdoorgroup " .. k)
				end)
			end
			m:Open()
		end,
	},
}

AdminMenu = function()
	if IsValid(fr) then fr:Close() end
	if !LocalPlayer():IsSuperAdmin() then return end
	ent = LocalPlayer():GetEyeTrace().Entity
	if IsValid(ent) and ent:IsDoor() and (ent:GetPos():DistToSqr(LocalPlayer():GetPos()) < 13225) then
		fr = vgui.Create("dank_ui.frame")
		fr:SetTitle("Admin Door Options")
		fr:Center()
		fr.Think = function(self)
			ent = LocalPlayer():GetEyeTrace().Entity
			if not IsValid(ent) or (ent:GetPos():DistToSqr(LocalPlayer():GetPos()) > 13225) then
				fr:Close()
			end
		end

		local count = -1
		local x, y = 0, 29
		for k, v in ipairs(adminOptions) do
			if (v.Check == nil) or (v.Check(ent) == true) then
				count = count + 1
				fr:SetSize(ScrW() * .125, ((count + 1) * 49) + (y + 1))
				fr:Center()
				local btn = vgui.Create("DButton", fr)
				btn:SetPos(x, (count * 49) + y)
				btn:SetSize(fr:GetWide(), 50)
				btn:SetText(v.Name)
				btn.DoClick = v.DoClick
			end
		end
	end
end
concommand.Add("darkrp_dooradminmenu", AdminMenu)
