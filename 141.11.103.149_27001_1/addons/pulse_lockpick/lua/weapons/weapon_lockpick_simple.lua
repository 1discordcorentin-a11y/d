-- oink.industries
-- lua source: addons/pulse_lockpick/lua/weapons/weapon_lockpick_simple.lua
AddCSLuaFile()

SWEP.PrintName      = "Crochet"
SWEP.Author         = "Lockpick Simple"
SWEP.Instructions   = "Clic gauche sur une porte VERROUILLEE pour la crocheter."
SWEP.Category       = "Lockpick Pulse"
SWEP.Spawnable      = true
SWEP.AdminOnly      = false

-- Modèles du jeu de base : ils servent seulement de support (ils sont rendus invisibles).
-- Le crochet et la clé de tension sont dessinés par le code, aucun modèle externe n'est nécessaire.
SWEP.ViewModel      = "models/weapons/v_crowbar.mdl"
SWEP.WorldModel     = "models/weapons/w_crowbar.mdl"
SWEP.UseHands       = false
SWEP.ViewModelFOV   = 62
SWEP.HoldType       = "normal"

SWEP.Primary.ClipSize      = -1
SWEP.Primary.DefaultClip   = -1
SWEP.Primary.Automatic     = false
SWEP.Primary.Ammo          = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = true
SWEP.Slot           = 1
SWEP.SlotPos        = 10

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    if CLIENT then self.AnimStart = CurTime() - 10 end
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)

    if CLIENT then
        self.AnimStart = CurTime()
        return
    end

    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    local tr = ply:GetEyeTrace()
    local ent = tr.Entity

    if not LockpickSimple.IsDoor(ent) then
        ply:ChatPrint("Vise une porte.")
        return
    end

    if ply:GetShootPos():Distance(tr.HitPos) > 120 then
        ply:ChatPrint("Rapproche-toi de la porte.")
        return
    end

    if not ent:GetInternalVariable("m_bLocked") then
        ply:ChatPrint("Cette porte n'est pas verrouillée.")
        return
    end

    LockpickSimple.Begin(ply, ent)
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if SERVER then return end

----------------------------------------------------------------------
-- VISUEL EN MAINS (client) : crochet + clé de tension en 3D
-- Si la position ne te plaît pas, ajuste en console :
--   lockpick_vm_x (avant/arrière)  lockpick_vm_y (droite/gauche)  lockpick_vm_z (haut/bas)
----------------------------------------------------------------------
CreateClientConVar("lockpick_vm_x", "0", true, false, "Décalage avant/arrière du crochet en main")
CreateClientConVar("lockpick_vm_y", "0", true, false, "Décalage droite/gauche du crochet en main")
CreateClientConVar("lockpick_vm_z", "0", true, false, "Décalage haut/bas du crochet en main")

local C_STEEL  = Color(168, 174, 184)
local C_STEELD = Color(86, 91, 100)
local C_SHINE  = Color(238, 242, 250)
local C_RUBBER = Color(26, 26, 30)
local C_RIDGE  = Color(70, 70, 78)
local C_BRASS  = Color(176, 138, 74)

-- Dessine une boîte positionnée dans le repère de l'outil (x avant, y droite, z haut)
local function Part(origin, ang, ox, oy, oz, x0, y0, z0, x1, y1, z1, col)
    local p = origin + ang:Forward() * ox + ang:Right() * oy + ang:Up() * oz
    render.DrawBox(p, ang, Vector(x0, y0, z0), Vector(x1, y1, z1), col, true)
end

local function DrawTool(origin, ang, scale)
    render.SetColorMaterial()

    local k = scale or 1

    -- crochet : tige + reflet + pointe recourbée
    Part(origin, ang, 0, 0, 0, 0, -0.12 * k, -0.12 * k, 9.5 * k, 0.12 * k, 0.12 * k, C_STEELD)
    Part(origin, ang, 0, 0, 0, 0, -0.07 * k, -0.02 * k, 9.5 * k, 0.07 * k, 0.13 * k, C_STEEL)
    Part(origin, ang, 0, 0, 0, 0, -0.03 * k, 0.1 * k, 9.5 * k, 0.03 * k, 0.14 * k, C_SHINE)
    Part(origin, ang, 0, 0, 0, 9.3 * k, -0.12 * k, -0.12 * k, 10.1 * k, 0.12 * k, 0.55 * k, C_STEELD)
    Part(origin, ang, 0, 0, 0, 9.35 * k, -0.07 * k, 0.1 * k, 10.05 * k, 0.07 * k, 0.55 * k, C_STEEL)

    -- manche en caoutchouc avec nervures
    Part(origin, ang, 0, 0, 0, -6 * k, -0.34 * k, -0.34 * k, 0.1 * k, 0.34 * k, 0.34 * k, C_RUBBER)
    for i = 0, 5 do
        Part(origin, ang, 0, 0, 0, (-5.6 + i * 1) * k, -0.37 * k, -0.37 * k, (-5.4 + i * 1) * k, 0.37 * k, 0.37 * k, C_RIDGE)
    end

    -- clé de tension (L) tenue dans l'autre main, sous le crochet
    Part(origin, ang, 0, 0.95 * k, -0.85 * k, -5 * k, -0.28 * k, -0.07 * k, 6.2 * k, 0.28 * k, 0.07 * k, C_STEELD)
    Part(origin, ang, 0, 0.95 * k, -0.85 * k, -5 * k, -0.2 * k, 0.04 * k, 6.2 * k, 0.2 * k, 0.09 * k, C_STEEL)
    Part(origin, ang, 0, 0.95 * k, -0.85 * k, 5.9 * k, -0.28 * k, -0.07 * k, 6.3 * k, 0.28 * k, 0.95 * k, C_STEELD)
    Part(origin, ang, 0, 0.95 * k, -0.85 * k, -5 * k, -0.28 * k, -0.1 * k, -3.2 * k, 0.28 * k, 0.1 * k, C_BRASS)
end

function SWEP:PreDrawViewModel(vm, wep, ply)
    -- on cache le modèle de support (le crochet est dessiné dans ViewModelDrawn)
    render.SetBlend(0)
end

function SWEP:ViewModelDrawn(vm)
    render.SetBlend(1)

    local pos, ang = vm:GetPos(), vm:GetAngles()
    local t = CurTime()

    local fx = 15 + GetConVar("lockpick_vm_x"):GetFloat()
    local fy = 6.5 + GetConVar("lockpick_vm_y"):GetFloat()
    local fz = -5.2 + GetConVar("lockpick_vm_z"):GetFloat()

    -- léger balancement de respiration
    fz = fz + math.sin(t * 1.4) * 0.07
    fy = fy + math.sin(t * 0.9) * 0.05

    -- petit geste de crochetage quand on clique sur la porte
    local k = (t - (self.AnimStart or 0)) / 0.55
    if k >= 0 and k < 1 then
        fx = fx + math.sin(k * math.pi) * 2.6
        fy = fy + math.sin(k * 38) * 0.14 * (1 - k)
        fz = fz + math.sin(k * 30) * 0.1 * (1 - k)
    end

    local origin = pos + ang:Forward() * fx + ang:Right() * fy + ang:Up() * fz

    -- l'outil pointe légèrement vers le haut et vers le centre de l'écran
    local a = Angle(ang.p, ang.y, ang.r)
    a:RotateAroundAxis(ang:Up(), 9)
    a:RotateAroundAxis(ang:Right(), 6)

    DrawTool(origin, a, 1)
end

-- Vu par les autres joueurs : dans la main droite
function SWEP:DrawWorldModel()
    local owner = self:GetOwner()
    local pos, ang

    if IsValid(owner) then
        local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        if not bone then return end
        local bp, ba = owner:GetBonePosition(bone)
        if not bp then return end
        pos = bp + ba:Forward() * 3.5 + ba:Right() * 0.6 + ba:Up() * -1.2
        ang = Angle(ba.p, ba.y, ba.r)
        ang:RotateAroundAxis(ba:Right(), 90)
    else
        pos = self:GetPos() + Vector(0, 0, 2)
        ang = self:GetAngles()
    end

    DrawTool(pos, ang, 0.9)
end

