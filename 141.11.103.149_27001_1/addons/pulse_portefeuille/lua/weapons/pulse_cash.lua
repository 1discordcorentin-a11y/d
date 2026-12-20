-- oink.industries
-- lua source: addons/pulse_portefeuille/lua/weapons/pulse_cash.lua
-- ============================================================
--  Billet en main (SWEP DarkRP)
--  Emplacement : garrysmod/addons/pulse_portefeuille/lua/weapons/pulse_cash.lua
--
--  Le billet utilise la meme image que dans le portefeuille (materials/pulse_wallet/bill100.png).
--  Clic gauche : affiche ton argent actuel + donner / jeter
--  Ce SWEP est donne temporairement par le portefeuille.
-- ============================================================

AddCSLuaFile()

SWEP.PrintName      = "Argent liquide"
SWEP.Author         = ""
SWEP.Instructions   = "Clic gauche : voir / donner / jeter votre argent"
SWEP.Category       = "Roleplay"
SWEP.Spawnable      = false
SWEP.AdminOnly      = true

SWEP.Slot           = 1
SWEP.SlotPos        = 11
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = false

SWEP.UseHands       = true
SWEP.ViewModel      = "models/weapons/c_pistol.mdl"
SWEP.ViewModelFOV   = 62
SWEP.WorldModel     = "models/props/cs_assault/money.mdl"
SWEP.HoldType       = "slam"

SWEP.Primary.ClipSize      = -1
SWEP.Primary.DefaultClip   = -1
SWEP.Primary.Automatic     = false
SWEP.Primary.Ammo          = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- ------------------------------------------------------------
--  CONFIG
-- ------------------------------------------------------------
local CFG = {
    MaxAmount    = 1000000,  -- montant max par action
    GiveDistance = 100,      -- distance max pour donner
    DropDistance = 60,       -- distance devant soi ou l'argent est jete
    Cooldown     = 1,        -- secondes entre deux actions

    -- Vue des autres joueurs (main droite)
    WorldScale   = 0.014,
    WorldPos     = Vector(3, -1, 0),
    WorldAng     = Angle(0, 0, 90),
}

local CLASS = "pulse_cash"

-- ------------------------------------------------------------
--  COMMUN
-- ------------------------------------------------------------
function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.5)

    if SERVER then
        net.Start("pulse_cash_open")
        net.Send(self:GetOwner())
    end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Deploy()
    if CLIENT then self.DeployAt = CurTime() end
    return true
end

function SWEP:Holster()
    if CLIENT then self:ResetVM() end
    return true
end

function SWEP:OnRemove()
    if CLIENT then self:ResetVM() end
end

-- ------------------------------------------------------------
--  SERVEUR
-- ------------------------------------------------------------
if SERVER then
    util.AddNetworkString("pulse_cash_open")
    util.AddNetworkString("pulse_cash_action")

    local function Notify(ply, kind, text)
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, kind, 4, text)
        else
            ply:ChatPrint(text)
        end
    end

    net.Receive("pulse_cash_action", function(_, ply)
        if not IsValid(ply) or not ply:Alive() then return end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= CLASS then return end

        if (ply.PulseCashCD or 0) > CurTime() then return end
        ply.PulseCashCD = CurTime() + CFG.Cooldown

        local mode   = net.ReadUInt(2) -- 1 = donner, 2 = jeter
        local amount = net.ReadUInt(32)

        if amount < 1 then
            Notify(ply, 1, "Montant invalide.")
            return
        end

        if amount > CFG.MaxAmount then
            Notify(ply, 1, "Montant maximum : " .. DarkRP.formatMoney(CFG.MaxAmount))
            return
        end

        if not ply:canAfford(amount) then
            Notify(ply, 1, "Vous n'avez pas assez d'argent.")
            return
        end

        -- DONNER
        if mode == 1 then
            local tr = util.TraceLine({
                start  = ply:GetShootPos(),
                endpos = ply:GetShootPos() + ply:GetAimVector() * CFG.GiveDistance,
                filter = ply
            })

            local target = tr.Entity
            if not IsValid(target) or not target:IsPlayer() or not target:Alive() then
                Notify(ply, 1, "Personne devant vous.")
                return
            end

            ply:addMoney(-amount)
            target:addMoney(amount)

            Notify(ply, 0, "Vous avez donné " .. DarkRP.formatMoney(amount) .. " à " .. target:Nick() .. ".")
            Notify(target, 0, ply:Nick() .. " vous a donné " .. DarkRP.formatMoney(amount) .. ".")

        -- JETER
        elseif mode == 2 then
            local tr = util.TraceLine({
                start  = ply:GetShootPos(),
                endpos = ply:GetShootPos() + ply:GetAimVector() * CFG.DropDistance,
                filter = ply
            })

            ply:addMoney(-amount)
            DarkRP.createMoneyBag(tr.HitPos + tr.HitNormal * 5, amount)

            Notify(ply, 0, "Vous avez jeté " .. DarkRP.formatMoney(amount) .. ".")
        end
    end)
end

-- ------------------------------------------------------------
--  CLIENT
-- ------------------------------------------------------------
if CLIENT then
    local C = Color

    surface.CreateFont("PulseC_Big",   { font = "Roboto", size = 32, weight = 900, extended = true })
    surface.CreateFont("PulseC_Num",   { font = "Roboto", size = 44, weight = 800, extended = true })
    surface.CreateFont("PulseC_Mid",   { font = "Roboto", size = 18, weight = 600, extended = true })
    surface.CreateFont("PulseC_Small", { font = "Roboto", size = 13, weight = 700, extended = true })
    surface.CreateFont("PulseC_Tiny",  { font = "Roboto", size = 10, weight = 700, extended = true })

    -- Reglages de position en vue FPS (console : pulse_cash_x 5 ...)
    local cvX     = CreateClientConVar("pulse_cash_x",     "3",    true, false)
    local cvY     = CreateClientConVar("pulse_cash_y",     "1",    true, false)
    local cvZ     = CreateClientConVar("pulse_cash_z",     "5",    true, false)
    local cvTilt  = CreateClientConVar("pulse_cash_tilt",  "-30",  true, false)
    local cvRoll  = CreateClientConVar("pulse_cash_roll",  "0",    true, false)
    local cvScale = CreateClientConVar("pulse_cash_scale", "0.02", true, false)

    local matGradD = Material("vgui/gradient-d")

    local function easeBack(t)
        t = math.Clamp(t, 0, 1)
        local c1, c3 = 1.70158, 2.70158
        return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
    end

    local function GetMoney()
        return LocalPlayer():getDarkRPVar("money") or 0
    end

    local function SendAction(mode, amount)
        net.Start("pulse_cash_action")
        net.WriteUInt(mode, 2)
        net.WriteUInt(math.Clamp(amount, 0, 4294967295), 32)
        net.SendToServer()
    end

    -- ---------------- Le billet (meme image que dans le portefeuille) ----------------
    local BW, BH = 300, 128
    local BILL_V = 437 / 512
    local matBill = Material("pulse_wallet/bill100.png", "smooth noclamp")

    local function DrawBill(w, h)
        surface.SetDrawColor(0, 0, 0, 90)
        surface.DrawRect(1, 2, w, h)
        surface.SetMaterial(matBill)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, 1, BILL_V)
    end

    local function DrawBillAt(pos, ang, s, ignoreZ)
        local origin = pos - ang:Forward() * (BW * s * 0.5) - ang:Right() * (BH * s * 0.5)
        cam.IgnoreZ(ignoreZ and true or false)
        cam.Start3D2D(origin, ang, s)
            DrawBill(BW, BH)
        cam.End3D2D()
        cam.IgnoreZ(false)
    end

    -- ---------------- Menu argent ----------------
    local panel

    local function ClosePanel()
        if not IsValid(panel) then return end
        local p = panel
        p:AlphaTo(0, 0.15, 0, function() if IsValid(p) then p:Remove() end end)
    end

    local function OpenCash()
        if IsValid(panel) then panel:Remove() end

        local sw, sh = ScrW(), ScrH()
        surface.PlaySound("physics/plastic/plastic_box_impact_soft2.wav")

        panel = vgui.Create("DPanel")
        panel:SetSize(sw, sh)
        panel:SetPos(0, 0)
        panel:MakePopup()
        panel:SetKeyboardInputEnabled(true)
        panel:SetAlpha(0)
        panel:AlphaTo(255, 0.15, 0)
        panel.Paint = function(s, w, h)
            surface.SetDrawColor(0, 0, 0, 140)
            surface.DrawRect(0, 0, w, h)
        end
        panel.OnMousePressed = function(s, code) ClosePanel() end -- clic en dehors de la carte
        panel.OnKeyCodePressed = function(s, key)
            if key == KEY_ESCAPE then ClosePanel() end
        end
        panel.Think = function(s)
            local wep = LocalPlayer():GetActiveWeapon()
            if not IsValid(wep) or wep:GetClass() ~= CLASS then s:Remove() end
        end

        local cw, ch = 320, 190
        local cx, cy = (sw - cw) / 2, (sh - ch) / 2

        local card = vgui.Create("DPanel", panel)
        card:SetSize(cw, ch)
        card:SetPos(cx, cy + 30)
        card:MoveTo(cx, cy, 0.25, 0, 0.3)

        local shown = GetMoney()
        card.Paint = function(s, w, h)
            shown = Lerp(math.min(FrameTime() * 7, 1), shown, GetMoney())

            draw.RoundedBox(8, 0, 0, w, h, C(24, 26, 31, 245))
            draw.SimpleText(DarkRP.formatMoney(math.Round(shown)), "PulseC_Num", w / 2, 44, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- Champ montant : saisie geree a la main (ne depend pas de DTextEntry)
        local amountStr = ""
        local field = vgui.Create("DPanel", card)
        field:SetPos(20, 84)
        field:SetSize(cw - 40, 36)
        field:SetCursor("beam")
        field.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, C(38, 41, 49))
            surface.SetDrawColor(110, 120, 140, 255)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            if amountStr == "" then
                draw.SimpleText("Montant", "PulseC_Mid", 10, h / 2, C(120, 126, 138), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(amountStr, "PulseC_Mid", 10, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if math.floor(CurTime() * 2) % 2 == 0 then
                surface.SetFont("PulseC_Mid")
                local tw = amountStr == "" and 0 or surface.GetTextSize(amountStr)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawRect(10 + tw + 2, 8, 2, h - 16)
            end
        end

        local function KeyToDigit(key)
            if key >= KEY_0 and key <= KEY_9 then return key - KEY_0 end
            if key >= KEY_PAD_0 and key <= KEY_PAD_9 then return key - KEY_PAD_0 end
        end

        panel.OnKeyCodePressed = function(s, key)
            if key == KEY_ESCAPE then ClosePanel() return end
            local d = KeyToDigit(key)
            if d and #amountStr < 9 then
                amountStr = amountStr .. d
            elseif key == KEY_BACKSPACE then
                amountStr = amountStr:sub(1, -2)
            end
        end
        panel:RequestFocus()

        -- empeche les touches 1-9 de changer d'arme pendant la saisie
        hook.Add("PlayerBindPress", "PulseCashBlockBinds", function(ply, bind)
            if IsValid(panel) and bind:find("^slot%d") then return true end
        end)

        local function GetAmount()
            local n = math.floor(tonumber(amountStr) or 0)
            if n < 1 then
                notification.AddLegacy("Entrez un montant valide.", NOTIFY_ERROR, 3)
                return nil
            end
            return n
        end

        local function ActionButton(x, label, mode)
            local b = vgui.Create("DButton", card)
            b:SetPos(x, 134)
            b:SetSize(135, 36)
            b:SetText("")
            b.Paint = function(s, w, h)
                draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C(62, 67, 80) or C(46, 50, 60))
                draw.SimpleText(label, "PulseC_Mid", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                local amount = GetAmount()
                if not amount then return end
                SendAction(mode, amount)
                ClosePanel()
            end
        end

        ActionButton(20,  "Donner", 1)
        ActionButton(165, "Jeter",  2)
    end

    net.Receive("pulse_cash_open", OpenCash)

    -- ---------------- Rendu en main (FPS) ----------------
    function SWEP:PreDrawViewModel(vm)
        if IsValid(vm) then vm:SetMaterial("engine/occlusionproxy") end
    end

    function SWEP:ResetVM()
        local ply = self:GetOwner()
        if IsValid(ply) and ply == LocalPlayer() then
            local vm = ply:GetViewModel()
            if IsValid(vm) then vm:SetMaterial("") end
        end
        if IsValid(panel) then panel:Remove() end
    end

    function SWEP:ViewModelDrawn(vm)
        local ply = self:GetOwner()
        if not IsValid(ply) then return end

        local hp
        local bone = vm:LookupBone("ValveBiped.Bip01_R_Hand")
        if bone then
            local m = vm:GetBoneMatrix(bone)
            if m then hp = m:GetTranslation() end
        end
        hp = hp or vm:GetPos()

        local t   = CurTime()
        local dep = easeBack((t - (self.DeployAt or (t - 1))) / 0.55)
        self.OpenLerp = Lerp(math.min(FrameTime() * 8, 1), self.OpenLerp or 0, IsValid(panel) and 1 or 0)
        local o = self.OpenLerp

        local eye = ply:EyeAngles()
        local pos = hp
            + eye:Right()   * cvX:GetFloat()
            + eye:Up()      * (cvY:GetFloat() - (1 - dep) * 6 + o * 1.2 + math.sin(t * 1.7) * 0.05)
            + eye:Forward() * (cvZ:GetFloat() + o * 1.5)

        local ang = Angle(eye.p, eye.y, eye.r)
        ang:RotateAroundAxis(ang:Up(), -90)
        ang:RotateAroundAxis(ang:Forward(), 90)
        ang:RotateAroundAxis(ang:Forward(), cvTilt:GetFloat() - o * 10)
        ang:RotateAroundAxis(ang:Up(), cvRoll:GetFloat() + math.sin(t * 1.3) * 1.5)

        DrawBillAt(pos, ang, cvScale:GetFloat(), true)
    end

    -- ---------------- Rendu en vue des autres ----------------
    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()

        if not IsValid(owner) then
            self:DrawModel()
            return
        end

        local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        if not bone then return end

        local m = owner:GetBoneMatrix(bone)
        if not m then return end

        local p, a = m:GetTranslation(), m:GetAngles()
        p = p + a:Forward() * CFG.WorldPos.x + a:Right() * CFG.WorldPos.y + a:Up() * CFG.WorldPos.z
        a:RotateAroundAxis(a:Right(),   CFG.WorldAng.p)
        a:RotateAroundAxis(a:Up(),      CFG.WorldAng.y)
        a:RotateAroundAxis(a:Forward(), CFG.WorldAng.r)

        DrawBillAt(p, a, CFG.WorldScale, false)
    end
end

