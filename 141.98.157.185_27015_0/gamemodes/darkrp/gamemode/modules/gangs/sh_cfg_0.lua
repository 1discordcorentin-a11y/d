-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/sh_cfg.lua
Gangs = Gangs or {}

-- Staff Discord URL: server-only in sv_prestige_manual_webhook.lua (never here - sh_* is sent to clients).
-- Set Gangs.PrestigeManualStaffWebhook on the server before this module loads if you override via another file.

-- Server: rate-limit MySQL-backed gang nets with ply.NextCommand (see AGENTS.md).
Gangs.DB_COMMAND_COOLDOWN = Gangs.DB_COMMAND_COOLDOWN or 15

-- Daily server restart is 06:00 local. Minutes after restart; +30 avoids Gang Turf on-the-hour marks.
-- Defaults: 12h30 = 18:30 war, 13h30 = 19:30 selection event. Each replaces one 15-minute rotation vote at that slot.
-- Only Special Turf War/Event are pinned in EventQueue (package and other rewards still shift).
Gangs.SpecialTurfWarMinutesAfterRestart = Gangs.SpecialTurfWarMinutesAfterRestart or (12 * 60 + 30)
Gangs.SpecialTurfEventMinutesAfterRestart = Gangs.SpecialTurfEventMinutesAfterRestart or (13 * 60 + 30)

Gangs.Config = Gangs.Config or {
    CreationCost = 500000,
    NameChangeCost = 10000000,
    RankChatColorChangeCost = 50000,
    RankChatColorChangeCooldownSeconds = 5,
    DefaultMaxRanks = 1,
	PrestigeCost = 150000000,
	VIPEventCost = 5000000,
    PowerPerMember = 5,
	ItemBankSlots = 14,
	ItemBankPerRow = 7,
	MethLevel = 7, -- gang level that grants meth entities (The Bad jobs only, not terrorist/custom)
	ESPLevel = 13, -- gang level that unlocks gang ESP (see teammates through walls when cg_gang_esp 1)
	VIPEventDiscountLevel = 19, -- gang level that gives 50% off VIP event cost
}
DarkRP.AddNotifyType("Gangs", Color(200, 50, 50))
local player_GetAll = player.GetAll
local string_len = string.len
local get_name 
local ipairs = ipairs
local table_insert = table.insert
hook.Add("DarkRPFinishedLoading", "Gangs.Localise", function()
	get_name = Gangs.Cache.GetName
end)

DarkRP.DontLoadDirectory("modules/gangs/events")
hook.Add("Events.LoadCustom", "Gangs.Events", function()
    Cloud.Events.ReadFiles(GAMEMODE.FolderName.."/gamemode/modules/gangs/events/", true)
end)

if CLIENT then
    local spacing = 20
    function Gangs.CreateCommandButton(name, flag, parent, doClick)
        local buttonW = (parent:GetWide() - spacing) * 0.5
        local btn = vgui.Create("DButton", parent)
        btn:SetSize(buttonW - spacing, 30)
        btn:SetEnabled(Gangs.Permissions.HasPermission(flag))
        btn:SetText(name)
        btn.DoClick = doClick
        return btn
    end

    CreateClientConVar("cg_gang_event_sound", 1, true, false)
    function Gangs.EventStartSound()
        if GetConVar("cg_gang_event_sound"):GetBool() then
            LocalPlayer():EmitSound("ambient/alarms/warningbell1.wav", 75, 100, 0.5)
        end
    end
end

function PLAYER:GetGang()
	if self.Gangs_PackageDevGang then
		return self.Gangs_PackageDevGang
	end
	if Cloud.DevMode && self:IsBot() then
		local botID = tonumber(self:Nick():match("Bot(%d+)"))

		if #player.GetBots() == 4 then
			if self == Dev.GetBot(1) || self == Dev.GetBot(2) then
				return Dev.Me():GetGang()
			end

			return "pee"
		end

		if !botID || botID % 2 == 0 then
			return "pee"
		else
			return "poo"
		end
	end
	local id = self:GetNetVar("gang")
	return id && get_name(id)
end

function PLAYER:getGang()
    return self:GetGang() or "" -- backwards compatbility
end

function Gangs.OnlineMembers(gang, with_permission)
    local online = {}
    for k, v in ipairs(player_GetAll()) do
        if v:GetGang() == gang && (!with_permission || Gangs.Permissions.HasPermission(v, gang, with_permission)) then
            table_insert(online, v)
        end
    end
    return online
end

function Gangs.IsValidName(str)
	if str:match("[^%w%s]") then
		return false
	end
	if Cloud.ContainsBadWord(str) then
		return false
	end
	local len = string_len(str)
	return len <= 25 && len >=2
end

function PLAYER:GetGangID()
	return self:GetNetVar("gang")
end

nw.Register "gang"
	:Write(net.WriteUInt, 13)
	:Read(net.ReadUInt, 13)
    :SetPlayer()

nw.Register "gangRank"
	:Write(net.WriteString)
	:Read(net.ReadString)
    :SetLocalPlayer()

nw.Register "gangAllyName"
	:Write(net.WriteString)
	:Read(net.ReadString)
    :SetLocalPlayer()

if SERVER then
	-- exclude: { turf, vote, selection, package } skips that check (event being started).
	function Gangs.OtherGangEventsRunning(exclude)
		exclude = exclude or {}
		if not exclude.turf and Turfs and Turfs.HasActive and Turfs.HasActive() then
			return true, "a gang turf battle"
		end
		if not exclude.vote and Gangs.TurfVoteInProgress and Gangs.TurfVoteInProgress() then
			return true, "a gang turf vote"
		end
		if not exclude.selection and Gangs.SelectionEventActive and Gangs.SelectionEventActive() then
			return true, "a gang turf event"
		end
		if not exclude.package and Gangs.PackageEvent and Gangs.PackageEvent.IsActive and Gangs.PackageEvent.IsActive() then
			local label = Gangs.PackageEvent.IsCrownMode and Gangs.PackageEvent.IsCrownMode() and "Hold the Crown" or "Deliver the Package"
			return true, label
		end
		return false
	end

	util.AddNetworkString("Gangs.EventStartSound")

	function Gangs.PlayEventStartSound()
		net.Start("Gangs.EventStartSound")
		net.Broadcast()
	end
end

