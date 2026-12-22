-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/defcon/config/sh_config.lua
local config = RDV.DEFCON.Config()

config:AddDefcon(0, {
    Name = "Code Violet",
    Description = "Un incident interne est en cours dans la zone.",
    Color = Color(174, 76, 255)
})

config:AddDefcon(7, {
    Name = "Code Blanc",
    Description = "Situation normale, aucun incident signalé.",
    Color = Color(235, 244, 248)
})

config:AddDefcon(6, {
    Name = "Code 10-00",
    Description = "Rassemblement immédiat sur la position désignée.",
    Color = Color(255, 182, 193)
})

config:AddDefcon(5, {
    Name = "Code Rouge",
    Description = "Présence hostile confirmée dans la zone.",
    Color = Color(255, 72, 72)
})

config:AddDefcon(4, {
    Name = "Code Orange",
    Description = "Forces alliées et hostiles engagées dans la zone.",
    Color = Color(255, 150, 45)
})

config:AddDefcon(3, {
    Name = "Code Jaune",
    Description = "Présence nuisible ou menace potentielle signalée.",
    Color = Color(255, 214, 64)
})

config:AddDefcon(2, {
    Name = "Code Vert",
    Description = "Menace NRBC-A détectée sur zone.",
    Color = Color(61, 220, 138)
})

config:AddDefcon(1, {
    Name = "Code Bleu",
    Description = "Un ou plusieurs blessés sont signalés sur zone.",
    Color = Color(75, 160, 255)
})

config:SetPrefix({Appension = "ÉTAT OPÉRATIONNEL", Color = Color(0, 210, 230)})
config:SetModel("models/kingpommes/starwars/misc/palp_panel1.mdl")
config:SetAdjustment({W = 0, H = 0})
config:SetAdmins({"admin", "superadmin"})
config:DisplayChanger(true)
config:SetCommand("/code")

