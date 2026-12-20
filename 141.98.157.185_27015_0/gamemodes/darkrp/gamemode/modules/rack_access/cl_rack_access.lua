-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/rack_access/cl_rack_access.lua
local CHANGE_OPEN, CHANGE_ADD, CHANGE_REMOVE, CHANGE_GANG = 0, 1, 2, 3
local menu

local function sendChange(ent, change, id)
	net.Start("RackAccess.Change")
		net.WriteEntity(ent)
		net.WriteUInt(change, 2)
		net.WriteString(id or "")
	net.SendToServer()
end

function RackAccess.OpenMenu(ent)
	sendChange(ent, CHANGE_OPEN)
end

local function addButton(list, ent, name, text, tall, change, id)
	local button = vgui.Create("DButton", list)
	button:SetSize(list:GetWide(), tall)
	button:SetText(text)
	button.ID = name
	button.DoClick = function()
		sendChange(ent, change, id)
	end
	list:AddItem(button)
end

local function fillList(frame, listed)
	if IsValid(frame.List) then
		frame.List:Remove()
	end
	local list = vgui.Create("dank_ui.searchable_list", frame)
	list:SetSize(frame:GetWide(), frame:GetTall() - 30)
	list:SetPos(0, 30)
	frame.List = list
	for id, name in SortedPairsByValue(listed) do
		addButton(list, frame.Rack, name, "Remove " .. name, 50, CHANGE_REMOVE, id)
	end
	for _, ply in ipairs(DarkRP.SortByNick()) do
		if not listed[ply:SteamID64()] then
			addButton(list, frame.Rack, ply:Nick(), "Add " .. ply:Nick(), 35, CHANGE_ADD, ply:SteamID64())
		end
	end
end

local function openFrame(ent)
	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(550, 500)
	frame:SetTitle("Access")
	frame:Center()
	frame:MakePopup()
	frame.Rack = ent
	local frameThink = frame.Think
	frame.Think = function(self)
		if frameThink then
			frameThink(self)
		end
		if not IsValid(ent) or LocalPlayer():GetPos():DistToSqr(ent:GetPos()) > RackUpgrades.UseRange ^ 2 then
			self:Close()
		end
	end
	local gang = vgui.Create("DButton", frame)
	gang:SetSize(150, 30)
	gang:SetPos(frame:GetWide() - 30 - gang:GetWide(), 0)
	gang.DoClick = function()
		sendChange(ent, CHANGE_GANG)
	end
	frame.Gang = gang
	return frame
end

net.Receive("RackAccess.Menu", function()
	local ent = net.ReadEntity()
	local gang = net.ReadBool()
	local listed = {}
	for _ = 1, net.ReadUInt(5) do
		local id = net.ReadString()
		listed[id] = net.ReadString()
	end
	if not IsValid(ent) then return end
	if not IsValid(menu) or menu.Rack ~= ent then
		if IsValid(menu) then
			menu:Remove()
		end
		menu = openFrame(ent)
	end
	menu.Gang:SetText(gang and "Remove gang access" or "Give gang access")
	fillList(menu, listed)
end)

