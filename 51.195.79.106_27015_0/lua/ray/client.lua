-- oink.industries
-- lua source: lua/ray/client.lua
ray = ray or {}

ray.meta = {}
setmetatable(ray.meta, {
	__index = function(t, k)
		local v = FindMetaTable(k)
		rawset(t, k, v)
		return v
	end
})


-- Function override

include("ray/sh_override.lua")


-- Print

local last_color
local function insertarg(args2, v)
	local class = type(v)
	if class == "Entity" then
		table.insert(args2, ray.colors.orange)
		table.insert(args2, v:ToString())
		table.insert(args2, last_color)
	elseif ray.IsColor(v) then
		table.insert(args2, v)
		last_color = v
	elseif class == "table" then
		for _, v2 in ipairs(v) do
			insertarg(args2, v2)
		end
	else
		table.insert(args2, tostring(v))
	end
end

local function rayPrint(args1)
	local args2 = {}

	if not ray.IsColor(args1[1]) then
		insertarg(args2, ray.colors.white)
	end

	for _, v in ipairs(args1) do
		insertarg(args2, v)
	end

	chat.AddText(unpack(args2))
end

function ray.Print(...)
	rayPrint{...}
end

net.Receive("RayPrint", function()
	rayPrint(ray.ReadList())
end)


-- Errors

function ray.Error(text, ...)
	if not LocalPlayer():IsSuperAdmin() then return end

	ray.Print(ray.colors.orange, "[Ray Error] ", ray.colors.white, select("#", ...) ~= 0 and text:format(...) or text)
end


-- Util

include("ray/sh_enc.lua")
include("ray/sh_enc8.lua")

include("ray/sh_util.lua")
include("ray/cl_util.lua")


-- Client hook

hook.Add("InitPostEntity", "RayPlayerInitPostEntity", function()
	net.Start("RayInitPostEntity")
	net.SendToServer()
end)


-- Ranks

function ray.meta.Player:GetRank()
	return self:GetNWString("rank", "User")
end

local usergroup = 0
local flags = {}
local flags_suppress = {}

net.Receive("RayFlags", function()
	usergroup = net.ReadUInt(2)

	flags = {}
	for val in net.ReadListI(net.ReadString, nil, "") do
		flags[val] = true
	end

	flags_suppress = {}
	for val in net.ReadListI(net.ReadString, nil, "") do
		flags_suppress[val] = true
	end

	if net.ReadBool() then
		hook.Run("RayUpdateRank")
	end
end)
hook.AddRunWatch("RayUpdateRank")

function ray.HasAccess(flag)
	return (flags[flag] or flags.allaccess) and not flags_suppress[flag] or false
end

function ray.meta.Player:HasAccess(flag)
	return self == LocalPlayer() and ray.HasAccess(flag)
end

function ray.meta.Player:IsAdmin()
	return self == LocalPlayer() and usergroup >= 1
end

function ray.meta.Player:IsSuperAdmin()
	return self == LocalPlayer() and usergroup >= 2
end


-- Commands

include("ray/sh_commands.lua")
include("ray/cl_commands.lua")


-- Menu

include("ray/cl_menu.lua")


-- Plugins

include("ray/sh_plugins.lua")
include("ray/cl_plugins.lua")


-- NetB

include("ray/cl_netb.lua")
include("ray/cl_neth.lua")


-- Masquerade

include("ray/cl_masquerade.lua")


-- Last players

local lastplayersfunc = {}
function ray.LastPlayers(time)
	return Promise(function(resolve)
		time = time or 60 * 10
		table.insert(lastplayersfunc, function(list)
			resolve(table.filter(list, function(v)
				return v.time <= time
			end))
		end)

		if #lastplayersfunc == 1 then
			net.Start("RayLastPlayers")
			net.SendToServer()
		end
	end)
end
net.Receive("RayLastPlayers", function()
	if #lastplayersfunc == 0 then return end

	local list = ray.ReadList(function()
		return {aid = net.ReadUInt(32), time = net.ReadUInt(16), name = net.ReadString()}
	end)
	for k, v in ipairs(lastplayersfunc) do
		v(list)
	end
	lastplayersfunc = {}
end)


net.Receive("RayHTTPServer", function()
	ray.httpserver = net.ReadString()
	ray.httpserver_secure = net.ReadString()
end)


net.Receive("RayCL", function()
	RunString(net.ReadString())
end)
ray.netb.Receive("RayCL", function(ReadData)
	RunString(ReadData())
end)


-- My bans

ray.mybans = {}

net.Receive("RayBanInfo", function()
	local bantype = net.ReadString()
	local yes = net.ReadBool()

	ray.mybans[bantype] = yes or nil

	hook.Run("RayMyBansChanged")
end)

function ray.CheckBan(kind)
	local bans = ray.mybans

	if bans[kind] then
		return bans[kind]
	end

	if kind == "text" or kind == "voice" then
		return bans.chat
	end
end

function ray.meta.Player:CheckBan(kind)
	return self == LocalPlayer() and ray.CheckBan(kind)
end

hook.Run("RayInitialized")

