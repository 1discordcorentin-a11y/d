-- oink.industries
-- lua source: addons/pulse_mdt/lua/weapons/weapon_mdt_tablet/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Tablette Sheriff"
SWEP.Author = "PulseRP"
SWEP.Instructions = "Clic gauche : ouvrir la tablette MDT"
SWEP.Category = "PulseRP"

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.Slot = 1
SWEP.SlotPos = 10
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

-- Rien dans les mains en vue FPS (le viewmodel est caché plus bas)
SWEP.ViewModel = "models/weapons/c_slam.mdl"
SWEP.WorldModel = "models/props_lab/binderblue.mdl"
SWEP.UseHands = false

-- Position de la tablette dessinée dans la main (vue des autres joueurs / 3e personne)
-- Ajuste ces valeurs si tu veux la décaler : avant/arrière, droite/gauche, haut/bas
SWEP.TabletPos = Vector(4, 1.5, 0)
SWEP.TabletAng = Angle(0, 0, 90)
SWEP.TabletSize = Vector(5.2, 3.6, 0.35) -- demi-dimensions (longueur, largeur, épaisseur)

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    -- pose "il tient quelque chose" (main tendue devant lui)
    self:SetHoldType("slam")
end

function SWEP:Deploy()
    self:SetHoldType("slam")
    return true
end

function SWEP:Holster()
    if CLIENT and MDT and MDT.Close and self:GetOwner() == LocalPlayer() then
        MDT.Close()
    end
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)
    if CLIENT and IsFirstTimePredicted() then
        MDT.Open()
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.6)
    if CLIENT and IsFirstTimePredicted() then
        MDT.Open()
    end
end

function SWEP:Reload() end

if CLIENT then
    -- Aucun viewmodel : rien dans les mains à l'écran
    function SWEP:PreDrawViewModel()
        return true
    end

    function SWEP:ShouldDrawViewModel()
        return false
    end

    -- Tablette dessinée dans la main du policier (visible par les autres)
    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()
        if not IsValid(owner) then
            self:DrawModel() -- tablette posée / lâchée au sol
            return
        end

        local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        if not bone then return end
        local m = owner:GetBoneMatrix(bone)
        if not m then return end

        local ang = m:GetAngles()
        local pos = m:GetTranslation()
        pos = pos + ang:Forward() * self.TabletPos.x + ang:Right() * self.TabletPos.y + ang:Up() * self.TabletPos.z
        ang:RotateAroundAxis(ang:Forward(), self.TabletAng.r)
        ang:RotateAroundAxis(ang:Right(), self.TabletAng.p)
        ang:RotateAroundAxis(ang:Up(), self.TabletAng.y)

        local s = self.TabletSize
        render.SetColorMaterial()
        render.DrawBox(pos, ang, -s, s, Color(16, 18, 24))
        local open = owner == LocalPlayer() and IsValid(MDT.Frame)
        render.DrawBox(pos + ang:Up() * (s.z + 0.02), ang,
            Vector(-s.x + 0.35, -s.y + 0.35, 0), Vector(s.x - 0.35, s.y - 0.35, 0.05),
            open and Color(30, 107, 255) or Color(6, 9, 18))
    end

    function SWEP:DrawWorldModelTranslucent()
        self:DrawWorldModel()
    end

    ---------------------------------------------------------
    -- HUD : moitié de tablette éteinte en bas à droite
    -- (disparaît quand la tablette MDT est ouverte)
    ---------------------------------------------------------
    local slide = 0 -- 0 = visible, 1 = cachée
    local fontReady = false

    function SWEP:DrawHUD()
        if not fontReady then
            surface.CreateFont("MDT.HeldHint", { font = "Roboto", size = 16, weight = 600, extended = true })
            fontReady = true
        end

        local open = MDT and IsValid(MDT.Frame)
        slide = Lerp(math.min(FrameTime() * 9, 1), slide, open and 1 or 0)
        if slide > 0.995 then return end

        local sw, sh = ScrW(), ScrH()
        local w, h = math.floor(sw * 0.24), math.floor(sh * 0.34)
        local x = sw - w - sw * 0.02 + slide * (w + 60)
        local y = sh - h * 0.52 + slide * 60

        local mat = Matrix()
        mat:Translate(Vector(x, y, 0))
        mat:Rotate(Angle(0, -7, 0))
        cam.PushModelMatrix(mat)
            -- ombre + coque
            draw.RoundedBox(26, -6, -2, w + 12, h + 12, Color(0, 0, 0, 110))
            draw.RoundedBox(24, 0, 0, w, h, Color(10, 11, 15))
            draw.RoundedBox(22, 3, 3, w - 6, h - 6, Color(44, 47, 56))
            draw.RoundedBox(20, 6, 6, w - 12, h - 12, Color(8, 9, 12))
            -- écran éteint + léger reflet
            draw.RoundedBox(14, 18, 18, w - 36, h - 36, Color(4, 6, 10))
            surface.SetDrawColor(255, 255, 255, 7)
            surface.DrawLine(30, 30, w * 0.45, 30)
            draw.RoundedBox(2, w * 0.5 - 3, 9, 6, 6, Color(24, 26, 34)) -- caméra
            draw.SimpleText("Clic gauche : ouvrir", "MDT.HeldHint", w / 2, 40, Color(255, 255, 255, 40), TEXT_ALIGN_CENTER)
        cam.PopModelMatrix()
    end
end

