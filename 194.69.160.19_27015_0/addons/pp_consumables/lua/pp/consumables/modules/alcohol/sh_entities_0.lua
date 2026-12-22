-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/alcohol/sh_entities.lua
local A = PPAlcohol
local function register(class, title, model, station, terminal)
    local ENT = {Type = "anim", Base = "base_anim", PrintName = title, Category = "Projet Patate",
        Spawnable = station, AdminOnly = false, RenderGroup = RENDERGROUP_OPAQUE, DoNotDuplicate = not station}
    function ENT:Initialize()
        if not SERVER then return end
        self:SetModel(self.PPDrink and self.PPDrink.model or model)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() if station then phys:EnableMotion(false) end end
    end
    function ENT:SpawnFunction(ply, tr)
        if not station or not tr.Hit or not A.IsStaff(ply) then return end
        local ent = ents.Create(class)
        ent:SetPos(tr.HitPos + tr.HitNormal * 8)
        ent:SetAngles(Angle(0, ply:EyeAngles().y, 0))
        ent:Spawn() ent:Activate()
        if ent.CPPISetOwner then ent:CPPISetOwner(ply) end
        return ent
    end
    function ENT:Use(ply)
        if not SERVER then return end
        if terminal or not station then A.UseInteraction(ply)
        elseif station then A.OpenBar(ply, self)
        end
    end

    function ENT:OnDuplicated()
        if not SERVER then return end
        if not station then self.PPDrink = nil end
        if terminal then A.ClearInvoice(self) end
    end
    function ENT:Draw() self:DrawModel() end
    scripted_ents.Register(ENT, class)
end
register("pp_alcohol_bar", "Bar à cocktails Spirits", A.Config.BarModel, true)
register("pp_alcohol_drink", "Boisson préparée", A.Config.CocktailModel, false)
register("pp_alcohol_terminal", "Terminal de paiement Spirits", A.Config.TerminalModel, true, true)
register("pp_alcohol_bar_gi", "Shaker du Groupe d'intérêt", A.Config.BarModel, true)
register("pp_alcohol_terminal_gi", "Terminal de paiement du Groupe d'intérêt", A.Config.TerminalModel, true, true)

