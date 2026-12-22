-- oink.industries
-- lua source: lua/autorun/000_gmodrp_config_access.lua
if SERVER then
    AddCSLuaFile()
    include("gmodrp_bridge/server/bootstrap.lua")
end
require 'nw'

nw.Register 'GmodRPConfigAccess'
    :Write(net.WriteTable)
    :Read(net.ReadTable)
    :SetLocalPlayer()

local PLAYER = FindMetaTable('Player')

function PLAYER:GetConfigValue(key)
    if SERVER then
        return GmodRPBridge.Config.List(key)[self:SteamID64()]
    end
    if self ~= LocalPlayer() then return end
    return (self:GetNetVar('GmodRPConfigAccess') or {})[key]
end

function PLAYER:HasConfigAccess(key)
    return self:GetConfigValue(key) == true
end

if CLIENT then return end

local clientKeys = {
    'staff', 'event_props', 'job_madara', 'job_terrorist', 'job_captor', 'job_tagilla',
    'job_shadowgirl', 'job_soviet', 'tool_client', 'bangun',
    'house_limit', 'qmenu_exception'
}

local function apply(ply)
    if not IsValid(ply) then return end
    local values = {}
    for _, key in ipairs(clientKeys) do values[key] = ply:GetConfigValue(key) end
    ply:SetNetVar('GmodRPConfigAccess', values)
end

hook.Add('PlayerInitialSpawn', 'GmodRP.ConfigAccess', function(ply)
    nw.WaitForPlayer(ply, function() apply(ply) end)
end)

hook.Add('GmodRPConfigChanged', 'GmodRP.ConfigAccess', function(key)
    if not table.HasValue(clientKeys, key) then return end
    for _, ply in ipairs(player.GetHumans()) do apply(ply) end
end)

