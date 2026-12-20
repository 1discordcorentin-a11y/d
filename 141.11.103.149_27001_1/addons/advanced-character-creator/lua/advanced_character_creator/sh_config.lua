-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/sh_config.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fbb654c7b91f67b0fb62a462b8464ead378de038c4567d3536e2f505d9065bd0

ACC2 = ACC2 or {}

--[[ If you use mysql you have to activate this and configure the mysql information and restart your server !! ]]
ACC2.Mysql = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5b8111a974124d353f0b39400cb6d1aa1457a81c48ef7b03f73ddcf148e58173

--[[ Which rank can have access to the admin configuration ]]
ACC2.AdminRank = {
    ["superadmin"] = true
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 37c6207f776dda736a617d005fb4a05fd79677f50fe191a0e646768de12a4f98

--[[ Do you want to disable the synchronisation menu when you join the server ]]
ACC2.DisableSyncMenu = false

--[[ All colors used on the addon ]]
ACC2.Colors = {
    ["black"] = Color(0, 0, 0),
    ["blackpurple"] = Color(23, 20, 35, 245),
    ["blackpurple255"] = Color(23, 20, 35),
    ["black18200"] = Color(18, 30, 42, 200),
    ["black18220"] = Color(18, 30, 42, 220),
    ["grey"] = Color(150, 150, 150),
    ["grey30"] = Color(150, 150, 150, 30),
    ["grey69"] = Color(69, 67, 79, 255),
    ["grey84"] = Color(84, 84, 88, 140),
    ["green97"] = Color(97, 181, 111),
    ["grey10010"] = Color(100, 100, 100, 10),
    ["grey10020"] = Color(100, 100, 100, 20),
    ["grey10050"] = Color(100, 100, 100, 50),
    ["grey134"] = Color(134, 119, 221, 20),
    ["grey187"] = Color(187, 178, -8, 108),
    ["notifycolor"] = Color(54, 140, 220),
    ["purple"] = Color(81, 56, 237),
    ["purple100"] = Color(81, 56, 237, 100),
    ["purple3"] = Color(81, 56, 237, 3),
    ["purple51"] = Color(84, 85, 165, 51),
    ["purple55"] = Color(55, 39, 134),
    ["purple84"] = Color(84, 86, 165),
    ["purple99"] = Color(99, 79, 210),
    ["purple120"] = Color(81, 56, 237, 100),
    ["red150"] = Color(255, 0, 0, 50),
    ["red"] = Color(255, 0, 0, 255),
    ["red202"] = Color(202, 77, 68),
    ["speedoRed"] = Color(237, 56, 56),
    ["white"] = Color(248, 247, 252),
    ["white0"] = Color(255, 255, 255, 0),
    ["white1"] = Color(255, 255, 255, 1),
    ["white2"] = Color(248, 247, 252, 2),
    ["white5"] = Color(248, 247, 252, 5),
    ["white10"] = Color(248, 247, 252, 10),
    ["white20"] = Color(248, 247, 252, 20),
    ["white30"] = Color(248, 247, 252, 5),
    ["white50"] = Color(248, 247, 252, 50),
    ["white80"] = Color(248, 247, 252, 80),
    ["white80248"] = Color(248, 247, 252, 80),
    ["white100"] = Color(248, 247, 252, 100),
    ["white120"] = Color(248, 247, 252, 120),
    ["white200"] = Color(248, 247, 252, 200),
    ["white200255"] = Color(200, 200, 200),
    ["white220"] = Color(255, 255, 255, 220),
    ["white250250"] = Color(250, 250, 250),
    ["white255200"] = Color(255, 255, 255, 200),
    ["white255"] = Color(255, 255, 255, 255),
    ["yellow"] = Color(183, 158, 55, 255),
    ["red45"] = Color(190, 45, 45),
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f33e62aab323c658dae9ac391d5e9f9c8a1cf139043da4f3fe1a7cead7b727f9

