-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/client/cl_pp_shot_range.lua
-- La table complète des réglages est chargée après les fichiers cl_pp_*.
timer.Simple(0, function()
    for _, group in ipairs(ARC9.SettingsTable) do
        if group.TabName == "Balistique" then
            for _, row in ipairs(group) do
                if row.convar == "shot_range" then return end
            end
            group[#group + 1] = {sv = true, type = "slider",
                text = "Portée maximale des tirs (mètres)",
                desc = "Réglage serveur : 100 mètres par défaut, de 1 à 1000 mètres. " ..
                    "Fondu sur les derniers 20 % et coupure à la limite. Les tirs du joueur restent audibles.",
                convar = "shot_range", min = 1, max = 1000, decimals = 0}
            return
        end
    end
end)

