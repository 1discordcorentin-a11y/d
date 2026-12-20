-- oink.industries
-- lua source: addons/advanced_weapon_license_v1.1.6/lua/advanced_weapon_license/sh_advanced_config.lua
/*
    Addon id: 298e22d1-de1d-4fc5-8779-0cba05488946
    Version: v1.1.6 (stable)
*/

AWLicense.Theory = AWLicense.Theory or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cdd0b1d1a6df05999ab1623abdbc4afa3f55feb2df2cf31561d3f4e3d025443
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

AWLicense.Theory[1] = {
    ["Name"] = "Fusil d'assaut", 
    ["Price"] = 12900,
    ["LogoMat"] = Material("advanced_weapon_license/awl_assault.png"),
    ["Icon"] =  Material("advanced_weapon_license/awl_rifle01_card.png"),
    ["WeaponClass"] = "tfa_ins2_m4a1",
    ["Activate"] = 1,
    ["Information"] = 1,
    ["Questions"] = {
        [1] = {
            ["Image"] = "http://image.noelshack.com/fichiers/2021/10/2/1615314615-5eac01305b4fa.jpg",
            ["Statement"] = "Do you have the right to defend yourself ?",
            ["Answers"] = {
                [1] = "I have the right to kill this person",
                [2] = "I don't have the right to kill this person",
                [3] = "I have the right to shoot in the air",
                [4] = "I can just insult him",
            },
            ["GoodAnswer"] = 1,
            ["Base"] = true, 
        },
        [2] = {
            ["Image"] = "http://image.noelshack.com/fichiers/2021/09/2/1614708520-https-specials-images-forbesimg-com-imageserve-1026205392-0x0.jpg",
            ["Statement"] = "Do you have the right to shoot in your house ?",
            ["Answers"] = {
                [1] = "Yes I can to test my weapon",
                [2] = "No I can't because it can be dangerous",
                [3] = "Yes I can to play with my children",
                [4] = "I don't know",
            },
            ["GoodAnswer"] = 2,
            ["Base"] = true, 
        },
    },
}

AWLicense.Theory[2] = {
    ["Name"] = "Fusil a pompe", 
    ["Price"] = 7850,
    ["LogoMat"] = Material("advanced_weapon_license/awl_shotgun.png"),
    ["Icon"] = Material("advanced_weapon_license/awl_shotgun01_card.png"),
    ["WeaponClass"] = "tfa_ins2_nova",
    ["Activate"] = 1,
    ["Information"] = 2,
    ["Questions"] = {
        [1] = {
            ["Image"] = "http://image.noelshack.com/fichiers/2021/10/2/1615314615-5eac01305b4fa.jpg",
            ["Statement"] = "Do you have the right to defend yourself ?",
            ["Answers"] = {
                [1] = "I have the right to kill this person",
                [2] = "I don't have the right to kill this person",
                [3] = "I have the right to shoot in the air",
                [4] = "I can just insult him",
            },
            ["GoodAnswer"] = 1,
            ["Base"] = true, 
        },
        [2] = {
            ["Image"] = "http://image.noelshack.com/fichiers/2021/09/2/1614708520-https-specials-images-forbesimg-com-imageserve-1026205392-0x0.jpg",
            ["Statement"] = "Do you have the right to shoot in your house ?",
            ["Answers"] = {
                [1] = "Yes I can to test my weapon",
                [2] = "No I can't because it can be dangerous",
                [3] = "Yes I can to play with my children",
                [4] = "I don't know",
            },
            ["GoodAnswer"] = 2,
            ["Base"] = true, 
        },
    },
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6392f6dcb0886a10e8e5ecf8d8bbe8ad1e584d8514a38c8b72837a6359aa9c9

AWLicense.Theory[3] = {
    ["Name"] = "Fusil de précision", 
    ["Price"] = 22500,
    ["LogoMat"] = Material("advanced_weapon_license/awl_sniper.png"),
    ["Icon"] = Material("advanced_weapon_license/awl_sniper02_card.png"),
    ["WeaponClass"] = "tfa_ins2_k98",
    ["Activate"] = 1,
    ["Information"] = 3,
    ["Questions"] = {
        [1] = {
            ["Image"] = "http://image.noelshack.com/fichiers/2021/10/2/1615314615-5eac01305b4fa.jpg",
            ["Statement"] = "Do you have the right to defend yourself ?",
            ["Answers"] = {
                [1] = "I have the right to kill this person",
                [2] = "I don't have the right to kill this person",
                [3] = "I have the right to shoot in the air",
                [4] = "I can just insult him",
            },
            ["GoodAnswer"] = 1,
            ["Base"] = true, 
        },
        [2] = {
            ["Image"] = "http://image.noelshack.com/fichiers/2021/09/2/1614708520-https-specials-images-forbesimg-com-imageserve-1026205392-0x0.jpg",
            ["Statement"] = "Do you have the right to shoot in your house ?",
            ["Answers"] = {
                [1] = "Yes I can to test my weapon",
                [2] = "No I can't because it can be dangerous",
                [3] = "Yes I can to play with my children",
                [4] = "I don't know",
            },
            ["GoodAnswer"] = 2,
            ["Base"] = true, 
        },
    },
}

AWLicense.Theory[4] = {
    ["Name"] = "Arme de poing", 
    ["Price"] = 5000,
    ["LogoMat"] = Material("advanced_weapon_license/awl_gun.png"),
    ["Icon"] = Material("advanced_weapon_license/awl_pistol01_card.png"),
    ["WeaponClass"] = "tfa_ins2_glock_19",
    ["Activate"] = 1,
    ["Information"] = 4,
    ["Questions"] = {
        [1] = {
            ["Image"] = "http://image.noelshack.com/fichiers/2021/10/2/1615314615-5eac01305b4fa.jpg",
            ["Statement"] = "Do you have the right to defend yourself ?",
            ["Answers"] = {
                [1] = "I have the right to kill this person",
                [2] = "I don't have the right to kill this person",
                [3] = "I have the right to shoot in the air",
                [4] = "I can just insult him",
            },
            ["GoodAnswer"] = 1,
            ["Base"] = true, 
        },
        [2] = {
            ["Image"] = "http://image.noelshack.com/fichiers/2021/09/2/1614708520-https-specials-images-forbesimg-com-imageserve-1026205392-0x0.jpg",
            ["Statement"] = "Do you have the right to shoot in your house ?",
            ["Answers"] = {
                [1] = "Yes I can to test my weapon",
                [2] = "No I can't because it can be dangerous",
                [3] = "Yes I can to play with my children",
                [4] = "I don't know",
            },
            ["GoodAnswer"] = 2,
            ["Base"] = true, 
        },
    },
}

local tbl = table.Copy(AWLicense.Theory)
function AWLicense.GetBaseTableIndex(index)
    return tbl[index]
end

