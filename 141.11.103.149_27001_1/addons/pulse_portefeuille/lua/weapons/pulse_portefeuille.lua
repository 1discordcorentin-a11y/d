-- oink.industries
-- lua source: addons/pulse_portefeuille/lua/weapons/pulse_portefeuille.lua
-- ============================================================
--  Portefeuille cuir marron (SWEP DarkRP)
--  Emplacement : garrysmod/addons/pulse_portefeuille/lua/weapons/pulse_portefeuille.lua
--
--  Clic gauche : le portefeuille s'ouvre (3D dans la main + menu)
--  Survol      : l'objet monte legerement
--  Clic        : l'objet sort et se retrouve EN MAIN (jamais dans le stuff :
--                des que tu changes d'arme, il est retire automatiquement)
-- ============================================================

AddCSLuaFile()

SWEP.PrintName      = "Portefeuille"
SWEP.Author         = ""
SWEP.Instructions   = "Clic gauche : ouvrir le portefeuille"
SWEP.Category       = "Roleplay"
SWEP.Spawnable      = true
SWEP.AdminOnly      = false

SWEP.Slot           = 1
SWEP.SlotPos        = 10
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
PulseWallet = PulseWallet or {}
local W = PulseWallet
local CLASS = "pulse_portefeuille"

-- Objets rangés dans le portefeuille (de haut en bas)
W.Items = {
    { id = "cash",  name = "Argent liquide",       desc = "Sortir vos billets : voir, donner ou jeter",   class = "pulse_cash" },
    { id = "bank",  name = "Carte bancaire",       desc = "Sortir votre carte bancaire",           class = "weapon_ch_atm_card" },
    { id = "idc",   name = "Carte d'identité",     desc = "Sortir votre carte d'identité / passeport",         class = "idcard" },
    { id = "gun",   name = "Permis de port d'arme", desc = "Sortir votre permis de port d'arme",   class = "weapon_awl_license" },
    { id = "drive", name = "Permis de conduire",   desc = "Sortir votre permis de conduire",       class = "pulse_license_card" },
}

local CFG = {
    Cooldown   = 0.8,    -- secondes entre deux sorties d'objet
    TempGrace  = 0.6,    -- delai avant de verifier que l'objet est toujours en main

    FoldSign   = 1,      -- mets -1 si le rabat du portefeuille s'ouvre dans le mauvais sens

    -- Vue des autres joueurs (main droite) : a ajuster si besoin
    WorldScale = 0.008,
    WorldPos   = Vector(3, -1, 0),
    WorldAng   = Angle(0, 0, 90),
}

-- Mise en page du portefeuille (unites internes)
W.W, W.H                 = 350, 290          -- une moitie du portefeuille (paysage)
W.CardX, W.CardW         = 27, 296
W.Top, W.Step, W.LipY    = 22, 54, 234

-- ------------------------------------------------------------
--  COMMUN
-- ------------------------------------------------------------
function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)

    if SERVER then
        net.Start("pulse_wallet_open")
        net.Send(self:GetOwner())
    end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Deploy()
    if CLIENT then
        W.Reset()
        self.DeployAt = CurTime()
    end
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
    util.AddNetworkString("pulse_wallet_open")
    util.AddNetworkString("pulse_wallet_take")

    local function Notify(ply, kind, text)
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, kind, 4, text)
        else
            ply:ChatPrint(text)
        end
    end

    -- Retire l'objet "temporaire" sorti du portefeuille
    local function StripTemp(ply)
        local w = ply.PulseTempWep
        ply.PulseTempWep = nil
        if IsValid(w) then w:Remove() end
    end
    W.StripTemp = StripTemp

    net.Receive("pulse_wallet_take", function(_, ply)
        if not IsValid(ply) or not ply:Alive() then return end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= CLASS then return end

        if (ply.PulseWalletCD or 0) > CurTime() then return end
        ply.PulseWalletCD = CurTime() + CFG.Cooldown

        local item = W.Items[net.ReadUInt(3)]
        if not item then return end

        StripTemp(ply)

        local isTemp = false
        local w = ply:GetWeapon(item.class)

        -- si le joueur l'a deja en vrai (job, etc.), on ne le supprimera jamais
        if not IsValid(w) then
            ply:Give(item.class, true)
            w = ply:GetWeapon(item.class)
            isTemp = true
        end

        if not IsValid(w) then
            Notify(ply, 1, "Impossible de sortir : " .. item.name)
            return
        end

        if isTemp then
            w.PulseTemp        = true
            ply.PulseTempWep   = w
            ply.PulseTempSince = CurTime()
        end

        ply:SelectWeapon(item.class)
    end)

    -- Si l'objet n'est plus en main -> il retourne dans le portefeuille (supprime)
    local nextCheck = 0
    hook.Add("Think", "PulseWallet_TempCheck", function()
        if CurTime() < nextCheck then return end
        nextCheck = CurTime() + 0.15

        for _, ply in ipairs(player.GetAll()) do
            local w = ply.PulseTempWep
            if w ~= nil then
                if not IsValid(w) then
                    ply.PulseTempWep = nil
                elseif CurTime() - (ply.PulseTempSince or 0) > CFG.TempGrace and ply:GetActiveWeapon() ~= w then
                    StripTemp(ply)
                end
            end
        end
    end)

    -- Jamais droppable / jamais de loot a la mort
    hook.Add("canDropWeapon", "PulseWallet_NoDrop", function(ply, wep)
        if IsValid(wep) and wep.PulseTemp then return false end
    end)

    hook.Add("DoPlayerDeath", "PulseWallet_DeathStrip", function(ply)
        StripTemp(ply)
    end)

    hook.Add("PlayerDisconnected", "PulseWallet_DiscStrip", function(ply)
        StripTemp(ply)
    end)
end

-- ------------------------------------------------------------
--  CLIENT
-- ------------------------------------------------------------
if CLIENT then
    local C = Color

    surface.CreateFont("PulseW_Title", { font = "Roboto", size = 26, weight = 800, extended = true })
    surface.CreateFont("PulseW_Text",  { font = "Roboto", size = 18, weight = 500, extended = true })
    surface.CreateFont("PulseW_Card",  { font = "Roboto", size = 15, weight = 800, extended = true })
    surface.CreateFont("PulseW_Small", { font = "Roboto", size = 12, weight = 600, extended = true })
    surface.CreateFont("PulseW_Tiny",  { font = "Roboto", size = 9,  weight = 600, extended = true })
    surface.CreateFont("PulseW_Big",   { font = "Roboto", size = 34, weight = 900, extended = true })

    -- Reglages de position en vue FPS (console : pulse_wallet_x 5 ...)
    -- Reglages (decalage par rapport a la paume, en unites) : console wallet_hand_x 1 ...
    local cvX     = CreateClientConVar("wallet_hand_x",     "0",      true, false) -- droite/gauche
    local cvY     = CreateClientConVar("wallet_hand_y",     "0.8",    true, false) -- haut/bas
    local cvZ     = CreateClientConVar("wallet_hand_z",     "0.5",    true, false) -- avant/arriere
    local cvTilt  = CreateClientConVar("wallet_hand_tilt",  "-25",    true, false) -- inclinaison
    local cvRoll  = CreateClientConVar("wallet_hand_roll",  "0",      true, false)
    local cvScale = CreateClientConVar("wallet_hand_scale", "0.0125", true, false)

    local matGradD = Material("vgui/gradient-d")
    local matGradU = Material("vgui/gradient-u")

    local function clamp01(t) return math.Clamp(t, 0, 1) end
    local function easeOut(t) t = clamp01(t) return 1 - (1 - t) ^ 3 end
    local function easeBack(t)
        t = clamp01(t)
        local c1, c3 = 1.70158, 2.70158
        return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
    end

    local function Grad(mat, x, y, w, h, col)
        surface.SetMaterial(mat)
        surface.SetDrawColor(col)
        surface.DrawTexturedRect(x, y, w, h)
    end

    local function Stitch(x, y, w, h, col)
        col = col or Color(206, 172, 124)
        for pass = 1, 2 do
            local o = (pass == 1) and 1 or 0
            if pass == 1 then surface.SetDrawColor(12, 6, 3, 190) else surface.SetDrawColor(col.r, col.g, col.b, 235) end
            for i = 0, w - 8, 12 do
                surface.DrawRect(x + i + o, y + o, 7, 2)
                surface.DrawRect(x + i + o, y + h - 2 + o, 7, 2)
            end
            for j = 0, h - 8, 12 do
                surface.DrawRect(x + o, y + j + o, 2, 7)
                surface.DrawRect(x + w - 2 + o, y + j + o, 2, 7)
            end
        end
    end

    -- ---------------- Images des cartes (haut de chaque carte) ----------------
    -- Fichiers dans addons/pulse_portefeuille/materials/pulse_wallet/
    local function Img(file, w, h)
        return { mat = Material("pulse_wallet/" .. file, "smooth noclamp"), w = w, h = h }
    end

    W.Img = {
        bank  = Img("card_bank.png",  1024, 256),
        idc   = Img("card_id.png",    1024, 256),
        gun   = Img("card_gun.png",   1024, 256),
        drive = Img("card_drive.png", 1024, 256),
    }

    -- ordre des cartes dans les fentes (haut -> bas) : index dans W.Items
    W.CardItem = { 2, 3, 4, 5 }
    W.CardKey  = { [2] = "bank", [3] = "idc", [4] = "gun", [5] = "drive" }

    W.PocketTop, W.PocketBot = 70, 272   -- longue poche du haut (moitie droite)
    W.LiftCard, W.LiftBill   = 22, 26

    -- Bouton ACCESSOIRE (commande envoyee dans le chat)
    W.AccessoryCmd = "/accessory"
    W.AccItem = { name = "Accessoires", desc = "Ouvrir vos accessoires" }

    -- grain du cuir (genere une seule fois, sans toucher au random global)
    W.Grain = W.Grain or (function()
        local seed, t = 1337, {}
        local function rnd() seed = (seed * 1103515245 + 12345) % 2147483648 return seed / 2147483648 end
        for i = 1, 150 do t[i] = { rnd(), rnd(), math.floor(5 + rnd() * 13), 1 + math.floor(rnd() * 2) } end
        return t
    end)()

    local function Grain(x, y, w, h)
        for _, g in ipairs(W.Grain) do
            surface.SetDrawColor(255, 255, 255, g[3])
            surface.DrawRect(x + g[1] * w, y + g[2] * h, g[4], 1)
        end
    end

    -- cuir realiste : vraie texture tuilee + relief/ombres
    local matLeather = Material("pulse_wallet/leather_tex.png", "smooth noclamp")
    local TS = 230
    local LEA_EDGE = C(22, 12, 7)
    local LEA_BASE = C(68, 40, 25)

    local function LeatherBox(x, y, w, h, r, tint)
        tint = tint or 255
        local b = 2.5
        local t = math.ceil(r - 0.707 * (r - b))
        draw.RoundedBox(r, x, y, w, h, LEA_EDGE)
        draw.RoundedBox(math.max(r - b, 1), x + b, y + b, w - 2 * b, h - 2 * b, LEA_BASE)

        surface.SetMaterial(matLeather)
        surface.SetDrawColor(tint, tint, tint, 255)
        surface.DrawTexturedRectUV(x + t, y + t, w - 2 * t, h - 2 * t,
            (x + t) / TS, (y + t) / TS, (x + w - t) / TS, (y + h - t) / TS)

        Grain(x + t, y + t, w - 2 * t, h - 2 * t)
        Grad(matGradD, x + t, y + t, w - 2 * t, (h - 2 * t) * 0.55, C(255, 232, 205, 22))   -- lumiere du haut
        Grad(matGradU, x + t, y + h * 0.5, w - 2 * t, h * 0.5 - t, C(0, 0, 0, 60))          -- ombre du bas
        surface.SetDrawColor(255, 225, 190, 45)                                              -- arete eclairee
        surface.DrawRect(x + t, y + b, w - 2 * t, 1)
    end

    -- ---------------- Etat partage (3D main + menu) ----------------
    W.State = W.State or {
        open = 0, target = 0, pick = nil, pickT = 0,
        hover = { 0, 0, 0, 0, 0, 0 }, hoverT = { 0, 0, 0, 0, 0, 0 },
    }
    W.ClosedState = { open = 0, hover = { 0, 0, 0, 0, 0, 0 } }

    function W.Reset()
        local st = W.State
        st.open, st.target, st.pick, st.pickT, st.sent = 0, 0, nil, 0, false
        for i = 1, 6 do st.hover[i] = 0 st.hoverT[i] = 0 end
        if IsValid(W.Panel) then W.Panel:Remove() end
    end

    hook.Add("Think", "PulseWallet_State", function()
        local st = W.State
        if st.open == 0 and st.target == 0 and not st.pick then return end

        local dt = FrameTime()
        st.open = math.Approach(st.open, st.target, dt * (st.target == 1 and 1.7 or 3.2))
        for i = 1, 6 do
            st.hover[i] = Lerp(math.min(dt * 14, 1), st.hover[i], st.hoverT[i])
        end
        if st.pick then st.pickT = math.Approach(st.pickT, 1, dt * 2.2) end
    end)

    -- ---------------- Billet de 100 dollars (image) ----------------
    local BILL_W, BILL_H = 252, 108
    local BILL_V = 437 / 512
    local matBill = Material("pulse_wallet/bill100.png", "smooth noclamp")

    local function DrawBill(x, y, dim)
        local c = 255 - (dim or 0)
        surface.SetDrawColor(0, 0, 0, 90)
        surface.DrawRect(x + 1, y + 2, BILL_W, BILL_H)
        surface.SetMaterial(matBill)
        surface.SetDrawColor(c, c, c, 255)
        surface.DrawTexturedRectUV(x, y, BILL_W, BILL_H, 0, 0, 1, BILL_V)
    end

    -- ---------------- Cartes dans les fentes (moitie gauche) ----------------
    local function DrawSlotCard(j, st, base)
        local item = W.CardItem[j]
        local img  = W.Img[W.CardKey[item]]
        local cw   = W.CardW
        local ch   = cw * img.h / img.w

        local k    = clamp01((st.open or 0) * 1.8 - (j - 1) * 0.16)
        local hv   = (st.hover and st.hover[item]) or 0
        local y    = W.Top + (j - 1) * W.Step
        local a    = base * k
        local lift = hv * W.LiftCard

        if st.pick == item then
            local t = easeOut(st.pickT or 0)
            y    = y - t * (y + ch + 50)
            a    = base * (1 - math.max(0, ((st.pickT or 0) - 0.7) / 0.3))
            lift = lift * (1 - t)
        elseif st.pick then
            a = a * (1 - 0.5 * easeOut(st.pickT or 0))
        end

        y = y - lift + (1 - easeOut(k)) * 30

        local sc = 1 + hv * 0.025
        local w2, h2 = cw * sc, ch * sc
        local x2 = W.CardX - (w2 - cw) / 2

        surface.SetAlphaMultiplier(a)
        Grad(matGradU, x2 - 2, y - 7, w2 + 4, 7, C(0, 0, 0, 70))
        if hv > 0.02 then
            draw.RoundedBox(10, x2 - 3, y - 3, w2 + 6, h2 + 6, C(212, 175, 90, 90 * hv))
        end
        surface.SetMaterial(img.mat)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(x2, y, w2, h2)
        surface.SetAlphaMultiplier(base)
    end

    -- ---------------- Moitie gauche : porte-cartes ----------------
    function W.DrawBody(st, alpha)
        local base = alpha or 1
        local bw, bh = W.W, W.H
        st = st or W.ClosedState

        surface.SetAlphaMultiplier(base)
        LeatherBox(0, 0, bw, bh, 12, 255)
        Stitch(8, 8, bw - 16, bh - 16)

        -- interieur du porte-cartes (cuir plus sombre)
        LeatherBox(14, 12, bw - 28, W.LipY - 6, 8, 110)

        for j = 1, #W.CardItem do
            if st.pick ~= W.CardItem[j] then DrawSlotCard(j, st, base) end
        end

        surface.SetAlphaMultiplier(base)
        -- poche avant (cache le bas des cartes)
        Grad(matGradU, 14, W.LipY - 12, bw - 28, 12, C(0, 0, 0, 160))
        LeatherBox(4, W.LipY, bw - 8, bh - W.LipY - 4, 10, 255)
        Stitch(14, W.LipY + 9, bw - 28, bh - W.LipY - 26)

        if st.pick and W.CardKey[st.pick] then
            for j = 1, #W.CardItem do
                if W.CardItem[j] == st.pick then DrawSlotCard(j, st, base) end
            end
        end
        surface.SetAlphaMultiplier(1)
    end

    -- ---------------- Moitie droite : longue poche a billets + porte-monnaie ----------------
    local function DrawBills(st, base, picked)
        local k   = clamp01((st.open or 0) * 1.8 - 0.55)
        local hv  = (st.hover and st.hover[1]) or 0
        local PT  = W.PocketTop
        local t   = CurTime()
        local isP = (st.pick == 1)

        if picked ~= isP then return end

        for n = 1, 3 do
            local bx = 36 + n * 5
            local by = PT - 46 + (n - 1) * 5               -- les billets depassent de la longue poche
            by = by + (1 - easeOut(k)) * 60                -- montent depuis la poche
            by = by - hv * W.LiftBill * (0.6 + 0.2 * n)    -- survol : ils sortent un peu
            by = by + math.sin(t * 1.7 + n * 1.1) * 0.8 * k
            local a = base * k

            if isP then
                local pt = easeOut(st.pickT or 0)
                by = by - pt * (by + BILL_H + 60)
                a  = base * (1 - math.max(0, ((st.pickT or 0) - 0.7) / 0.3))
            elseif st.pick then
                a = a * (1 - 0.5 * easeOut(st.pickT or 0))
            end

            surface.SetAlphaMultiplier(a)
            if hv > 0.02 and n == 3 then
                draw.RoundedBox(8, bx - 4, by - 4, BILL_W + 8, BILL_H + 8, C(212, 175, 90, 80 * hv))
            end
            DrawBill(bx, by, (3 - n) * 24)
            surface.SetAlphaMultiplier(base)
        end
    end

    function W.DrawFlapInner(w, h, st, alpha)
        st = st or W.ClosedState
        local base = alpha or 1
        local PT, PB = W.PocketTop, W.PocketBot
        local hv6 = (st.hover and st.hover[6]) or 0

        surface.SetAlphaMultiplier(base)
        LeatherBox(0, 0, w, h, 12, 255)
        Stitch(8, 8, w - 16, h - 16)

        -- fond de la longue poche (en haut)
        draw.RoundedBox(6, 20, PT - 12, w - 40, 30, C(16, 9, 5))

        -- billets ranges dans la longue poche
        DrawBills(st, base, false)

        surface.SetAlphaMultiplier(base)
        -- facade de la longue poche (c'est elle qui ouvre les accessoires)
        Grad(matGradU, 16, PT - 9, w - 32, 9, C(0, 0, 0, 140))
        LeatherBox(14, PT, w - 28, PB - PT, 10, 240)
        Stitch(24, PT + 9, w - 48, PB - PT - 18)

        -- porte-monnaie : corps + rabat
        local px, pw = 44, w - 88
        local lift = hv6 * 5
        LeatherBox(px, 150, pw, 112, 10, 228)
        Grad(matGradU, px, 198, pw, 12, C(0, 0, 0, 120))
        if hv6 > 0.02 then
            draw.RoundedBox(12, px - 8, 98 - lift, pw + 16, 108, C(212, 175, 90, 70 * hv6))
        end
        LeatherBox(px - 3, 106 - lift, pw + 6, 92, 10, 255)
        Stitch(px + 6, 115 - lift, pw - 10, 74)
        draw.SimpleText("Accessoires", "PulseW_Small", w / 2 + 1, 171 - lift + 1, C(8, 4, 2, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Accessoires", "PulseW_Small", w / 2, 171 - lift, C(214, 182, 136, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        if st.pick == 1 then DrawBills(st, base, true) end
        surface.SetAlphaMultiplier(1)
    end

    -- Exterieur du rabat (portefeuille ferme)
    function W.DrawCover(w, h)
        LeatherBox(0, 0, w, h, 12, 255)
        Stitch(8, 8, w - 16, h - 16)
    end

    -- Rendu 3D du portefeuille (main / monde)
    function W.Draw3D(origin, ang, s, st, ignoreZ)
        local e     = easeOut(math.Clamp(st.open or 0, 0, 1))
        local theta = (1 - e) * 180 * CFG.FoldSign

        cam.IgnoreZ(ignoreZ and true or false)

        cam.Start3D2D(origin, ang, s)
            W.DrawBody(st, 1)
        cam.End3D2D()

        local hinge = origin + ang:Forward() * (W.W * s) + ang:Up() * 0.08
        local fa = Angle(ang.p, ang.y, ang.r)
        fa:RotateAroundAxis(ang:Right(), theta)

        cam.Start3D2D(hinge, fa, s)
            if math.abs(theta) < 90 then
                W.DrawFlapInner(W.W, W.H, st, 1)
            else
                W.DrawCover(W.W, W.H)
            end
        cam.End3D2D()

        cam.IgnoreZ(false)
    end

    -- ---------------- Menu ----------------
    function W.OpenUI()
        local st = W.State
        if IsValid(W.Panel) then W.Panel:Remove() end

        st.target, st.pick, st.pickT, st.sent = 1, nil, 0, false
        surface.PlaySound("physics/plastic/plastic_box_impact_soft1.wav")
        timer.Simple(0.25, function() surface.PlaySound("physics/cardboard/cardboard_box_impact_soft3.wav") end)

        local panel = vgui.Create("DPanel")
        W.Panel = panel
        panel:SetPos(0, 0)
        panel:SetSize(ScrW(), ScrH())
        panel:MakePopup()
        panel.BtnHover = 0

        panel.Paint = function(s, w, h)
            local a   = clamp01(st.open * 1.5)
            local e   = easeBack(st.open)
            local sc  = ScrH() * 0.0015
            local pop = 0.88 + 0.12 * e
            local ww, hh = W.W * sc * pop, W.H * sc * pop
            local cx = w * 0.5
            local cy = h * 0.5 - 10 + (1 - e) * hh * 0.45
            local rot = (1 - e) * -8

            surface.SetDrawColor(0, 0, 0, 170 * a)
            surface.DrawRect(0, 0, w, h)

            -- position du curseur dans le repere du portefeuille
            local mx, my = s:CursorPos()
            local lx = (mx - cx) / (sc * pop) + W.W
            local ly = (my - cy) / (sc * pop) + W.H * 0.5

            local hov
            local ready = (not st.pick) and st.target == 1 and st.open > 0.6
            if ready then
                if lx >= W.CardX and lx <= W.CardX + W.CardW then
                    for j = 1, #W.CardItem do
                        local item = W.CardItem[j]
                        local top = W.Top + (j - 1) * W.Step - W.LiftCard * st.hover[item]
                        local bot = (j < #W.CardItem) and (W.Top + j * W.Step) or W.LipY
                        if ly >= top and ly < bot then hov = item end
                    end
                end
                local bx0, bx1 = W.W + 30, W.W * 2 - 30
                local by0 = W.PocketTop - 50 - W.LiftBill * st.hover[1]
                local by1 = W.PocketTop + 20
                if lx >= bx0 and lx <= bx1 and ly >= by0 and ly <= by1 then hov = 1 end
                -- la poche sous les billets = accessoires
                if hov ~= 1 and lx >= W.W + 20 and lx <= W.W * 2 - 20 and ly > W.PocketTop + 20 and ly <= W.PocketBot then hov = 6 end
            end

            if hov ~= s.Hov then
                s.Hov = hov
                if hov == 1 then
                    surface.PlaySound("physics/cardboard/cardboard_box_impact_soft5.wav")
                elseif hov then
                    surface.PlaySound("ui/buttonrollover.wav")
                end
            end
            for i = 1, 6 do st.hoverT[i] = (hov == i) and 1 or 0 end
            s:SetCursor(hov and "hand" or "arrow")
            s.InWallet = lx >= 0 and lx <= W.W * 2 and ly >= 0 and ly <= W.H

            -- ombre portee
            draw.RoundedBox(26, cx - ww - 12, cy - hh * 0.5 + 22, ww * 2 + 24, hh, Color(0, 0, 0, 120 * a))

            -- portefeuille ouvert : moitie gauche + moitie droite
            local m = Matrix()
            m:Translate(Vector(cx, cy, 0))
            m:Rotate(Angle(0, rot, 0))
            m:Scale(Vector(sc * pop, sc * pop, 1))
            m:Translate(Vector(-W.W, -W.H * 0.5, 0))

            cam.PushModelMatrix(m)
                W.DrawBody(st, a)
            cam.PopModelMatrix()

            m:Translate(Vector(W.W, 0, 0))
            cam.PushModelMatrix(m)
                W.DrawFlapInner(W.W, W.H, st, a)
            cam.PopModelMatrix()

            -- pli central
            surface.SetDrawColor(0, 0, 0, 120 * a)
            surface.DrawRect(cx - 1, cy - hh * 0.5 + 10, 2, hh - 20)

            -- info de l'objet survole
            local bi, bv = nil, 0.05
            for i = 1, 6 do
                if st.hover[i] > bv then bi, bv = i, st.hover[i] end
            end
            if bi then
                local it = W.Items[bi] or W.AccItem
                local ty = cy + hh * 0.5 + 34
                draw.SimpleText(it.name, "PulseW_Title", cx - 40, ty, Color(255, 255, 255, 255 * bv), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(it.desc, "PulseW_Text", cx - 40, ty + 28, Color(180, 186, 198, 255 * bv), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        panel.OnMousePressed = function(s, code)
            if st.pick or st.target == 0 then return end

            if code == MOUSE_LEFT and s.Hov == 6 then
                surface.PlaySound("ui/buttonclickrelease.wav")
                st.target = 0
                local cmd = W.AccessoryCmd
                timer.Simple(0.05, function() RunConsoleCommand("say", cmd) end)
            elseif code == MOUSE_LEFT and s.Hov then
                st.pick  = s.Hov
                st.pickT = 0
                surface.PlaySound(s.Hov == 1 and "physics/cardboard/cardboard_box_impact_soft2.wav" or "ui/buttonclickrelease.wav")
            elseif code == MOUSE_RIGHT or (code == MOUSE_LEFT and not s.InWallet) then
                st.target = 0
                surface.PlaySound("physics/plastic/plastic_box_impact_soft2.wav")
            end
        end

        panel.OnKeyCodePressed = function(s, key)
            if (key == KEY_ESCAPE or key == KEY_TAB) and not st.pick then
                st.target = 0
            end
        end

        panel.Think = function(s)
            local wep = LocalPlayer():GetActiveWeapon()
            if not IsValid(wep) or wep:GetClass() ~= CLASS then
                W.Reset()
                return
            end

            if st.pick and st.pickT >= 1 and not st.sent then
                st.sent = true
                net.Start("pulse_wallet_take")
                    net.WriteUInt(st.pick, 3)
                net.SendToServer()
                st.target = 0
            end

            if st.target == 0 and st.open <= 0.01 and (not st.pick or st.sent) then
                s:Remove()
                st.pick, st.pickT = nil, 0
            end
        end
    end

    
    net.Receive("pulse_wallet_open", function()
        W.OpenUI()
    end)

    -- ---------------- Rendu en main (FPS) ----------------
    function SWEP:PreDrawViewModel(vm)
        if IsValid(vm) then vm:SetMaterial("engine/occlusionproxy") end -- cache le pistolet, garde les mains
    end

    function SWEP:ResetVM()
        local ply = self:GetOwner()
        if IsValid(ply) and ply == LocalPlayer() then
            local vm = ply:GetViewModel()
            if IsValid(vm) then vm:SetMaterial("") end
        end
        W.Reset()
    end

    local function BonePos(ent, name)
        if not IsValid(ent) then return end
        local b = ent:LookupBone(name)
        if not b then return end
        local m = ent:GetBoneMatrix(b)
        return m and m:GetTranslation()
    end

    function SWEP:ViewModelDrawn(vm)
        local ply = self:GetOwner()
        if not IsValid(ply) then return end

        local t   = CurTime()
        local dep = easeBack((t - (self.DeployAt or (t - 1))) / 0.55)
        local eye = ply:EyeAngles()

        -- centre de la paume = entre le poignet et la base du majeur (suit la vraie main)
        local wrist  = BonePos(vm, "ValveBiped.Bip01_R_Hand")
        local finger = BonePos(vm, "ValveBiped.Bip01_R_Finger2")
        if not wrist then
            local hands = ply:GetHands()
            wrist  = BonePos(hands, "ValveBiped.Bip01_R_Hand")
            finger = BonePos(hands, "ValveBiped.Bip01_R_Finger2")
        end

        local palm
        if wrist and finger then
            palm = wrist + (finger - wrist) * 0.6
        elseif wrist then
            palm = wrist
        else
            palm = EyePos() + eye:Forward() * 14 + eye:Right() * 4 + eye:Up() * -7
        end

        local pos = palm
            + eye:Right()   * (cvX:GetFloat() + math.sin(t * 0.9) * 0.03)
            + eye:Up()      * (cvY:GetFloat() - (1 - dep) * 6 + math.sin(t * 1.6) * 0.04)
            + eye:Forward() * cvZ:GetFloat()

        -- le portefeuille fait face au joueur, incline vers l'arriere
        local ang = Angle(eye.p, eye.y, eye.r)
        ang:RotateAroundAxis(ang:Up(), -90)
        ang:RotateAroundAxis(ang:Forward(), 90)
        ang:RotateAroundAxis(ang:Forward(), cvTilt:GetFloat())
        ang:RotateAroundAxis(ang:Up(), cvRoll:GetFloat())

        -- la main tient le bas de la moitie gauche (le rabat s'ouvre vers la droite)
        local s = cvScale:GetFloat()
        local origin = pos - ang:Forward() * (W.W * s * 0.5) - ang:Right() * (W.H * s)

        W.Draw3D(origin, ang, s, W.State, true)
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

        local s = CFG.WorldScale
        local origin = p - a:Forward() * (W.W * s) - a:Right() * (W.H * s * 0.5)
        local st = (owner == LocalPlayer()) and W.State or W.ClosedState

        W.Draw3D(origin, a, s, st, false)
    end
end

