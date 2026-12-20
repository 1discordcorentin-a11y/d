-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/weapons/pulse_license_card.lua
--[[-------------------------------------------------------------------------
    Carte de permis physique (3D)
    - Clic gauche : présenter la carte au joueur visé (affichage 2D chez lui)
    - Clic droit  : consulter sa propre carte
    - Rechargement : changer de catégorie affichée sur la carte tenue en main
    Le contenu est toujours fourni par le serveur : la carte est infalsifiable.
---------------------------------------------------------------------------]]

AddCSLuaFile()

SWEP.PrintName = "Permis de conduire"
SWEP.Author = "Pulse RP"
SWEP.Category = "Pulse RP"
SWEP.Instructions = "Clic gauche : présenter • Clic droit : consulter • R : changer de catégorie"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.ViewModelFOV = 54

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

-- Carte de 1000 x 630 unités 3D2D
local CW, CH = 1000, 630

function SWEP:Initialize()
    self:SetHoldType("pistol")
    self.CardIndex = 1
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 3)
    if SERVER then PulseDL.PresentCard(self:GetOwner(), nil) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 1)
    if SERVER then PulseDL.ShowCard(self:GetOwner(), self:GetOwner(), false) end
end

function SWEP:Reload()
    if not CLIENT or not IsFirstTimePredicted() then return end
    if (self.NextCycle or 0) > CurTime() then return end
    self.NextCycle = CurTime() + 0.4
    self.CardIndex = (self.CardIndex or 1) + 1
    surface.PlaySound("ui/buttonclick.wav")
end

function SWEP:Deploy()
    return true
end

function SWEP:Holster()
    return true
end

if SERVER then return end

-- ---------------------------------------------------------------------------
--  Données affichées
-- ---------------------------------------------------------------------------
function SWEP:GetCardData()
    local owner = self:GetOwner()
    if not IsValid(owner) then return nil end
    local list = {}
    if owner == LocalPlayer() then
        for _, l in pairs(PulseDL.My.licenses) do list[#list + 1] = l end
    else
        -- autre joueur : seules les informations publiques (catégorie + statut) sont connues
        for cat, st in pairs(PulseDL.GetLicenseStates(owner)) do
            list[#list + 1] = { category = cat, status = st, holder = PulseDL.GetRPName(owner) }
        end
    end
    if #list == 0 then return nil end
    table.sort(list, function(a, b)
        local ca, cb = PulseDL.GetCategory(a.category), PulseDL.GetCategory(b.category)
        return (ca and ca.order or 99) < (cb and cb.order or 99)
    end)
    local idx = ((self.CardIndex or 1) - 1) % #list + 1
    local card = {
        holder = PulseDL.GetRPName(owner),
        sid = owner == LocalPlayer() and owner:SteamID64() or "•••••••••••••••••",
        server = PulseDL.Config.ServerName, country = PulseDL.Config.CardCountry,
    }
    return card, list[idx]
end

local function DrawBack(acc)
    draw.RoundedBox(36, 0, 0, CW, CH, Color(24, 28, 38))
    surface.SetDrawColor(acc.r, acc.g, acc.b, 60)
    surface.SetMaterial(PulseDL.UI.GradRight)
    surface.DrawTexturedRect(0, 0, CW, CH)
    draw.SimpleText(PulseDL.Config.ServerName, "PulseDL.C48b", CW / 2, CH / 2 - 30, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("PERMIS DE CONDUIRE", "PulseDL.C28", CW / 2, CH / 2 + 30, Color(255, 255, 255, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Dessine la carte centrée sur "center", face orientée selon "normal"
local function DrawCardAt(card, lic, center, right, normal, scale, withBack)
    local ang = right:AngleEx(normal)
    local origin = center - ang:Forward() * (CW * scale / 2) - ang:Right() * (CH * scale / 2)
    cam.Start3D2D(origin, ang, scale)
        PulseDL.PaintCard(CW, CH, card, lic, { fonts = PulseDL.UI.CardFonts3D, noPhoto = true })
    cam.End3D2D()

    if withBack then
        local bang = (-right):AngleEx(-normal)
        local borigin = center - normal * 0.05 - bang:Forward() * (CW * scale / 2) - bang:Right() * (CH * scale / 2)
        cam.Start3D2D(borigin, bang, scale)
            DrawBack(PulseDL.GetAccent())
        cam.End3D2D()
    end
end

-- Vue à la première personne : la carte est dessinée en 2D, à une taille
-- calculée sur la résolution de l'écran (toujours entière et lisible),
-- en bas à droite, au-dessus de la barre d'aide.
function SWEP:GetHUDCardRect()
    local S = PulseDL.S
    local cw = math.floor(math.min(S(520), ScrW() * 0.34))
    local ch = math.floor(cw / 1.585)
    local x = ScrW() - cw - S(30)
    local y = math.max(S(20), ScrH() - ch - S(115))
    return x, y, cw, ch
end

function SWEP:GetAvatarPanel()
    if not IsValid(self.AvatarPanel) then
        local av = vgui.Create("AvatarImage")
        av:SetPaintedManually(true)
        av:SetMouseInputEnabled(false)
        av:SetSteamID(LocalPlayer():SteamID64() or "0", 184)
        self.AvatarPanel = av
    end
    return self.AvatarPanel
end

function SWEP:DrawHeldCard(card, lic)
    local S = PulseDL.S
    local UI = PulseDL.UI
    local x, y, cw, ch = self:GetHUDCardRect()

    -- animation d'apparition + léger balancement
    self.CardAnim = Lerp(FrameTime() * 8, self.CardAnim or 0, 1)
    local a = self.CardAnim
    y = y + (1 - a) * ch * 0.5 + math.sin(RealTime() * 1.5) * S(2)
    x, y = math.floor(x), math.floor(y)

    surface.SetAlphaMultiplier(a)
    UI.Shadow(math.floor(ch * 0.06), x, y, cw, ch, 6)

    local m = Matrix()
    m:Translate(Vector(x, y, 0))
    cam.PushModelMatrix(m, true)
        local k = cw / S(600)
        PulseDL.PaintCard(cw, ch, card, lic, {
            scissor = { x, y },
            fonts = {
                big = UI.Font(26 * k, true), mid = UI.Font(17 * k, true), small = UI.Font(14 * k),
                tiny = UI.Font(12 * k), label = UI.Font(12 * k, true),
            },
        })
    cam.PopModelMatrix()

    -- photo du titulaire (avatar Steam)
    local px, py, pw, ph = PulseDL.CardPhotoRect(cw, ch)
    local av = self:GetAvatarPanel()
    av:SetPos(x + px, y + py)
    av:SetSize(pw, ph)
    av:PaintManual()
    surface.SetAlphaMultiplier(1)
end

function SWEP:Holster()
    self.CardAnim = 0
    if CLIENT and IsValid(self.AvatarPanel) then self.AvatarPanel:Remove() end
    return true
end

function SWEP:OnRemove()
    if IsValid(self.AvatarPanel) then self.AvatarPanel:Remove() end
end

-- Vue des autres joueurs (et à la troisième personne) : carte tenue devant soi
function SWEP:DrawWorldModel()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local card, lic = self:GetCardData()
    if not card then return end

    local center
    local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
    if bone then
        local m = owner:GetBoneMatrix(bone)
        if m then center = m:GetTranslation() end
    end
    local yawAng = Angle(0, owner:EyeAngles().y, 0)
    local fwd, right = yawAng:Forward(), yawAng:Right()
    if not center then center = owner:GetPos() + Vector(0, 0, 50) end
    center = center + fwd * 3 + Vector(0, 0, 3)

    render.SuppressEngineLighting(true)
    DrawCardAt(card, lic, center, -right, fwd, 0.0085, true)
    render.SuppressEngineLighting(false)
end

function SWEP:DrawHUD()
    local card, lic = self:GetCardData()
    local S = PulseDL.S
    if card and lic then self:DrawHeldCard(card, lic) end
    local text = card and ("Catégorie affichée : " .. PulseDL.CategoryName(lic.category) .. "   •   [Clic gauche] présenter   •   [Clic droit] consulter   •   [R] changer")
        or "Vous ne possédez aucun permis."
    surface.SetFont("PulseDL.14b")
    local tw = surface.GetTextSize(text) + S(30)
    draw.RoundedBox(S(8), (ScrW() - tw) / 2, ScrH() - S(90), tw, S(34), Color(14, 16, 22, 220))
    draw.SimpleText(text, "PulseDL.14b", ScrW() / 2, ScrH() - S(73), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

