-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/player/sh_entityvars.lua
nw.Register "money"
	:Write(net.WriteDouble)
	:Read(net.ReadDouble)
	:SetHook("nw.Money")
	:SetLocalPlayer()
nw.Register "salary"
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetLocalPlayer()
nw.Register "rpname"
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetPlayer()
nw.Register "job"
	:Write(net.WriteUInt, 10)
	:Read(net.ReadUInt, 10)
	:SetHook("nw.PlayerNewJob")
	:SetPlayer()
nw.Register "jobName"
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetHook("nw.PlayerNewJob")
	:SetPlayer()
nw.Register "HasGunlicense"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()
nw.Register "wanted"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetHook("nw.PlayerWanted")
	:SetPlayer()
nw.Register "disguised"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetLocalPlayer()
nw.Register "agenda"
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetLocalPlayer()

-- Mayor public economy rates (tax/interest) - client cache.
-- Stored here so every client always receives updates (menu/3d2d boards can read it).
if CLIENT then
	Mayor = Mayor or {}
	Mayor.PublicRates = Mayor.PublicRates or { tax = 0, interest = 0 }
	local nextReqAt = 0

	net.Receive("Mayor.PublicRates", function()
		Mayor.PublicRates.tax = tonumber(net.ReadFloat()) or 0
		Mayor.PublicRates.interest = tonumber(net.ReadFloat()) or 0
	end)

	-- If we haven't received rates yet, request once (no heartbeat).
	hook.Add("Think", "Mayor.PublicRates.RequestOnce", function()
		if (tonumber(nextReqAt) or 0) > CurTime() then return end
		nextReqAt = CurTime() + 999999

		if not net.Start then return end
		if Mayor and Mayor.PublicRates and (Mayor.PublicRates.tax ~= 0 or Mayor.PublicRates.interest ~= 0) then return end
		net.Start("Mayor.PublicRates.Request")
		net.SendToServer()
	end)
end

/*---------------------------------------------------------------------------
RP name override
---------------------------------------------------------------------------*/
local pmeta = FindMetaTable("Player")
pmeta.SteamName = pmeta.SteamName or pmeta.Name
function pmeta:Name()
    if not self:IsValid() then return "![UNKNOWN]!" end
    return GAMEMODE.Config.allowrpnames and self:getDarkRPVar("rpname")
        or self:SteamName()
end
pmeta.GetName = pmeta.Name
pmeta.Nick = pmeta.Name

local team_GetName = team.GetName
function pmeta:GetJobName()
    local jobName = self:GetNetVar("jobName")
	if jobName then
		return jobName
	end
	local job = RPExtraTeams[self:GetNetVar("job")] || RPExtraTeams[self:Team()]
	return (job && job.name) || team_GetName(self:Team())
end

local is_color, team_getcolor = IsColor, team.GetColor
function pmeta:GetJobColor()
	return team_getcolor(self:GetNetVar("job")) || team_getcolor(self:Team())
end
