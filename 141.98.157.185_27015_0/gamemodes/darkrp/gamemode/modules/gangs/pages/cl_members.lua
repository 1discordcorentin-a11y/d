-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/pages/cl_members.lua
local function UpdateRank(rank, option)
	if Gangs.Permissions.CanTarget(gang, option.data.rank) and LocalPlayer():SteamID64() != option.data.steamid then
		RunConsoleCommand("gw_set_rank", option.data.steamid, rank) 
		option:SetText(Gangs.Cache.GetRankName(LocalPlayer():GetGang(), rank) .. " | " .. option.data.name)
	else
		Gangs.Notify("You cannot target " .. option.data.name .. "!")
	end
end

local spacing = 20

local function CreateCommandButton(name, flag, parent, doClick)
	local buttonW = (parent:GetWide() - spacing) * 0.5
	local btn = vgui.Create("DButton", parent)
	btn:SetSize(buttonW - spacing, 30)
	btn:SetEnabled(Gangs.Permissions.HasPermission(flag))
	btn:SetText(name)
	btn.DoClick = doClick
	return btn
end

local function SortMembersByRankWeight(members)
	local sorted = {}
	local gang = LocalPlayer():GetGang()
	for k, v in pairs(members) do
	    v.weight = Gangs.Cache.GetRankWeight(gang, v.rank)
		table.insert(sorted, v)
	end
	table.SortByMember(sorted, "weight", false)
	return sorted
end

local function GetGangMembers(gang)
	local members = {}
	for k, v in pairs(Gangs.Cache.GetMembers(gang)) do
		v.steamid = k
		table.insert(members, v)
	end
	return SortMembersByRankWeight(members)
end

local function IsMemberOnline(steamid)
	for _, p in ipairs(player.GetAll()) do
		if IsValid(p) and p:SteamID64() == steamid and p:GetNetVar("gang") == LocalPlayer():GetNetVar("gang") then
			return true
		end
	end
	return false
end

local function FormatLastSeen(last_seen, steamid)
	if IsMemberOnline(steamid) then return "Online" end
	if not last_seen or last_seen == 0 then return "Unknown" end
	local diff = os.time() - (tonumber(last_seen) or 0)
	if diff < 60 then return "Just now" end
	if diff < 3600 then return math.floor(diff / 60) .. " min ago" end
	if diff < 86400 then return math.floor(diff / 3600) .. " hours ago" end
	if diff < 604800 then return math.floor(diff / 86400) .. " days ago" end
	return math.floor(diff / 604800) .. " weeks ago"
end

function Gangs.CreateMembersPage(panel)
	local gang = LocalPlayer():GetGang()
	Gangs.Cache.RemoveDeadRanks(gang)
	local selection = vgui.Create("dank_ui.selection", panel)
	selection:SetSize(panel:GetSize())
	selection:AddOptions(GetGangMembers(gang), function(option, key, value)
		option:SetText(Gangs.Cache.GetRankName(gang, value.rank) .. " | " .. value.name)
		local ranks = table.Merge(Gangs.Cache.GetRanks(LocalPlayer():GetGang()), Gangs.DefaultRanks)
		option.Style = function(self, w, h, col)
			local rank = ranks[value.rank]
			local weight = istable(rank) and rank["weight"]
			local color = value.rank == "owner" and HSVToColor(360, 1, 1) or HSVToColor(weight * 90, weight * 0.18, weight * 0.18)
			draw.Gradient(self, panel, w - 2, h, color, 0.25, "right",Color(50, 50, 50, col.a) , 1, 1)
		end
	end)

	selection.OnSelect = function(self, option)
		local wealth = DankUI.CreateLabel(self.selected, "Wealth: " .. DarkRP.formatMoney(option.data.wealth), "dank_ui.medium")
		wealth:SetContentAlignment(5)
		self.selected:AddItem(wealth)
		local lastSeen = DankUI.CreateLabel(self.selected, "Last seen: " .. FormatLastSeen(option.data.last_seen, option.data.steamid), "dank_ui.medium")
		lastSeen:SetContentAlignment(5)
		lastSeen:SetPos(0, wealth:GetTall())
		self.selected:AddItem(lastSeen)
		local contrib = tonumber(option.data.contribution_total) or 0
		local contribLbl = DankUI.CreateLabel(self.selected, "Total contributions: " .. DarkRP.formatMoney(contrib), "dank_ui.medium")
		contribLbl:SetContentAlignment(5)
		contribLbl:SetPos(0, wealth:GetTall() + lastSeen:GetTall())
		self.selected:AddItem(contribLbl)
		local kick = Gangs.CreateCommandButton("Kick", "k", self.selected, function()
			if Gangs.Permissions.CanTarget(gang, option.data.rank) and LocalPlayer():SteamID64() != option.data.steamid then
				RunConsoleCommand("gw_kick", option.data.steamid)
				option:Remove()
				self.selected:Remove()
			else
				Gangs.Notify("You cannot target " .. option.data.name .. "!")
			end
		end)
		kick:SetPos(20, wealth.y + wealth:GetTall() + lastSeen:GetTall() + contribLbl:GetTall())
		self.selected:AddItem(kick)

		local setRank = Gangs.CreateCommandButton("Set rank", "s", self.selected, function()
			local ranks = DermaMenu()
			for k, v in pairs(Gangs.Cache.GetRanks(gang)) do
				ranks:AddOption(Gangs.Cache.GetRankName(gang, k), function()
					local confirm = vgui.Create("dank_ui.confirm")
					if k == "owner" then
						confirm:SetQuestion("Are you sure you want to transfer your ownership?\nYou will be set to a member.")
					else
						confirm:SetQuestion("Are you sure you want to set this persons rank to\n" .. Gangs.Cache.GetRankName(gang, k) .. "?")
					end
					confirm.OnYes = function()
						UpdateRank(k, option) 
						confirm:Remove()
					end
				end)
			end
			ranks:Open()
		end)
		setRank:SetPos(kick.x + kick:GetWide() + spacing, wealth.y + wealth:GetTall() + lastSeen:GetTall() + contribLbl:GetTall() + 10)
		self.selected:AddItem(setRank)
	end
end
