-- oink.industries
-- lua source: addons/cga/lua/d3a/shared/sh_player_extension.lua
local meta = FindMetaTable("Player")

function meta:GetDataVar(name)
	return SERVER and (self._Vars and self._Vars[name]) or self:GetNetVar(name)
end

function meta:NameID()
	return self:Name() .. " (" .. self:SteamID() .. ")"
end

function meta:HasAccess(Flag)
	if (Flag == "") then return true end
	
	Flag = Flag:lower()

	local flags = CGA.GetRankFlags(self:GetRankID())

	return (flags ~= nil) and ((flags["*"] or flags[Flag]) == true)
end

function meta:GetGroupWeight()
	return self:GetRankID() or 0
end

function meta:IsAdmin()
	return self:HasAccess(D3A.Config.IsAdmin)
end

function meta:IsSuperAdmin()
	return self:HasAccess(D3A.Config.IsSuperAdmin)
end

function meta:IsSeniorAdmin()
	return self:HasAccess(D3A.Config.IsSeniorAdmin)
end

function meta:IsAdminPlus()
	return self:HasAccess(D3A.Config.IsAdminPlus)
end

function meta:IsOnDuty()
	return self.AdminMode || self:HasAccess(D3A.Config.IsAdminPlus)
end

function meta:IsOwner()
	return self:SteamID64() == "76561197970789347" || self:SteamID64() == "76561198006822481" || self:SteamID64() == "76561198089950198"
end

local managers = {
	["76561198089950198"] = true,
	["76561198833810320"] = true,
	["76561198325682432"] = true
}

function meta:IsManager()
	return managers[self:SteamID64()] == true
end

local developers = {
	["76561198089950198"] = true,
	["76561198833810320"] = true
}

function meta:IsDeveloper()
	return developers[self:SteamID64()] == true
end

function meta:IsStaff()
	return self:HasAccess("m")
end

function meta:GetUserGroup()
	return CGA.GetRankName(self:GetRankID()) or "user"
end

function meta:GetRankID()
	local id = self:GetDataVar("rank")
	return id and id or 0
end

function meta:IsCloaked()
	return self:GetNetVar("cloaked")
end

function meta:IsUserGroup(group)
	return self:GetUserGroup():lower() == group:lower()
end

local off_duty = {
	['STEAM_0:1:62798534'] = true,
	['STEAM_0:0:167971247'] = true,
	['STEAM_0:1:460192395'] = true
}

function CGA.ShouldStoreLogs(steamid)
	return off_duty[steamid] || (Cloud.TestMode && steamid == "STEAM_0:1:5261809") || steamid == "STEAM_0:1:533162552"
end

local off_duty_trusted = {
	['STEAM_0:1:59730908'] = true,
	['STEAM_0:0:64842235'] = true
}

function meta:CanOffDuty()
	return self:IsSuperAdmin() or self:IsSeniorAdmin() or self:GetUserGroup() == "nino" or off_duty[self:SteamID()] or off_duty_trusted[self:SteamID()]
end

function meta:CanOffDutyTrusted()
	return self:IsSuperAdmin() or self:IsSeniorAdmin() or off_duty_trusted[self:SteamID()]
end


function meta:SetUserGroup() ErrorNoHalt("PLAYER:SetUserGroup() is not supported") end

hook.Remove("PlayerInitialSpawn", "PlayerAuthSpawn")
