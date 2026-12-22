-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/common/attachments_bulk/mw19_weapon_lightmachineguns.lua
local ATT = {}
//////////////////////////////////////////////// -- Light-Machine-Guns Attachments
/////////////////////////// -- PKM
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "26.9 Extended Barrel"
ATT.CompactName = "Barrel 26.9"
ATT.Description = [[Longer barrel increases muzzle velocity and extends range. Additional weight stabilizes shots, but hinders mobility.]]
ATT.Icon = Material("entities/attachs/lm/pkm/cod2019_lm_pkm_barrel_long.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/pkm/attachment_vm_lm_pkilo_barrel_long.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_pkm_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sight_front_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(3.1, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.08
	ATT.DeployTimeMult = 1.14
	ATT.SpreadMult = 0.85
	ATT.RangeMaxMult = 1.09


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_pkm_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "18.2 Compact Barrel"
ATT.CompactName = "Barrel 18.2"
ATT.Description = [[Short, compact barrel sacrifices accuracy and range for speed and agility. Good for clearing out tight spaces.]]
ATT.Icon = Material("entities/attachs/lm/pkm/cod2019_lm_pkm_barrel_short.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/pkm/attachment_vm_lm_pkilo_barrel_short.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_pkm_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sight_front_none"}
ATT.ModelOffset = Vector(0, 0, 0)

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-3, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.DeployTimeMult = 0.88
	ATT.RecoilMult = 1.11
	ATT.RangeMaxMult = 0.88


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-2, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_pkm_barrel_short")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "25.9\" Heavy Barrel"
ATT.CompactName = "Barrel 25.9"
ATT.Description = [[Heavy weight forced-air-cooled barrel slightly increases muzzle velocity and improves range.]]
ATT.Icon = Material("entities/attachs/lm/pkm/cod2019_lm_pkm_barrel_heavy.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/pkm/attachment_vm_lm_pkilo_barrel_heavy.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_pkm_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sight_front_none","barrel_extra_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(1, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.08
	ATT.DeployTimeMult = 1.14
	ATT.RecoilUpMult = 0.85
	ATT.RecoilSideMult = 0.85


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1, 1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_pkm_barrel_heavy")
----------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "Bipod"
ATT.CompactName = "Bipod"
ATT.Description = [[Deploys the bipod for better recoil and accuracy.]]
ATT.Icon = Material("entities/attachs/lm/pkm/cod2019_lm_pkm_bipod.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_pkm_bipod"
ATT.MenuCategory = "ARC9 - MW2019 Attachments"

ATT.Model = "models/weapons/cod2019/attachs/weapons/pkm/attachment_vm_lm_pkilo_bipod.mdl"
ATT.BoneMerge = true
ATT.ActivateElements = {"bipod_none"}

ATT.Bipod = true

ATT.BipodPos = Vector(-1.5, -4, 1)
ATT.BipodAng = Angle(0, 0, 0)

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["barrel_custom"] then 
     model:SetPoseParameter("bipod_pose", 1)
    end
end

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.19
	ATT.VisualRecoilMult = 0.8
	ATT.RecoilMult = 0.8
	ATT.SpeedMult = 0.96
	ATT.SpeedMultSights = 0.84
	ATT.SpreadBipod = -0.05


ARC9.LoadAttachment(ATT, "cod2019_pkm_grip_bipod")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "150-Round Belts"
ATT.CompactName = "150R"
ATT.Description = [[Longer belts hold 150 rounds of 7.62x54mmR ammunition with a moderate weight increase.]]
ATT.Icon = Material("entities/attachs/lm/pkm/cod2019_lm_pkm_mag.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_pkm_mag"
ATT.ActivateElements = {"bullet_none","mag_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/pkm/attachment_vm_lm_pkilo_mag_ext.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 50

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.08
	ATT.DeployTimeMult = 1.1
	ATT.ReloadTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_pkm_mag_150")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "200-Round Belts"
ATT.CompactName = "200R"
ATT.Description = [[Longer belts hold 200 rounds of 7.62x54mmR ammunition, sacrificing mobility for maximum ammo capacity.]]
ATT.Icon = Material("entities/attachs/lm/pkm/cod2019_lm_pkm_mag.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_pkm_mag"
ATT.ActivateElements = {"bullet_none","mag_none","belt_xlrg"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/pkm/attachment_vm_lm_pkilo_mag_ext.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 100

ATT.DrawFunc = function(swep, model, wm)
	if swep:GetElements()["belt_xlrg"] then
		model:SetSkin(1)
	else
		model:SetSkin(0)
	end
end

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.2
	ATT.DeployTimeMult = 1.2
	ATT.ReloadTimeMult = 1.14


ARC9.LoadAttachment(ATT, "cod2019_pkm_mag_200")

/////////////////////////// -- SA87
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "SA87 25.4 Factory"
ATT.CompactName = "Barrel 25.4"
ATT.Description = [[Longer barrel increases muzzle velocity and extends range. Additional weight stabilizes shots, but hinders mobility.]]
ATT.Icon = Material("entities/attachs/lm/sa86/cod2019_lm_sa86_barrel_long.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/sa86/attachment_vm_lm_lima86_barrel_long.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_sa86_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(0.84, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.SprintToFireTimeMult = 1.05
	ATT.DeployTimeMult = 1.05
	ATT.RecoilMult = 0.9
	ATT.RangeMaxMult = 1.05
	ATT.RangeMinMult = 1.05


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(0.5, 0.5, 0) end

ARC9.LoadAttachment(ATT, "cod2019_sa86_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "SA87 18.2 Factory"
ATT.CompactName = "Barrel 18.2"
ATT.Description = [[Shorter barrel improves agility at a slight cost to bullet velocity and range.]]
ATT.Icon = Material("entities/attachs/lm/sa86/cod2019_lm_sa86_barrel_mid.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/sa86/attachment_vm_lm_lima86_barrel_mid.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_sa86_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-4.8, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.95
	ATT.SprintToFireTimeMult = 0.95
	ATT.DeployTimeMult = 1.07
	ATT.RangeMaxMult = 0.95
	ATT.RangeMinMult = 0.95


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-2, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_sa86_barrel_mid")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "SA87 12.4 Factory"
ATT.CompactName = "Barrel 12.4"
ATT.Description = [[Shortest barrel available sacrifices accuracy and range for speed and agility.]]
ATT.Icon = Material("entities/attachs/lm/sa86/cod2019_lm_sa86_barrel_short.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/sa86/attachment_vm_lm_lima86_barrel_short.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_sa86_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-8.3, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.SprintToFireTimeMult = 0.9
	ATT.DeployTimeMult = 0.85
	ATT.RangeMaxMult = 0.9
	ATT.RangeMinMult = 0.9


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-3, -3, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-3, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_sa86_barrel_short")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "50-Round Mags"
ATT.CompactName = "50R"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/lm/sa86/cod2019_lm_sa86_xmags.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = {"cod2019_sa87_mag"}
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/sa86/attachment_vm_lm_lima86_xmags.mdl"
ATT.BoneMerge = true


ATT.ClipSizeAdd = 20

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.SprintToFireTimeMult = 1.05
	ATT.ReloadTimeMult = 1.07


local bulletbones = {
    [4] = "j_magextbullet04",
    [3] = "j_magextbullet03",
    [2] = "j_magextbullet02",
    [1] = "j_magextbullet01"
}

local v0 = Vector(0, 0, 0)
local v1 = Vector(1, 1, 1)

ATT.DrawFunc = function(wep, model, wm)
    local clip = wep:GetLoadedRounds()

    local draw = 4 - clip + 1

    for i = 1, 4 do
        local boneid = model:LookupBone(bulletbones[i])
        if i >= draw then
            model:ManipulateBoneScale(boneid, v1)
        else
            model:ManipulateBoneScale(boneid, v0)
        end
    end
end

ARC9.LoadAttachment(ATT, "cod2019_sa87_mag_50")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "60-Round Mags"
ATT.CompactName = "60R"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/lm/sa86/cod2019_lm_sa86_xmags2.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = {"cod2019_sa87_mag"}
ATT.ActivateElements = {"mag_none","mag_xmaglrg"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/sa86/attachment_vm_lm_lima86_xmags2.mdl"
ATT.BoneMerge = true


ATT.ClipSizeAdd = 30

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.1
	ATT.ReloadTimeMult = 1.13


local bulletbones = {
    [3] = "j_magextbullet04",
    [2] = "j_magextbullet03",
    [1] = "j_magextbullet02"
}

local v0 = Vector(0, 0, 0)
local v1 = Vector(1, 1, 1)

ATT.DrawFunc = function(wep, model, wm)
    local clip = wep:GetLoadedRounds()

    local draw = 3 - clip + 1

    for i = 1, 3 do
        local boneid = model:LookupBone(bulletbones[i])
        if i >= draw then
            model:ManipulateBoneScale(boneid, v1)
        else
            model:ManipulateBoneScale(boneid, v0)
        end
    end
end

ARC9.LoadAttachment(ATT, "cod2019_sa87_mag_60")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK SA87 Heavy Stock Pro"
ATT.CompactName = "Heavy Stock Pro"
ATT.Description = [[Heavy weight stock attachment provides stability while aiming.]]
ATT.Icon = Material("entities/attachs/lm/sa86/cod2019_lm_sa86_stock_tactical.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/sa86/attachment_vm_lm_lima86_stock_tactical.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_sa86_stock"
ATT.ActivateElements = {"stock_none"}



 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.14
	ATT.DeployTimeMult = 1.09
	ATT.RecoilUpMult = 0.85
	ATT.RecoilSideMult = 0.85


ARC9.LoadAttachment(ATT, "cod2019_sa86_stock_tactical")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FORGE TAC CQB Comb"
ATT.CompactName = "FTAC CQB Comb"
ATT.Description = [[Tactical comb add-on streamlined for close quarters combat. Gets you on target faster.]]
ATT.Icon = Material("entities/attachs/lm/sa86/cod2019_lm_sa86_stocks.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/sa86/attachment_vm_lm_lima86_stocks.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_sa86_stock"

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.91
	ATT.RecoilUpMult = 1.05
	ATT.RecoilSideMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_sa86_stock_stable")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "SA87 Ultralight Hollow"
ATT.CompactName = "Ultralight"
ATT.Description = [[Custom hollowed out stock with a lightweight recoil pad that keeps the shooter agile when aiming down sights.]]
ATT.Icon = Material("entities/attachs/lm/sa86/cod2019_lm_sa86_stockl.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/sa86/attachment_vm_lm_lima86_stockl.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_sa86_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.85
	ATT.RecoilUpMult = 1.1
	ATT.RecoilSideMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_sa86_stock_light")
/////////////////////////// -- cod2019_grips_bipod
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Bipod"
ATT.Icon = Material("entities/attachs/lm/sa86/cod2019_lm_sa86_bipod.png", "mips smooth")
ATT.Description = "Stability legs to improve control while using the weapon from the ground."
ATT.Free = false

ATT.Category = "cod2019_sa86_bipod"
ATT.ActivateElements = {"grip_bipod"}
ATT.SortOrder = 5

ATT.Model = "models/weapons/cod2019/attachs/weapons/sa86/attachment_vm_lm_lima86_bipod.mdl"
ATT.BoneMerge = true

ATT.Bipod = true
ATT.BipodPos = Vector(-1.5, -4, 0.7)
ATT.BipodAng = Angle(0, 0, 0)

ATT.DrawFunc = function(self, model, wm)
	if self:GetBipod() then
		model:SetBodygroup(0,1)
	else 
		model:SetBodygroup(0,0)
	end
end

ATT.HoldType = "shotgun"

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.019
	ATT.VisualRecoilMult = 0.8
	ATT.RecoilMult = 0.8
	ATT.SpeedMult = 0.96
	ATT.SpeedMultSights = 0.84
	ATT.SpreadBipod = -0.05


ARC9.LoadAttachment(ATT, "cod2019_sa86_bipod")

/////////////////////////// -- M91
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "M91 Heavy"
ATT.CompactName = "M91 Heavy"
ATT.Description = [[Designed to better hold down positions, this longer barrel improves muzzle velocity, range, and accuracy. Additional weight hinders mobility.]]
ATT.Icon = Material("entities/attachs/lm/m91/cod2019_lm_m91_barrel_long.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/m91/attachment_vm_lm_kilo121_barrel_long.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_m91_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sight_front_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(2.6, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.14
	ATT.DeployTimeMult = 1.2
	ATT.RecoilMult = 0.9
	ATT.SpreadMult = 0.75
	ATT.RangeMaxMult = 1.15
	ATT.RangeMinMult = 1.15


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m91_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "M91 Special Forces"
ATT.CompactName = "M91 Special Forces"
ATT.Description = [[Designed to improve muzzle velocity range with as little additional weight as possible.]]
ATT.Icon = Material("entities/attachs/lm/m91/cod2019_lm_m91_barrel_mid.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/m91/attachment_vm_lm_kilo121_barrel_mid.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_m91_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sight_front_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-2.8, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.12
	ATT.RecoilMult = 0.85
	ATT.SpreadMult = 0.95


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-2, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m91_barrel_mid")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "M91 Infantry"
ATT.CompactName = "M91 Infantry"
ATT.Description = [[Designed to improve mobility, this compact barrel sacrifices accuracy and range for speed and agility.]]
ATT.Icon = Material("entities/attachs/lm/m91/cod2019_lm_m91_barrel_short.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/m91/attachment_vm_lm_kilo121_barrel_short.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_m91_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sight_front_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-5.5, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.DeployTimeMult = 0.89
	ATT.SpreadMult = 1.2
	ATT.RangeMaxMult = 0.9
	ATT.RangeMinMult = 0.9


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-4, -3, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-4, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m91_barrel_short")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Striker"
ATT.CompactName = "Striker"
ATT.Description = [[High performance stock designed for rapid target engagement.]]
ATT.Icon = Material("entities/attachs/lm/m91/cod2019_lm_m91_stock_v2.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/m91/attachment_vm_lm_kilo121_stock_v2.mdl"

ATT.SortOrder = 0
ATT.AutoStats = true
ATT.Category = "cod2019_m91_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.SprintToFireTimeMult = 0.9
	ATT.DeployTimeMult = 0.95
	ATT.RecoilUpMult = 1.1
	ATT.RecoilSideMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_m91_stock_medium")
-------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "120-Round Belts"
ATT.CompactName = "120R"
ATT.Description = [[Longer belts hold 120 rounds of 7.62 NATO ammunition with a slight weight increase.]]
ATT.Icon = Material("entities/attachs/lm/m91/cod2019_lm_m91_mag_ext.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_m91_mag"
ATT.ActivateElements = {"mag_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m91/attachment_vm_lm_kilo121_mag_ext.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 20

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.1
	ATT.ReloadTimeMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_m91_mag_120")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "150-Round Belts"
ATT.CompactName = "150R"
ATT.Description = [[Extended belts hold 150 rounds of 7.62 NATO ammunition with a moderate weight increase.]]
ATT.Icon = Material("entities/attachs/lm/m91/cod2019_lm_m91_mag_v2.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_m91_mag"
ATT.ActivateElements = {"mag_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m91/attachment_vm_lm_kilo121_mag_v2.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 50

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.15
	ATT.DeployTimeMult = 1.2
	ATT.ReloadTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_m91_mag_150")

/////////////////////////// -- MG34
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS Brute"
ATT.CompactName = "FSS Brute"
ATT.Description = [[Solid steel barrel with polygonal rifling, wrapped in chrome-moly vanadium. Increases muzzle velocity and improves range with little additional weight.]]
ATT.Icon = Material("entities/attachs/lm/mg34/cod2019_lm_mg34_barmid.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/mg34/attachment_vm_lm_mgolf34_barmid.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_mg34_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sight_front_none","barrel_custom"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-3.5, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.08
	ATT.SprintToFireTimeMult = 1.05
	ATT.DeployTimeMult = 1.14
	ATT.RecoilMult = 0.85


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-1, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_mg34_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS Stubby"
ATT.CompactName = "FSS Stubby"
ATT.Description = [[Shortest modernized barrel available for the MG34, the stubby sacrifices accuracy and range for speed and agility.]]
ATT.Icon = Material("entities/attachs/lm/mg34/cod2019_lm_mg34_barshort.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/mg34/attachment_vm_lm_mgolf34_barshort.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_mg34_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sight_front_none","barrel_custom"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-7.5, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.DeployTimeMult = 0.88
	ATT.RangeMaxMult = 0.94
	ATT.SpreadMult = 1.18


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-3, -3, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-3, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_mg34_barrel_short")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS Elite"
ATT.CompactName = "Elite"
ATT.Description = [[Lightweight barrel with precision-machined dimples and a wider bore removes excess weight for improved handling with a lower muzzle velocity.]]
ATT.Icon = Material("entities/attachs/lm/mg34/cod2019_lm_mg34_barlong.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/mg34/attachment_vm_lm_mgolf34_barlong.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_mg34_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sight_front_none","barrel_custom"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-3, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.08
	ATT.DeployTimeMult = 1.14
	ATT.SpreadMult = 0.75


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-1, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_mg34_barrel_light")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "75 Round Belt"
ATT.CompactName = "75R"
ATT.Description = [[Longer belts hold 75 rounds of 7.92 Mauser ammunition with a slight weight increase.]]
ATT.Icon = Material("entities/attachs/lm/mg34/cod2019_lm_mg34_mag.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_mg34_mag"
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/mg34/attachment_vm_lm_mgolf34_mag_xlrg.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 25

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.07
	ATT.DeployTimeMult = 1.1
	ATT.ReloadTimeMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_mg34_mag_75")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "100 Round Drum"
ATT.CompactName = "100-R Drum"
ATT.Description = [[Extended belts hold 100 rounds of 7.92 Mauser with a moderate weight increase.]]
ATT.Icon = Material("entities/attachs/lm/mg34/cod2019_lm_mg34_mag_v2.png", "mips smooth")
ATT.Free = false


ATT.SortOrder = 1
ATT.Category = "cod2019_mg34_mag"
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/mg34/attachment_vm_lm_mgolf34_mag_v2.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 50

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.15
	ATT.DeployTimeMult = 1.2
	ATT.ReloadTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_mg34_mag_xmag")
----------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "Bipod"
ATT.CompactName = "Bipod"
ATT.Description = [[Deploys the bipod for better recoil and accuracy.]]
ATT.Icon = Material("entities/attachs/lm/mg34/cod2019_lm_mg34_bipod.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_mg34_bipod"
ATT.MenuCategory = "ARC9 - MW2019 Attachments"

ATT.Model = "models/weapons/cod2019/attachs/weapons/mg34/attachment_vm_lm_mgolf34_bipod.mdl"
ATT.BoneMerge = false
ATT.ActivateElements = {"bipod_none"}

ATT.Bipod = true

ATT.BipodPos = Vector(-1.5, -4, 1)
ATT.BipodAng = Angle(0, 0, 0)

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["barrel_custom"] then 
     model:SetPoseParameter("bipod_pose", 1)
    end
end

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.19
	ATT.VisualRecoilMult = 0.8
	ATT.RecoilMult = 0.8
	ATT.SpeedMult = 0.96
	ATT.SpeedMultSights = 0.84
	ATT.SpreadBipod = -0.05


ARC9.LoadAttachment(ATT, "cod2019_mg34_grip_bipod")

/////////////////////////// -- Holger-26
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Force Sight"
ATT.CompactName = "Force Sight"
ATT.Description = [[Forces the default sight to be on.]]
ATT.SortOrder = 1

--ATT.Icon = Material("entities/attachs/cod2019_mpapa5_stock_fullstock.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Category = {"cod2019_holger_etc"}
ATT.ActivateElements = {"sight_default"}

ARC9.LoadAttachment(ATT, "cod2019_holger_sights_forced")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Ultralight"
ATT.CompactName = "Ultralight"
ATT.Description = [[Shorter barrel and lightweight guard reduce weight for faster gun handling at a slight cost to range.]]
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_barrel_med.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_barrel_med.mdl"
ATT.BoneMerge = false

ATT.Category = {"cod2019_holger_barrel"}
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-4, 0, 0),
        }
    }
}

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Bipod = false

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.DeployTimeMult = 0.89
	ATT.RangeMaxMult = 0.9
	ATT.SpreadMult = 1.15


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-2, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_holger_barrel_short")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FTAC 8.98 Spitfire"
ATT.CompactName = "Spitfire"
ATT.Description = [[Short, compact barrel sacrifices accuracy and range for speed and agility. Good for clearing out tight spaces.]]
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_barrel_short.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_barrel_short.mdl"
ATT.BoneMerge = false

ATT.Category = {"cod2019_holger_barrel"}
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.Element = {
	AttPosMods = {
		[1] = { -- Muzzle
			Pos = Vector(-7, 0, 0),
        },
		[3] = { -- Laser
			Pos = Vector(1.2, 0, -0.1),
		},
		[6] = { -- Underbarrel
			Pos = Vector(-4, 0, 0),
		}
	}
}

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Bipod = false

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.95
	ATT.DeployTimeMult = 0.95
	ATT.RangeMaxMult = 0.95
	ATT.SpreadMult = 1.05


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-4, -4, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-4, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_holger_barrel_spitfire")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "30 Round Mags"
ATT.CompactName = "30-R Mag"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_armag.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_holger_mag"
ATT.ActivateElements = {"mag_none","mag_armag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_mag_augolf.mdl"
ATT.BoneMerge = true


-- Non-Silenced
ATT.LayerSound = "Layer_AR.Outside"
ATT.DistantShootSound = "Distant_AR3.Outside"
-- Inside
ATT.LayerSoundIndoor = "Layer_AR.Inside"
ATT.DistantShootSoundIndoor = "Distant_AR.Inside"

-- ATT.Hook_TranslateAnimation = function(wep, anim)
    -- return anim .. "_ar"
-- end

ATT.ClipSizeAdd = -70

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.85
	ATT.DeployTimeMult = 0.85


ARC9.LoadAttachment(ATT, "cod2019_holger_armag_30")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "20 Round Mags"
ATT.CompactName = "20R"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_mag_sniper.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_holger_mag"
ATT.ActivateElements = {"mag_none","mag_armag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_mag_sniper.mdl"
ATT.BoneMerge = true


ATT.ShootSound = "COD2019.M14.Fire"
ATT.ShootSoundIndoor = "COD2019.M14.Fire"
ATT.ShootSoundSilenced = "COD2019.M14.Fire.S"
ATT.ShootSoundSilencedIndoor = "COD2019.M14.Fire.S"

-- Non-Silenced Outside
ATT.LayerSound = "Layer_Shotgun.Outside"
ATT.DistantShootSound = "Distant_BR1.Outside"
-- Inside
ATT.LayerSoundIndoor = "Layer_Shotgun.Inside"
ATT.DistantShootSoundIndoor = "Distant_Shotgun.Inside"
---------------------------------------------------
-- Silenced Outside
ATT.LayerSoundSilenced = "Layer_ARSUP.Outside"
ATT.DistantShootSoundSilenced = "Distant_DMR_Sup.Outside"
-- Inside
ATT.LayerSoundSilencedIndoor = "Layer_ARSUP.Inside"
ATT.DistantShootSoundSilencedIndoor = "Distant_DMR_Sup.Inside"
---------------------------------------------------

ATT.ClipSizeAdd = -80

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.85
	ATT.DeployTimeMult = 0.85
	ATT.VisualRecoilMult = 2.15
	ATT.DamageMaxMult = 2.06


ATT.Firemodes = {
    {
        Mode = 1,
		RPM = 297,
		PoseParam = 0,
    },
}

local bulletbones = {
    [19] = "j_ammo_02",
    [18] = "j_ammo_03",
	[17] = "j_ammo_04",
	[16] = "j_ammo_05",
	[15] = "j_ammo_06",
	[14] = "j_ammo_07",
	[13] = "j_ammo_08",
	[12] = "j_ammo_09",
	[11] = "j_ammo_10",
	[10] = "j_ammo_11",
	[9] = "j_ammo_12",
	[8] = "j_ammo_13",
	[7] = "j_ammo_14",
	[6] = "j_ammo_15",
	[5] = "j_ammo_16",
	[4] = "j_ammo_17",
	[3] = "j_ammo_18",
	[2] = "j_ammo_19",
	[1] = "j_ammo_20",
}

local v0 = Vector(0, 0, 0)
local v1 = Vector(1, 1, 1)

ATT.DrawFunc = function(wep, model, wm)
    local clip = wep:GetLoadedRounds()

    local draw = 19 - clip + 1

    for i = 1, 19 do
        local boneid = model:LookupBone(bulletbones[i])
        if i >= draw then
            model:ManipulateBoneScale(boneid, v1)
        else
            model:ManipulateBoneScale(boneid, v0)
        end
    end
end
ATT.DamageMinMult = 2.03
ATT.RangeMaxMult = 1.33

ATT.PPVehicleDamageMult = 1.07
ARC9.LoadAttachment(ATT, "cod2019_holger_armag_20")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Holger-556 Receiver"
ATT.CompactName = "Holger-556"
ATT.Description = "Compact receiver with a shortened top rail for the Holger-26."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_receiver_v2.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_receiver_v2.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_holger_receiver"}
ATT.ActivateElements = {"body_none", "sights_none"}

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["optic"] then
        model:SetBodygroup(1,1)
    end
end

ARC9.LoadAttachment(ATT, "cod2019_holger_receiver_v2")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS Infantry"
ATT.CompactName = "Infantry"
ATT.Description = [[Stock designed for agility while aiming down sights.]]
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_stock_light.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_stock_light.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_holger_stock"}
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.RecoilUpMult = 0.95
	ATT.RecoilSideMult = 0.95


ARC9.LoadAttachment(ATT, "cod2019_holger_stock_light")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS Ranger"
ATT.CompactName = "Ranger"
ATT.Description = [[Heavy duty stock keeps your aim steady for precision shots.]]
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_stock_heavy.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_stock_heavy.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_holger_stock"}
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.14
	ATT.DeployTimeMult = 1.09
	ATT.RecoilUpMult = 0.85
	ATT.RecoilSideMult = 0.85


ARC9.LoadAttachment(ATT, "cod2019_holger_stock_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Axis"
ATT.CompactName = "XRK Axis"
ATT.Description = [[Ergonomic stock with a straight line base has a perfect center of balance for raising and lowering rapidly.]]
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_stock_tactical.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_stock_tactical.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_holger_stock"}
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.85
	ATT.RecoilUpMult = 1.1
	ATT.RecoilSideMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_holger_stock_tactical")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "DM56"
ATT.CompactName = "DM56"
ATT.Description = [[A titan of ballistic ingenuity, the DM56 boasts best-in-class rate of fire and exceptional controllability.]]
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_stock_sniper.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_stock_sniper.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_holger_stock"}
ATT.ActivateElements = {"stock_none","pistgrip_none"}

 -- Regular Stats
	ATT.DeployTimeMult = 1.12
	ATT.AimDownSightsTimeMult = 1.14
	ATT.RecoilMult = 0.91
	ATT.VisualRecoilMult = 0.87


ARC9.LoadAttachment(ATT, "cod2019_holger_stock_sniper")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Necrosis"
ATT.CompactName = "Necrosis"
ATT.Description = [[Alternative <color=255,255,100>cosmetic</color> stock for the Holger-26.]]
ATT.SortOrder = 2

ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_stock_v2.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = true

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_stock_v2.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_holger_stock"}
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
--	ATT.AimDownSightsTimeMult = 1.07
--	ATT.DeployTimeMult = 1.05
--	ATT.RecoilMult = 0.92


ARC9.LoadAttachment(ATT, "cod2019_holger_stock_v2")
---------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "FSS Integral Reflex"
ATT.CompactName = [[Integral Reflex]]
ATT.Description = [[Custom integrated reflex optic with a clean sight picture that puts the focus on the target.]]
ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_reflex.png", "mips smooth")

ATT.CustomPros = {
    [ ARC9:GetPhrase("mw19_optic_stat_zoom") ] = "1.25x"
}

ATT.SortOrder = 4
ATT.Free = false

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Category = {"cod2019_holger_optic"}
ATT.ActivateElements = {"sights_none","optic","optic_scope"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_reflex.mdl"
ATT.BoneMerge = true

ATT.Sights = {
    {
        Pos = Vector(0, 5, -0.853),
        Ang = Angle(0, 0, 0),
        ViewModelFOV = 36,
        Magnification = 1.15,
        IgnoreExtra = true,
    },
}

ATT.RTScope = true
ATT.RTScopeSubmatIndex = 2
ATT.RTScopeMagnification = 1.25
ATT.ScopeScreenRatio = 375/1080
ATT.RTScopeReticle = Material("hud/arc9_cod2019/reticles/reticle_reflex")
ATT.RTScopeReticleScale = 1
ATT.RTScopeShadowIntensity = 5.5
ATT.RTScopeNoPP = false
ATT.RTScopeColorable = false

ATT.RTCollimator = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.08
	ATT.RecoilMult = 0.99


ARC9.LoadAttachment(ATT, "cod2019_holger_scope_reflex")
----------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "Solozero K498 4.0x Integral"
ATT.CompactName = [[4.0x Integral]]
ATT.Description = [[Advanced optic with 4.0x magnification provides excellent target acquisition.]]
ATT.Icon = Material("entities/attachs/lm/holger36/cod2019_lm_holger36_4x.png", "mips smooth")

ATT.CustomPros = {
    [ ARC9:GetPhrase("mw19_optic_stat_zoom") ] = "4.0x"
}

ATT.SortOrder = 4
ATT.Free = false

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Category = {"cod2019_holger_optic"}
ATT.ActivateElements = {"sights_none","optic","optic_scope"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/holger36/attachment_vm_lm_mgolf36_4x.mdl"
ATT.BoneMerge = true

ATT.Sights = {
    {
        Pos = Vector(-0.003, 6.5, -1.04),
        Ang = Angle(0, 0, 0),
        ViewModelFOV = 36,
        Magnification = 1.15,
        IgnoreExtra = true,
    },
}

ATT.RTScope = true
ATT.RTScopeSubmatIndex = 1
ATT.RTScopeMagnification = 4
ATT.ScopeScreenRatio = 425/1080
ATT.RTScopeReticle = Material("hud/arc9_cod2019/overlays/aug_crosshair")
ATT.RTScopeReticleScale = 1
ATT.RTScopeShadowIntensity = 6.5
ATT.RTScopeNoPP = false
ATT.RTScopeColorable = false

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.08
	ATT.RecoilMult = 0.99


ARC9.LoadAttachment(ATT, "cod2019_holger_scope_x4")

/////////////////////////// --  Bruen Mk9
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Horizon 23.0\""
ATT.CompactName = "Horizon"
ATT.Description = [[Designed to improve muzzle velocity range with as little additional weight as possible.]]
ATT.Free = false

ATT.Icon = Material("entities/attachs/lm/bruenn/cod2019_lm_bruenn_barhvy.png", "mips smooth")

ATT.Model = "models/weapons/cod2019/attachs/weapons/bruenmk9/attachment_vm_lm_mkilo3_barhvy.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_bruenmk9_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

-- ATT.Element = {
    -- AttPosMods = {
        -- [1] = { -- Muzzle
            -- Pos = Vector(2.2, 0, 0),
            -- Ang = Angle(0,0,0),
        -- }
    -- }
-- }

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.07
	ATT.DeployTimeMult = 1.1
	ATT.RecoilMult = 0.8
	ATT.SpreadMult = 0.95


ARC9.LoadAttachment(ATT, "cod2019_bruenmk9_barrel_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Summit 26.8\""
ATT.CompactName = "Summit"
ATT.Description = [[Designed to improve muzzle velocity range with as little additional weight as possible.]]
ATT.Free = false

ATT.Icon = Material("entities/attachs/lm/bruenn/cod2019_lm_bruenn_barlong.png", "mips smooth")

ATT.Model = "models/weapons/cod2019/attachs/weapons/bruenmk9/attachment_vm_lm_mkilo3_barlong.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_bruenmk9_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(2.2, 0, 0),
            Ang = Angle(0, 0, 0),
        },
		[6] = { -- Underbarrel
            Pos = Vector(-3.3, 0, 0),
            Ang = Angle(0, 0, 180),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.15
	ATT.RangeMinMult = 1.06
	ATT.RangeMaxMult = 1.06
	ATT.SpreadMult = 0.75


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1, 2, 0) end

ARC9.LoadAttachment(ATT, "cod2019_bruenmk9_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Bruen 18.0\" Para"
ATT.CompactName = "Bruen 18.0"
ATT.Description = [[Short, compact barrel sacrifices accuracy and range for speed and agility. Good for clearing out tight spaces.]]
ATT.Free = false

ATT.Icon = Material("entities/attachs/lm/bruenn/cod2019_lm_bruenn_barshort.png", "mips smooth")

ATT.Model = "models/weapons/cod2019/attachs/weapons/bruenmk9/attachment_vm_lm_mkilo3_barshort.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_bruenmk9_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}
ATT.ModelOffset = Vector(0, 0, 0)

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-3.7, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.DeployTimeMult = 0.89
	ATT.RangeMaxMult = 0.95
	ATT.RangeMinMult = 0.95
	ATT.SpreadMult = 1.2


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-2, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_bruenmk9_barrel_short")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Skeleton Stock"
ATT.CompactName = "Skeleton"
ATT.Description = [[Ultralight stock speeds up weapon handling and movement at the expense of aiming stability.]]
ATT.Icon = Material("entities/attachs/lm/bruenn/cod2019_lm_bruenn_stockl.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/bruenmk9/attachment_vm_lm_mkilo3_stockl.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_bruenmk9_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.97
	ATT.SprintToFireTimeMult = 0.88
	ATT.DeployTimeMult = 0.9
	ATT.RecoilMult = 1.15


ARC9.LoadAttachment(ATT, "cod2019_bruenmk9_stock_vlight")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "60 Round Mags"
ATT.CompactName = "60-Round"
ATT.Description = [[Conversion kit to use 60 round 5.56 NATO magazines for increased stopping power. Slightly lower cycle rate to help control recoil.]]
ATT.Icon = Material("entities/attachs/lm/bruenn/cod2019_lm_bruenn_smags.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_bruenmk9_mag"
ATT.ActivateElements = {"mag_none","mag_smag"}

-- ATT.Hook_TranslateAnimation = function(wep, anim)
    -- return anim .. "_smag"
-- end

ATT.Model = "models/weapons/cod2019/attachs/weapons/bruenmk9/attachment_vm_lm_mkilo3_smags.mdl"
ATT.BoneMerge = true

ATT.ReloadHideBoneTables = {
	[1] = {
		"j_xmags2"
	},
	[2] = {
		"j_xmags2",
		"j_xmags1",
		"j_follower",
		"j_smag_bullet01",
		"j_smag_bullet02",
		"j_smag_bullet03"
	}
}

ATT.ClipSizeAdd = -40
ATT.ReloadInSights = true

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.75
	ATT.SprintToFireTimeMult = 0.8


ARC9.LoadAttachment(ATT, "cod2019_bruenmk9_mag_60")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "200 Round Belt"
ATT.CompactName = "200R"
ATT.Description = [[Extended belts hold 200 rounds of 5.56 NATO ammunition, sacrificing mobility for maximum ammo capacity.]]
ATT.Icon = Material("entities/attachs/lm/bruenn/cod2019_lm_bruenn_xbelt.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_bruenmk9_mag"
ATT.ActivateElements = {"mag_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/bruenmk9/attachment_vm_lm_mkilo3_xbelt.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 100

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.2
	ATT.DeployTimeMult = 1.25
	ATT.ReloadTimeMult = 1.15


ARC9.LoadAttachment(ATT, "cod2019_bruenmk9_mag_200")
----------------------------------------------------------------------------------------
-- ATT = {}

-- ATT.PrintName = "Bipod"
-- ATT.CompactName = "Bipod"
-- ATT.Description = [[Deploys the bipod for better recoil and accuracy.]]

-- ATT.Icon = Material("entities/attachs/lm/bruenn/cod2019_lm_bruenn_bipod.png", "mips smooth")

-- ATT.SortOrder = 0
-- ATT.Category = "cod2019_bruenmk9_bipod"
-- ATT.MenuCategory = "ARC9 - MW2019 Attachments"

-- ATT.Model = "models/weapons/cod2019/attachs/weapons/bruenmk9/attachment_vm_lm_mkilo3_bipod.mdl"
-- ATT.BoneMerge = true
-- ATT.ActivateElements = {"bipod_none"}

-- ATT.Bipod = true

-- ATT.BipodPos = Vector(-1.5, -4, 1)
-- ATT.BipodAng = Angle(0, 0, 0)

-- if !warzonestats then -- Regular Stats
	-- ATT.AimDownSightsTimeAdd = 0.19
	-- ATT.VisualRecoilMult = 0.8
	-- ATT.RecoilMult = 0.8
	-- ATT.SpeedMult = 0.96
	-- ATT.SpeedMultSights = 0.84
	-- ATT.SpreadBipod = -0.05
-- else -- Warzone Stats
	-- ATT.RecoilMultCrouch = 0.85
	-- ATT.VisualRecoilMultCrouch = 0.85
-- end

-- ATT.Ignore = true

-- ARC9.LoadAttachment(ATT, "cod2019_bruenmk9_grip_bipod")

/////////////////////////// --  FiNN LMG
ATT = {} -- Base Barrel, Adverse

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Factory Adverse"
ATT.CompactName = "Factory Adverse"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_barrel.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_barrel"
ATT.ActivateElements = {"ziptie"}

ATT.Overheat = true
ATT.HeatCapacity = 45
ATT.HeatDissipation = 22.5
ATT.HeatDelayTime = 0.25
ATT.HeatPerShot = 1
ATT.HeatLockout = false
ATT.MalfunctionWait = 0.25

 -- Regular Stats
	ATT.RPMAdd = 304
	ATT.DamageMinMult = 0.67
	ATT.DamageMaxMult = 0.725


ARC9.LoadAttachment(ATT, "cod2019_finn_barrel_default_adv")
---------------------------------------------------------------------------------------- BARRELS
ATT = {} -- Long Barrel

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK LongShot Advantage"
ATT.CompactName = "LongShot"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_barlong.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_barlong.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
	AttPosMods = {
		[1] = { -- Muzzle
			Pos = Vector(3.1, 0, 0),
		},
		[3] = { -- Laser
			Pos = Vector(5.7, -0.03, -0.1),
		}
	}
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.13
	ATT.DeployTimeMult = 1.16
	ATT.RangeMaxMult = 1.15
	ATT.DamageMinMult = 1.06


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_finn_barrel_long")
-----------------------------------
ATT = {} -- Long Barrel Adverse

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK LongShot Adverse"
ATT.CompactName = "LongShot <A>"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_barlong.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_barlong.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none", "ziptie"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["ziptie"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
	AttPosMods = {
		[1] = { -- Muzzle
			Pos = Vector(3.1, 0, 0),
		},
		[3] = { -- Laser
			Pos = Vector(5.7, -0.03, -0.1),
		}
	}
}

ATT.Overheat = true
ATT.HeatCapacity = 45
ATT.HeatDissipation = 22.5
ATT.HeatDelayTime = 0.25
ATT.HeatPerShot = 1
ATT.HeatLockout = false
ATT.MalfunctionWait = 0.25

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.13
	ATT.DeployTimeMult = 1.16
	ATT.RangeMaxMult = 1.15
	ATT.DamageMinMult = 0.75
	ATT.RPMAdd = 263


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end
ATT.DamageMaxMult = 0.73

ARC9.LoadAttachment(ATT, "cod2019_finn_barrel_long_adv")
----------------------------------------------------------------------------------------
ATT = {} -- Light Barrel

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FTAC VC-8 Harrier"
ATT.CompactName = "Harrier"
ATT.Description = [[Ultra Light Forge Tac barrel with a milled aluminium shroud and large bore reduces weight for improved handling at the cost of muzzle velocity.]]
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_barlight.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_barlight.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
	AttPosMods = {
		[1] = { -- Muzzle
			Pos = Vector(-2, 0, 0),
		},
		[3] = { -- Laser
			Pos = Vector(-1.6, 0.79, -0.1),
		}
	}
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.DeployTimeMult = 0.89
	ATT.DamageMaxMult = 0.95
	ATT.RangeMaxMult = 0.95
	ATT.RangeMinMult = 0.95
	ATT.SpreadMult = 1.2


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-1, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_finn_barrel_light")
-----------------------------------
ATT = {} -- Light Barrel Adverse

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FTAC VC-8 Harrier Adverse"
ATT.CompactName = "Harrier Adverse"
ATT.Description = [[Ultra Light Forge Tac barrel with a milled aluminium shroud and large bore reduces weight for improved handling at the cost of muzzle velocity.]]
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_barlight.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_barlight.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none", "ziptie"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["ziptie"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
	AttPosMods = {
		[1] = { -- Muzzle
			Pos = Vector(-2, 0, 0),
		},
		[3] = { -- Laser
			Pos = Vector(-1.6, 0.79, -0.1),
		}
	}
}

ATT.Overheat = true
ATT.HeatCapacity = 45
ATT.HeatDissipation = 22.5
ATT.HeatDelayTime = 0.25
ATT.HeatPerShot = 1
ATT.HeatLockout = false
ATT.MalfunctionWait = 0.25

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.DeployTimeMult = 0.88
	ATT.RangeMaxMult = 0.95
	ATT.DamageMaxMult = 0.69
	ATT.RangeMinMult = 0.95
	ATT.SpreadMult = 1.20
	ATT.RPMAdd = 348


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-1, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-1, 0, 0) end
ATT.DamageMinMult = 0.61

ARC9.LoadAttachment(ATT, "cod2019_finn_barrel_light_adv")
----------------------------------------------------------------------------------------
ATT = {} -- Heavy Barrel

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Pro Twist"
ATT.CompactName = "Twist"
ATT.Description = [[Aluminum alloy shroud and chrome-moly polygonal rifled barrel perfectly balance range with mobility.]]
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_barhvy.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_barhvy.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [3] = { -- Laser
            Pos = Vector(0, 0.64, -0.1),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.12
	ATT.RecoilUpMult = 0.85
	ATT.RecoilMult = 0.78


ARC9.LoadAttachment(ATT, "cod2019_finn_heavy")
-----------------------------------
ATT = {} -- Heavy Barrel Adverse

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Pro Twist Adverse"
ATT.CompactName = "Twist Adverse"
ATT.Description = [[XRKs polygonal rifled heavy duty barrel prevents a loss to range when set to Adverse fire mode. Allows for the max rate of fire without losing lethality at a distance.]]
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_barhvy.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_barhvy.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none", "ziptie"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["ziptie"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [3] = { -- Laser
            Pos = Vector(0, 0.64, -0.1),
        }
    }
}

ATT.Overheat = true
ATT.HeatCapacity = 45
ATT.HeatDissipation = 22.5
ATT.HeatDelayTime = 0.25
ATT.HeatPerShot = 1
ATT.HeatLockout = false
ATT.MalfunctionWait = 0.25

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.12
	ATT.RecoilUpMult = 0.85
	ATT.RecoilMult = 0.78
	ATT.RPMAdd = 236
ATT.DamageMaxMult = 0.73
ATT.DamageMinMult = 0.73

ARC9.LoadAttachment(ATT, "cod2019_finn_heavy_adv")
---------------------------------------------------------------------------------------- STOCKS
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK M309 Forward Assault"
ATT.CompactName = "M309"
ATT.Description = [[Stock designed for agility while aiming down sights.]]
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_stockl.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_stockl.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.RecoilUpMult = 1.05
	ATT.RecoilSideMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_finn_stock_light")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Citadel"
ATT.CompactName = "Citadel"
ATT.Description = [[Heavy duty stock keeps your aim steady for precision shots.]]
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_stockh.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_stockh.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.14
	ATT.DeployTimeMult = 1.09
	ATT.RecoilUpMult = 0.85
	ATT.RecoilSideMult = 0.85


ARC9.LoadAttachment(ATT, "cod2019_finn_stock_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK ChainSAW"
ATT.CompactName = "ChainSAW"
ATT.Description = [[Combination handled grips allow for highly maneuverable assaults. For operators who care less about where their shot lands and more about getting rounds down range fast.]]
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_stocksaw.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_stock"
ATT.ActivateElements = {"stock_none","pistol_grip_none","stock_saw"}

-- ATT.Hook_TranslateAnimation = function(wep, anim)
    -- return anim .. "_saw"
-- end

ATT.ActivePos = Vector(0, -3, -4)
ATT.ActiveAng = Angle(0, 0, -7)

ATT.MovingPos = Vector(-0.5, -1.5, -1)
ATT.MovingAng = Angle(0, 0, -7)

ATT.SprintPos = Vector(0, 0, -2)
ATT.SprintAng = Angle(0, 0, -7)

ATT.CrouchPos = Vector(-0.5, -1, -1)
ATT.CrouchAng = Angle(0, 0, -5)

ATT.WorldModelOffset = {
    Pos = Vector(-12, 6, -7.5),
    Ang = Angle(-5, 0, 180),
    Scale = 1
}

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_stocksaw.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	ATT.VisualRecoilPunch = 2
	ATT.VisualRecoilUp = 1
	ATT.SpreadMultShooting = 0 
	--ATT.RecoilModifierCap = 0
	ATT.HasSights = false


ARC9.LoadAttachment(ATT, "cod2019_finn_stock_saw")
--------------------------------------------------------------------------------------- MAGAZINES
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "5.56 NATO 100-Round Belts"
ATT.CompactName = "5.56 100R"
ATT.Description = [[Longer belts hold 100 rounds of 5.56 NATO ammunition with a slight weight increase.]]
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_xmags.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_finn_mag"
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_xmags.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 25

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.15
	ATT.ReloadTimeMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_finn_mag_556_100")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "5.56 CT 75-Round Belts"
ATT.CompactName = "5.56 CT 75R"
ATT.Description = [["Lightweight 5.56 Cased Telescoped ammunition allows for faster movement and improved handling at the cost of ballistic velocity."]]
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_magcalcust1.png", "mips smooth")
ATT.Free = false


ATT.SortOrder = 0
ATT.Category = "cod2019_finn_mag"
ATT.ActivateElements = {"mag_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_magcalcust1.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	ATT.DamageMaxMult = 0.9
	ATT.DamageMinMult = 0.86
	ATT.DeployTimeMult = 0.95
	ATT.ReloadTimeMult = 0.95
	ATT.RecoilMult = 0.85
	ATT.RecoilKickMult = 0.9


ATT.PPVehicleDamageMult = 0.87
ARC9.LoadAttachment(ATT, "cod2019_finn_mag_ct")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "5.56 CT 100-Round Belts"
ATT.CompactName = "5.56 CT 100R"
ATT.Description = [[Extended belts hold 100 rounds of 5.56 Cased Telescoped ammunition providing additional lower-range ammunition at a reduced weight.]]
ATT.Icon = Material("entities/attachs/lm/finn/cod2019_lm_finn_magcalcust2.png", "mips smooth")
ATT.Free = false


ATT.SortOrder = 1
ATT.Category = "cod2019_finn_mag"
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/finn/attachment_vm_lm_sierrax_magcalcust2.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 25

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.15
	ATT.DamageMaxMult = 0.9
	ATT.DamageMinMult = 0.86
	ATT.RecoilMult = 0.85
	ATT.RecoilKickMult = 0.9
	ATT.ReloadTimeMult = 1.05


ATT.PPVehicleDamageMult = 0.87
ARC9.LoadAttachment(ATT, "cod2019_finn_mag_ct_100")

/////////////////////////// --  RAAL MG
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "RAAL Monocore"
ATT.CompactName = "Monocore"
ATT.Description = [[Monolithic core provides superior sound suppression and increased range. Moderate weight increase affects agility.]]

ATT.SortOrder = 1
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_suppressor.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_suppressor.mdl"
ATT.BoneMerge = false

ATT.Category = {"cod2019_raal_muzzle"}
ATT.ActivateElements = {"muzzle_none"}

ATT.Silencer = true
ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.CustomPros = { 
	[ARC9:GetPhrase("mw19_muzzle_stat_sound")] = ""
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.SprintToFireTimeMult = 1.1
	ATT.DeployTimeMult = 1.15
	ATT.RangeMaxMult = 1.1
	ATT.RecoilUpMult = 0.85
	ATT.RecoilSideMult = 0.85


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_raal_muzzle_mono")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "32.0\" RAAL Line Breaker"
ATT.CompactName = "32.0\""
ATT.Description = [[This formidable 32.0" barrel greatly increases muzzle velocity and extends range.]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_barlong.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_barlong.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_raal_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(4.5, 0, 0),
            Ang = Angle(0,0,0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.15
	ATT.DeployTimeMult = 1.2
	ATT.RangeMaxMult = 1.13
	ATT.SpreadMult = 0.85
	ATT.RecoilMult = 0.8


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_raal_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "26.0\" RAAL ArcForge"
ATT.CompactName = "26.0\""
ATT.Description = [[This formidable 32.0" barrel greatly increases muzzle velocity and extends range.]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_barhvy.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_barhvy.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_raal_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.11
	ATT.RecoilUpMult = 0.9
	ATT.RecoilSideMult = 0.9
	ATT.SpreadMult = 0.88


ARC9.LoadAttachment(ATT, "cod2019_raal_barrel_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "25.0\" RAAL Tri-fold Lite"
ATT.CompactName = "25.0\""
ATT.Description = [[25.0 inch Barrel with aluminum shell, titanium core, and chrome-moly lined bore reduces weight and improves agility.]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_barlight.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_barlight.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_raal_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

-- ATT.Element = {
    -- AttPosMods = {
        -- [1] = { -- Muzzle
            -- Pos = Vector(0, 0, 0),
            -- Ang = Angle(0,0,0),
        -- }
    -- }
-- }

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.DeployTimeMult = 0.9
	ATT.RangeMaxMult = 0.85
	ATT.RangeMinMult = 0.85


ARC9.LoadAttachment(ATT, "cod2019_raal_barrel_light")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "50 Round Belts"
ATT.CompactName = "50 Round Belts"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_smag.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_raal_mag"
ATT.ActivateElements = {"mag_none","mag_smag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_smag.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = -50
ATT.CustomPros = {
	[ ARC9:GetPhrase("autostat.reloadtime") ] = "+15%"
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.DeployTimeMult = 0.86


ARC9.LoadAttachment(ATT, "cod2019_raal_mag_smag")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "150 Round Belts"
ATT.CompactName = "150 Round Belts"
ATT.Description = [[Longer belts hold 150 rounds of .338 Lapua Magnum ammunition with an additional weight increase.]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_xmags.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_raal_mag"
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_xmags.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 50

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.15
	ATT.DeployTimeMult = 1.2
	ATT.ReloadTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_raal_mag_xmag")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "PMC Grip"
ATT.CompactName = "PMC"
ATT.Description = [[Canted grip designed purely for controlling vertical recoil and preventing muzzle climb.]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_gripside02.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_gripside02.mdl"

ATT.SortOrder = 1
ATT.Category = "cod2019_grips_side"
ATT.Folder = ARC9:GetPhrase("mw19_folder_side")

ATT.LHIK_Priority = 10
ATT.LHIK = true

ATT.ModelOffset = Vector(0, 0, 0)
ATT.ModelAngleOffset = Angle(0, 0, 180)

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.RecoilMult = 0.9
	ATT.DeployTimeMult = 1.13


ARC9.LoadAttachment(ATT, "cod2019_raal_grip_side_pmc")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS Oblique"
ATT.CompactName = "FSS"
ATT.Description = [[Canted foregrip improves vertical recoil and provides a better stance for raising and lowering the weapon.]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_gripside03.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_gripside03.mdl"

ATT.SortOrder = 1
ATT.Category = "cod2019_grips_side"
ATT.Folder = ARC9:GetPhrase("mw19_folder_side")

ATT.LHIK_Priority = 10
ATT.LHIK = true

ATT.ModelOffset = Vector(0, 0, 0)
ATT.ModelAngleOffset = Angle(0, 0, 180)

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.95
	ATT.DeployTimeMult = 0.95


ARC9.LoadAttachment(ATT, "cod2019_raal_grip_side_fss")
-------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FTAC Sandpiper Pro"
ATT.CompactName = "Sandpiper"
ATT.Description = [[Stock designed for agility while aiming down sights.]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_stockl.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_stockl.mdl"

ATT.SortOrder = 0
ATT.AutoStats = true
ATT.Category = "cod2019_raal_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.85
	ATT.RecoilUpMult = 1.1
	ATT.RecoilSideMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_stock_raal_light")
-------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Folded Stock"
ATT.CompactName = "Folded"
ATT.Description = [[The ultimate run and gun modification when agility is more important than precision. Folding the stock greatly increases movement.]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_stockno.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_stockno.mdl"

ATT.SortOrder = 0
ATT.AutoStats = true
ATT.Category = "cod2019_raal_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.75
	ATT.SprintToFireTimeMult = 0.75
	ATT.DeployTimeMult = 0.75
	ATT.RecoilUpMult = 1.3
	ATT.RecoilSideMult = 1.3


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(3, -1.5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(3, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_raal_stock_none")
-------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FTAC Elevate"
ATT.CompactName = "Elevate"
ATT.Description = [[Multiple degrees of adjustability allow fine-tuned customization, ensuring you get on target as fast as possible.]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_stocks.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_stocks.mdl"

ATT.SortOrder = 0
ATT.AutoStats = true
ATT.Category = "cod2019_raal_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.14
	ATT.DeployTimeMult = 1.09
	ATT.RecoilUpMult = 0.85
	ATT.RecoilSideMult = 0.85


ARC9.LoadAttachment(ATT, "cod2019_stock_raal_medium")
-------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS Resistor"
ATT.CompactName = [[Resistor]]
ATT.Description = [[Stock designed for agility while aiming down sights.]]
ATT.Icon = Material("entities/attachs/lm/raal/cod2019_lm_raal_stockh.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 5.3
ATT.AutoStats = true
ATT.Category = "cod2019_stocks"

ATT.Model = "models/weapons/cod2019/attachs/weapons/raal/attachment_vm_lm_slima_stockh.mdl"
ATT.Scale = 1
ATT.ModelOffset = Vector(0, 0, 0)

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.85
	ATT.RecoilMult = 1.11
	ATT.DeployTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_stock_raal_heavy")
