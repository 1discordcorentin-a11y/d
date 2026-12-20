-- oink.industries
-- lua source: addons/rp_teleport_portals/lua/entities/rp_tp_portal.lua
AddCSLuaFile()

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Portail de téléportation"
ENT.Author    = "Toi"
ENT.Category  = "RP Téléportation"
ENT.Spawnable = true
ENT.AdminOnly = true

-- ================= CONFIG =================
ENT.Model        = "models/props_c17/door01_left.mdl"
ENT.TriggerRange = 50   -- distance de déclenchement (unités)
ENT.Cooldown     = 3    -- secondes avant de pouvoir re-téléporter le même joueur
ENT.ExitDistance = 70   -- distance de sortie devant le portail d'arrivée
ENT.Sound        = ""
-- ==========================================

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "PortalID")
    self:NetworkVar("String", 1, "TargetID")
    self:NetworkVar("String", 2, "Label")
end

if SERVER then
    util.AddNetworkString("RPTP_Open")
    util.AddNetworkString("RPTP_Save")

    function ENT:SpawnFunction(ply, tr, class)
        if not tr.Hit then return end
        local ent = ents.Create(class)
        ent:SetPos(tr.HitPos)
        ent:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))
        ent:Spawn()
        ent:Activate()
        return ent
    end

    function ENT:Initialize()
        self:SetModel(self.Model)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetCollisionGroup(COLLISION_GROUP_WORLD) -- les joueurs passent à trav
        self:SetUseType(SIMPLE_USE)

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
        end

        if self:GetPortalID() == "" then
            self:SetPortalID("portail_" .. self:EntIndex())
        end
        if self:GetLabel() == "" then
            self:SetLabel("Portail")
        end
    end

    function ENT:FindTarget()
        local dest = self:GetTargetID()
        if dest == "" then return end
        for _, e in ipairs(ents.FindByClass("rp_tp_portal")) do
            if e ~= self and e:GetPortalID() == dest then
                return e
            end
        end
    end

    function ENT:Teleport(ply, target)
        local yaw = target:GetAngles().y
        local fwd = Angle(0, yaw, 0):Forward()
        local pos = target:GetPos() + fwd * self.ExitDistance + Vector(0, 0, 8)

        ply.RPTP_Next = CurTime() + self.Cooldown

        self:EmitSound(self.Sound)
        ply:SetPos(pos)
        ply:SetEyeAngles(Angle(0, yaw, 0))
        ply:SetLocalVelocity(Vector(0, 0, 0))
        target:EmitSound(self.Sound)
    end

    function ENT:Think()
        local target = self:FindTarget()

        if target then
            local center = self:LocalToWorld(self:OBBCenter())
            for _, ply in ipairs(ents.FindInSphere(center, self.TriggerRange)) do
                if ply:IsPlayer() and ply:Alive() and (ply.RPTP_Next or 0) < CurTime() then
                    self:Teleport(ply, target)
                end
            end
        end

        self:NextThink(CurTime() + 0.1)
        return true
    end

    -- Un superadmin appuie sur E pour configurer
    function ENT:Use(ply)
        if not IsValid(ply) or not ply:IsPlayer() or not ply:IsSuperAdmin() then return end
        net.Start("RPTP_Open")
            net.WriteEntity(self)
        net.Send(ply)
    end

    net.Receive("RPTP_Save", function(_, ply)
        if not ply:IsSuperAdmin() then return end

        local ent = net.ReadEntity()
        local id, target, label = net.ReadString(), net.ReadString(), net.ReadString()

        if not IsValid(ent) or ent:GetClass() ~= "rp_tp_portal" then return end
        if ent:GetPos():DistToSqr(ply:GetPos()) > 300 * 300 then return end

        ent:SetPortalID(string.sub(id, 1, 32))
        ent:SetTargetID(string.sub(target, 1, 32))
        ent:SetLabel(string.sub(label, 1, 32))

        ply:ChatPrint("[RP-TP] Portail mis à jour. Tape !tpsave pour sauvegarder sur la map.")
    end)
end

if CLIENT then
    function ENT:Draw()
        self:DrawModel()

        local dl = DynamicLight(self:EntIndex())
        if dl then
            dl.pos = self:LocalToWorld(self:OBBCenter())
            dl.r, dl.g, dl.b = 80, 160, 255
            dl.brightness = 2
            dl.Decay = 1000
            dl.Size = 120
            dl.DieTime = CurTime() + 0.1
        end

        local ply = LocalPlayer()
        if ply:GetPos():DistToSqr(self:GetPos()) > 500 * 500 then return end

        local ang = Angle(0, ply:EyeAngles().y - 90, 90)
        local pos = self:GetPos() + Vector(0, 0, self:OBB_Height() + 10)

        cam.Start3D2D(pos, ang, 0.1)
            draw.SimpleTextOutlined(self:GetLabel(), "DermaLarge", 0, 0,
                Color(120, 190, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        cam.End3D2D()
    end

    function ENT:OBB_Height()
        local mins, maxs = self:OBBMins(), self:OBBMaxs()
        return maxs.z - mins.z
    end

    net.Receive("RPTP_Open", function()
        local ent = net.ReadEntity()
        if not IsValid(ent) then return end

        local f = vgui.Create("DFrame")
        f:SetTitle("Configuration du portail")
        f:SetSize(320, 230)
        f:Center()
        f:MakePopup()

        local function addField(labelText, value, y)
            local l = vgui.Create("DLabel", f)
            l:SetPos(15, y)
            l:SetText(labelText)
            l:SizeToContents()

            local t = vgui.Create("DTextEntry", f)
            t:SetPos(15, y + 18)
            t:SetSize(290, 22)
            t:SetText(value)
            return t
        end

        local id     = addField("ID de ce portail :", ent:GetPortalID(), 35)
        local target = addField("ID du portail de destination :", ent:GetTargetID(), 85)
        local label  = addField("Nom affiché au-dessus :", ent:GetLabel(), 135)

        local btn = vgui.Create("DButton", f)
        btn:SetPos(15, 190)
        btn:SetSize(290, 28)
        btn:SetText("Enregistrer")
        btn.DoClick = function()
            net.Start("RPTP_Save")
                net.WriteEntity(ent)
                net.WriteString(id:GetValue())
                net.WriteString(target:GetValue())
                net.WriteString(label:GetValue())
            net.SendToServer()
            f:Close()
        end
    end)
end

