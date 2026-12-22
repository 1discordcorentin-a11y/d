-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/common/attachments_bulk/mw19_weapon_assaultrifles.lua
local ATT = {}
//////////////////////////////////////////////// -- Assault Rifle Attachments
//////////////////////////////////////////////// -- Kilo 141
/////////////////////////// -- Barrel
/////////////// -- cod2019_kilo141_barrel_long
ATT = {}

ATT.PrintName = "Singuard Arms 19.8\" Prowler"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/kilo141/cod2019_ar_kilo141_long_barrel.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false
ATT.InstallSound = "weapons/prowler.ogg"

ATT.SortOrder = 2
ATT.Category = "cod2019_kilo141_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","barrel_long"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/kilo141/attachment_vm_ar_kilo433_long_barrel.mdl"
ATT.BoneMerge = false

ATT.MuzzleDevice_Priority = 2
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(3.4, 0, 0),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.07
	ATT.DeployTimeMult = 1.08
	ATT.RecoilMult = 0.97
	ATT.RangeMaxMult = 1.06


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_kilo141_barrel_long")

/////////////// -- cod2019_kilo141_barrel_short
ATT = {}

ATT.PrintName = "Singuard Arms 16.6\" SOCOM"
ATT.CompactName = "SOCOM"
ATT.Description = "Titanium-cobalt alloy barrel with guard extension improves muzzle velocity and range. Moderate weight increase stabilizes shots but slows handling."
ATT.Icon = Material("entities/attachs/ar/kilo141/cod2019_ar_kilo141_barshort.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_kilo141_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/kilo141/attachment_vm_ar_kilo433_barshort.mdl"
ATT.BoneMerge = false

ATT.MuzzleDevice_Priority = 2
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(1.3, 0, 0),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.DeployTimeMult = 1.05
	ATT.SpreadMult = 0.92
	ATT.RangeMaxMult = 1.05


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1, 1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_kilo141_barrel_short")

/////////////// -- cod2019_kilo141_barrel_supp
ATT = {}

ATT.PrintName = "Singuard Arms Whisper"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/kilo141/cod2019_ar_kilo141_barsil.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 3
ATT.Category = "cod2019_kilo141_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","barrel_suppressed"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/kilo141/attachment_vm_ar_kilo433_barsil.mdl"
ATT.BoneMerge = false

ATT.Silencer = true
ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.CustomPros = { 
	[ARC9:GetPhrase("mw19_muzzle_stat_sound")] = ""
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.95
	ATT.DeployTimeMult = 0.95
	ATT.RecoilMult = 1.05
	ATT.RangeMaxMult = 0.93


ARC9.LoadAttachment(ATT, "cod2019_kilo141_barrel_supp")

/////////////////////////// -- Stock
/////////////// -- cod2019_kilo141_stock_heavy
ATT = {}

ATT.PrintName = "Singuard Arms Sniper Pro"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/kilo141/cod2019_ar_kilo141_stock_heavy.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_kilo141_stock"
ATT.ActivateElements = {"stock_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/kilo141/attachment_vm_ar_kilo433_stock_heavy.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	ATT.RecoilUpMult = 0.92
	ATT.RecoilRandomSideMult = 1.08


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-1, 1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_kilo141_stock_heavy")

/////////////// -- cod2019_kilo141_stock_medium
ATT = {}

ATT.PrintName = "FSS Close Quarters Stock"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/kilo141/cod2019_ar_kilo141_stock_v2.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_kilo141_stock"
ATT.ActivateElements = {"stock_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/kilo141/attachment_vm_ar_kilo433_stock_v2.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.RecoilMult = 1.13
	ATT.DeployTimeMult = 0.92


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1.5, -1.5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1.5, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_kilo141_stock_medium")

/////////////////////////// -- Magazine
/////////////// -- cod2019_kilo141_mag_drum
ATT = {}

ATT.PrintName = "100R Drum"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/kilo141/cod2019_ar_kilo141_drum_mag.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_kilo141_mag"
ATT.ActivateElements = {"mag_none","mag_drum"}

ATT.ExcludeElements = {"m203", "shotgun"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/kilo141/attachment_vm_ar_kilo433_drum_mag.mdl"
ATT.BoneMerge = true


local bulletbones = {
    [1] = "j_drum_bullet1",
    [2] = "j_drum_bullet2",
	[3] = "j_drum_bullet3",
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

ATT.ClipSizeAdd = 70

ATT.CustomCons = {
	[ ARC9:GetPhrase("autostat.reloadtime") ] = "-15%"
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.15
	ATT.SprintToFireTimeMult = 1.15
	ATT.DeployTimeMult = 1.2


ARC9.LoadAttachment(ATT, "cod2019_kilo141_mag_drum")

//////////////////////////////////////////////// -- FAL
/////////////////////////// -- Barrels
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Marksman"
ATT.CompactName = "XRK Marksman"
ATT.Description = [[Hammer forged precision barrel increases muzzle velocity and extends range. Additional weight stabilize shots but hinders mobility.]]
ATT.Icon = Material("entities/attachs/ar/fal/cod2019_ar_fal_barlong.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_fal_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/fal/attachment_vm_ar_falima_barlong.mdl"
ATT.BoneMerge = false

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(0,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- slot of the weapon's attachment
            Pos = Vector(1.5, 0, 0),
            Ang = Angle(0,0,0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.09
	ATT.RangeMaxMult = 1.05


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1.5, 1.5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1.5, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_fal_barrel_long")
-------------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "18.0\" Ultralight"
ATT.CompactName = "Ultralight"
ATT.Description = [[Custom dimpled large bore barrel reduces weight for improved handling at the cost of muzzle velocity.]]
ATT.Icon = Material("entities/attachs/ar/fal/cod2019_ar_fal_barlong2.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_fal_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/fal/attachment_vm_ar_falima_barlong2.mdl"
ATT.BoneMerge = false

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- slot of the weapon's attachment
            Pos = Vector(1.5, 0, 0),
            Ang = Angle(0,0,0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.91
	ATT.RangeMaxMult = 0.95


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1.5, 1.5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1.5, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_fal_barrel_light")
-------------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "13.0\" OSW Para"
ATT.CompactName = "13.0\" OSW Para"
ATT.Description = [[Compact medium contoured barrel improves speed and agility with a minor decrease to muzzle velocity and accuracy.]]
ATT.Icon = Material("entities/attachs/ar/fal/cod2019_ar_fal_barsmg.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_fal_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/fal/attachment_vm_ar_falima_barsmg.mdl"
ATT.BoneMerge = false

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2



ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(0,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- slot of the weapon's attachment
            Pos = Vector(-2.3, 0, 0),
            Ang = Angle(0,0,0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.DeployTimeMult = 0.95
	ATT.RangeMaxMult = 0.92


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-2, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_fal_barrel_short")

/////////////////////////// -- Receiver
/////////////// -- cod2019_fal_body_v2
ATT = {}

ATT.PrintName = "Smooth Dominator"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/fal/cod2019_ar_fal_reciever_v2.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = true

ATT.SortOrder = 1
ATT.Category = "cod2019_fal_receiver"
ATT.ActivateElements = {"body_none","body_custom","foregrip_none","sight_adapter_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/fal/attachment_vm_ar_falima_reciever_v2.mdl"
ATT.BoneMerge = true

ATT.Element = {
    AttPosMods = {
        [3] = { -- Muzzle
            Pos = Vector(-1, -0.35, -0.93),
        },
        [6] = { -- Underbarrel
            Pos = Vector(-2, 0, 0),
        },
    }
}

 -- Regular Stats
	


ARC9.LoadAttachment(ATT, "cod2019_fal_body_v2")

/////////////////////////// -- Stock
/////////////// -- cod2019_fal_stock_v2
ATT = {}

ATT.PrintName = "Smooth Dominator"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/fal/cod2019_ar_fal_stock_v2.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = {"cod2019_fal_stock"}
ATT.ActivateElements = {"stock_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/fal/attachment_vm_ar_falima_stock_v2.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	


ARC9.LoadAttachment(ATT, "cod2019_fal_stock_v2")
-------------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "Factory 18\" Aluminum Stock"
ATT.CompactName = "Factory 18\""
ATT.Description = "Lightweight aluminum stock keeps you agile while aiming down sights."
ATT.Icon = Material("entities/attachs/ar/fal/cod2019_ar_fal_stockl.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = {"cod2019_fal_stock"}
ATT.ActivateElements = {"stock_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/fal/attachment_vm_ar_falima_stockl.mdl"
ATT.BoneMerge = true

 -- Regular Stats
   ATT.AimDownSightsTimeMult = 0.94
   ATT.DeployTimeMult = 0.94
   ATT.RecoilUpMult = 1.04
   ATT.RecoilSideMult = 1.04


ARC9.LoadAttachment(ATT, "cod2019_fal_stock_light")
-------------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "24-Round Mags"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/fal/cod2019_ar_fal_mmags.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_fal_mag"
ATT.ActivateElements = {"mag_none","mag_mmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/fal/attachment_vm_ar_falima_mmags.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 4

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.ReloadTimeMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_fal_mag_24")
-------------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "30-Round Mags"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/fal/cod2019_ar_fal_xmags.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_fal_mag"
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/fal/attachment_vm_ar_falima_xmags.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 10

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.05
	ATT.ReloadTimeMult = 1.13


ARC9.LoadAttachment(ATT, "cod2019_fal_mag_30")

//////////////////////////////////////////////// -- M4A1
/////////////////////////// -- Barrel
/////////////// -- cod2019_m4a1_barrel_short
ATT = {}

ATT.PrintName = "FSS 11.5\" Commando"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_barshort.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_m4_barrel"
ATT.ActivateElements = {"barrel_none","sight_front_none","muzzle_none","barrel_custom"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/attachment_vm_ar_mike4_shortbarrel.mdl"
ATT.BoneMerge = false

ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["carry_handle"] then
        model:SetBodygroup(2,0)
	elseif swep:GetElements()["sight_front_folded"] then
	model:SetBodygroup(2,1)
    end
	
    if swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,2)
    end

    if swep:GetElements()["muzzle_none2"] then
        model:SetBodygroup(1,1)
    end

    if swep:GetElements()["grip_angled"] then 
     model:SetPoseParameter("gripstyle", 1)
    elseif swep:GetElements()["grip"] then 
     model:SetPoseParameter("gripstyle", 2)
	 else
	 model:SetPoseParameter("gripstyle", 0)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-2.7, 0, 0),
        },
        [3] = { -- Laser
            Pos = Vector(2, 0, -0.1),
            Ang = Angle(0,0,180),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.83
	ATT.DeployTimeMult = 0.85
	ATT.RangeMaxMult = 0.9
	ATT.RangeMinMult = 0.9
	ATT.RecoilMult = 1.1


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-2, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m4a1_barrel_short")

/////////////// -- cod2019_m4a1_barrel_mid
ATT = {}

ATT.PrintName = "Stock M16 Grenadier"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_barmid.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_m4_barrel"
ATT.ActivateElements = {"barrel_none","sight_front_none","muzzle_none","barrel_m16","barrel_custom"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/attachment_vm_ar_mike4_mike203barrel.mdl"
ATT.BoneMerge = false
ATT.LHIK = true
ATT.LHIK_Priority = 10

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["carry_handle"] then
        model:SetBodygroup(2,0)
	elseif swep:GetElements()["sight_front_folded"] then
	model:SetBodygroup(2,1)
    end
    if swep:GetElements()["muzzle_none2"] then
        model:SetBodygroup(1,1)
    end
    -- if swep:GetElements()["sight_front_folded"] then
        -- model:SetBodygroup(2,1)
    -- end
    if swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,2)
    end
	
    if swep:GetElements()["grip_angled"] then 
     model:SetPoseParameter("gripstyle", 1)
    elseif swep:GetElements()["grip"] then 
     model:SetPoseParameter("gripstyle", 2)
	 else
	 model:SetPoseParameter("gripstyle", 0)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(7.7, 0, 0),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.07
	ATT.DeployTimeMult = 1.1
	ATT.RangeMaxMult = 1.1
	ATT.RangeMinMult = 1.1
	ATT.SpreadMult = 0.95


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(4, 4, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(4, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m4a1_barrel_mid")

/////////////// -- cod2019_m4a1_barrel_v3
ATT = {}

ATT.PrintName = "FSS 14.5\" Tac Lite"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_barrel_v03.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 3
ATT.Category = "cod2019_m4_barrel"
ATT.ActivateElements = {"barrel_none","sight_front_none","muzzle_none","barrel_custom"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/attachment_vm_ar_mike4_barrel_v3_alt.mdl"
ATT.BoneMerge = false
ATT.LHIK = false
ATT.LHIK_Priority = 10

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["carry_handle"] then
        model:SetBodygroup(1,0)
	elseif swep:GetElements()["sight_front_folded"] then
	model:SetBodygroup(1,1)
    end
	
    if swep:GetElements()["optic_scope"] then
        model:SetBodygroup(1,2)
    end

    if swep:GetElements()["muzzle_none2"] then
        model:SetBodygroup(2,1)
    end
end

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.93
	ATT.RecoilMult = 1.05
	ATT.SpreadMult = 0.95


ARC9.LoadAttachment(ATT, "cod2019_m4a1_barrel_v3")

/////////////// -- cod2019_m4a1_barrel_v4
ATT = {}

ATT.PrintName = "14.5\" Carbine Shroud"
ATT.CompactName = "Carbine Shroud"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_barrel_v04.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 3
ATT.Category = "cod2019_m4_barrel"
ATT.ActivateElements = {"barrel_none","sight_front_none","muzzle_none","barrel_custom"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/att_vm_p01_ar_mike4_barhvyshort_v0.mdl"
ATT.ModelOffset = Vector(-0.02, 0, 1.15)
ATT.BoneMerge = false
ATT.LHIK = true
ATT.LHIK_Priority = 10

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["carry_handle"] then
        model:SetBodygroup(2,0)
	elseif swep:GetElements()["sight_front_folded"] then
	model:SetBodygroup(2,1)
    end
    if swep:GetElements()["muzzle_none2"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,1)
    end
    if swep:GetElements()["grip"] or swep:GetElements()["grip_angled"] then
        model:SetBodygroup(3,1)
    end
	
    if swep:GetElements()["grip_angled"] then 
     model:SetPoseParameter("gripstyle", 1)
    elseif swep:GetElements()["grip"] then 
     model:SetPoseParameter("gripstyle", 2)
	 else
	 model:SetPoseParameter("gripstyle", 0)
    end
end

 -- Regular Stats



ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(2.2, 0, -0.025),
        },
        [6] = { -- Grips
            Pos = Vector(-2.5, 0, -0.6),
        },
        [3] = { -- Lasers
            Pos = Vector(4.5, 0.85, -1.35),
            Ang = Angle(0, 0, -90),
        },
    }
}

ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1, 1.5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m4a1_barrel_v4")
/////////////// -- cod2019_m4a1_barrel_v4
ATT = {}

ATT.PrintName = "Corvus Custom Marksman"
ATT.CompactName = "Corvus Marksman"
ATT.Description = "Custom 19 inch M16A4 style barrel increases muzzle velocity and extends range. Additional weight stabilizes shots, but hinders mobility."
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_barcust.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 3
ATT.Category = "cod2019_m4_barrel"
ATT.ActivateElements = {"barrel_none","sight_front_none","muzzle_none","barrel_custom"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/attachment_vm_ar_mike4_custombarrel.mdl"
ATT.BoneMerge = false

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["carry_handle"] then
        model:SetBodygroup(2,0)
	elseif swep:GetElements()["sight_front_folded"] then
	model:SetBodygroup(2,1)
    end
    if swep:GetElements()["muzzle_none2"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,1)
    end
    if swep:GetElements()["grip"] or swep:GetElements()["grip_angled"] then
        model:SetBodygroup(3,1)
    end
    if swep:GetElements()["laser"] then
        model:SetBodygroup(4,1)
    end
end

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.08
	ATT.DeployTimeMult = 1.06
	ATT.RangeMaxMult = 1.1


ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(6.5, 0, 0),
        },
        [6] = { -- Grips
            Pos = Vector(-3, 0, -0.15),
        },
    }
}

ATT.CustomizePosHook = function(wep, vec) return vec + Vector(4, 4, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(4, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m4a1_barrel_sniper")

/////////////// -- cod2019_m4a1_barrel_sil
ATT = {}

ATT.PrintName = "FSS 12.4\" Predator"
ATT.Description = "Integral suppressor with lightweight aluminum baffles keep the weapon silent and agile, but reduce the muzzle velocity."
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_barsil.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 3
ATT.Category = "cod2019_m4_barrel"
ATT.ActivateElements = {"barrel_none","sight_front_none","muzzle_none","barrel_custom","barrel_sil"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/attachment_vm_ar_mike4_barsil.mdl"
ATT.BoneMerge = false

ATT.Silencer = true
ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["carry_handle"] then
       model:SetBodygroup(1,0)
	elseif swep:GetElements()["sight_front_folded"] then
	model:SetBodygroup(1,1)
    end
	
    if swep:GetElements()["optic_scope"] then
        model:SetBodygroup(1,2)
    end

    if swep:GetElements()["muzzle_none2"] then
        model:SetBodygroup(2,1)
    end
end

ATT.CustomPros = { 
	[ARC9:GetPhrase("mw19_muzzle_stat_sound")] = ""
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.RangeMaxMult = 1.04
	ATT.RecoilKickMult = 1.05
	ATT.SpreadMult = 0.95
	ATT.SpreadMultRecoil = 0.85


ARC9.LoadAttachment(ATT, "cod2019_m4a1_barrel_sil")

/////////////////////////// -- Magazines
/////////////// -- cod2019_m4_mag_9mm
ATT = {}

ATT.PrintName = "9mm Para 32-Round Mags"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_calsmg.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 3
ATT.Category = "cod2019_m4_mag"
ATT.ActivateElements = {"mag_none","mag_calsmg"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/attachment_vm_ar_mike4_calsmg.mdl"
ATT.BoneMerge = true



-- Outside
ATT.LayerSound = "layer_AR.Outside"
ATT.DistanceSound = "distant_SMG.Outside"
-- Inside
ATT.LayerSoundIndoor = "layer_AR.Inside"
ATT.DistanceSoundIndoor = "distant_SMG.Inside"

local bulletbones = {
    [4] = "j_b_015",
    [3] = "j_b_014",
    [2] = "j_b_016",
    [1] = "j_b_017"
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

ATT.ClipSizeAdd = 2
ATT.Ammo = "smg1"

 -- Regular Stats
	ATT.DamageMaxMult = 0.875
	ATT.DamageMinMult = 0.68
	ATT.DeployTimeMult = 0.9
	ATT.RangeMaxMult = 0.6
	ATT.RangeMinMult = 0.6
	ATT.RPMMult = 1.25
ATT.PenetrationMult = 0.6

ATT.PPVehicleDamageMult = 0.46
ARC9.LoadAttachment(ATT, "cod2019_m4_mag_9mm")

/////////////// -- cod2019_m4_mag_alt
ATT = {}

ATT.PrintName = "Kilo 141 Magazine"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/famas/cod2019_ar_famas_xmags.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = true

ATT.SortOrder = 100
ATT.Category = {"cod2019_m4_mag","cod2019_famas_mag"}
ATT.ActivateElements = {"mag_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/attachment_vm_ar_kilo433_mag_mike4.mdl"
ATT.BoneMerge = true

ARC9.LoadAttachment(ATT, "cod2019_m4_mag_alt")
/////////////// -- cod2019_m4_mag_sniper
ATT = {}

ATT.PrintName = ".458 SOCOM 10-Round Mags"
ATT.Description = ".458 10-Rnd"
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_mag_v5.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 4
ATT.Category = "cod2019_m4_mag"
ATT.ActivateElements = {"mag_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/attachment_vm_ar_mike4_mag_v5.mdl"
ATT.BoneMerge = true


-- Non-Silenced Outside
ATT.DistantShootSound = "Distant_BR1.Outside"
-- Inside
ATT.DistantShootSoundIndoor = "Distant_Shotgun.Inside"
---------------------------------------------------
-- Silenced Outside
ATT.DistantShootSoundSilenced = "Distant_DMR_Sup.Outside"
-- Inside
ATT.DistantShootSoundSilencedIndoor = "Distant_DMR_Sup.Inside"
---------------------------------------------------

ATT.ClipSizeAdd = -20

 -- Regular Stats
	ATT.Firemodes = {
		{
			Mode = 1,
			PoseParam = 1,
		},
	}
	ATT.DamageMaxMult = 2.03
	ATT.DamageMinMult = 2.04
	ATT.RangeMaxMult = 1.47
	ATT.RecoilUpMult = 1.5
	ATT.RecoilSideMult = 1.5
	ATT.RPM = 368
ATT.PenetrationMult = 1.5

ATT.PPVehicleDamageMult = 1.39
ARC9.LoadAttachment(ATT, "cod2019_m4_mag_sniper")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "M-16 Stock"
ATT.CompactName = "M-16"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_stockcust.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/attachment_vm_ar_mike4_customstock.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_m4_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.07
	ATT.DeployTimeMult = 1.07
	ATT.RecoilMult = 0.92


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-1, 0, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m4_stock_m16")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "No Stock"
ATT.CompactName = "N/A"
ATT.Description = [[The ultimate run and gun modification when agility is more important than precision. Removing the stock greatly increases movement.]]
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_stockno.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/stocks/attachment_vm_ar_mike4_stockno.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_m4_stock"
ATT.ActivateElements = {"stock_main"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.8
	ATT.DeployTimeMult = 0.8
	ATT.RecoilKickMult = 1.3
	ATT.RecoilUpMult = 1.05
	ATT.RecoilSideMult = 1.05


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(0, -4, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m4_stock_none")
---------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "Old Faithful"
ATT.CompactName = "Old Faithful"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_carryhandle.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = true

ATT.SortOrder = 3
ATT.Category = {"cod2019_m4_optic"}
ATT.ActivateElements = {"carry_handle"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/attachment_vm_ar_mike4_aliascus_carryhandle.mdl"
ATT.BoneMerge = true

-- ATT.Sights = {
    -- {
        -- Pos = Vector(0, 7.5, -1.5),
        -- Ang = Angle(0, 0, 0),
        -- Magnification = 1.15,
        -- ViewModelFOV = 54,
        -- IgnoreExtra = false,
		-- IsIronSight = true
    -- },
-- }

ARC9.LoadAttachment(ATT, "cod2019_m4_carryhandle")
----------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "Carry Handle"
ATT.CompactName = "Carry Handle"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/ar/m4/cod2019_ar_m4_carryhandle.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = true

ATT.SortOrder = 3
ATT.Category = {"cod2019_m4_optic"}
ATT.ActivateElements = {"carry_handle"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m4a1/att_vm_p01_ar_mike16_carryhandle.mdl"
ATT.BoneMerge = true

-- ATT.Sights = {
    -- {
        -- Pos = Vector(0, 8, -1.55),
        -- Ang = Angle(0, 0, 0),
        -- Magnification = 1.2,
        -- ViewModelFOV = 54,
        -- IgnoreExtra = false,
		-- IsIronSight = true
    -- },
-- }

ARC9.LoadAttachment(ATT, "cod2019_m4_carryhandle_v2")

//////////////////////////////////////////////// -- FR 5.56
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FR 24.4\" Sniper"
ATT.CompactName = "FR 24.4\" Sniper"
ATT.Description = [[Longer barrel increases muzzle velocity and extends range. Additional weight stabilizes grouping but hinders mobility.]]
ATT.Icon = Material("entities/attachs/ar/famas/cod2019_ar_famas_barrellong.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/famas/attachment_vm_ar_falpha_barrellong_alt.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_famas_barrel"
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
            Pos = Vector(3.3, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.SprintToFireTimeMult = 1.1
	ATT.DeployTimeMult = 1.1
	ATT.RecoilMult = 1.08
	ATT.RangeMaxMult = 1.08
	ATT.RangeMinMult = 1.08


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_famas_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FR 15.9\" Commando"
ATT.CompactName = "15.9\" Commando"
ATT.Description = [[Short, compact barrel sacrifices accuracy and range for speed and agility. Improves close range combat.]]
ATT.Icon = Material("entities/attachs/ar/famas/cod2019_ar_famas_barshort.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/famas/attachment_vm_ar_falpha_barshort.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_famas_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}
ATT.ModelOffset = Vector(0, 0, 0)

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
            Pos = Vector(-2.1, 0, 0),
            Icon_Offset = Vector(1.5, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.SprintToFireTimeMult = 0.9
	ATT.RecoilMult = 1.1
	ATT.RangeMaxMult = 0.95
	ATT.RangeMinMult = 0.95


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-1, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_famas_barrel_short")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FORGE TAC Ultralight"
ATT.CompactName = "Ultralight"
ATT.Description = [[Fluted barrel with a wider bore reduces weight for improved handling at the cost of muzzle velocity.]]
ATT.Icon = Material("entities/attachs/ar/famas/cod2019_ar_famas_barlong2.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/famas/attachment_vm_ar_falpha_barlong2.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_famas_barrel"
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
            -- Pos = Vector(0.2, 0, 0),
        -- },
    -- }
-- }

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.DeployTimeMult = 0.92
	ATT.RangeMaxMult = 0.91
	ATT.RangeMinMult = 0.91


ARC9.LoadAttachment(ATT, "cod2019_famas_barrel_light")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FR Ultralight Hollow"
ATT.CompactName = "Ultralight"
ATT.Description = [[Custom hollowed out stock with a lightweight recoil pad that keeps the shooter agile when aiming down sights.]]
ATT.Icon = Material("entities/attachs/ar/famas/cod2019_ar_famas_stock_light_v1.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/famas/attachment_vm_ar_falpha_stock_light.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_famas_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.RecoilSideMult = 0.95
	ATT.RecoilUpMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_famas_stock_light")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FORGE TAC Ballast Pack"
ATT.CompactName = "Ballast"
ATT.Description = [[Weighted packs provide stability while aiming.]]
ATT.Icon = Material("entities/attachs/ar/famas/cod2019_ar_famas_stock_tactical_v1.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/famas/attachment_vm_ar_falpha_stock_tactical.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_famas_stock"

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.RecoilMult = 0.9


ARC9.LoadAttachment(ATT, "cod2019_famas_stock_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS Tac-Wrap"
ATT.CompactName = "Tac-Wrap"
ATT.Description = [[Tactical comb add-on streamlined for close quarters combat. Gets you on target faster.]]
ATT.Icon = Material("entities/attachs/ar/famas/cod2019_ar_famas_stock_stable_v1.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/famas/attachment_vm_ar_falpha_stock_stable.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_famas_stock"

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.95
	ATT.DeployTimeMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_famas_stock_tactical")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FR Avancer Receiver"
ATT.CompactName = "Avancer"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/famas/cod2019_ar_famas_railcust.png", "mips smooth")
ATT.Free = true

ATT.Model = "models/weapons/cod2019/attachs/weapons/famas/attachment_vm_ar_falpha_railcust.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_famas_receiver"
ATT.ActivateElements = {"upper_none","bipod_none","railcust"}

ATT.ActivePos = Vector(-0.5, 0, 1)
ATT.ActiveAng = Angle(0, 0, 0)

ATT.SprintPos = Vector(1, 0, 0)
ATT.SprintAng = Angle(0, 0, 25)

-- ATT.Attachments = {
    -- {
        -- PrintName = ARC9:GetPhrase("mw19_category_optic"),
        -- Pos = Vector(-7, 0, -1.37),
        -- Ang = Angle(0, 0, 0),
        -- Icon_Offset = Vector(0, 0, 0),
        -- Category = "cod2019_optic",
		-- Scale = 1
    -- }
-- }

ATT.Element = {
    AttPosMods = {
        [4] = { -- Optics
            Pos = Vector(6.5, 0, 0.635 + 0.75),
        },
        [19] = { -- Stats
            Pos = Vector(5.5, -0.7, -2.2),
            Icon_Offset = Vector(-12.5, 0, 5),
        },
    }
}

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["optic"] then
        model:SetBodygroup(1,1)
    end
end

ARC9.LoadAttachment(ATT, "cod2019_famas_upper_railcust")

//////////////////////////////////////////////// -- Oden
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Oden Factory 810mm"
ATT.CompactName = "810mm"
ATT.Description = [[Longest barrel available. Greatly increases muzzle velocity and helps build a heftier, steadier weapon at the cost of mobility.]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_barlong2.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_barlong2.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 2
ATT.Category = "cod2019_oden_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice_Priority = 2
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(4.64, 0, 0),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.1
	ATT.RangeMaxMult = 1.13
	ATT.SpreadMult = 0.9


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2.5, 2.5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_oden_barrel_long2")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Oden Factory 730mm"
ATT.CompactName = "Oden 730mm"
ATT.Description = [[Longer barrel increases muzzle velocity and extends range. Additional weight stabilize shots but slightly affects mobility.]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_barlong.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_barlong.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 1
ATT.Category = "cod2019_oden_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice_Priority = 2
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(2.4, 0, 0),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.07
	ATT.DeployTimeMult = 1.05
	ATT.RangeMaxMult = 1.07
	ATT.RecoilMult = 0.95
	ATT.SpreadMult = 0.95


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1.25, 1.5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1.25, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_oden_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Oden Factory 420mm"
ATT.CompactName = "Oden 420mm"
ATT.Description = [[Short, compact barrel sacrifices accuracy and range for speed and agility. When mobility matters more than precision.]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_barshort.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_barshort.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_oden_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice_Priority = 2
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-1.5, 0, 0),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.94
	ATT.DeployTimeMult = 0.9
	ATT.RecoilMult = 1.05
	ATT.RangeMaxMult = 0.93


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-0.5, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-0.5, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_oden_barrel_short")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Colossus Suppressor"
ATT.CompactName = "Colossus"
ATT.Description = [[Extended suppressor adds considerable weight to the barrel, but greatly increases the muzzle velocity and reduces recoil to help with long range precision.]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_longsuppressor.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 1
ATT.AutoStats = true

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_longsuppressor.mdl"
ATT.BoneMerge = false

ATT.Category = {"cod2019_oden_muzzle"}
ATT.ActivateElements = {"muzzle"}

ATT.Silencer = true
ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.CustomPros = { 
	[ARC9:GetPhrase("mw19_muzzle_stat_sound")] = ""
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.15
	ATT.SprintToFireTimeMult = 1.15
	ATT.DeployTimeMult = 1.25
	ATT.RangeMaxMult = 1.2
	ATT.RecoilMult = 0.85
	ATT.VisualRecoilMult = 0.85


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(9, 9, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_oden_muzzle_big")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Oden Ultralight Hollow"
ATT.CompactName = "Ultralight"
ATT.Description = [[Custom hollowed out stock with a lightweight recoil pad that keeps the shooter agile when aiming down sights.]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_stockl.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_stockl.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_oden_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.93
	ATT.DeployTimeMult = 0.93
	ATT.RecoilUpMult = 1.05
	ATT.RecoilSideMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_oden_stock_light")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FORGE TAC Ballast Pack"
ATT.CompactName = "FTAC Ballast"
ATT.Description = [[Weighted packs provide stability while aiming.]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_stockh.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_stockh_v2.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_oden_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.07
	ATT.RecoilUpMult = 0.9


ARC9.LoadAttachment(ATT, "cod2019_oden_stock_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FTAC XL Elite Comb"
ATT.CompactName = "XL Elite"
ATT.Description = [[Tactical comb add-on streamlined for close quarters combat. Gets you on target faster.]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_stocks.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_stocks.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_oden_stock"

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.RecoilUpMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_oden_stock_medium")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "25 Round Mags"
ATT.CompactName = "25-Round"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_xmags.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_xmags.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_oden_mag"
ATT.ActivateElements = {"mag_none"}

ATT.ClipSizeAdd = 5

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.ReloadTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_oden_mag_25")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "30 Round Mags"
ATT.CompactName = "30-Round"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_xxmags.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_xxmags.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_oden_mag"
ATT.ActivateElements = {"mag_none"}

ATT.ClipSizeAdd = 10

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.DeployTimeMult = 1.1
	ATT.ReloadTimeMult = 1.15


ARC9.LoadAttachment(ATT, "cod2019_oden_mag_30")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "50 Round Mags"
ATT.CompactName = "50-Round"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_xxmags.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_xxmags2.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_oden_mag"
ATT.ActivateElements = {"mag_none"}

ATT.ClipSizeAdd = 30

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.11
	ATT.DeployTimeMult = 1.13
	ATT.ReloadTimeMult = 1.18


ARC9.LoadAttachment(ATT, "cod2019_oden_mag_50")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "10 TP Round Mags"
ATT.CompactName = "10-Round TP"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/ar/oden/cod2019_ar_oden_mag_sniper.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/oden/attachment_vm_ar_asierra12_mag_sniper.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 1
ATT.Category = "cod2019_oden_mag"
ATT.ActivateElements = {"mag_none"}

ATT.ClipSizeAdd = -10
ATT.RPM = 286

ATT.AimDownSightsTimeMult = 0.93
ATT.ReloadTimeMult = 0.9
ATT.DamageMaxMult = 1.29
ATT.DamageMinMult = 1.34
ATT.RangeMaxMult = 1.36

ATT.Firemodes = {
    {
        Mode = 1,
		PoseParam = 1,
    },
}

-- Non-Silenced Outside
ATT.DistantShootSound = "Distant_BR1.Outside"
-- Inside
ATT.DistantShootSoundIndoor = "Distant_Shotgun.Inside"
---------------------------------------------------
-- Silenced Outside
ATT.DistantShootSoundSilenced = "Distant_DMR_Sup.Outside"
-- Inside
ATT.DistantShootSoundSilencedIndoor = "Distant_DMR_Sup.Inside"
---------------------------------------------------

ATT.PPVehicleDamageMult = 1.13
ARC9.LoadAttachment(ATT, "cod2019_oden_mag_10")

//////////////////////////////////////////////// -- M13
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Tempus Cyclone"
ATT.CompactName = "Tempus Cyclone"
ATT.Description = [[Integrated suppressor with a heavy duty monolithic core increases muzzle velocity while maintaining a low sound signature.]]
ATT.Icon = Material("entities/attachs/ar/m13/cod2019_ar_m13_suppressorbarrel.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/m13/attachment_vm_ar_mcharlie_suppressorbarrel.mdl"
ATT.BoneMerge = false

ATT.LHIK_Priority = 2
ATT.LHIK = true

ATT.SortOrder = 0
ATT.Category = "cod2019_m13_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sights_front_none","barrel_suppressed"}

ATT.Silencer = true
ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.CustomPros = { 
	[ARC9:GetPhrase("mw19_muzzle_stat_sound")] = ""
}

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] then
        model:SetBodygroup(2,1)
    end
    if swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,2)
    end
end

 -- Regular Stats
	ATT.DeployTimeMult = 1.05
	ATT.RecoilMult = 1.08
	ATT.RangeMaxMult = 1.08
	ATT.SpreadMult = 0.95


ARC9.LoadAttachment(ATT, "cod2019_m13_barrel_supp")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Tempus Marksman"
ATT.CompactName = "Tempus Marksman"
ATT.Description = [[16" chrome-moly barrel with extended guard increases muzzle velocity and range. Additional weight stabilizes shots for the most accurate barrel available.]]
ATT.Icon = Material("entities/attachs/ar/m13/cod2019_ar_m13_longbarrel.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/m13/attachment_vm_ar_mcharlie_longbarrel.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_m13_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sights_front_none","barrel_long"}

ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] then
        model:SetBodygroup(2,1)
    end
    if swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,2)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(3, 0, 0),
        },
        [3] = { -- Laser
            Pos = Vector(4, 0, -0.1),
            Ang = Angle(0,0,180),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.1
	ATT.RangeMaxMult = 1.1
	ATT.RangeMinMult = 1.1
	ATT.SpreadMult = 0.9


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m13_barrel_long")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Tempus Mini"
ATT.CompactName = "Tempus Mini"
ATT.Description = [[Short, compact barrel sacrifices accuracy and range for speed and agility. Good for clearing out tight spaces.]]
ATT.Icon = Material("entities/attachs/ar/m13/cod2019_ar_m13_shortbarrel.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/m13/attachment_vm_ar_mcharlie_shortbarrel.mdl"
ATT.BoneMerge = false

ATT.LHIK_Priority = 10
ATT.LHIK = true

ATT.SortOrder = 0
ATT.Category = "cod2019_m13_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","sights_front_none","barrel_custom"}

ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] then
        model:SetBodygroup(2,1)
    end
    if swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,2)
    end
	
    if swep:GetElements()["grip_angled"] then 
     model:SetPoseParameter("gripstyle", 1)
    elseif swep:GetElements()["grip_vertpro"] then 
     model:SetPoseParameter("gripstyle", 3)
    elseif swep:GetElements()["grip"] then 
     model:SetPoseParameter("gripstyle", 2)
	 else
	 model:SetPoseParameter("gripstyle", 0)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-4, 0, 0),
        },
        [3] = { -- Laser
            Pos = Vector(-2.5, 0, -0.1),
            Ang = Angle(0,0,180),
        },
        [6] = { -- Underbarrel
            Pos = Vector(-5.8, 0, -0.05),
            Ang = Angle(0,0,180),
        },
        [20] = { -- Grenade Launcher
            Pos = Vector(11.5, 0, -2.45),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.91
	ATT.DeployTimeMult = 0.91
	ATT.RecoilMult = 1.09
	ATT.RangeMaxMult = 0.85
	ATT.RangeMinMult = 0.85


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-2, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_m13_barrel_short")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "M13 Skeleton Stock"
ATT.CompactName = "M13 Skeleton"
ATT.Description = [[Ultralight stock speeds up weapon handling and movement at the expense of aiming stability.]]
ATT.Icon = Material("entities/attachs/ar/m13/cod2019_ar_m13_lightstock.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/m13/attachment_vm_ar_mcharlie_lightstock.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_m13_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.DeployTimeMult = 0.9
	ATT.RecoilMult = 1.15


ARC9.LoadAttachment(ATT, "cod2019_m13_stock_light")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = ".300 Blackout 30-Round Mags"
ATT.CompactName = "30R .300"
ATT.Description = [[Conversion kit to use .300 Blackout ammunition. Higher caliber with a lower muzzle velocity, these subsonic rounds pack more energy over greater distances.]]
ATT.Icon = Material("entities/attachs/ar/m13/cod2019_ar_m13_magsub.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_m13_mag"
ATT.ActivateElements = {"mag_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/m13/attachment_vm_ar_mcharlie_magsub.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	ATT.DamageMaxMult = 1.055
	ATT.DamageMinMult = 0.96
	ATT.RangeMaxMult = 0.94
	ATT.RecoilUpMult = 1.2
	ATT.RecoilSideMult = 1.2


ATT.PPVehicleDamageMult = 0.87
ARC9.LoadAttachment(ATT, "cod2019_m13_mag_blackout")
//////////////////////////////////////////////// -- FN Scar-17
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FORGE TAC 20.0 LB"
ATT.CompactName = "20.0 LB"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/ar/scar/cod2019_ar_scar_barrel_long.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/scar/attachment_vm_ar_scharlie_barrel_long.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_scar_barrel"
ATT.ActivateElements = {"barrel_none","sight_front_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["sight_back_folded"] then
        model:SetBodygroup(2,1)
    end
	
    if swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,2)
    end

    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(2.7, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.05
	ATT.RangeMaxMult = 1.1
	ATT.RecoilMult = 0.95


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1, 1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_scar_barrel_long")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FORGE TAC 17.2\" LB"
ATT.CompactName = "17.2\" LB"
ATT.Description = [[17.2\" barrel with a guard extension increase muzzle velocity and extend range. Additional weight stabilizes shots at a small cost to mobility.]]
ATT.Icon = Material("entities/attachs/ar/scar/cod2019_ar_scar_barrel_mid.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/scar/attachment_vm_ar_scharlie_barrel_mid.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_scar_barrel"
ATT.ActivateElements = {"barrel_none","sight_front_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
	if swep:GetElements()["sight_back_folded"] then
		model:SetBodygroup(2,1)
	end
	
	if swep:GetElements()["optic_scope"] then
		model:SetBodygroup(2,2)
	end

	if swep:GetElements()["muzzle"] then
		model:SetBodygroup(1,1)
	end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(0.3, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.RangeMaxMult = 1.05


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1, 1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_scar_barrel_mid")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FORGE TAC CQC Pro"
ATT.CompactName = "FTAC CQC"
ATT.Description = [[]]
ATT.Icon = Material("entities/attachs/ar/scar/cod2019_ar_scar_barrel_pdw.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/scar/attachment_vm_ar_scharlie_barrel_pdw.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_scar_barrel"
ATT.ActivateElements = {"barrel_none","sight_front_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 3

ATT.DrawFunc = function(swep, model, wm)
	if swep:GetElements()["sight_back_folded"] then
		model:SetBodygroup(2,1)
	end

	if swep:GetElements()["optic_scope"] then
		model:SetBodygroup(2,2)
	end

	if swep:GetElements()["muzzle"] then
		model:SetBodygroup(1,1)
	end
end

ATT.Element = {
	AttPosMods = {
		[1] = { -- Muzzle
			Pos = Vector(-6.3, 0, 0),
		},
		[3] = { -- Laser
			Pos = Vector(-1, 0, -0.1),
			Ang = Angle(0,0,180),
		}
	}
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.DeployTimeMult = 0.9
	ATT.RecoilMult = 1.05
	ATT.RangeMaxMult = 0.85
	ATT.RangeMinMult = 0.85


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-3, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-3, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_scar_barrel_short")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FTAC Collapsible Stock"
ATT.CompactName = "FTAC Collapsible"
ATT.Description = [[The ultimate run and gun modification when agility is more important than precision. Collapsing the stock greatly increases movement.]]
ATT.Icon = Material("entities/attachs/ar/scar/cod2019_ar_scar_stock_light.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/scar/attachment_vm_ar_scharlie_stock_light.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_scar_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.89
	ATT.DeployTimeMult = 0.87
	ATT.HolsterTimeMult = 0.87
	ATT.RecoilKickMult = 1.25


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_scar_stock_light")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Obelisk Pro"
ATT.CompactName = "Obelisk Pro"
ATT.Description = [[The most stable stock available, provides exceptional control while aiming at the cost of mobility.]]
ATT.Icon = Material("entities/attachs/ar/scar/cod2019_ar_scar_stock_dmr.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/scar/attachment_vm_ar_scharlie_stock_dmr.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_scar_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.1
	ATT.RecoilUpMult = 0.9
	ATT.RecoilSideMult = 0.9


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-0.5, 1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-0.5, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_scar_stock_dmr")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "25 Round Mags"
ATT.CompactName = "25R 7.62"
ATT.Description = "Extended capacity magazines hold 25 rounds of 7.62 NATO ammunition with a slight weight increase."
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/ar/scar/cod2019_ar_scar_mmags.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/scar/attachment_vm_ar_scharlie_mmags.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_scar_mag"}
ATT.ActivateElements = {"mag_none","mag_xmags"}

ATT.BulletBones = {
	[1] = "j_bullet1",
	[2] = "j_bullet2",
	[3] = "j_bullet3",
}

ATT.ClipSizeAdd = 5

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.ReloadTimeMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_scar_mag_ext")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "30 Round Mags"
ATT.CompactName = "30R 7.62"
ATT.Description = "High capacity magazines hold 30 rounds of 7.62 NATO ammunition with a moderate weight increase."
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/ar/scar/cod2019_ar_scar_mag_ext.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/scar/attachment_vm_ar_scharlie_xmags.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_scar_mag"}
ATT.ActivateElements = {"mag_none","mag_xmaglrg"}

ATT.BulletBones = {
	[1] = "j_bullet1",
	[2] = "j_bullet2",
	[3] = "j_bullet3",
}

ATT.ClipSizeAdd = 10

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.ReloadTimeMult = 1.13


ARC9.LoadAttachment(ATT, "cod2019_scar_mag_30")
----------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "6.5mm Creedmoor Mag"
ATT.CompactName = "6.5mm 10-Round"
ATT.Description = [[]]
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/ar/scar/cod2019_ar_scar_mag_dmr.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/scar/attachment_vm_ar_scharlie_mag_dmr.mdl"
ATT.BoneMerge = true

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Category = {"cod2019_scar_mag"}
ATT.ActivateElements = {"mag_none","mag_dmr"}

ATT.ExcludeElements = {"m203"}

ATT.ClipSizeAdd = -10
ATT.RPM = 338

ATT.RecoilMult = 1.15
ATT.RecoilKickMult = 1.2

ATT.DamageMaxMult = 1.62
ATT.DamageMinMult = 1.55

ATT.BulletBones = {
    [1] = "j_bullet1",
    [2] = "j_bullet2",
	[3] = "j_bullet3",
}

ATT.Firemodes = {
	{
		Mode = 1,
		PoseParam = 1,
	},
}

-- Non-Silenced Outside
ATT.DistantShootSound = "Distant_BR1.Outside"
-- Inside
ATT.DistantShootSoundIndoor = "Distant_Shotgun.Inside"
---------------------------------------------------
-- Silenced Outside
ATT.DistantShootSoundSilenced = "Distant_DMR_Sup.Outside"
-- Inside
ATT.DistantShootSoundSilencedIndoor = "Distant_DMR_Sup.Inside"
---------------------------------------------------
ATT.RangeMaxMult = 1.32

ATT.PPVehicleDamageMult = 1.19
ARC9.LoadAttachment(ATT, "cod2019_scar_mag_dmr")
---------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "30 Round 5.56 NATO Mag"
ATT.CompactName = "30R 5.56"
ATT.Description = "Extended magazines hold 30 rounds of 5.56 NATO with a slight weight increase."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/ar/famas/cod2019_ar_famas_xmags.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false


ATT.Model = "models/weapons/cod2019/attachs/weapons/scar/attachment_vm_ar_scharlie_mags_ar.mdl"
ATT.BoneMerge = true

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Category = {"cod2019_scar_mag"}
ATT.ActivateElements = {"mag_none","mag_armag"}

ATT.ClipSizeAdd = 10
ATT.RPM = 667
ATT.RecoilMult = 1.1
ATT.DamageMaxMult = 0.88
ATT.DamageMinMult = 0.79
ATT.ReloadTimeMult = 1.1

ATT.BulletBones = {
	[1] = "j_bullet1",
	[2] = "j_bullet2",
	[3] = "j_bullet3",
}


-- Non-Silenced
ATT.LayerSound = "Layer_AR.Outside"
ATT.DistantShootSound = "Distant_AR2.Outside"
-- Inside
ATT.LayerSoundIndoor = "Layer_AR.Inside"
ATT.DistantShootSoundIndoor = "Distant_AR.Inside"
---------------------------------------------------
-- Silenced
ATT.LayerSoundSilenced = "Layer_ARSUP.Outside"
ATT.DistantShootSoundSilenced = "Distant_AR_Sup.Outside"
-- Inside
ATT.LayerSoundSilencedIndoor = "Layer_ARSUP.Inside"
ATT.DistantShootSoundSilencedIndoor = "Distant_AR_Sup.Inside"
---------------------------------------------------

ATT.PPVehicleDamageMult = 0.82
ARC9.LoadAttachment(ATT, "cod2019_scar_mag_ar")
---------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "50-Round Drum Mag"
ATT.CompactName = "50-Round"
ATT.Description = "Extended drum mag that can hold 50 rounds with a medium weight increase."
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/ar/scar/cod2019_ar_scar_mag_drum.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/scar/attachment_vm_ar_scharlie_drum_mags.mdl"
ATT.BoneMerge = true

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Category = {"cod2019_scar_mag"}
ATT.ActivateElements = {"mag_none","mag_drum"}

ATT.ExcludeElements = {"m203", "shotgun"}

ATT.AimDownSightsTimeMult = 1.07
ATT.DeployTimeMult = 1.08
ATT.ClipSizeAdd = 30
ATT.RecoilMult = 1.07
ATT.ReloadTimeMult = 1.1

ATT.BulletBones = {
    [1] = "j_ammo_01",
    [2] = "j_ammo_02",
	[3] = "j_ammo_03",
}


ARC9.LoadAttachment(ATT, "cod2019_scar_mag_drum")

//////////////////////////////////////////////// -- AK-47
/////////////// -- cod2019_akilo47_rail_sight
ATT = {}

ATT.PrintName = "Upper Sight Rail"
ATT.CompactName = "Sight Rail"
ATT.Description = "Adds an upper rail on the receiver for custom optics."
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_upper_rail.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_ak47_optics"
ATT.ActivateElements = {"reciever_rail"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_akilo47_sight_rail.mdl"
ATT.BoneMerge = true

ATT.Attachments = {
    {
        PrintName = ARC9:GetPhrase("mw19_category_optic"),
        Pos = Vector(0, 0, 0.35),
        Ang = Angle(0, 0, 0),
        Icon_Offset = Vector(0, 0, 2.5),
        Category = {"cod2019_optic"},
		Scale = 1
    }
}

ARC9.LoadAttachment(ATT, "cod2019_akilo47_rail_sight")

/////////////// -- cod2019_akilo47_bayonet
ATT = {}

ATT.PrintName = "Bayonet"
ATT.CompactName = "Bayonet"
ATT.Description = "Lethal Melee Attack."
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_bayonet.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = {"cod2019_ak47_extra","cod2019_ak47_muzzle"}
ATT.ActivateElements = {"bayonet"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_bayonet_akilo47.mdl"
ATT.BoneMerge = false

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.BashRangeMult = 1.3
	ATT.BashDamageMult = 1.3


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_akilo47_bayonet")

/////////////////////////// -- Barrel
/////////////// -- cod2019_akilo47_barrel_custom
ATT = {}

ATT.PrintName = "Spetsnaz Elite"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_custombarrel.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_ak47_barrel"
ATT.ActivateElements = {"barrel_none","barrel_custom"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_ar_akilo47_custombarrel.mdl"
ATT.BoneMerge = true

ATT.Element = {
    AttPosMods = {
        [6] = { Pos = Vector(-2, 0, -0.1) }, -- Underbarrel
        [20] = { Pos = Vector(21.75, 0, 1.875) }, -- GL
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.RangeMinMult = 1.07
	ATT.RangeMaxMult = 1.07
	ATT.RecoilKickMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_akilo47_barrel_custom")

/////////////// -- cod2019_akilo47_barrel_lmg
ATT = {}

ATT.PrintName = "23.0\" RPK Barrel"
ATT.CompactName = "RPK"
ATT.Description = "Heavy duty 23.0\" barrel increases muzzle velocity and extends range. Additional weight stabilizes shots but hinders mobility."
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_lmgbarrel.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 3
ATT.Category = "cod2019_ak47_barrel"
ATT.ActivateElements = {"barrel_none","barrel_custom","barrel_rpk"}

ATT.ExcludeElements = {"gp25", "shotgun"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_lmgbarrel_akilo47.mdl"
ATT.BoneMerge = false

ATT.MuzzleDevice_Priority = 2
ATT.MuzzleDevice = true

ATT.Bipod = true
ATT.BipodPos = Vector(-1.5, -4, 0.7)
ATT.BipodAng = Angle(0, 0, 0)

ATT.Element = {
    AttPosMods = {
        [1] = { Pos = Vector(6.3, 0, 0) }, -- Muzzle
    }
}

 -- Regular Stats
	ATT.SprintToFireTimeMult = 1.09
	ATT.DeployTimeMult = 1.09
	ATT.RecoilMult = 0.95
	ATT.RangeMaxMult = 1.08


ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["grip"] or swep:GetElements()["grip_angled"] then
        model:SetBodygroup(0,1)
    end
	if swep:GetBipod() then
		model:SetBodygroup(3,1)
	else 
		model:SetBodygroup(3,0)
	end
end

ATT.CustomizePosHook = function(wep, vec) return vec + Vector(3, 6, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(3, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_akilo47_barrel_lmg")

/////////////// -- cod2019_akilo47_barrel_lmg_grip
ATT = {}

ATT.PrintName = "23.0\" Romanian"
ATT.CompactName = "Romanian"
ATT.Description = "23.0\" barrel with a built in solid wood grip is the most stable and accurate barrel available. Substantial weight slows movement and handling."
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_gripvert.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 3
ATT.Category = "cod2019_ak47_barrel"
ATT.ActivateElements = {"barrel_none","barrel_custom","barrel_rpk_grip"}

ATT.ExcludeElements = {"gp25", "shotgun"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_ar_akilo47_lmgbarrel_grip.mdl"
ATT.BoneMerge = false

ATT.LHIK_Priority = 10
ATT.LHIK = true
ATT.MuzzleDevice_Priority = 2
ATT.MuzzleDevice = true
ATT.Bipod = true
ATT.BipodPos = Vector(-1.5, -4, 0.7)
ATT.BipodAng = Angle(0, 0, 0)

ATT.DrawFunc = function(swep, model, wm)
	if swep:GetElements()["muzzle"] then
		model:SetBodygroup(1,1)
	end
	if swep:GetBipod() then
		model:SetBodygroup(2,1)
	else 
		model:SetBodygroup(2,0)
	end
end

ATT.Element = {
    AttPosMods = {
        [1] = { Pos = Vector(6.3, 0, 0) }, -- Muzzle
    }
}

 -- Regular Stats
	ATT.SprintToFireTimeMult = 1.13
	ATT.DeployTimeMult = 1.13
	ATT.RecoilMult = 0.9
	ATT.RangeMaxMult = 1.08


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(3, 6, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(3, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_akilo47_barrel_lmg_grip")

/////////////// -- cod2019_akilo47_barrel_smg
ATT = {}

ATT.PrintName = "8.1\" Compact Barrel"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_smgbarrel.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 3
ATT.Category = "cod2019_ak47_barrel"
ATT.ActivateElements = {"barrel_none","barrel_custom","barrel_smg"}

ATT.ExcludeElements = {"gp25", "shotgun"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_smgbarrel_akilo47.mdl"
ATT.BoneMerge = false

ATT.LHIK_Priority = 10
ATT.LHIK = true

ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["grip"] then
        model:SetBodygroup(0,1)
    end
    if swep:GetElements()["laser_cylinder"] then
        model:SetBodygroup(2,1)
    end
	
    if swep:GetElements()["grip_angled"] then 
     model:SetPoseParameter("gripstyle", 1)
    elseif swep:GetElements()["grip"] then 
     model:SetPoseParameter("gripstyle", 2)
	 else
	 model:SetPoseParameter("gripstyle", 0)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { Pos = Vector(-8.4, 0, -0.12) }, -- Muzzle
        [6] = { Pos = Vector(-3.5, 0, -0.2) }, -- Underbarrel
        [20] = { Pos = Vector(21.5, 0, 1.875) }, -- GL
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.SprintToFireTimeMult = 0.9
	ATT.RecoilMult = 1.1
	ATT.RangeMaxMult = 0.9
	ATT.RangeMinMult = 0.9


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-3.5, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-3.5, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_akilo47_barrel_smg")

/////////////// -- cod2019_akilo47_barrel_smgbarcust
ATT = {}

ATT.PrintName = "8.1\" Compact Barrel"
ATT.CompactName = "Compact Grip"
ATT.Description = "Short, custom compact barrel with a built in solid wood grip sacrifices accuracy and range for speed and agility. Good for clearing out tight spaces."
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_vertgrip.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 3
ATT.Category = "cod2019_ak47_barrel"
ATT.ActivateElements = {"barrel_none","barrel_custom","barrel_rpk_grip"}

ATT.ExcludeElements = {"gp25", "shotgun"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_akilo47_smgbarcust.mdl"
ATT.BoneMerge = false

ATT.LHIK_Priority = 10
ATT.LHIK = true
ATT.MuzzleDevice_Priority = 2
ATT.MuzzleDevice = true

ATT.Element = {
	AttPosMods = {
		[1] = { -- Muzzle
			Pos = Vector(-6.65, 0, -0.12),
		},
		[3] = { -- Laser
			Pos = Vector(-0.34, -1.34, -0.125),
		},
	}
}

ATT.DrawFunc = function(swep, model, wm)
	if swep:GetElements()["muzzle"] then
		model:SetBodygroup(1,1)
	end
--	if swep:GetElements()["laser"] then
--		model:SetBodygroup(2,1)
--	end
end

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.08
	ATT.DeployTimeMult = 0.92
	ATT.RangeMinMult = 0.9
	ATT.RangeMaxMult = 0.9
	ATT.RecoilSideMult = 0.85


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-2, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_akilo47_barrel_smg_grip")

----------------------------------------------------------------------------------------STOCKS
ATT = {}

ATT.PrintName = "Skeleton Stock"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_smgstock_unfolded.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = {"cod2019_ak47_stock"}
ATT.ActivateElements = {"stock_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_smgstock_unfolded_akilo47.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.SprintToFireTimeMult = 0.9
	ATT.RecoilMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_akilo47_stockskel")
----------------------------------------------------------------------------------------
ATT = {}

ATT.PrintName = "Field LMG Stock"
ATT.CompactName = "Field LMG"
ATT.Description = "Heavy duty stock provides stability while aiming."
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_stocklmg.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = {"cod2019_ak47_stock"}
ATT.ActivateElements = {"stock_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_lmgstock_akilo47.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.14
	ATT.DeployTimeMult = 1.1
	ATT.RecoilUpMult = 0.85
	ATT.RecoilSideMult = 0.85


ARC9.LoadAttachment(ATT, "cod2019_ak47_stock_heavy")

/////////////////////////// -- Magazine
/////////////// -- cod2019_ak47_mag_40
ATT = {}

ATT.PrintName = "40-Round Mag"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_smgmag.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_ak47_mag"
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_xmags_akilo47.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 10

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.ReloadTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_ak47_mag_40")

/////////////// -- cod2019_akilo47_mag_smg
ATT = {}

ATT.PrintName = "5.45x39mm 30-Round Mags"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_smgmag.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_ak47_mag"
ATT.ActivateElements = {"mag_none","mag_545"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_ar_akilo47_smgmag.mdl"
ATT.BoneMerge = true

ATT.ShootSound = "Cod2019.ak47.smgcal.fire"
ATT.ShootSoundIndoor = "Cod2019.ak47.smgcal.fire"

-- Non-Silenced Outside
ATT.LayerSound = "Layer_AR.Outside"
ATT.AtmosSound = "Distant_AR3.Outside"
-- Non-Silenced Inside
ATT.LayerSoundIndoor = "Layer_AR.Inside"
ATT.AtmosSoundIndoor = "Distant_AR.Inside"

ATT.BulletBones = {
    [1] = "j_ammo1",
    [2] = "j_ammo2",
	[3] = "j_ammo3",
	[4] = "j_ammo4",
}

 -- Regular Stats
	ATT.RPM = 735
	ATT.DamageMaxMult = 0.79
	ATT.DamageMinMult = 0.59
	ATT.RangeMaxMult = 0.65
	ATT.RangeMinMult = 0.58
ATT.PenetrationMult = 0.58

ATT.PPVehicleDamageMult = 0.43
ARC9.LoadAttachment(ATT, "cod2019_akilo47_mag_smg")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "5.45x39mm 80 Round Casket Drum"
ATT.CompactName = "80R 5.45"
ATT.Description = [[High capacity drum that holds 80 rounds with a heavy weight increase.]]
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_drums.png", "mips smooth")

ATT.SortOrder = 2
ATT.Category = {"cod2019_ak47_mag"}
ATT.ActivateElements = {"mag_none","mag_drum_mw22"}

ATT.ExcludeElements = {"gp25", "shotgun"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/rkilo_410g_mag.mdl"
ATT.BoneMerge = true


ATT.ShootSound = "Cod2019.ak47.smgcal.fire"
ATT.ShootSoundIndoor = "Cod2019.ak47.smgcal.fire"

-- Non-Silenced Outside
ATT.LayerSound = "Layer_AR.Outside"
ATT.AtmosSound = "Distant_AR3.Outside"
-- Non-Silenced Inside
ATT.LayerSoundIndoor = "Layer_AR.Inside"
ATT.AtmosSoundIndoor = "Distant_AR.Inside"

ATT.BulletBones = {
    [1] = {"j_bullet1","j_ammo1"},
    [2] = {"j_bullet2","j_ammo2"},
	[3] = {"j_bullet3","j_ammo3"},
	[4] = {"j_bullet4","j_ammo4"},
}

ATT.ClipSizeAdd = 50

 -- Regular Stats
	ATT.RPM = 735
	ATT.DamageMaxMult = 0.79
	ATT.DamageMinMult = 0.59
	ATT.RangeMaxMult = 0.65
	ATT.RangeMinMult = 0.58
	ATT.ReloadTimeMult = 1.13
	ATT.DeployTimeMult = 1.13
	ATT.AimDownSightsTimeMult = 1.13


local bulletbones = {
    [3] = "j_b_011",
    [2] = "j_b_012",
    [1] = "j_b_013"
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
ATT.PenetrationMult = 0.58

ATT.PPVehicleDamageMult = 0.43
ARC9.LoadAttachment(ATT, "cod2019_akilo47_smg_drum")

/////////////// -- cod2019_akilo47_mag_drum
ATT = {}

ATT.PrintName = "75-Round Drum Mags"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_drums.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_ak47_mag"
ATT.ActivateElements = {"mag_none","mag_drum"}

ATT.ExcludeElements = {"gp25", "shotgun"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_ar_akilo47_drum_mag.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = 45

 -- Regular Stats
	ATT.ReloadTimeMult = 1.15
	ATT.ReloadMult = 1.15
	ATT.AimDownSightsTimeMult = 1.1



ARC9.LoadAttachment(ATT, "cod2019_akilo47_mag_drum")

/////////////// -- cod2019_akilo47_mag_origin12
ATT = {}

ATT.PrintName = "12-Gauge Mag"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/sh/origin12/cod2019_sh_origin12_xmags.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 4
ATT.Category = "cod2019_ak47_mag"
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_ar_akilo47_originmag.mdl"
ATT.BoneMerge = true

-- Non-Silenced Outside
ATT.LayerSound = "Layer_Shotgun.Outside"
ATT.DistantShootSound = "Distant_Sniper.Outside"
-- Inside
ATT.LayerSoundIndoor = "Layer_Sniper.Inside"
ATT.DistantShootSoundIndoor = "Distant_Shotgun.Inside"
---------------------------------------------------
-- Silenced Outside
ATT.LayerSoundSilenced = "Layer_ARSUP.Outside"
ATT.DistantShootSoundSilenced = "Distant_Shotgun2.Outside"
-- Inside
ATT.LayerSoundSilencedIndoor = "Layer_ShotgunSUP.Inside"
ATT.SoundSilencedIndoor = "Distant_Shotgun2.Outside"
---------------------------------------------------


ATT.RPM = 234
ATT.ClipSizeAdd = -18
ATT.AimDownSightsTimeMult = 1.25
ATT.DeployTimeMult = 1.13
ATT.RangeMaxMult = 0.34
ATT.RangeMinMult = 0.31
ATT.RecoilMult = 1.25
ATT.Penetration = 0
ATT.Num = 6
ATT.RicochetChance = 0
ATT.SpreadMult = 2.25
ATT.SpreadSights = 0.15
ATT.DistributeDamage = true
ATT.BodyDamageMults = {
    [HITGROUP_HEAD] = 1.2,
    [HITGROUP_CHEST] = 1,
    [HITGROUP_STOMACH] = 1,
    [HITGROUP_LEFTARM] = 0.92,
    [HITGROUP_RIGHTARM] = 0.92,
    [HITGROUP_LEFTLEG] = 0.84,
    [HITGROUP_RIGHTLEG] = 0.84,
}
ATT.DamageMaxOverride = 92
ATT.DamageMinOverride = 21
ATT.DamageType = DMG_BULLET + DMG_BUCKSHOT

ATT.PPVehicleDamageMult = 0.38
ARC9.LoadAttachment(ATT, "cod2019_akilo47_mag_origin12")

//////////////////////////////////////////////// -- RAM-7
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FTAC 13.5\" Compact"
ATT.CompactName = "Compact"
ATT.Description = [[Short, compact barrel sacrifices accuracy and range for speed and agility. Good for clearing out tight spaces.]]
ATT.Icon = Material("entities/attachs/ar/ram7/cod2019_ar_ram7_barrel_short.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/ram7/attachment_vm_ar_tango21_barrel_short.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_ram7_barrel"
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
            Pos = Vector(-0.9, 0, -0.01),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.DeployTimeMult = 0.9
	ATT.RangeMaxMult = 0.92
	ATT.RangeMinMult = 0.92


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_ram7_barrel_short")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FORGE TAC Eclipse"
ATT.CompactName = "FTAC Eclipse"
ATT.Description = [[Lightweight extended front shroud houses a 16" polygonal rifled barrel, increasing both range and muzzle velocity.]]
ATT.Icon = Material("entities/attachs/ar/ram7/cod2019_ar_ram7_barrel_med.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/ram7/attachment_vm_ar_tango21_barrel_med.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_ram7_barrel"
ATT.ActivateElements = {"foregrip_none","barrel_none","muzzle_none"}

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
            Pos = Vector(3.5, 0, 0),
        },
        [3] = { -- Laser
            Pos = Vector(7.5, 1.2, -2.23),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.SprintToFireTimeMult = 1.05
	ATT.RecoilMult = 0.95
	ATT.RangeMaxMult = 1.1
	ATT.RangeMinMult = 1.1


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 4, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_ram7_barrel_mid")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS Ranger"
ATT.CompactName = "FSS Ranger"
ATT.Description = [[Fully enclosed 460mm barrel provides the ultimate range and accuracy for this weapon. Additional weight affects mobility.]]
ATT.Icon = Material("entities/attachs/ar/ram7/cod2019_ar_ram7_barrel_long.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/ram7/attachment_vm_ar_tango21_barrel_long.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_ram7_barrel"
ATT.ActivateElements = {"foregrip_none","barrel_none","muzzle_none"}
ATT.ModelOffset = Vector(0, 0, 0)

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
            Pos = Vector(6.3, 0, 0),
        },
        [3] = { -- Laser
            Pos = Vector(9.5, 1.2, -2.23),
        },
    }
}

 -- Regular Stats
	ATT.SprintToFireTimeMult = 1.1
	ATT.AimDownSightsTimeMult = 1.1
	ATT.RecoilMult = 0.9
	ATT.RangeMaxMult = 1.15
	ATT.RangeMinMult = 1.15


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(3, 6, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(3, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_ram7_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Ultralight Hollow"
ATT.CompactName = "Ultralight"
ATT.Description = [[Aluminum core synthetic stock designed for agility while aiming down sights.]]
ATT.Icon = Material("entities/attachs/ar/ram7/cod2019_ar_ram7_stock_light.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/ram7/attachment_vm_ar_tango21_stock_light.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_ram7_stock"
ATT.ActivateElements = {"stock_none","stock_light"}

 -- Regular Stats
	ATT.RecoilSideMult = 1.07
	ATT.RecoilUpMult = 0.95


ARC9.LoadAttachment(ATT, "cod2019_ram7_stock_light")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FTAC Equilibrium"
ATT.CompactName = "Equilibrium"
ATT.Description = [[Weighted stock with cushioned recoil pad keeps your aim steady for precision shots.]]
ATT.Icon = Material("entities/attachs/ar/ram7/cod2019_ar_ram7_stock_heavy.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/ram7/attachment_vm_ar_tango21_stock_heavy.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_ram7_stock"
ATT.ActivateElements = {"stock_none","stock_heavy"}

 -- Regular Stats
	ATT.DeployTimeMult = 1.05
	ATT.RecoilSideMult = 0.9
	ATT.RecoilUpMult = 1.06


ARC9.LoadAttachment(ATT, "cod2019_ram7_stock_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Close Quarters Stock"
ATT.CompactName = "XRK CQ"
ATT.Description = [[Tactical stock streamlined for close quarters combat. Gets you on target faster.]]
ATT.Icon = Material("entities/attachs/ar/ram7/cod2019_ar_ram7_stock_tactical.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/ram7/attachment_vm_ar_tango21_stock_tactical.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_ram7_stock"
ATT.ActivateElements = {"stock_none","stock_tactical"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.DeployTimeMult = 0.9
	ATT.RecoilKickMult = 1.15


ARC9.LoadAttachment(ATT, "cod2019_ram7_stock_tactical")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "60 Round 9mm Drum"
ATT.CompactName = "60-Round"
ATT.Description = [[Extended magazines hold 60 rounds of 9mm conversion with a slight weight increase.]]
ATT.Icon = Material("entities/attachs/ar/ram7/cod2019_ar_ram7_drummag.png", "mips smooth")
ATT.Free = false

ATT.Ammo = "smg1"
ATT.ClipSizeAdd = 30
ATT.ReloadTimeMult = 1.1
ATT.SprintToFireTimeMult = 1.05
ATT.AimDownSightsTimeMult = 1.05
ATT.RangeMaxMult = 0.8
ATT.RangeMinMult = 0.7

ATT.DamageMaxMult = 0.88
ATT.DamageMinMult = 0.74

ATT.RPM = 981

ATT.SortOrder = 1
ATT.Category = {"cod2019_ram7_mag"}
ATT.ActivateElements = {"mag_none","mag_drum"}


ATT.Model = "models/weapons/cod2019/attachs/weapons/ram7/attachment_vm_ar_tango21_drummag.mdl"
ATT.BoneMerge = true
--ATT.ModelOffset = Vector(1, 0, 1)


ATT.BulletBones = {
    [1] = {"j_bullet1","j_ammo1"},
    [2] = {"j_bullet2","j_ammo2"},
	[3] = {"j_bullet3","j_ammo3"},
	[4] = {"j_bullet4","j_ammo4"},
}
ATT.PenetrationMult = 0.62

ATT.PPVehicleDamageMult = 0.46
ARC9.LoadAttachment(ATT, "cod2019_ram7_mag_drum_9mm")

//////////////////////////////////////////////// -- Grau 5.56
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Tempus 26.4\" Archangel"
ATT.CompactName = "Archangel"
ATT.Description = [[Partially shrouded 26.4" barrel from FSS provides the ultimate in range and accuracy. This heavy weight barrel is ideal for improving long range marksmanship.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_barxlong.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_barxlong.mdl"
ATT.BoneMerge = false

ATT.LHIK_Priority = 1
ATT.LHIK = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_barrel"
ATT.ActivateElements = {"barrel_none","barrel_long","muzzle_none","sight_front_none","barrel_custom"}

ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] or swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(11.3, 0, 0),
        },
        [3] = { -- Laser
            Pos = Vector(0, -0.45, -0.05),
        },
        [6] = { -- Grips
            Pos = Vector(0, 0, 0),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.2
	ATT.DeployTimeMult = 1.2
	ATT.RangeMaxMult = 1.2
	ATT.RangeMinMult = 1.2
	ATT.SpreadMult = 0.9


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(5.75, 9, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(5.75, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_grau556_barrel_barxlong")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS 20.8 Nexus"
ATT.CompactName = "FSS 20.8"
ATT.Description = [[Stainless steel 20.8" barrel increases muzzle velocity and extends range. Additional weight stabilizes shots but hinders mobility.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_barlong.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_barlong.mdl"
ATT.BoneMerge = false

ATT.LHIK_Priority = 1
ATT.LHIK = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_barrel"
ATT.ActivateElements = {"barrel_none","barrel_long","muzzle_none","sight_front_none","barrel_custom"}

ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] or swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(5.3, 0, 0),
        },
        [3] = { -- Laser
            Pos = Vector(-0.1, -0.45, -0.05),
        },
        [6] = { -- Grips
            Pos = Vector(-1, 0, 0),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.1
	ATT.RangeMaxMult = 1.1
	ATT.RangeMinMult = 1.1
	ATT.SpreadMult = 0.95


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(4, 5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(4, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_grau556_barrel_long")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "ZLR Drifter A-08"
ATT.CompactName = "Drifter"
ATT.Description = [[Ultra short 5.3\" barrel with a built in foregrip allows first class agility and maneuverability without sacrificing recoil control.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_barshort.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_barshort.mdl"
ATT.BoneMerge = false

ATT.LHIK_Priority = 1
ATT.LHIK = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_barrel"
ATT.ActivateElements = {"barrel_none","barrel_short","muzzle_none","sight_front_none","barrel_custom","barrel_drifter_grip"}

ATT.ExcludeElements = {"m203", "shotgun"}

ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["optic"] or swep:GetElements()["optic_scope"] then
        model:SetBodygroup(1,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-3.04, 0, 0),
        },
        [3] = { -- Laser
            Pos = Vector(-3.35, -0.45, -0.05),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.88
	ATT.SprintToFireTimeMult = 0.9
	ATT.DeployTimeMult = 0.85
	ATT.RangeMaxMult = 0.87
	ATT.RangeMinMult = 0.87
	ATT.RecoilUpMult = 0.95


ARC9.LoadAttachment(ATT, "cod2019_grau556_barrel_short")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK CZEN mk2"
ATT.CompactName = "XRK CZEN"
ATT.Description = [[Aluminum alloy shroud and chrome-moly polygonal rifled barrel perfectly balance range with mobility.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_barh.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_barh.mdl"
ATT.BoneMerge = false

ATT.LHIK_Priority = 1
ATT.LHIK = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_barrel"
ATT.ActivateElements = {"barrel_none","barrel_short","muzzle_none","sight_front_none","barrel_custom"}

ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] or swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(0.6, 0, 0),
        },
        [3] = { -- Laser
            Pos = Vector(-1.5, -0.45, -0.05),
        },
        [6] = { -- Grips
            Pos = Vector(-1.5, 0, 0),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.DeployTimeMult = 0.92
	ATT.RecoilKickMult = 1.1


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(0.5, 1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(0.5, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_grau556_barrel_heavy")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS 11.8\" Squall"
ATT.CompactName = "Squall"
ATT.Description = [[Lightweight shroud and large bore barrel reduce weight for improved handling at the cost of muzzle velocity.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_barlight.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_barlight.mdl"
ATT.BoneMerge = false

ATT.LHIK_Priority = 1
ATT.LHIK = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_barrel"
ATT.ActivateElements = {"barrel_none","barrel_short","muzzle_none","sight_front_none","barrel_custom"}

ATT.MuzzleDevice_Priority = 5
ATT.MuzzleDevice = true

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["optic"] or swep:GetElements()["optic_scope"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(3.55, 0, 0),
        },
        [3] = { -- Laser
            Pos = Vector(4.1, -0.53, -0.11),
        },
        [6] = { -- Grips
            Pos = Vector(-2.3, 0, 0),
        },
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.95
	ATT.RecoilKickMult = 1.07
	ATT.DeployTimeMult = 1.05
	ATT.RangeMaxMult = 1.04
	ATT.RangeMinMult = 1.04


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, 2.5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_grau556_barrel_light")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS Blackjack"
ATT.CompactName = "FSS Blackjack"
ATT.Description = [[Heavy duty fixed stock provides reliable stability while aiming.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_stockh.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_stockh.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.25
	ATT.RecoilMult = 0.9
	ATT.DeployTimeMult = 1.25


ARC9.LoadAttachment(ATT, "cod2019_grau556_stock_heavy")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK StrikeLite III"
ATT.CompactName = "StrikeLite III"
ATT.Description = [[Aluminum core synthetic stock designed for agility while aiming down sights.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_stockl.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_stockl.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_stock"
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.94
	ATT.DeployTimeMult = 0.9
	ATT.RecoilUpMult = 1.18


ARC9.LoadAttachment(ATT, "cod2019_grau556_stock_light")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "No Stock"
ATT.CompactName = "No Stock"
ATT.Description = [[The ultimate run and gun modification when agility is more important than precision. Removing the stock greatly increases movement.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_stockno.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_stockno.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_stock"
ATT.ActivateElements = {"stock_none2"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.85
	ATT.DeployTimeMult = 0.85
	ATT.RecoilKickMult = 1.25


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(4, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(4, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_grau556_stock_none")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Void II"
ATT.CompactName = "XRK Void II"
ATT.Description = [[Skeletonized grip for the ultimate in high speed maneuvering.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_pstlgripl.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_pstlgripl.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_pstlgrip"
ATT.ActivateElements = {"pistol_grip_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.92
	ATT.DrawTimeMult = 0.95
	ATT.RecoilKickMult = 1.05
	ATT.RecoilMult = 1.07


ARC9.LoadAttachment(ATT, "cod2019_grau556_pistgrip_light")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Cronen Sniper Elite"
ATT.CompactName = "Cronen"
ATT.Description = [[Textured polymer with an adjustable palm shelf keeps the weapon incredibly stable while aiming.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_pstlgripcust.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_pstlgripcust.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_pstlgrip"
ATT.ActivateElements = {"pistol_grip_none"}

 -- Regular Stats
	ATT.DeployTimeMult = 1.07
	ATT.AimDownSightsTimeMult = 1.08
	ATT.SpreadMult = 0.95
	ATT.RecoilMult = 0.9


ARC9.LoadAttachment(ATT, "cod2019_grau556_pistgrip_custom")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FTAC R-89 Rubber"
ATT.CompactName = "FTAC R-89 Rubber"
ATT.Description = [[Rubberized no-slip grip keeps gun tight in hand. Less steady, but helps control recoil.]]
ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_pstlgriph.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/grau556/attachment_vm_ar_sierra552_pstlgriph.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_grau556_pstlgrip"
ATT.ActivateElements = {"pistol_grip_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.07
	ATT.DrawTimeMult = 1.05
	ATT.RecoilKickMult = 0.95
	ATT.RecoilMult = 0.92


ARC9.LoadAttachment(ATT, "cod2019_grau556_pistgrip_heavy")
----------------------------------------------------------------------------------------
-- ATT = {}

-- ATT.PrintName = [[.300 Blackout 30-Round Mags]]
-- ATT.CompactName = [[300-30-Round]]
-- ATT.Icon = Material("entities/attachs/ext_mag.png")
-- ATT.Description = [[Conversion kit to use .300 Blackout ammunition. Higher caliber with a lower muzzle velocity, these subsonic rounds pack more energy over greater distances.]]
-- ATT.Pros = {}
-- ATT.Cons = {}
-- ATT.SortOrder = 1
-- ATT.Free = false
-- ATT.BoneMerge = true

-- ATT.MenuCategory = "ARC9 - MW2019 Attachments"
-- ATT.Category = {"cod2019_grau556_mag"}

-- ATT.ActivateElements = {"mag_m13"}
-- --ATT.Model = "models/weapons/cod2019/attachs/mag/grau556_xmag.mdl"

-- ATT.ClipSizeAdd = 30
-- ATT.RecoilMult = 1.1

-- ATT.DamageMaxMult = 1.15
-- ATT.DamageMinMult = 1.15

-- ARC9.LoadAttachment(ATT, "cod2019_grau556_mag_m13")

//////////////////////////////////////////////// -- CR-56 AMAX
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "7.62 Type"
ATT.CompactName = "30-7.62"
ATT.Description = [[]]
ATT.SortOrder = 1
ATT.Icon = Material("entities/attachs/ar/ak47/cod2019_ar_ak47_xmags_v11.png", "mips smooth")
ATT.AutoStats = true

ATT.Free = false


ATT.Model = "models/weapons/cod2019/attachs/weapons/ak47/attachment_vm_xmags_akilo47.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_cr56_mag"}
ATT.ActivateElements = {"mag_none"}

-- ATT.ClipSizeAdd = 30
ATT.RPMMult = 0.85
ATT.DamageMaxMult = 1.16
ATT.DamageMinMult = 1.21

ATT.ShootSound = "Cod2019.fal.fire"
ATT.ShootSoundIndoor = "Cod2019.fal.fire"

ATT.ShootSoundSilenced = "Cod2019.fal.fire.s"
ATT.ShootSoundSilencedIndoor = "Cod2019.fal.fire.s"

ATT.PPVehicleDamageMult = 1.07
ARC9.LoadAttachment(ATT, "cod2019_cr56_mag_fal")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "5.56 Type"
ATT.CompactName = "30-5.56"
ATT.Description = [[]]
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/ar/grau556/cod2019_ar_grau556_xmags.png", "mips smooth")
ATT.AutoStats = true

ATT.Free = false


ATT.Model = "models/weapons/cod2019/attachs/weapons/cr56amax/attachment_vm_ar_grau556_mag.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_cr56_mag"}
ATT.ActivateElements = {"mag_none"}

-- ATT.ClipSizeAdd = 30
ATT.RPMMult = 1.1
ATT.DamageMaxMult = 0.89
ATT.DamageMinMult = 0.85
ATT.RecoilMult = 0.93

ATT.ShootSound = "Cod2019.grau556.fire"
ATT.ShootSoundIndoor = "Cod2019.grau556.fire"

ATT.ShootSoundSilenced = "Cod2019.grau556.fire.s"
ATT.ShootSoundSilencedIndoor = "Cod2019.grau556.fire.s"

ATT.PPVehicleDamageMult = 0.88
ARC9.LoadAttachment(ATT, "cod2019_cr56_mag_grau552")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS 11.8\" Squall"
ATT.CompactName = "FSS 11.8"
ATT.Description = [[Lightweight shroud and large bore barrel reduce weight for improved handling at the cost of muzzle velocity.]]
ATT.Icon = Material("entities/attachs/ar/cr56armax/cod2019_ar_cr56armax_barlight.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/cr56amax/attachment_vm_ar_galima_barlight.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_cr56_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","rail_grip","rail_laser"}
ATT.ModelOffset = Vector(0, 0, 0)

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["grip"] or swep:GetElements()["grip_angled"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-0.5, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.95
	ATT.SprintToFireTimeMult = 0.95
	ATT.RangeMaxMult = 0.9
	ATT.RangeMinMult = 0.9
	ATT.SpreadMult = 0.9


ARC9.LoadAttachment(ATT, "cod2019_cr56_barrel_light")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Zodiac S440"
ATT.CompactName = "XRK Zodiac"
ATT.Description = [[Achieve the pinnacle of range with this precision barrel from XRK. Superior muzzle velocity and stabilization at the cost of agility.]]
ATT.Icon = Material("entities/attachs/ar/cr56armax/cod2019_ar_cr56armax_barlong.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/cr56amax/attachment_vm_ar_galima_barlong.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 0
ATT.Category = "cod2019_cr56_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","rail_grip","rail_laser"}
ATT.ModelOffset = Vector(0, 0, 0)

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
            Pos = Vector(6, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.15
	ATT.SprintToFireTimeMult = 1.15
	ATT.RecoilMult = 0.9
	ATT.RangeMaxMult = 1.15
	ATT.RangeMinMult = 1.15


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(4.5, 6, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(4.5, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_cr56_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "FSS 8.3\" Intruder"
ATT.CompactName = "FSS 8.3\""
ATT.Description = [[Short, compact barrel sacrifices accuracy and range for speed and accuracy. Excels in CQB and room clearing.]]
ATT.Icon = Material("entities/attachs/ar/cr56armax/cod2019_ar_cr56armax_barshort.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_cr56_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none","rail_grip","rail_laser"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/cr56amax/attachment_vm_ar_galima_barshort.mdl"
ATT.BoneMerge = false

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.DrawFunc = function(swep, model, wm)
    if swep:GetElements()["muzzle"] then
        model:SetBodygroup(1,1)
    end
    if swep:GetElements()["grip"] or swep:GetElements()["grip_angled"] then
        model:SetBodygroup(2,1)
    end
end

ATT.Element = {
    AttPosMods = {
        [1] = { -- Muzzle
            Pos = Vector(-4, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.DeployTimeMult = 0.9
	ATT.RecoilMult = 1.1
	ATT.RangeMaxMult = 0.9
	ATT.RangeMinMult = 0.9


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-2, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-2, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_cr56_barrel_short")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "45 Round Mags"
ATT.CompactName = "45-Round"
ATT.Description = [[High capacity magazines hold 45 rounds with a moderate weight increase.]]
ATT.Icon = Material("entities/attachs/ar/cr56armax/cod2019_ar_cr56armax_xmag.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = {"cod2019_cr56_mag"}
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/cr56amax/attachment_vm_ar_galima_xmag.mdl"
ATT.BoneMerge = true
--ATT.ModelOffset = Vector(1, 0, 1)


ATT.BulletBones = {
    [1] = {"j_bullet1","j_ammo1"},
    [2] = {"j_bullet2","j_ammo2"},
	[3] = {"j_bullet3","j_ammo3"},
	[4] = {"j_bullet4","j_ammo4"},
}

ATT.ClipSizeAdd = 15

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.SprintToFireTimeMult = 1.05
	ATT.ReloadTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_cr56_mag_xmag")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "M67 10-R Mags"
ATT.CompactName = "M67 10-R"
ATT.Description = [[10 rounds of 7.62 M67 ammunition designed for increased muzzle velocity, improved accuracy, and superior damage. Weapon defaults to semi-auto.]]
ATT.Icon = Material("entities/attachs/ar/cr56armax/cod2019_ar_cr56armax_smag.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = {"cod2019_cr56_mag"}
ATT.ActivateElements = {"mag_none","mag_smag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/cr56amax/attachment_vm_ar_galima_smag.mdl"
ATT.BoneMerge = true

ATT.ClipSizeAdd = -20

ATT.Firemodes = {
	{
		Mode = 1,
		PoseParam = 1,
	},
}

 -- Regular Stats
	ATT.RPM = 332
	ATT.AimDownSightsTimeMult = 0.85
	ATT.RecoilUpMult = 1.3
	ATT.DamageMaxMult = 1.72
	ATT.DamageMinMult = 1.84
	ATT.RangeMaxMult = 1.51


ATT.PPVehicleDamageMult = 1.24
ARC9.LoadAttachment(ATT, "cod2019_cr56_mag_m67")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "XRK Gatekeeper"
ATT.CompactName = "XRK Gatekeeper"
ATT.Description = [[The most stable stock available, provides exceptional control while aiming at the cost of mobility.]]
ATT.Icon = Material("entities/attachs/ar/cr56armax/cod2019_ar_cr56armax_stocksn.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_cr56_stock"
ATT.ActivateElements = {"stock_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/cr56amax/attachment_vm_ar_galima_stocksn.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.2
	ATT.DeployTimeMult = 1.2
	ATT.RecoilUpMult = 0.84
	ATT.RecoilSideMult = 0.84


ARC9.LoadAttachment(ATT, "cod2019_cr56_stock_sniper")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "CR-56 EXO"
ATT.CompactName = "EXO"
ATT.Description = [[Ultralight stock speeds up weapon handling and movement at the expense of aiming stability.]]
ATT.Icon = Material("entities/attachs/ar/cr56armax/cod2019_ar_cr56armax_stockskel.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_cr56_stock"
ATT.ActivateElements = {"stock_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/cr56amax/attachment_vm_ar_galima_stockskel.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.88
	ATT.SprintToFireTimeMult = 0.85
	ATT.RecoilUpMult = 1.1
	ATT.RecoilSideMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_cr56_stock_vlight")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "No Stock"
ATT.CompactName = "N/A"
ATT.Description = [[The ultimate run and gun modification when agility is more important than precision. Removing the stock greatly increases movement.]]
ATT.Icon = Material("entities/attachs/ar/cr56armax/cod2019_ar_cr56armax_stockno.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0.1
ATT.Category = "cod2019_cr56_stock"
ATT.ActivateElements = {"stock_none"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/cr56amax/attachment_vm_ar_galima_stockno.mdl"
ATT.BoneMerge = true

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.74
	ATT.DeployTimeMult = 0.74
	ATT.RecoilMult = 1.3


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, -1, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_cr56_stock_none")

//////////////////////////////////////////////// -- AN-94
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "AN-94 Factory X-438mm"
ATT.CompactName = "X-438mm"
ATT.Description = [[Experimental 438mm extended barrel pushes the operational limit of this weapon with progressive rate springs and a case hardened chrome-moly bore.]]
ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_barlong.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_barlong.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_an94_barrel"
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
            Pos = Vector(1.9, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.15
	ATT.SprintToFireTimeMult = 1.15
	ATT.DeployTimeMult = 1.1
	ATT.RecoilMult = 0.9
	ATT.RangeMaxMult = 1.25
	ATT.RangeMinMult = 1.25


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(1, 2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_an94_barrel_long")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "AN-94 Factory 330mm"
ATT.CompactName = "330mm"
ATT.Description = [[Factory installed 330mm barrel has a higher tension spring to compensate for the recoil dampening system's reduced travel. Designed for closer engagements.]]
ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_barshort.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_barshort.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_an94_barrel"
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
            Pos = Vector(-1.9, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.93
	ATT.SprintToFireTimeMult = 0.93
	ATT.DeployTimeMult = 0.9
	ATT.RecoilMult = 1.1
	ATT.RangeMaxMult = 0.9
	ATT.RangeMinMult = 0.9


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-1, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_an94_barrel_short")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "VLK AN-94 Sila"
ATT.CompactName = "Sila"
ATT.Description = [[After-market heavy duty polygonal rifled barrel extends range and bullet velocity. Anvil barrel guard prevents the extra weight from damaging the spring housing.]]
ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_barhvy.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_barhvy.mdl"
ATT.BoneMerge = true

ATT.SortOrder = 0
ATT.Category = "cod2019_an94_barrel"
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
            Pos = Vector(-0.1, 0, 0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.DeployTimeMult = 1.05
	ATT.RecoilUpMult = 0.94
	ATT.SpreadMult = 0.95


ARC9.LoadAttachment(ATT, "cod2019_an94_barrel_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "AN-94 Sonic Brake"
ATT.CompactName = "Sonic"
ATT.Description = [[Cutting edge muzzle brake mitigates hyperburst recoil without increasing the weapon's sound signature.]]
ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_brake.png", "mips smooth")
ATT.Free = false
ATT.AutoStats = true

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_brake.mdl"
ATT.BoneMerge = false

ATT.SortOrder = 1
ATT.Category = {"cod2019_an94_muzzle"}
ATT.ActivateElements = {"muzzle"}

ATT.MuzzleDevice_Priority = 2
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.07
	ATT.DeployTimeMult = 1.05
	ATT.RecoilSideMult = 0.9


ARC9.LoadAttachment(ATT, "cod2019_an94_muzzle_sonic")
----------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "AN-94 Factory Heavy"
ATT.CompactName = "Factory"
ATT.Description = [[Heavy duty stock with tactical comb. Keeps your aim steady for precision shots.]]
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_stockh.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_stockh.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_an94_stock"}
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.DeployTimeMult = 1.12
	ATT.RecoilUpMult = 0.85
	ATT.RecoilSideMult = 0.85


ARC9.LoadAttachment(ATT, "cod2019_an94_stock_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Folded Stock"
ATT.CompactName = "Folded"
ATT.Description = [[The ultimate run and gun modification when agility is more important than precision. Folding the stock greatly increases movement.]]
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_stockno.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Category = {"cod2019_an94_stock"}
ATT.ActivateElements = {"stock_retract"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.74
	ATT.DeployTimeMult = 0.74
	ATT.RecoilMult = 1.3


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(2, -2, 1) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-1, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_an94_stock_none")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "VLK PX-9 Pero"
ATT.CompactName = "Pero"
ATT.Description = [[Ultralight stock speeds up weapon handling and movement at the expense of aiming stability.]]
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_stockskel.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_stockskel.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_an94_stock"}
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.9
	ATT.SprintToFireTimeMult = 0.9
	ATT.DeployTimeMult = 0.9
	ATT.RecoilUpMult = 1.15
	ATT.RecoilSideMult = 1.15


ARC9.LoadAttachment(ATT, "cod2019_an94_stockskel")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "POS-M3 Thermal Scope"
ATT.CompactName = "POS-M3"
ATT.Description = "Advanced 3.25x Gen 3 night vision with thermal overlay for enhanced situational awareness. Not compatible with Night Vision Goggles."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_thermal.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_thermal.mdl"
ATT.ModelOffset = Vector(-2.55, 0, 0.1)

ATT.Category = {"cod2019_an94_optic"}
ATT.ActivateElements = {"optic","scope_sniper","optic_scope","optic_thermal"}
--ATT.Folder = ARC9:GetPhrase("mw19_folder_scope")

ATT.Sights = {
    {
        Pos = Vector(0.105, 6, -1),
        Ang = Angle(0, 0, 0),
        Magnification = 1.15,
        ViewModelFOV = 38,
        IgnoreExtra = false
    },
}

ATT.RTScope = true
ATT.RTScopeSubmatIndex = 4
ATT.RTScopeMagnification = 3.25
ATT.ScopeScreenRatio = 450/1080
ATT.RTScopeReticle = Material("hud/arc9_cod2019/reticles2/rt/reticle_anovember94_default.png", "mips smooth")
ATT.RTScopeReticleScale = 1
ATT.RTScopeColorable = false
ATT.RTScopeShadowIntensity = 5
ATT.RTScopeNoPP = false
ATT.RTScopeMotionBlur = true

ATT.RTScopeFLIR = true
ATT.RTScopeFLIRSolid = false -- Solid color FLIR instead of like a shaded look
ATT.RTScopeFLIRCCCold = { -- Color correction drawn only on FLIR targets
    ["$pp_colour_addr"] = 0.15,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 1.1,
    ["$pp_colour_brightness"] = 0.25,
    ["$pp_colour_contrast"] = 0.12,
    ["$pp_colour_colour"] = 0.5,
    ["$pp_colour_mulr"] = 0.1,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 1
}
ATT.RTScopeFLIRCCHot = { -- Color correction drawn only on FLIR targets
    ["$pp_colour_addr"] = 1,
    ["$pp_colour_addg"] = 0.06,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = -0.7,
    ["$pp_colour_contrast"] = 1.75,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0
}

local noise = Material("models/cod2019/shared/mw19_thermalnoise")

ATT.RTScopeDrawFunc = function(swep, rtsize)
cam.Start2D()
surface.SetMaterial(noise)
surface.SetDrawColor(255, 255, 255, 255)
surface.DrawTexturedRect(ScrW() * 0, ScrH() * 0, ScrW() * 1, ScrH() * 1)
cam.End2D()

--DrawBloom( 0.65, 2, 9, 9, 1, 1, 1, 1, 1 )
end

ATT.CustomPros = {
   [ ARC9:GetPhrase("mw19_optic_stat_zoom") ] = "3.25x"
}

 -- Regular Stats
    ATT.AimDownSightsTimeMult = 1.15


ARC9.LoadAttachment(ATT, "cod2019_an94_optic_thermal")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "45 Round Mags"
ATT.CompactName = "45-Round"
ATT.Description = [[High capacity magazines hold 45 rounds with a moderate weight increase.]]
ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_xmags.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = {"cod2019_an94_mag"}
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_xmags.mdl"
ATT.BoneMerge = true
--ATT.ModelOffset = Vector(1, 0, 1)


ATT.BulletBones = {
    [1] = {"j_bullet1","j_ammo1"},
    [2] = {"j_bullet2","j_ammo2"},
	[3] = {"j_bullet3","j_ammo3"},
	[4] = {"j_bullet4","j_ammo4"},
}

ATT.ClipSizeAdd = 15

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.05
	ATT.SprintToFireTimeMult = 1.05
	ATT.ReloadTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_an94_mag_45")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "60 Round Casket Mags"
ATT.CompactName = "60-Round"
ATT.Description = [[High capacity magazines hold 60 rounds with a moderate weight increase.]]
ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_xmagslrg.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = {"cod2019_an94_mag"}
ATT.ActivateElements = {"mag_none","mag_xmagslrg"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_xmagslrg.mdl"
ATT.BoneMerge = true
--ATT.ModelOffset = Vector(1, 0, 1)


ATT.BulletBones = {
    [1] = {"j_bullet1","j_ammo1"},
    [2] = {"j_bullet2","j_ammo2"},
	[3] = {"j_bullet3","j_ammo3"},
	[4] = {"j_bullet4","j_ammo4"},
}

ATT.ClipSizeAdd = 30

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.SprintToFireTimeMult = 1.1
	ATT.DeployTimeMult = 1.1
	ATT.ReloadTimeMult = 1.15


ARC9.LoadAttachment(ATT, "cod2019_an94_mag_60")
--------------------------------------------------------------------------------------- AK-47 Support
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "5.45x39mm 45-Round Mag"
ATT.CompactName = "45R 5.45"
ATT.Description = [[High capacity magazines hold 45 rounds with a moderate weight increase.]]
ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_xmags.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = {"cod2019_ak47_mag"}
ATT.ActivateElements = {"mag_none","mag_545"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_xmags.mdl"
ATT.BoneMerge = true


ATT.ShootSound = "Cod2019.ak47.smgcal.fire"
ATT.ShootSoundIndoor = "Cod2019.ak47.smgcal.fire"

-- Non-Silenced Outside
ATT.LayerSound = "Layer_AR.Outside"
ATT.AtmosSound = "Distant_AR3.Outside"
-- Non-Silenced Inside
ATT.LayerSoundIndoor = "Layer_AR.Inside"
ATT.AtmosSoundIndoor = "Distant_AR.Inside"

ATT.BulletBones = {
    [1] = {"j_bullet1","j_ammo1"},
    [2] = {"j_bullet2","j_ammo2"},
	[3] = {"j_bullet3","j_ammo3"},
	[4] = {"j_bullet4","j_ammo4"},
}

ATT.ClipSizeAdd = 15

 -- Regular Stats
	ATT.RPM = 634
	ATT.DamageMaxMult = 0.91
	ATT.DamageMinMult = 0.86
	ATT.RangeMaxMult = 0.87
	ATT.RangeMinMult = 0.85
	ATT.ReloadTimeMult = 1.05
	ATT.ReloadTimeMult = 1.1
	ATT.SprintToFireTimeMult = 1.05
	ATT.AimDownSightsTimeMult = 1.05


ARC9.LoadAttachment(ATT, "cod2019_an94_mag_45_ak47")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "5.45x39mm 60 Round Casket Mag"
ATT.CompactName = "60R 5.45"
ATT.Description = [[High capacity magazines hold 60 rounds with a moderate weight increase.]]
ATT.Icon = Material("entities/attachs/ar/an94/cod2019_ar_anov94_xmagslrg.png", "mips smooth")
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = {"cod2019_ak47_mag"}
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.Model = "models/weapons/cod2019/attachs/weapons/an94/attachment_vm_ar_anov94_xmagslrg.mdl"
ATT.BoneMerge = true


ATT.ShootSound = "Cod2019.ak47.smgcal.fire"
ATT.ShootSoundIndoor = "Cod2019.ak47.smgcal.fire"

-- Non-Silenced Outside
ATT.LayerSound = "Layer_AR.Outside"
ATT.AtmosSound = "Distant_AR3.Outside"
-- Non-Silenced Inside
ATT.LayerSoundIndoor = "Layer_AR.Inside"
ATT.AtmosSoundIndoor = "Distant_AR.Inside"

ATT.BulletBones = {
    [1] = {"j_bullet1","j_ammo1"},
    [2] = {"j_bullet2","j_ammo2"},
	[3] = {"j_bullet3","j_ammo3"},
	[4] = {"j_bullet4","j_ammo4"},
}

ATT.ClipSizeAdd = 30

 -- Regular Stats
	ATT.RPM = 634
	ATT.DamageMaxMult = 0.91
	ATT.DamageMinMult = 0.86
	ATT.RangeMaxMult = 0.87
	ATT.RangeMinMult = 0.85
	ATT.ReloadTimeMult = 1.1
	ATT.SprintToFireTimeMult = 1.1
	ATT.AimDownSightsTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_an94_mag_60_ak47")

//////////////////////////////////////////////// -- AS VAL
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "VLK 200mm Osa"
ATT.CompactName = "VLK 200mm"
ATT.Description = [[After-market monolithic integrally suppressed barrel with an aluminum honeycombed shroud significantly increased muzzle velocity and range.]]
ATT.SortOrder = 1
ATT.Icon = Material("entities/attachs/ar/asval/cod2019_ar_asval_barhvy.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/asval/attachment_vm_ar_valpha_barhvy.mdl"
ATT.BoneMerge = true

ATT.Category = "cod2019_asval_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.11
	ATT.RecoilMult = 1.1
	ATT.RangeMaxMult = 1.12


ARC9.LoadAttachment(ATT, "cod2019_asval_barrel_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Stovl SOF"
ATT.CompactName = "Stovl SOF"
ATT.Description = [[Designed for special forces' raids and reconnaissance, a proprietary monocore provides quality sound suppression in a shorter barrel.]]
ATT.SortOrder = 1
ATT.Icon = Material("entities/attachs/ar/asval/cod2019_ar_asval_barlight.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/asval/attachment_vm_ar_valpha_barlight.mdl"
ATT.BoneMerge = true
ATT.LHIK_Priority = 2
ATT.LHIK = true

ATT.Category = "cod2019_asval_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.Element = {
    AttPosMods = {
        [3] = { -- Laser
            Pos = Vector(-3, 2.04, 1.15),
            Ang = Angle(0,0,0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.87
	ATT.DeployTimeMult = 0.8
	ATT.RecoilKickMult = 1.125
	ATT.RangeMaxMult = 0.9


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-3, -2, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-3, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_asval_barrel_light")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "VLK 105mm Sova"
ATT.CompactName = "VLK 105mm"
ATT.Description = [[Lightweight and stealthy, titanium baffles and an aluminium shroud improve weapon maneuvering.]]
ATT.SortOrder = 1
ATT.Icon = Material("entities/attachs/ar/asval/cod2019_ar_asval_barshort.png", "mips smooth")
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/asval/attachment_vm_ar_valpha_barshort.mdl"
ATT.BoneMerge = true
ATT.LHIK_Priority = 2
ATT.LHIK = true

ATT.Category = "cod2019_asval_barrel"
ATT.ActivateElements = {"barrel_none","muzzle_none"}

ATT.MuzzleDevice = true -- set to true if you want to use this to emit particles
ATT.MuzzleDevice_Priority = 2

ATT.Element = {
    AttPosMods = {
        [3] = { -- Laser
            Pos = Vector(-3.2, 2.04, 1.15),
            Ang = Angle(0,0,0),
        }
    }
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.88
	ATT.DeployTimeMult = 0.87
	ATT.RecoilKickMult = 1.125
	ATT.RangeMaxMult = 0.95


ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-4, -4, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-4, 0, 0) end

ARC9.LoadAttachment(ATT, "cod2019_asval_barrel_short")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "30-Round Mags"
ATT.CompactName = "30-R"
ATT.Description = [[30-round mags for the AS VAL.]]
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/ar/asval/cod2019_ar_asval_xmags.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/asval/attachment_vm_ar_valpha_xmags.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_asval_mag"}
ATT.ActivateElements = {"mag_none","mag_xmag"}

ATT.BulletBones = {
    [1] = "j_bullet1",
    [2] = "j_bullet2",
    [3] = "j_bullet3",
}

ATT.ClipSizeAdd = 10

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.1
	ATT.RecoilMult = 1.05
	ATT.ReloadTimeMult = 1.1


ARC9.LoadAttachment(ATT, "cod2019_asval_mag_30")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "SPP 10-R Mags"
ATT.CompactName = "SPP 10-R"
ATT.Description = [[10 rounds of 9×39mm SPP armor-piercing ammunition designed for increased penetration, improved accuracy, and superior damage. Weapon defaults to semi-auto.]]
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/ar/asval/cod2019_ar_asval_smags.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/asval/attachment_vm_ar_valpha_smags.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_asval_mag"}
ATT.ActivateElements = {"mag_none","mag_smag"}

ATT.BulletBones = {
    [1] = "j_bullet1",
    [2] = "j_bullet2",
    [3] = "j_bullet3",
}

ATT.ClipSizeAdd = -10

ATT.Firemodes = {
	{
		Mode = 1,
		PoseParam = 1,
	},
}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.93
	ATT.DeployTimeMult = 0.88
	ATT.DamageMaxMult = 2.02
	ATT.DamageMinMult = 2.17
	ATT.RangeMaxMult = 1.68
ATT.RPM = 385
ATT.RangeMinMult = 1.45

ATT.PPVehicleDamageMult = 1.42
ARC9.LoadAttachment(ATT, "cod2019_asval_mag_10")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "VLK Vintazh"
ATT.CompactName = "VLK Vintazh"
ATT.Description = [[Classic wooden stock renowned for stability.]]
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/ar/asval/cod2019_ar_asval_stockh.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/asval/attachment_vm_ar_valpha_stockh.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_asval_stock"}
ATT.ActivateElements = {"stock_none","pistgrip_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.12
	ATT.RecoilUpMult = 0.91
	ATT.RecoilSideMult = 0.91


ARC9.LoadAttachment(ATT, "cod2019_asval_stock_heavy")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Stovl 6P30 Skelet"
ATT.CompactName = "Skelet"
ATT.Description = [[Ultralight stock speeds up weapon handling and movement at the expense of aiming stability.]]
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/ar/asval/cod2019_ar_asval_stockskel.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/asval/attachment_vm_ar_valpha_stockskel.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_asval_stock"}
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 0.87
	ATT.DeployTimeMult = 0.92
	ATT.RecoilUpMult = 1.11
	ATT.RecoilSideMult = 1.11


ARC9.LoadAttachment(ATT, "cod2019_asval_stock_vlight")
---------------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "VLK Strelok"
ATT.CompactName = "VLK Strelok"
ATT.Description = [[Precision Marksman stock provides exceptional accuracy and recoil dampening at the cost of agility.]]
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/ar/asval/cod2019_ar_asval_stocksn.png", "mips smooth")
ATT.AutoStats = true
ATT.Free = false

ATT.Model = "models/weapons/cod2019/attachs/weapons/asval/attachment_vm_ar_valpha_stocksn.mdl"
ATT.BoneMerge = true

ATT.Category = {"cod2019_asval_stock"}
ATT.ActivateElements = {"stock_none"}

 -- Regular Stats
	ATT.AimDownSightsTimeMult = 1.18
	ATT.DeployTimeMult = 1.16
	ATT.RecoilUpMult = 0.83
	ATT.RecoilSideMult = 0.83


ARC9.LoadAttachment(ATT, "cod2019_asval_stock_sniper")
