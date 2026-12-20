-- oink.industries
-- lua source: addons/pulse_printer/lua/entities/compact_printer_ink.lua
-- ============================================================
--  COMPACT PRINTER - CARTOUCHE D'ENCRE (batterie)
--  A placer dans : lua/entities/compact_printer_ink.lua
--  Utilisation : poser / cogner la cartouche contre l'imprimante.
-- ============================================================
AddCSLuaFile()

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Compact Printer - Encre"
ENT.Author    = "Toi"
ENT.Category  = "Compact Printer"
ENT.Spawnable = true
ENT.AdminOnly = false

ENT.Model = "models/freeman/compact_printer_ink.mdl"

if SERVER then

    function ENT:SpawnFunction(ply, tr, class)
        if not tr.Hit then return end

        local ent = ents.Create(class)
        ent:SetPos(tr.HitPos + tr.HitNormal * 8)
        ent:Spawn()
        ent:Activate()
        return ent
    end

    function ENT:Initialize()
        self:SetModel(self.Model)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end

        self.Used = false
    end

    function ENT:Use(activator)
        if IsValid(activator) and activator:IsPlayer() then
            CompactPrinter.Notify(activator, "Pose la cartouche sur une Compact Printer pour la recharger.")
        end
    end
end

if CLIENT then
    function ENT:Draw()
        self:DrawModel()
    end
end

