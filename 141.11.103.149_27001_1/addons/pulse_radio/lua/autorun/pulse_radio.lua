-- oink.industries
-- lua source: addons/pulse_radio/lua/autorun/pulse_radio.lua
--[[---------------------------------------------------------
    PULSE RADIO - Chargement + fonctions partagées
-----------------------------------------------------------]]

PulseRadio = PulseRadio or {}
PulseRadio.Class = "weapon_pulse_radio"

AddCSLuaFile("pulse_radio/config.lua")
include("pulse_radio/config.lua")

local C = PulseRadio.Config

-- ===== État (stocké sur le joueur, il survit au rangement de la radio) =====
function PulseRadio.GetFreq(ply)      return ply:GetNWInt("PulseRadio_Freq", C.DefaultFrequency) end
function PulseRadio.IsOn(ply)         return ply:GetNWBool("PulseRadio_On", false) end
function PulseRadio.IsConnected(ply)  return ply:GetNWBool("PulseRadio_Conn", false) end

function PulseRadio.InHand(ply)
    local w = ply:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == PulseRadio.Class
end

-- ===== Jobs =====
function PulseRadio.TeamIn(ply, list)
    for _, name in ipairs(list) do
        local t = _G[name]
        if t and ply:Team() == t then return true end
    end
    return false
end

function PulseRadio.GetJobFrequency(ply)
    for name, freq in pairs(C.JobFrequencies) do
        local t = _G[name]
        if t and ply:Team() == t then return freq end
    end
end

function PulseRadio.CanUseFrequency(ply, freq)
    local allowed = C.RestrictedFrequencies[freq]
    if not allowed then return true end
    return PulseRadio.TeamIn(ply, allowed)
end

-- ===== Chargement =====
if SERVER then
    AddCSLuaFile("pulse_radio/cl_radio.lua")
    include("pulse_radio/sv_radio.lua")
else
    include("pulse_radio/cl_radio.lua")
end

