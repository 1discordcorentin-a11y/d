-- oink.industries
-- lua source: lua/autorun/staff_functions.lua
if SERVER then
	AddCSLuaFile()
end

require 'nw'

local PLAYER = FindMetaTable('Player')

staff = staff or {}
staff.Moderators = staff.Moderators or {}

local STAFF = {
	['STEAM_0:1:82141713'] = true, // micvol
	['STEAM_0:1:560083668'] = true, // quiz
	['STEAM_0:0:631381825'] = true, // gamarjos
	['STEAM_0:0:773528494'] = true, // silenthill
	['STEAM_0:0:517643524'] = true // melvit
}

nw.Register 'ServerModerator'
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()

--- Проверка на наивысший доступ
---@return boolean
function PLAYER:IsServerStaff()
	return STAFF[self:SteamID()] == true or self:HasConfigAccess('staff')
end

function staff.GetSteamIDs()
	return table.GetKeys(STAFF)
end

--- Проверка на доступ модератора, у staff он есть всегда
---@return boolean
function PLAYER:IsServerModerator()
	return self:IsServerStaff() or (self:GetNetVar('ServerModerator') == true)
end

if CLIENT then return end

--- Проверка по стимайди, работает и для оффлайн игроков
---@return boolean
function staff.IsModerator(steamid64)
	return staff.Moderators[tostring(steamid64)] == true
end

local function apply(pl)
	if not IsValid(pl) then return end

	local enabled = staff.IsModerator(pl:SteamID64())
	if (not enabled) and (pl:GetNetVar('ServerModerator') == nil) then return end

	nw.WaitForPlayer(pl, function()
		if not IsValid(pl) then return end

		pl:SetNetVar('ServerModerator', enabled or nil)
	end)
end

function staff.SetModerator(steamid64, enabled)
	steamid64 = tostring(steamid64)

	staff.Moderators[steamid64] = enabled or nil

	local db = rp and rp._Stats

	if db then
		if enabled then
			db:Query('INSERT IGNORE INTO `server_moderators` (steamid) VALUES(?)', steamid64)
		else
			db:Query('DELETE FROM `server_moderators` WHERE steamid = ?', steamid64)
		end
	end

	apply(player.GetBySteamID64(steamid64))
end

hook.Add('PlayerInitialSpawn', 'staff.Moderators', apply)

hook.Add('PostGamemodeLoaded', 'staff.Moderators', function()
	local db = rp and rp._Stats
	if not db then return end

	db:Query('CREATE TABLE IF NOT EXISTS `server_moderators` (steamid varchar(20) NOT NULL, PRIMARY KEY (steamid))', function()
		db:Query('SELECT steamid FROM `server_moderators`', function(data)
			staff.Moderators = {}

			for _, row in ipairs(data or {}) do
				staff.Moderators[tostring(row.steamid)] = true
			end

			for _, pl in ipairs(player.GetAll()) do
				apply(pl)
			end
		end)
	end)
end)

