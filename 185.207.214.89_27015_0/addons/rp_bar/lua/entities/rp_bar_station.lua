-- oink.industries
-- lua source: addons/rp_bar/lua/entities/rp_bar_station.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Станция розлива"
ENT.Spawnable = false
ENT.DoNotDuplicate = true
ENT.RemoveOnJobChange = true
ENT.IsBarStation = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.DrinkKind = "beer"

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Operator")
    self:NetworkVar("Entity", 1, "owning_ent")
    self:NetworkVar("Float", 0, "Fill")
    self:NetworkVar("Float", 1, "CupX")
    self:NetworkVar("Float", 2, "CupY")
    self:NetworkVar("Float", 3, "Valve")
    self:NetworkVar("Float", 4, "Spill")
    self:NetworkVar("Float", 5, "Stock")
    self:NetworkVar("Bool", 0, "CupPlaced")
end

function ENT:BarConfig()
    return RPBar.Types[self.DrinkKind]
end

function ENT:Initialize()
    if CLIENT then return end
    self:SetModel(RPBar.Path .. self.DrinkKind .. "_station.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    if IsValid(self.ItemOwner) and self.CPPISetOwner then self:CPPISetOwner(self.ItemOwner) end
    self:SetCupX(-12)
    self:SetCupY(-6)
    self:SetStock(0)
    self.BarDrinks = {}
    self.BarLastTick = CurTime()
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:SetMass(250)
        phys:SetMaterial("wood")
        phys:EnableMotion(false)
    end
end

function ENT:PhysgunPickup(ply)
    return ply == self:Getowning_ent() or ply == self.ItemOwner
end

function ENT:GravGunPickupAllowed()
    return false
end

if CLIENT then
    function ENT:Think()
        if self:GetStock() <= 0 or self:GetValve() <= .65 or not self:GetCupPlaced() or EyePos():DistToSqr(self:GetPos()) > 600*600 then
            if self.BarSound then self.BarSound:Stop() self.BarSound = nil end
        elseif not self.BarSound then
            self.BarSound = CreateSound(self, "gmodrp/bar/" .. self.DrinkKind .. "_pour.wav")
            self.BarSound:SetSoundLevel(60)
            self.BarSound:PlayEx(.65, 100)
        end
    end

    function ENT:Draw()
        self:DrawModel()
        RPBar.DrawStation(self)
    end

    function ENT:DrawTranslucent()
        RPBar.DrawStock(self, false)
    end

    function ENT:OnRemove()
        RPBar.RemoveParts(self)
    end
    return
end

function ENT:ValidOperator(ply, carried)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or ply:InVehicle() or not RPBar.CanWork(ply) then return false end
    if ply:GetPos():DistToSqr(self:GetPos()) > 150 * 150 then return false end
    local owner = self:Getowning_ent()
    if IsValid(owner) and owner ~= ply then return false end
    local tr = util.TraceLine({start = ply:EyePos(), endpos = self:LocalToWorld(Vector(0, -5, 38)), filter = carried and {ply, carried} or ply})
    return not tr.Hit or tr.Entity == self
end

function ENT:Use(ply)
    if IsValid(ply) and ply.BarUseBlocked then return end
    if not self:ValidOperator(ply) then return end
    if IsValid(self:GetOperator()) then return end
    if IsValid(RPBar.Sessions[ply]) then RPBar.Sessions[ply]:EndSession() end
    self:SetOperator(ply)
    self.BarLastInput = CurTime()
    self.BarLastTick = CurTime()
    self.BarStartPos = self:GetPos()
    RPBar.Sessions[ply] = self
    net.Start("rp_bar_open")
    net.WriteEntity(self)
    net.Send(ply)
end

function ENT:EndSession()
    local ply = self:GetOperator()
    if IsValid(ply) then ply.BarUseBlocked = true end
    if RPBar.Sessions[ply] == self then RPBar.Sessions[ply] = nil end
    self:SetOperator(NULL)
    self:SetValve(0)
end

function ENT:BarAction(ply, action, x, y)
    if not RPBar.Finite(x) or not RPBar.Finite(y) then return false end
    if self:GetOperator() ~= ply then return false end
    if action == RPBar.Actions.close then self:EndSession() return true end
    if not self:ValidOperator(ply) then self:EndSession() return false end
    self.BarLastInput = CurTime()
    local data = self:BarConfig()
    if action == RPBar.Actions.move then
        if self:GetValve() > 0 or self:GetFill() > 0 then return false end
        if math.abs(x) > 17 or y < -12 or y > 1 then return false end
        local placed = x*x + (y-data.y)^2 < 9
        self:SetCupPlaced(placed)
        self:SetCupX(placed and 0 or x)
        self:SetCupY(placed and data.y or y)
        return true
    elseif action == RPBar.Actions.valve then
        x = math.Clamp(x, 0, 1)
        if x > 0 and not self:GetCupPlaced() then return false end
        if x > .65 and self:GetStock() <= 0 then
            self:SetValve(0)
            return false
        end
        if x > .65 and self:GetFill() <= 0 then
            local count = 0
            for ent in pairs(self.BarDrinks) do
                if IsValid(ent) then count = count + 1 else self.BarDrinks[ent] = nil end
            end
            if count >= 8 then
                ply:ChatPrint("Сначала заберите готовые напитки со стойки.")
                return false
            end
        end
        self:SetValve(x)
        return true
    elseif action == RPBar.Actions.serve then
        if self:GetValve() > 0 or not RPBar.CanServe(self) then return false end
        if (x-12)^2 + (y+6)^2 > 16 then return false end
        local pos = self:LocalToWorld(Vector(12, -6, 38))
        local tr = util.TraceHull({start = pos, endpos = pos, mins = Vector(-3, -3, 0), maxs = Vector(3, 3, 8), filter = {self, ply}})
        if tr.Hit then
            ply:ChatPrint("Освободите место справа для готового напитка.")
            return false
        end
        local drink = ents.Create("rp_bar_drink")
        if not IsValid(drink) then return false end
        drink:SetDrinkKind(self.DrinkKind)
        drink:SetPortion(self:GetFill())
        drink:SetPos(pos)
        drink:SetAngles(self:GetAngles())
        drink:Spawn()
        self.BarDrinks[drink] = true
        self:SetFill(0)
        self:SetSpill(0)
        self:SetCupPlaced(false)
        self:SetCupX(-12)
        self:SetCupY(-6)
        self:EmitSound("physics/glass/glass_impact_soft1.wav", 55, 110)
        return true
    end
    return false
end

function ENT:Think()
    local now = CurTime()
    local dt = math.Clamp(now - (self.BarLastTick or now), 0, .1)
    self.BarLastTick = now
    local ply = self:GetOperator()
    if IsValid(ply) then
        if not self:ValidOperator(ply) or now - self.BarLastInput > 45 or self:GetPos():DistToSqr(self.BarStartPos) > 64 then
            self:EndSession()
        elseif now - self.BarLastInput > .65 then
            self:SetValve(0)
        elseif self:GetValve() > .65 and self:GetCupPlaced() then
            local amount = math.min(self:GetStock(), dt / self:BarConfig().seconds)
            local fill = self:GetFill() + amount
            self:SetStock(math.max(0, self:GetStock() - amount))
            self:SetFill(math.min(1, fill))
            if fill > 1 then self:SetSpill(math.min(1, self:GetSpill() + (fill-1)*self:BarConfig().seconds*.25)) end
            if self:GetStock() <= 0 then self:SetValve(0) end
        end
    elseif self:GetValve() > 0 then
        self:EndSession()
    end
    self:NextThink(now + .05)
    return true
end

function ENT:OnRemove()
    self:EndSession()
end

function ENT:OnTakeDamage(info)
    self:TakePhysicsDamage(info)
end

