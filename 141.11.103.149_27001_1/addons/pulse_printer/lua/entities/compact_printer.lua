-- oink.industries
-- lua source: addons/pulse_printer/lua/entities/compact_printer.lua
-- ============================================================
--  COMPACT PRINTER
--  A placer dans : lua/entities/compact_printer.lua
-- ============================================================
AddCSLuaFile()

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Pulse Printer"
ENT.Author    = "shib"
ENT.Category  = "Pulse Printer"
ENT.Spawnable = true
ENT.AdminOnly = false

ENT.Model = "models/freeman/compact_printer.mdl"

function ENT:SetupDataTables()
    self:NetworkVar("Int",    0, "Stored")        -- argent stocke
    self:NetworkVar("Int",    1, "TotalMade")     -- argent total genere
    self:NetworkVar("Float",  0, "Battery")       -- batterie en %
    self:NetworkVar("Bool",   0, "Power")         -- allume / eteint
    self:NetworkVar("Bool",   1, "Printing")      -- en train d'imprimer
    self:NetworkVar("Entity", 0, "PrinterOwner")  -- proprietaire
end

-- ============================================================
--  SERVEUR
-- ============================================================
if SERVER then

    function ENT:SpawnFunction(ply, tr, class)
        if not tr.Hit then return end

        local cfg = CompactPrinter.Config
        if cfg.MaxPrintersPerPlayer > 0 then
            local count = 0
            for _, e in ipairs(ents.FindByClass(class)) do
                if e:GetPrinterOwner() == ply then count = count + 1 end
            end
            if count >= cfg.MaxPrintersPerPlayer then
                CompactPrinter.Notify(ply, "Tu as atteint la limite d'imprimantes (" .. cfg.MaxPrintersPerPlayer .. ").")
                return
            end
        end

        local ent = ents.Create(class)
        ent:SetPos(tr.HitPos + tr.HitNormal * 16)
        ent:Spawn()
        ent:Activate()
        ent:SetPrinterOwner(ply)
        return ent
    end

    function ENT:Initialize()
        local cfg = CompactPrinter.Config

        self:SetModel(self.Model)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end

        self:SetStored(0)
        self:SetTotalMade(0)
        self:SetBattery(math.Clamp(cfg.StartBattery, 0, cfg.MaxBattery))
        self:SetPower(true)
        self:SetPrinting(false)

        self.Health_    = cfg.Health
        self.NextPrint  = CurTime() + cfg.Interval
        self.LastThink  = CurTime()
        self.NextInk    = 0
    end

    function ENT:Think()
        local cfg = CompactPrinter.Config
        local now = CurTime()
        local dt  = now - (self.LastThink or now)
        self.LastThink = now

        -- Compatibilite DarkRP : recupere le proprietaire defini a l'achat
        if not IsValid(self:GetPrinterOwner()) and self.Getowning_ent then
            local o = self:Getowning_ent()
            if IsValid(o) then self:SetPrinterOwner(o) end
        end

        local canPrint = self:GetPower()
            and self:GetBattery() > 0
            and (cfg.AutoPay or self:GetStored() < cfg.MaxStored)

        if canPrint then
            self:SetPrinting(true)

            -- Consommation de batterie (continue, par seconde)
            self:SetBattery(math.max(0, self:GetBattery() - cfg.DrainPerSecond * dt))

            -- Generation d'argent (par intervalle)
            if now >= self.NextPrint then
                self.NextPrint = now + cfg.Interval

                local amount = cfg.AmountPerTick
                self:SetTotalMade(self:GetTotalMade() + amount)

                local owner = self:GetPrinterOwner()
                if cfg.AutoPay and IsValid(owner) then
                    CompactPrinter.GiveMoney(owner, amount)
                else
                    self:SetStored(math.min(cfg.MaxStored, self:GetStored() + amount))
                end

                if cfg.PrintSound then
                    self:EmitSound("buttons/button15.wav", 55, 120, 0.4)
                end
            end
        else
            self:SetPrinting(false)
            self.NextPrint = now + cfg.Interval -- evite de "rattraper" le temps perdu
        end

        self:NextThink(now + 0.1)
        return true
    end

    -- E = recuperer l'argent | SHIFT + E = allumer / eteindre
    function ENT:Use(activator)
        if not IsValid(activator) or not activator:IsPlayer() then return end

        local cfg   = CompactPrinter.Config
        local owner = self:GetPrinterOwner()

        if activator:KeyDown(IN_SPEED) then
            if cfg.OnlyOwnerToggle and IsValid(owner) and owner ~= activator then
                CompactPrinter.Notify(activator, "Seul le proprietaire peut allumer/eteindre l'imprimante.")
                return
            end
            self:SetPower(not self:GetPower())
            self:EmitSound(self:GetPower() and "buttons/button1.wav" or "buttons/button19.wav", 60)
            CompactPrinter.Notify(activator, "Imprimante " .. (self:GetPower() and "allumee." or "eteinte."))
            return
        end

        if cfg.OnlyOwnerCollect and IsValid(owner) and owner ~= activator then
            CompactPrinter.Notify(activator, "Cette imprimante ne t'appartient pas.")
            return
        end

        local amount = self:GetStored()
        if amount <= 0 then
            CompactPrinter.Notify(activator, "Il n'y a pas d'argent a recuperer.")
            return
        end

        self:SetStored(0)
        CompactPrinter.GiveMoney(activator, amount)
        CompactPrinter.Notify(activator, "Tu as recupere " .. string.Comma(amount) .. "$.")
        self:EmitSound("ambient/office/coinslot1.wav", 65)
    end

    -- Recharge : poser / cogner une cartouche dessus
    function ENT:StartTouch(ent)
        if not IsValid(ent) or ent:GetClass() ~= "compact_printer_ink" then return end
        if ent.Used or CurTime() < self.NextInk then return end

        local cfg = CompactPrinter.Config
        if self:GetBattery() >= cfg.MaxBattery - 0.5 then return end -- deja pleine

        ent.Used = true
        self.NextInk = CurTime() + 0.5

        self:SetBattery(math.min(cfg.MaxBattery, self:GetBattery() + cfg.InkRefill))
        self:EmitSound("items/ammo_pickup.wav", 65)
        ent:Remove()
    end

    function ENT:OnTakeDamage(dmg)
        self:TakePhysicsDamage(dmg)
        self.Health_ = (self.Health_ or CompactPrinter.Config.Health) - dmg:GetDamage()

        if self.Health_ <= 0 then
            local fx = EffectData()
            fx:SetOrigin(self:GetPos())
            util.Effect("Explosion", fx)
            self:Remove()
        end
    end
end

-- ============================================================
--  CLIENT : ecran 3D2D
-- ============================================================
if CLIENT then

    surface.CreateFont("CP_Title", { font = "Roboto", size = 16, weight = 800 })
    surface.CreateFont("CP_Big",   { font = "Roboto", size = 38, weight = 900 })
    surface.CreateFont("CP_Mid",   { font = "Roboto", size = 20, weight = 700 })
    surface.CreateFont("CP_Small", { font = "Roboto", size = 14, weight = 600 })

    CreateClientConVar("compact_printer_debug", "0", false, false,
        "1 = affiche un cadre rouge pour ajuster ScreenPos / ScreenAng")

    local colBg     = Color(255, 255, 255, 255)   -- fond blanc
    local colBorder = Color(0, 0, 0)              -- bordure noire
    local colRed    = Color(220, 50, 50)
    local colGreen  = Color(40, 170, 90)
    local colYellow = Color(235, 150, 20)
    local colWhite  = Color(0, 0, 0)              -- TEXTE principal (noir)
    local colGrey   = Color(110, 110, 110)        -- texte attenue (gris, imprimante inactive)

    local function BatteryColor(frac)
        if frac > 0.5 then
            return colGreen
        elseif frac > 0.2 then
            return colYellow
        end
        return colRed
    end

    function ENT:Draw()
        self:DrawModel()

        local cfg = CompactPrinter.Config
        if EyePos():DistToSqr(self:GetPos()) > cfg.DrawDistance ^ 2 then return end

        local pos = self:LocalToWorld(cfg.ScreenPos)
        local ang = self:LocalToWorldAngles(cfg.ScreenAng)

        local W, H = cfg.ScreenW, cfg.ScreenH

        -- Batterie affichee en douceur
        local battery = self:GetBattery()
        self.DispBattery = Lerp(FrameTime() * 6, self.DispBattery or battery, battery)
        local frac = math.Clamp(self.DispBattery / cfg.MaxBattery, 0, 1)

        local power    = self:GetPower()
        local printing = self:GetPrinting()
        local stored   = self:GetStored()

        -- Statut
        local status, statusCol
        if not power then
            status, statusCol = "ETEINTE", colGrey
        elseif battery <= 0 then
            status, statusCol = "ENCRE VIDE", colWhite
        elseif stored >= cfg.MaxStored and not cfg.AutoPay then
            status, statusCol = "STOCKAGE PLEIN", colWhite
        elseif printing then
            status, statusCol = "IMPRESSION...", colWhite
        else
            status, statusCol = "EN ATTENTE", colGrey
        end

        -- Rentabilite
        local perMin = (printing and cfg.AmountPerTick * (60 / cfg.Interval)) or 0

        cam.Start3D2D(pos, ang, cfg.ScreenScale)
            -- Fond
            draw.RoundedBox(8, 0, 0, W, H, colBorder)
            draw.RoundedBox(6, 2, 2, W - 4, H - 4, colBg)

            -- Titre + statut
            draw.SimpleText("PULSE PRINTER", "CP_Title", 8, 6, colWhite)
            draw.SimpleText(status, "CP_Small", W - 8, 8, statusCol, TEXT_ALIGN_RIGHT)

            -- Argent stocke
            local money = cfg.AutoPay and self:GetTotalMade() or stored
            draw.SimpleText("$" .. string.Comma(money), "CP_Big", W / 2, 20, colWhite, TEXT_ALIGN_CENTER)

            -- Debit
            draw.SimpleText("+$" .. string.Comma(math.floor(perMin)) .. " / min", "CP_Small",
                W / 2, 62, printing and colWhite or colGrey, TEXT_ALIGN_CENTER)

            -- Barre de batterie
            local bx, by, bw, bh = 10, 80, W - 20, 16
            draw.RoundedBox(4, bx, by, bw, bh, Color(225, 225, 225))
            if frac > 0 then
                draw.RoundedBox(4, bx, by, math.max(8, bw * frac), bh, BatteryColor(frac))
            end
            draw.SimpleTextOutlined("ENCRE " .. math.floor(frac * 100) .. "%", "CP_Small",
                W / 2, by + bh / 2, colWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_white)

            -- Pied : total genere + temps restant
            local secLeft = (cfg.DrainPerSecond > 0) and (battery / cfg.DrainPerSecond) or 0
            local timeStr = string.format("%02d:%02d", math.floor(secLeft / 60), math.floor(secLeft % 60))
            draw.SimpleText("Total: $" .. string.Comma(self:GetTotalMade()), "CP_Small", 10, H - 18, colGrey)
            draw.SimpleText("Reste: " .. timeStr, "CP_Small", W - 10, H - 18, colGrey, TEXT_ALIGN_RIGHT)

            -- Mode debug : cadre rouge pour caler l'ecran
            if GetConVar("compact_printer_debug"):GetBool() then
                surface.SetDrawColor(255, 0, 0, 255)
                surface.DrawOutlinedRect(0, 0, W, H, 2)
            end
        cam.End3D2D()
    end
end

