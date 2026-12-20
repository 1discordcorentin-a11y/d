-- oink.industries
-- lua source: addons/cga/lua/d3a/client/cl_chat.lua
D3A.Chat = {}

local white = Color(250, 250, 250)
local white2 = Color(45, 255, 45)
local black = Color(30, 30, 30)
local blue = Color(140, 110, 220)
local red = Color(255, 100, 100, 255)
local red2 = Color(180, 100, 100, 255)
local green2 = Color(0, 200, 0)

local ERROR = 0
local RULEBREAK = 1
local PM = 2
local DEFAULT = 3
local COMMAND = 4

D3A.Chat.TypeColors = {}
D3A.Chat.TypeColors[ERROR] = red 
D3A.Chat.TypeColors[RULEBREAK] = green2
D3A.Chat.TypeColors[PM] = blue
D3A.Chat.TypeColors[DEFAULT] = red
D3A.Chat.TypeColors[COMMAND] = white2

function D3A.Chat.Add(text)
	chat.AddText(black, "CG | ", red, text)
end

local cvar2 = CreateClientConVar("cg_chat_staff_ofd", 1)
net.Receive("D3A.Chat", function(len)
	local text = net.ReadString()
	local msgType = net.ReadUInt(3)
	local col = D3A.Chat.TypeColors[msgType or DEFAULT]

	if msgType == RULEBREAK then
		LocalPlayer():EmitSound("vo/k_lab/ba_whatthehell.wav")
	end

	if msgType == COMMAND then
		if !cvar2:GetBool() && !(LocalPlayer():Team() == TEAM_ADMIN || LocalPlayer():Team() == TEAM_MOD || LocalPlayer():IsSeniorAdmin()) then
			return
		end
	end

	if msgType == PM then
		chat.AddText(black, "CG | ", col, "[PM] ", white, text)
	else
		chat.AddText(black, "CG | ", col, text)
	end
end)


net.Receive("D3A.AdminChat", function(len)
	local sender = net.ReadPlayer()
	local text = net.ReadString()
	if !IsValid(sender) or !sender:IsPlayer() then return end
	chat.AddText(black, "CG | ", red, "[STAFF] ", team.GetColor(sender:Team()), sender:Nick(), white, ": " .. text)
end)

net.Receive("D3A.SeniorChat", function(len)
	local sender = net.ReadPlayer()
	local text = net.ReadString()
	if !IsValid(sender) or !sender:IsPlayer() then return end
	chat.AddText(black, "CG | ", red, "[SENIOR] ", team.GetColor(sender:Team()), sender:Nick(), white, ": " .. text)
end)

local connectionTypes = {
	[0] = "disconnected",
	[1] = "connected"
}


local cvar = CreateClientConVar("cg_chat_connections", 1)

net.Receive("CGA.Connection", function()
	if !cvar:GetBool() then return end
	local ply = net.ReadPlayer()
	if !IsValid(ply) then return end
	local connectionType = connectionTypes[net.ReadBit()]
	local msg = ply:SteamName() .. " (" .. ply:SteamID() .. ")" .. " has " .. connectionType
	if connectionType == "connected" then
		local firstTime = net.ReadBool()
		if firstTime then
			msg = msg .. " for the first time"
		end
	end
	chat.AddText(black, "CG | ", red, msg .. ".")
end)

hook.Add("ChatText", "D3A.Chat.SuppressChatText", function(plInd, plName, Text, Type)
	if (Type == "joinleave") then return true end
end)

net.Receive("PM", function()
	local sender = net.ReadPlayer()
	if !IsValid(sender) || sender.TextMuted then return end
	local text = net.ReadString()
	chat.AddText(black, "CG | ", blue, "[PM] ", white, sender:Name() .. ": " .. text)
end)
