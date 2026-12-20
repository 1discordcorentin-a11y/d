-- oink.industries
-- lua source: addons/pulse_printer/lua/autorun/compact_printer_darkrp.lua
-- ============================================================
--  COMPACT PRINTER - Entites DarkRP (menu F4 > Entites)
--  Charge automatiquement par l'addon, rien a copier ailleurs.
-- ============================================================
hook.Add("loadCustomDarkRPItems", "CompactPrinter_DarkRP", function()

    DarkRP.createEntity("Printer", {
        ent   = "compact_printer",
        model = "models/freeman/compact_printer.mdl",
        price = 400,
        max   = 1,
        cmd   = "buyprinter",
        allowed = {TEAM_CITOYEN, TEAM_MECHANIC, TEAM_ZMLAB_COOK, TEAM_COCAINE, TEAM_SECURITE, TEAM_VENDEUR, TEAM_BANQUIER, TEAM_CUISINIER, TEAM_MEDECIN, TEAM_AVOCAT, TEAM_TAXI},
    })

    DarkRP.createEntity("Encre Printer", {
        ent   = "compact_printer_ink",
        model = "models/freeman/compact_printer_ink.mdl",
        price = 40,
        max   = 10,
        cmd   = "buyprinterink",
        allowed = {TEAM_CITOYEN, TEAM_MECHANIC, TEAM_ZMLAB_COOK, TEAM_COCAINE, TEAM_SECURITE, TEAM_VENDEUR, TEAM_BANQUIER, TEAM_CUISINIER, TEAM_MEDECIN, TEAM_AVOCAT, TEAM_TAXI},
    })
end)

