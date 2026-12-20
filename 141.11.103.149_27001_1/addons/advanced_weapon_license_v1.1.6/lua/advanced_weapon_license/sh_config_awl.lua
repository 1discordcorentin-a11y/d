-- oink.industries
-- lua source: addons/advanced_weapon_license_v1.1.6/lua/advanced_weapon_license/sh_config_awl.lua
/*
    Addon id: 298e22d1-de1d-4fc5-8779-0cba05488946
    Version: v1.1.6 (stable)
*/


AWLicense = AWLicense or {}
AWLicense.PlayerLicense = AWLicense.PlayerLicense or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5ad33aec4aac76d05cffc36a7a7e0a7f0c48faf25ae23d1dbc1e3cf2df0c5a25

// Warning when you activate mysql you have to configure all information in the folder server/sv_function.lua
// You have also to restart the server before configure anything 

// If you want to configure new question you can go ingame and do the command /awlconfig 

AWLicense.Mysql = false -- SQLite = false or MYSQL = true 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cdd0b1d1a6df05999ab1623abdbc4afa3f55feb2df2cf31561d3f4e3d025443

AWLicense.Lang = "fr" -- Choose the langage of the addon ( en, fr, tr, ru )

AWLicense.ActivateCheck = true -- Can give his license to the player

AWLicense.AdminRank = { -- Admin Ranks ( Ranks can have access to the admin menu and can give weapon license )
    ["superadmin"] = true,
    ["cofonda"] = true, 
}

AWLicense.CanGiveLicense = { -- Which job can give weapon license or remove it ? 
    ["Civil Protection"]  = true, 
    ["Civil Protection Chief"] = true, 
}

AWLicense.NeedPractice = true -- Does the player need to pass the practice

AWLicense.CompletePourcent = 50 -- This is the pourcent of good response needed for the theory test 

AWLicense.TimePractice = 20 -- This is the time of the practical test 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6392f6dcb0886a10e8e5ecf8d8bbe8ad1e584d8514a38c8b72837a6359aa9c9

AWLicense.TargetScore = 3 -- how much target you have to hit during the TimePractice for sucess your practical test 

AWLicense.GiveLicense = false -- Give the license when the player spawn 

AWLicense.DeleteLicenseLeave = false -- Delete all license if the player leave the server
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6392f6dcb0886a10e8e5ecf8d8bbe8ad1e584d8514a38c8b72837a6359aa9c9

AWLicense.DeleteLicenseDeath = false -- Delete all license if the player death

AWLicense.RefundLicense = 75 -- Pourcent of money who receive the player when he stop the test 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cdd0b1d1a6df05999ab1623abdbc4afa3f55feb2df2cf31561d3f4e3d025443

AWLicense.RetryTime = 10 -- The waiting time when you failed the test 

AWLicense.CommandAdmin = "/awlconfig" -- the command for open the admin menu 

