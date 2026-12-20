-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/jackpot/cl_jackpot.lua
local LAST_PAGE = "No Limit"
local menu 
local pages = {}

local function AddUpEntries(entries)
	local total = 0
	for k, v in pairs(entries) do
		total = total + v
	end
	return total
end

local function SetupMenu(name)
	if !IsValid(menu) then
		pages = {}
		for k, v in pairs(Jackpot.Pots) do
			pages[v.name] = {id=k, panel=false, elements={}}
		end
		local w, h = math.Clamp(ScrW() * 0.65, 600, 3000), math.Clamp(ScrH() * 0.7, 600, 3000)
		menu = vgui.Create("dank_ui.top_menu")
		menu:SetSize(w, h)
		menu:Center()
		menu:SetTitle("Jackpot")
		menu:SetLastPage(LAST_PAGE)
		menu.OnClose = function()
			RunConsoleCommand("_jackpot_stop_watching")
		end
		menu.OnNewPage = function(self, title)
			LAST_PAGE = title
			net.Start("Jackpot.PotData")
				net.WriteUInt(pages[title].id, 3)
			net.SendToServer()
		end

		for k, v in SortedPairsByMemberValue(pages, "id") do
			local panel = vgui.Create("DPanel", menu)
			panel:SetSkin("material_dark")
			menu:AddPage(k, panel)
			pages[k].panel = panel
		end
	else
		for k, v in pairs(pages[name].elements) do
			v:Remove()
		end
	end
end

local function FindIDByName(name)
	for k, v in pairs(Jackpot.Pots) do
		if v.name == name then
			return k
		end
	end
end

local function DrawPot(id, all_data)
	local pot = net.ReadTable()
	local timeStarted = net.ReadFloat()
	local update, someoneWon = false, false
	if all_data then
		update, someoneWon = net.ReadBool(), net.ReadBool()
		if update and !IsValid(menu) then return end
	end
	local name = Jackpot.Pots[id].name
	local formatedPot = {
		entries = pot,
		total = AddUpEntries(pot),
		entryCount = table.Count(pot)
	}
	local winner
	if someoneWon then
		winner = net.ReadPlayer()
	end
	SetupMenu(name)
	Jackpot.CreateUI(formatedPot, someoneWon, winner, timeStarted, name, id, pages) 
end

function Jackpot.Open(id)
	if !id then id = 1 end
	LAST_PAGE = Jackpot.Pots[id].name
	net.Start("Jackpot.PotData")
		net.WriteUInt(id, 3)
	net.SendToServer()
end

net.Receive("Jackpot.PotData", function()
	DrawPot(net.ReadUInt(3), true)
end)

net.Receive("Jackpot.Menu", function()
	if Jackpot.Pots[1].name != LAST_PAGE then
		net.Start("Jackpot.PotData")
			net.WriteUInt(FindIDByName(LAST_PAGE), 3)
		net.SendToServer()
	else
		DrawPot(1, false)
	end
end)

net.Receive("Jackpot.Message", function()
	chat.AddText(Color(255, 105, 180), "Jackpot | ", color_white, net.ReadString())
end)
