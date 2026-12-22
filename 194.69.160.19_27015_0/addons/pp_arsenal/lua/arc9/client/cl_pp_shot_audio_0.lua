-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/client/cl_pp_shot_audio.lua
hook.Add("PopulateToolMenu", "ARC9_PP_ShotVolumeOption", function()
    spawnmenu.AddToolMenuOption("Options", "ARC9", "ARC9_PP_ShotVolume",
        "Volume des tirs", "", "", function(panel)
            local convar = GetConVar("arc9_shot_volume")
            PP.UI.Style(panel)
            local slider = PP.UI.VolumeControl(panel,"Volume des tirs",convar)
            panel:AddItem(slider)
            panel:AddItem(PP.UI.Label(panel,"Ce réglage s'applique aux tirs ARC9 proches, lointains et en boucle.","body"))
            panel:AddItem(PP.UI.Button(panel,"Rétablir 25 %",function() RunConsoleCommand("arc9_shot_volume","0.25") end))
        end)
end)

