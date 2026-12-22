-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/common/attachments_bulk/mw19_shared_muzzles.lua
local ATT = {}
//////////////////////////////////////////////// -- Muzzle Attachments
/////////////////////////// -- Shared

//////////////////////////////////////////////// -- Muzzle Brakes

local statsbrake = { -- Shared stats for Muzzle Brake
	gmod = {
		AimDownSightsTimeAdd = 0.07,
		VisualRecoilMult = 0.88,
		RecoilMult = 0.88,
	},
	wz = {
		AimDownSightsTimeAdd = 0.07,
		VisualRecoilMult = 0.88,
		RecoilMult = 0.88,
	},
}

/////////////////////////// -- cod2019_attach_muzzlebrake01
ATT = {}

ATT.PrintName = "Muzzle Brake"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_muzzlebrake01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_muzzle"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_muzzlebrake01.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	table.Merge(ATT, statsbrake.gmod)


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzlebrake01")

/////////////////////////// -- cod2019_attach_muzzlebrake02
ATT = {}

ATT.PrintName = "Muzzle Brake"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_muzzlebrake02.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_muzzle"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_muzzlebrake02.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	table.Merge(ATT, statsbrake.gmod)


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzlebrake02")

/////////////////////////// -- cod2019_attach_muzzlebrake03
ATT = {}

ATT.PrintName = "Muzzle Brake"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_muzzlebrake03.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_muzzle"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_muzzlebrake03.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	table.Merge(ATT, statsbrake.gmod)


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzlebrake03")

//////////////////////////////////////////////// -- Breacher Devices

local statsbreach = { -- Shared stats for Breacher Devices
	gmod = {
		BashDamageAdd = 45,
		AimDownSightsTimeAdd = 0.1,
	},
	wz = {
		BashDamageAdd = 45,
		AimDownSightsTimeAdd = 0.1,
	},
}

/////////////////////////// -- cod2019_attach_muzzlemelee01
ATT = {}

ATT.PrintName = "Breacher Device"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_muzzlemelee01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_muzzle"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_muzzlemelee01.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	table.Merge(ATT, statsbreach.gmod)


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzlemelee01")

/////////////////////////// -- cod2019_attach_muzzlemelee02
ATT = {}

ATT.PrintName = "Breacher Device"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_muzzlemelee02.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_muzzle"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_muzzlemelee02.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	table.Merge(ATT, statsbreach.gmod)


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzlemelee02")

//////////////////////////////////////////////// -- Flash Guards

local statsflash = { -- Shared stats for Flash Guards
	gmod = {
		AimDownSightsTimeAdd = 0.04,
	},
	wz = {
		AimDownSightsTimeAdd = 0.04,
	},
}

/////////////////////////// -- cod2019_attach_flashhider01
ATT = {}

ATT.PrintName = "Flash Guard"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_flashhider01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_muzzle"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_flashhider01.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true
ATT.NoFlash = true

 -- Regular Stats
	table.Merge(ATT, statsflash.gmod)


ARC9.LoadAttachment(ATT, "cod2019_attach_flashhider01")

/////////////////////////// -- cod2019_attach_flashhider02
ATT = {}

ATT.PrintName = "Flash Guard"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_flashhider02.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_muzzle"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_flashhider02.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true
ATT.NoFlash = true

 -- Regular Stats
	table.Merge(ATT, statsflash.gmod)


ARC9.LoadAttachment(ATT, "cod2019_attach_flashhider02")

/////////////////////////// -- cod2019_attach_flashhider03
ATT = {}

ATT.PrintName = "Flash Guard"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_flashhider03.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_muzzle"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_flashhider03.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true
ATT.NoFlash = true

 -- Regular Stats
	table.Merge(ATT, statsflash.gmod)


ARC9.LoadAttachment(ATT, "cod2019_attach_flashhider03")

/////////////////////////// -- cod2019_attach_flashhider04
ATT = {}

ATT.PrintName = "Flash Guard"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_flashhider05.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_muzzle"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_flashhider04.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true
ATT.NoFlash = true

 -- Regular Stats
	table.Merge(ATT, statsflash.gmod)


ARC9.LoadAttachment(ATT, "cod2019_attach_flashhider04")

//////////////////////////////////////////////// -- Shotgun Muzzles
/////////////////////////// -- cod2019_attach_muzzlebrake_shgn01
ATT = {}

ATT.PrintName = "Muzzle Brake"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_muzzlebrake_shgn01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_muzzle_shot"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_muzzlebrake_shgn01.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.011
	ATT.VisualRecoilMult = 0.88
	ATT.RecoilMult = 0.88


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzlebrake_shgn01")

/////////////////////////// -- cod2019_attach_romeo870_choke
ATT = {}

ATT.PrintName = "Choke"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_romeo870_choke.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_muzzle_shot"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_sh_romeo870_choke.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.010
	ATT.VisualRecoilMult = 1.1
	ATT.RecoilMult = 1.1
	ATT.SpreadSightsMult = 0.9
	ATT.SpreadMult = 0.9
	ATT.RangeMinMult = 0.96
	ATT.RangeMaxMult = 0.96


ARC9.LoadAttachment(ATT, "cod2019_attach_romeo870_choke")

/////////////////////////// -- cod2019_attach_compensator_shgn01
ATT = {}

ATT.PrintName = "Compensator"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_compensator_shgn01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_muzzle_shot"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_compensator_shgn01.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.011
	ATT.VisualRecoilMult = 0.75
	ATT.RecoilMult = 0.75


ARC9.LoadAttachment(ATT, "cod2019_attach_compensator_shgn01")

/////////////////////////// -- cod2019_attach_muzzlemelee_shgn01
ATT = {}

ATT.PrintName = "Muzzle Brake"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_muzzlemelee_shgn01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_muzzle_shot"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_muzzlemelee_shgn01.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.BashDamageAdd = 45
    ATT.AimDownSightsTimeAdd = 0.011


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzlemelee_shgn01")

/////////////////////////// -- cod2019_attach_flashhider_shtgn01
ATT = {}

ATT.PrintName = "Flash Guard"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_flashhider_shtgn01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_muzzle_shot"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_flashhider_shtgn01.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true
ATT.NoFlash = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.005


ARC9.LoadAttachment(ATT, "cod2019_attach_flashhider_shtgn01")

//////////////////////////////////////////////// -- Pistol Muzzles
/////////////////////////// -- cod2019_attach_compensator_pstl01
ATT = {}

ATT.PrintName = "Compensator"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_compensator_pstl01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_muzzle_pistols"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle","muzzle_comp"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_compensator_pstl01.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.005
	ATT.VisualRecoilMult = 0.75
	ATT.RecoilMult = 0.75


ARC9.LoadAttachment(ATT, "cod2019_attach_compensator_pstl01")

/////////////////////////// -- cod2019_attach_muzzlebrake_pstl01
ATT = {}

ATT.PrintName = "Muzzle Brake"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_muzzlebrake_pstl01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 1
ATT.Category = "cod2019_muzzle_pistols"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle","muzzle_comp"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_muzzlebrake_pstl01.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.07
	ATT.VisualRecoilMult = 0.88
	ATT.RecoilMult = 0.88


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzlebrake_pstl01")

/////////////////////////// -- cod2019_attach_flashhider_psl01
ATT = {}

ATT.PrintName = "Flash Guard"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_flashhider_pstl01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 2
ATT.Category = "cod2019_muzzle_pistols"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle","muzzle_comp"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/attachment_vm_flashhider_psl01.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true
ATT.NoFlash = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.002


ARC9.LoadAttachment(ATT, "cod2019_attach_flashhider_psl01")

//////////////////////////////////////////////// -- 725
/////////////////////////// -- Muzzles
/////////////// -- cod2019_attach_muzzle_db_brake
ATT = {}

ATT.PrintName = "Muzzle Brake"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_muzzlebrake_shgn01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_muzzle_shot_db"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/db/attachment_vm_sh_charlie725_muzzlebrake.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.012
	ATT.VisualRecoilMult = 0.88
	ATT.RecoilMult = 0.88


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzle_db_brake")

/////////////// -- cod2019_attach_muzzle_db_choke
ATT = {}

ATT.PrintName = "Choke"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_romeo870_choke.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 0
ATT.Category = "cod2019_muzzle_shot_db"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/db/attachment_vm_sh_charlie725_choke.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.011
	ATT.VisualRecoilMult = 1.1
	ATT.RecoilMult = 1.1
	ATT.SpreadMultSights = 0.7
	ATT.SpreadMult = 0.9
    ATT.RangeMinMult = 0.96
    ATT.RangeMaxMult = 0.96


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzle_db_choke")

////////////////////////////// -- 752 Muzzles
/////////////// -- cod2019_attach_muzzle_db_comp
ATT = {}

ATT.PrintName = "Compensator"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_compensator_shgn01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 0.15
ATT.Category = "cod2019_muzzle_shot_db"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/db/attachment_vm_sh_charlie725_comp.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.012
	ATT.VisualRecoilMult = 0.75
	ATT.RecoilMult = 0.75


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzle_db_comp")

/////////////// -- cod2019_attach_muzzle_db_melee
ATT = {}

ATT.PrintName = "Breacher Device"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_muzzlemelee_shgn01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 0.2
ATT.Category = "cod2019_muzzle_shot_db"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/db/attachment_vm_sh_charlie725_muzzlemelee.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true

 -- Regular Stats
	ATT.BashDamageAdd = 45
    ATT.AimDownSightsTimeAdd = 0.016


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzle_db_melee")

/////////////// -- cod2019_attach_muzzle_db_hider
ATT = {}

ATT.PrintName = "Flash Guard"
ATT.Description = ""
ATT.Icon = Material("entities/attachs/cod2019_muzzle_flashhider_shtgn01.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Free = false

ATT.SortOrder = 0.3
ATT.Category = "cod2019_muzzle_shot_db"
ATT.Folder = ARC9:GetPhrase("mw19_folder_muzzle")
ATT.ActivateElements = {"muzzle"}

ATT.Model = "models/weapons/cod2019/attachs/muzzles/db/attachment_vm_sh_charlie725_flashhider.mdl"

ATT.MuzzleDevice_Priority = 10
ATT.MuzzleDevice = true
ATT.NoFlash = true

 -- Regular Stats
	ATT.AimDownSightsTimeAdd = 0.006


ARC9.LoadAttachment(ATT, "cod2019_attach_muzzle_db_hider")

