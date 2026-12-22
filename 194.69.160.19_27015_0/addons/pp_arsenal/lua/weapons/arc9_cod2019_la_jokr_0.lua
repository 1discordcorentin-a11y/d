-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_cod2019_la_jokr.lua
AddCSLuaFile()
if CLIENT then
    killicon.Add( "arc9_cod2019_proj_strela_default", "vgui/killicons/cod2019_la_jokr.png", Color(251, 85, 25, 255))
end

SWEP.LoadoutImage = "entities/loadout/arc9_cod2019_la_jokr.png"

SWEP.Base = "arc9_cod2019_base"

SWEP.Spawnable = true
SWEP.Category = "ARC9 - MW2019"
SWEP.SubCategory = ARC9:GetPhrase("mw19_category_weapon_launcher") or "Launchers"
SWEP.ARC9WeaponCategory = 6

SWEP.PrintName = ARC9:GetPhrase("mw19_weapon_javelin") or "JOKR"

SWEP.Class = ARC9:GetPhrase("mw19_class_weapon_launcher") or "Rocket Launcher"
SWEP.Trivia = {
    [ ARC9:GetPhrase("mw19_manufacturer") ] = ARC9:GetPhrase("mw19_manufacturer_forgetac"),
}

SWEP.Credits = {
    [ ARC9:GetPhrase("mw19_author") ] = "Twilight Sparkle/Palindrone/Firmeteran",
    [ ARC9:GetPhrase("mw19_assets") ] = "Activision/Infinity Ward"
}

SWEP.Description = ARC9:GetPhrase("mw19_weapon_javelin_desc") or [[Fire and forget lock-on portable missile launcher with a large explosive yield. Infrared guided missiles take a top-attack trajectory, ensuring destruction of heavily armored vehicles.]]

SWEP.ViewModel = "models/weapons/cod2019/c_eq_jokr.mdl"
SWEP.WorldModel = "models/weapons/cod2019/w_eq_jokr.mdl"
SWEP.DefaultBodygroups = "00000000"

SWEP.Slot = 3

SWEP.MirrorVMWM = true
SWEP.WorldModelMirror = "models/weapons/cod2019/c_eq_jokr.mdl"
SWEP.WorldModelOffset = {
    Pos = Vector(-15, 1, -9),
    Ang = Angle(-17, -7, 199),
    Scale = 1
}

SWEP.CantPeek = true
SWEP.NotForNPCs = true -- Won't be given to NPCs.


-------------------------- DAMAGE PROFILE

SWEP.ShootEnt = "arc9_cod2019_proj_jokr_default" -- Set to an entity to launch it out of this weapon.
SWEP.ShootEntForce = 1650

SWEP.ShootPosOffset = Vector(30, -10, 0)
SWEP.ShootPosOffsetSights = Vector(30, -10, 0)

SWEP.PushBackForce = 5

-------------------------- MAGAZINE

SWEP.Ammo = "RPG_Round" -- what ammo type the gun uses

SWEP.ChamberSize = 0 -- The amount of rounds this gun can chamber.
SWEP.ClipSize = 1 -- Self-explanatory.
SWEP.SupplyLimit = 3 -- Amount of magazines of ammo this gun can take from an ARC9 supply crate.
SWEP.SecondarySupplyLimit = 12 -- Amount of reserve UBGL magazines you can take.

SWEP.ReloadInSights = false -- This weapon can aim down sights while reloading.
SWEP.DrawCrosshair = true
SWEP.Crosshair = true
SWEP.MissileCrosshair = false

SWEP.CustomCrosshair = true
SWEP.CustomCrosshairMaterial = Material("hud/arc9_cod2019/shotguncrosshair")
SWEP.CustomCrosshairSize = 22

-------------------------- FIREMODES

SWEP.RPM = 55

SWEP.Firemodes = {
    {
        Mode = -1,
        PrintName = ARC9:GetPhrase("mw19_firemode_lockon"),
        TopAttack = true
    },
    {
        Mode = -1,
        PrintName = ARC9:GetPhrase("mw19_firemode_lockon_top"),
        TopAttack = false
    },
}

-------------------------- RECOIL

-- General recoil multiplier
SWEP.Recoil = 3

-- These multipliers affect the predictible recoil by making the pattern taller, shorter, wider, or thinner.
SWEP.RecoilUp = 3 -- Multiplier for vertical recoil

SWEP.RecoilSide = 1 -- Multiplier for vertical recoil

-- These values determine how much extra movement is applied to the recoil entirely randomly, like in a circle.
-- This type of recoil CANNOT be predicted.
SWEP.RecoilRandomUp = 0.3
SWEP.RecoilRandomSide = 0.3

SWEP.RecoilDissipationRate = 40 -- How much recoil dissipates per second.
SWEP.RecoilDissipationRateSights = 50
SWEP.RecoilResetTime = 0 -- How long the gun must go before the recoil pattern starts to reset.

SWEP.RecoilAutoControl = 10 -- Multiplier for automatic recoil control.

SWEP.RecoilKick = 3

SWEP.RecoilMultCrouch = 0.9

SWEP.RecoilPerShot = 1
SWEP.RecoilMax = 1

-------------------------- VISUAL RECOIL

SWEP.UseVisualRecoil = true
SWEP.VisualRecoilMultSights = 0.7
SWEP.VisualRecoilPunchSights = 4
SWEP.VisualRecoilPunch = 3
SWEP.VisualRecoilUp = 0.1
SWEP.VisualRecoilRoll = 5
SWEP.VisualRecoilSide = -1/6

-------------------------- SPREAD

SWEP.Spread = 0.02

SWEP.SpreadAddRecoil = 0.01

SWEP.SpreadAddHipFire = 0
SWEP.SpreadAddMove = 0.005
SWEP.SpreadAddMidAir = 0.01
SWEP.SpreadAddCrouch = -0.03
SWEP.SpreadAddSights = -(SWEP.Spread)
-- SWEP.SpreadAddSights = -(SWEP.Spread + (SWEP.SpreadAddMove / 2))

SWEP.SpreadMultRecoil = 1
SWEP.RecoilModifierCap = 3
SWEP.RecoilModifierCapMove = 0
SWEP.RecoilModifierCapSights = 0

SWEP.RecoilPatternDrift = 20

-------------------------- HANDLING

SWEP.Sway = 0 -- How much the gun sways.

SWEP.SpeedMult = 0.9 -- Walk speed multiplier
SWEP.SpeedMultSights = 0.75 -- When aiming
SWEP.SpeedMultShooting = 0.5

SWEP.AimDownSightsTime = 1 -- How long it takes to go from hip fire to aiming down sights.
SWEP.SprintToFireTime = 0.4 -- How long it takes to go from sprinting to being able to fire.

-------------------------- MELEE

SWEP.Bash = true
SWEP.PrimaryBash = false
SWEP.PreBashTime = 0.2
SWEP.PostBashTime = 0.6

-------------------------- TRACERS

SWEP.TracerNum = 1 -- Tracer every X
SWEP.TracerColor = Color(255, 255, 155) -- Color of tracers. Only works if tracer effect supports it. For physical bullets, this is compressed down to 9-bit color.

-------------------------- POSITIONS

SWEP.IronSights = {
    Pos = Vector(-0.658, -12.25, 1.5915),
    Ang = Angle(0, 15, 9.25),
    Magnification = 1.25,
    ViewModelFOV = 64,
    CrosshairInSights = false
}

SWEP.SightMidPoint = { -- Where the gun should be at the middle of it's irons
    Pos = Vector(1.4, 30, 0),
    Ang = Angle(0.45, 0, 0.23),
}

----------------------------------------------------

SWEP.ViewModelFOVBase = 64

SWEP.MovingMidPoint = {
    Pos = Vector(-0.5, -0.5, -0.5),
    Ang = Angle(0, 0, -5)
}

SWEP.ActivePosShooting = Vector(0, 0, 0)
SWEP.ActiveAngShooting = Angle(0, 0, 0)

SWEP.ActivePos = Vector(0, 0, 0)
SWEP.ActiveAng = Angle(0, 0, 0)

SWEP.MovingPos = Vector(-1.5, -1, -1.5)
SWEP.MovingAng = Angle(0, 0, -8)

SWEP.CrouchPos = Vector(-1, -0.5, -1)
SWEP.CrouchAng = Angle(0, 0, -5)

SWEP.SprintPos = Vector(1, 0, -2.5)
SWEP.SprintAng = Angle(0, -2, 0)

SWEP.CustomizeAng = Angle(90, -5, 20)
SWEP.CustomizePos = Vector(8, 55, 3)
SWEP.CustomizeRotateAnchor = Vector(3, -7.5, -3)
SWEP.CustomizeSnapshotFOV = 65
SWEP.CustomizeNoRotate = false
SWEP.CustomizeSnapshotPos = Vector(-1, 25, -0)

-------------------------- HoldTypes

SWEP.HoldType = "rpg"
SWEP.HoldTypeSprint = "rpg"
SWEP.HoldTypeHolstered = "rpg"
SWEP.HoldTypeSights = "rpg"
SWEP.HoldTypeCustomize = "rpg"
SWEP.HoldTypeBlindfire = "pistol"
SWEP.HoldTypeNPC = "rpg"

SWEP.AnimShoot = ACT_HL2MP_GESTURE_RANGE_ATTACK_RPG
SWEP.AnimReload = ACT_HL2MP_GESTURE_RELOAD_MAGIC
SWEP.PlayerGestureAnimReload = ACT_HL2MP_GESTURE_RELOAD_RPG
SWEP.AnimDraw = false

-------------------------- EFFECTS

SWEP.MuzzleEffectQCA = 1
SWEP.ProceduralViewQCA = 1

SWEP.CamQCA = 3
SWEP.CamQCA_Mult = 1

------------------------------------

SWEP.NoShellEject = true


-------------------------- SOUNDS
SWEP.ShootVolume = 180

local path = "weapons/cod2019/jokr/"

SWEP.ShootSound = "COD2019.JOKR.Fire"
SWEP.ShootSoundIndoor = "COD2019.JOKR.Fire"

-- Outside
SWEP.LayerSound = ""
SWEP.DistantShootSound = "Distant_JOKR.Outside"
-- Inside
SWEP.LayerSoundIndoor = ""
SWEP.DistantShootSoundIndoor = "Distant_JOKR.Inside"
---------------------------------------------------

SWEP.DryFireSound = ""
SWEP.FiremodeSound = "weapons/cod2019/strela/weap_kgolf_fire_plr_fcg_01.ogg"

SWEP.EnterSightsSound = path .. "weap_la_juliet_ads_up.ogg"
SWEP.ExitSightsSound = path .. "weap_la_juliet_ads_down.ogg"

SWEP.TriggerDelay = 0.02 -- Set to > 0 to play the "trigger" animation before shooting. Delay time is based on this value.
SWEP.TriggerDelay = true -- Add a delay before the weapon fires.
SWEP.TriggerDelayTime = 0.02 -- Time until weapon fires.

SWEP.TriggerDownSound = "weapons/cod2019/strela/weap_kgolf_fire_plr_fcg_01.ogg"
SWEP.TriggerUpSound = ""

SWEP.BulletBones = {
    [1] = {"j_rocket","j_frontfin_1","j_frontfin_2","j_rearfin_1","j_rearfin_2","j_rearfin_3","j_rearfin_4"},
}

function SWEP:HookP_BlockFire()
    -- local tracktime = math.Clamp((CurTime() - self.StartTrackTime) / self.LockTime, 0, 1)
    -- if self:GetSightAmount() < 1 or !(tracktime >= 1 and self.TargetEntity and IsValid(self.TargetEntity)) then
        -- return true
    -- end
    if self:GetSightAmount() < 1 then
        return true
    end
end

SWEP.Hook_GetShootEntData = function(self, data)
    local tracktime = math.Clamp((CurTime() - self.StartTrackTime) / self.LockTime, 0, 1)

    if tracktime >= 1 and self.TargetEntity and IsValid(self.TargetEntity) then
        data.Target = self.TargetEntity
    end
end


---- LOCK-IN FUNCTIONS

SWEP.NextBeepTime = 0
SWEP.TargetEntity = nil
SWEP.StartTrackTime = 0
SWEP.LockTime = 2.15

SWEP.Hook_Think2 = function(self)
    if self:GetSightAmount() >= 0.75 and self:Clip1() > 0 and self:GetCurrentFiremodeTable().TopAttack then

        if self.NextBeepTime > CurTime() then return end

        local tracktime = math.Clamp((CurTime() - self.StartTrackTime) / self.LockTime, 0, 2)

        -- if CLIENT then
        if tracktime >= 1 and self.TargetEntity then
            if CLIENT then
                self:EmitSound("weapons/cod2019/jokr/JOKR_ui_reticle_locked.ogg", 75, 100)
            end
            self.NextBeepTime = CurTime() + 0.15
        elseif tracktime >= 0 and self.TargetEntity then
            if CLIENT then
                self:EmitSound("weapons/cod2019/jokr/JOKR_ui_reticle_tracking.ogg", 75, 100)
            end
            self.NextBeepTime = CurTime() + 0.4
        else
            if CLIENT then
                self:EmitSound("", 75, 100)
            end
            self.NextBeepTime = CurTime() + 0.4
        end
        -- end

        local targets = ents.FindInCone(self:GetShootPos() + (self:GetShootDir():Forward() * 32), self:GetShootDir():Forward(), 30000, math.cos(math.rad(5)))

        local best = nil
        local targetscore = 0

        for _, ent in ipairs(targets) do
            if ent:IsWorld() then continue end
            if ent == self:GetOwner() then continue end
            if ent.IsProjectile then continue end
            if ent.UnTrackable then continue end
            if ent:GetClass():find("prop_") then continue end

            local aa, bb = ent:GetRotatedAABB(ent:OBBMins(), ent:OBBMaxs())
            local vol = math.abs(bb.x - aa.x) * math.abs(bb.y - aa.y) * math.abs(bb.z - aa.z)
            if vol <= 20000 then continue end

            local dot = (ent:GetPos() - self:GetShootPos()):GetNormalized():Dot(self:GetShootDir():Forward())
            local entscore = 1
            if ent:IsPlayer() then entscore = entscore + 5 end
            if ent:IsNPC() or ent:IsNextBot() then entscore = entscore + 2 end
            if ent:IsVehicle() or ent.LVS then entscore = entscore + 10 end
            if ent:Health() > 0 then entscore = entscore + 5 end

            entscore = entscore + dot * 5

            entscore = entscore + (ent.ARC9TrackingScore or 0)

            if entscore > targetscore then
                local tr = util.TraceLine({
                    start = self:GetShootPos(),
                    endpos = ent:WorldSpaceCenter(),
                    filter = self:GetOwner(),
                    mask = MASK_SHOT
                })
                if tr.Entity == ent then
                best = ent
                bestang = dot
                targetscore = entscore
                end
            end
        end

        if !best then self.TargetEntity = nil return end

        if !self.TargetEntity then
            self.StartTrackTime = CurTime()
        end

        self.TargetEntity = best
    else
        self.TargetEntity = nil
    end
end

function SWEP:PrimaryAttack()
    local clip = self:Clip1()
    weapons.Get(self.Base).PrimaryAttack(self)
    if (clip != self:Clip1()) then
        self:MakeEnvironmentDust(200)
    end
end

SWEP.Animations = {
    ["fire"] = {
        Source = "shoot1",
    },
    ["dryfire"] = {
        Source = "firemode",
        MinProgress = 0.01,
        FireASAP = true,
    },
    ["reload"] = {
        Source = "reload",
        MinProgress = 0.95,
        FireASAP = true,
        RefillProgress = 0.8,
        IKTimeLine = {
            { t = 0, lhik = 1, rhik = 0 },
            { t = 0.2, lhik = 0, rhik = 0 },
            { t = 0.7, lhik = 0, rhik = 0 },
            { t = 1, lhik = 1, rhik = 1 },
        },
        EventTable = {
            {s = path .. "wfoly_la_juliet_reload_start.ogg", t = 9/30},
            {s = path .. "wfoly_la_juliet_reload_rocketin_01.ogg", t = 25/30},
            {s = path .. "wfoly_la_juliet_reload_end.ogg", t = 51/30},
        },
    },
    ["reload_fast"] = {
        Source = "reload_fast",
        MinProgress = 0.95,
        FireASAP = true,
        RefillProgress = 0.75,
        IKTimeLine = {
            { t = 0, lhik = 1, rhik = 0 },
            { t = 0.2, lhik = 0, rhik = 0 },
            { t = 0.7, lhik = 0, rhik = 0 },
            { t = 1, lhik = 1, rhik = 1 },
        },
        EventTable = {
            {s = path .. "wfoly_la_juliet_reload_start.ogg", t = 1/30},
            {s = path .. "wfoly_la_juliet_reload_rocketin_01.ogg", t = 10/30},
            {s = path .. "wfoly_la_juliet_reload_end.ogg", t = 34/30},
        },
    },
    ["ready"] = {
        Source = {"draw"},
        IKTimeLine = {
            { t = 0, lhik = 0, rhik = 1 },
            { t = 1, lhik = 1, rhik = 1 },
        },
        EventTable = {
            {s = path .. "wfoly_la_juliet_raise_first_up.ogg", t = 3/30},
            {s = path .. "wfoly_la_juliet_raise_first_settle.ogg", t = 20/30},
        },
    },
    ["draw"] = {
        Source = "draw_short",
        MinProgress = 0.4,
        FireASAP = true,
        EventTable = {
            {s = path .. "wfoly_la_juliet_raise_up.ogg", t = 2/30},
            {s = path .. "wfoly_la_juliet_raise_settle.ogg", t = 22/30},
        },
    },
    ["holster"] = {
        Source = "holster",
        IKTimeLine = {
            { t = 0, lhik = 1, rhik = 1 },
            { t = 0.5, lhik = 0, rhik = 1 },
        },
        EventTable = {
            {s = path .. "weap_la_juliet_ads_down.ogg", t = 3/30},
            {s = path .. "wfoly_la_juliet_raise_first_settle.ogg", t = 7/30},
        },
    },
    ["idle"] = {
        Source = "idle",
    },
    ["idle_sprint"] = {
        Source = "sprint",
    },
    ["exit_sprint"] = {
        Source = "sprint_out",
        Mult = 3,
    },
    ["enter_sprint"] = {
        Source = "sprint_in",
        IKTimeLine = { { t = 0,  lhik = 1, rhik = 1} },
        Mult = 3,
    },
    ["super_sprint_idle"] = {
        Source = "super_sprint",
    },
    ["super_sprint_in"] = {
        Source = "super_sprint_in",
        Mult = 3,
    },
    ["super_sprint_out"] = {
        Source = "super_sprint_out",
        Mult = 3,
    },
    ["inspect"] = {
        Source = "lookat01",
        MinProgress = 0.9,
        FireASAP = true,
        IKTimeLine = {
            { t = 0, lhik = 1, rhik = 0 },
            { t = 0.2, lhik = 0, rhik = 0 },
            { t = 0.7, lhik = 0, rhik = 0 },
            { t = 1.1, lhik = 1, rhik = 1 },
        },
        EventTable = {
            {s = path .. "wfoly_la_juliet_inspect_01.ogg", t = 1/30},
            {s = path .. "wfoly_la_juliet_inspect_02.ogg", t = 47/30},
            {s = path .. "wfoly_la_juliet_inspect_03.ogg", t = 78/30},
        },
    },
    ["bash"] = {
        Source = "melee_01",
    },
    ["firemode_1"] = {
        Source = "firemode",
    },
    ["firemode_2"] = {
        Source = "firemode",
    },
}

-- SWEP.Hook_Think	= ARC9.COD2019.BlendEmpty

-------------------------- ATTACHMENTS

--- Fast & Tac. Sprint ---



SWEP.Hook_TranslateAnimation = function(wep, anim)
    --local attached = self:GetElements()


    

    
    end

SWEP.AttachmentTableOverrides = {
    ["arc9_stat_proscreen_main"] = {
    ModelOffset = Vector(0, 0, 0),
    ModelAngleOffset = Angle(0, 0, 0),
    Scale = 0.8,
    },
    
}

SWEP.Attachments = {
    {
        PrintName = ARC9:GetPhrase("mw19_category_optic"),
        DefaultIcon = Material("arc9/def_att_icons/optic.png", "mips smooth"),
        Bone = "tag_launcher_offset",
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, 0, 0),
        Category = {"cod2019_jokr_optic"},
        Installed = "cod2019_optic_default_jokr",
        Integral = "cod2019_optic_default_jokr",
        Hidden = true,
    },
    {
        PrintName = ARC9:GetPhrase("mw19_category_ammo"),
        DefaultIcon = Material("arc9/def_att_icons/ammotype.png", "mips smooth"),
        Bone = "j_tube",
        Category = {"cod2019_jokr_ammo"},
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, 0, 0),
    },
    { -- Historical address retained for saved presets and networking.
        Hidden = true,
        Category = {},
        ARC9RemovedSlot = true,
    },
    {
        PrintName = ARC9:GetPhrase("mw19_category_skins"),
        --Bone = "v_weapon.Clip",
        Category = "cod2019_jokr_skins",
        Bone = "tag_cosmetic",
        Pos = Vector(7, 0, 6),
        CosmeticOnly = true,
    },
    {
        PrintName = ARC9:GetPhrase("mw19_category_camouflage"),
        Category = {"universal_camo"},
        Bone = "tag_cosmetic",
        Pos = Vector(5, 0, 5.5),
        CosmeticOnly = true,
    },
    {
        PrintName = ARC9:GetPhrase("mw19_category_sticker"),
        StickerModel = "models/weapons/cod2019/stickers/eq_jokr_decal_a.mdl",
        Category = "stickers",
        Bone = "tag_cosmetic",
        Pos = Vector(3, 0, 5),
    },
    {
        PrintName = ARC9:GetPhrase("mw19_category_sticker"),
        StickerModel = "models/weapons/cod2019/stickers/eq_jokr_decal_b.mdl",
        Category = "stickers",
        Bone = "tag_cosmetic",
        Pos = Vector(1, 0, 4.5),
    },
    {
        PrintName = ARC9:GetPhrase("mw19_category_sticker"),
        StickerModel = "models/weapons/cod2019/stickers/eq_jokr_decal_c.mdl",
        Category = "stickers",
        Bone = "tag_cosmetic",
        Pos = Vector(-1, 0, 4),
    },
    {
        PrintName = ARC9:GetPhrase("mw19_category_sticker"),
        StickerModel = "models/weapons/cod2019/stickers/eq_jokr_decal_d.mdl",
        Category = "stickers",
        Bone = "tag_cosmetic",
        Pos = Vector(-3, 0, 3.5),
    },
    {
        PrintName = ARC9:GetPhrase("mw19_category_sticker"),
        StickerModel = "models/weapons/cod2019/stickers/eq_jokr_decal_e.mdl",
        Category = "stickers",
        Bone = "tag_cosmetic",
        Pos = Vector(-4, 0, 4.5),
    },
    {
        PrintName = ARC9:GetPhrase("mw19_category_charm"),
        Category = {"charm", "killcounter"},
        RejectAttachments = { ["arc9_stat_proscreen"] = true },
        CosmeticOnly = true,
        Bone = "j_tube",
        Pos = Vector(4, -2.3, 1.1),
        Ang = Angle(0, 0, 22.5),
        Scale = 1.5,
        Icon_Offset = Vector(5.75, 0, 3.25),
    },
}

if CLIENT then
    function SWEP:DrawWorldModel(flags)
        local owner = self:GetOwner()
        local base = weapons.GetStored("arc9_base")
        local attachments = GetConVar("arc9_wm_attachments"):GetBool()
        if (attachments and self:ShouldLOD() < 2) or not IsValid(owner) or not owner:IsPlayer() or not self.MirrorVMWM
            or not owner:LookupBone("ValveBiped.Bip01_R_Hand") then
            if self.PPJavelinBaseWMOnly then
                self:KillSpecificModel(true)
                self.PPJavelinBaseWMOnly = nil
            end
            return base.DrawWorldModel(self, flags)
        end

        if ARC9.RTScopeRender then return end

        local model = self.WModel and self.WModel[1]
        if not self.PPJavelinBaseWMOnly or not IsValid(model) then
            self:KillSpecificModel(true)
            self.AttPosCache = {}
            model = ClientsideModel(self.WorldModelMirror or self.ViewModel)
            if not IsValid(model) then return end
            model.weapon = self
            model:SetNoDraw(true)
            model.atttbl = {}
            model.slottbl = {
                WMBase = true,
                Pos = self.WorldModelOffset.Pos or Vector(0, 0, 0),
                Ang = self.WorldModelOffset.Ang or Angle(-5, 0, 180)
            }
            local entry = self:GetAnimationEntry("idle")
            local seq = entry and entry.Source or "idle"
            if istable(seq) then seq = seq[1] end
            if not isnumber(seq) then seq = model:LookupSequence(seq) end
            if seq >= 0 then model:ResetSequence(seq) end
            local matrix = Matrix()
            local scale = self.WorldModelOffset.Scale or 1
            matrix:Scale(Vector(scale, scale, scale))
            model:EnableMatrix("RenderMultiply", matrix)
            model.PPJavelinMaterialCount = #model:GetMaterials()
            self.WModel = {model}
            self.PPJavelinBaseWMOnly = true
            table.insert(ARC9.CSModelPile, {Model = model, Weapon = self, Version = self.ModelVersion})
        end

        model:SetMaterial(self:GetProcessedValue("Material", true))
        for index = 0, model.PPJavelinMaterialCount - 1 do
            local material = self:GetProcessedValue("SubMaterial" .. index, true)
            model:SetSubMaterial(index, material)
        end
        self:DoBodygroups(true)
        local pos, ang = self:GetAttachmentPos(model.slottbl, true)
        model:SetPos(pos)
        model:SetAngles(ang)
        model:SetRenderOrigin(pos)
        model:SetRenderAngles(ang)
        model:SetupBones()
        model:DrawModel()
        local pass = flags or STUDIO_RENDER
        local depth = bit.band(pass, STUDIO_SSAODEPTHTEXTURE) ~= 0 or bit.band(pass, STUDIO_SHADOWDEPTHTEXTURE) ~= 0
        if not depth and GetConVar("arc9_drawprojectedlights"):GetBool() then
            if not model.DrawModelFlashlightFunc then
                model.DrawModelFlashlightFunc = function() model:DrawModel() end
            end
            render.RenderFlashlights(model.DrawModelFlashlightFunc)
        end
    end
end

function SWEP:DoPlayerAnimationEvent(event)
    local owner = self:GetOwner()
    if isnumber(event) and IsValid(owner) then
        if event == ACT_HL2MP_GESTURE_RELOAD_MAGIC then
            owner:AnimResetGestureSlot(GESTURE_SLOT_ATTACK_AND_RELOAD)
        else
            local activity = event
            local sequence = owner:SelectWeightedSequence(activity)
            if sequence < 0 and event == ACT_HL2MP_GESTURE_RELOAD_RPG then
                for _, fallback in ipairs({ACT_HL2MP_GESTURE_RELOAD_AR2, ACT_HL2MP_GESTURE_RELOAD_SMG1}) do
                    local fallbackSequence = owner:SelectWeightedSequence(fallback)
                    if fallbackSequence >= 0 then
                        activity = fallback
                        sequence = fallbackSequence
                        break
                    end
                end
            end
            if sequence >= 0 then
                owner:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, activity, true)
            end
        end
    end
    if SERVER then self:CallOnClient("DoPlayerAnimationEvent", event) end
end

