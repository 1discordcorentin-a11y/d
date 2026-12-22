-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/pp_air_support_marker.lua
if SERVER then AddCSLuaFile() end

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Marqueur GPS Projet Patate"
ENT.Category = "Projet Patate"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "WaypointName")
    self:NetworkVar("Entity", 0, "WPOwner")
    self:NetworkVar("Int", 0, "ColorType")
end

if SERVER then
    function ENT:UpdateTransmitState()
        return TRANSMIT_ALWAYS
    end

    function ENT:Initialize()
        self:SetModel("models/props_junk/PopCan01a.mdl")

        self:SetNoDraw(false)
        self:SetNW2Bool("PP_PropCull_Exclude", true)
        self:DrawShadow(false)
        self:SetSolid(SOLID_NONE)
        self:SetMoveType(MOVETYPE_NONE)
    end
else
    function ENT:Draw()
        return false
    end
end

