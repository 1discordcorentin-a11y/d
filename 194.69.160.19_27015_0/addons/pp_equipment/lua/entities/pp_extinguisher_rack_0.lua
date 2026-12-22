-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/pp_extinguisher_rack.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Support d'extincteur"
ENT.Category = "Projet Patate"
ENT.Spawnable = true
ENT.AdminOnly = true
function ENT:SetupDataTables() self:NetworkVar("Bool",0,"Stocked") end
function ENT:Initialize()
    if not SERVER then return end
    self:SetModel("models/props_blackmesa/fireextinguisher.mdl")
    self:PhysicsInit(SOLID_VPHYSICS) self:SetMoveType(MOVETYPE_VPHYSICS) self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE) self:SetStocked(true)
    local phys=self:GetPhysicsObject()
    if IsValid(phys) then phys:EnableMotion(false) end
end
if SERVER then
    local class="weapon_extinguisher"
    local function action(ply,text)
        if PP_Core and PP_Core.SendRoleplayAction then PP_Core.SendRoleplayAction(ply,text)
        else ply:Say("/me "..text) end
    end
    function ENT:Use(ply)
        if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive()
            or ply:GetPos():DistToSqr(self:GetPos())>150^2 or (ply.PPNextExtinguisherUse or 0)>CurTime() then return end

        ply.PPNextExtinguisherUse=CurTime()+0.7
        local wep=ply:GetWeapon(class)
        if not IsValid(wep) then
            if not weapons.GetStored(class) then ply:ChatPrint("L’extincteur est indisponible. Signalez-le au staff.") return end
            wep=ply:Give(class,true)
            if not IsValid(wep) then return end

            wep:SetClip1(-1)
            ply:SetAmmo(500,"rb655_extinguisher")
            action(ply,"décroche l'extincteur de son support.")
        else
            ply:StripWeapon(class)
            if ply:HasWeapon(class) then return end
            ply:SetAmmo(0,"rb655_extinguisher")
            action(ply,"replace l'extincteur sur son support.")
        end
        self.StoredClip=nil
        self:SetStocked(true)
    end
else
    function ENT:Draw()
        self:DrawModel()
    end
end

