-- oink.industries
-- lua source: addons/pulse_nerf/lua/entities/ent_dart.lua
AddCSLuaFile()

-- ============================================================
-- AUCUN DEGAT : bloque 100% des degats (tous types) causes par
-- la fleche Nerf ou par les armes Nerf Jolt / Nerf Jolt Admin.
-- ============================================================
if SERVER then
    local NERF_CLASSES = {
        ["ent_dart"] = true,
        ["weapon_jolt"] = true,
        ["weapon_jolt_admin"] = true,
    }

    hook.Add("EntityTakeDamage", "NerfJolt_AucunDegat", function(target, dmginfo)
        local inflictor = dmginfo:GetInflictor()
        local attacker  = dmginfo:GetAttacker()

        if (IsValid(inflictor) and NERF_CLASSES[inflictor:GetClass()])
        or (IsValid(attacker) and NERF_CLASSES[attacker:GetClass()]) then
            dmginfo:SetDamage(0)
            dmginfo:SetDamageForce(vector_origin)
            return true -- annule completement le degat
        end
    end)
end

if CLIENT then
	killicon.Add( "ent_dart", "entities/ent_dart_killicon", Color(255, 255, 255, 255) )
end

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Nerf Dart"
ENT.Spawnable = false


function ENT:Initialize()
    self:SetModel("models/goldbrick/dart.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:Wake()
    end

    timer.Simple(10, function()
        if SERVER and IsValid(self) then self:Remove() end
    end)
end

function ENT:Think()
    if SERVER then
        if self:WaterLevel() > 0 then
            self:Remove()
            return
        end
    end

    self:NextThink(CurTime())
    return true
end

function ENT:PhysicsCollide(data, phys)
    local hitEnt = data.HitEntity
    if hitEnt:IsWorld() then
        if not self.MarkedForRemoval then
            self.MarkedForRemoval = true
            timer.Simple(0.075, function()
                if IsValid(self) then
                    self:Remove()
                end
            end)
        end
        return
    end
end
