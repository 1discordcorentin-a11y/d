-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/binoculars/entries/rpw_binoculars_pack_autorun.lua
return function(...)
if (GetConVar( "rpw_binoculars_hold" ) == nil) then	CreateConVar( "rpw_binoculars_hold", 1, FCVAR_ARCHIVE, "0 or 1, whether or not binoculars are toggle-to-use rather than hold-to-use." )endfunction rpw_PopulateOptionsMenu_Binoculars( CPanel )	CPanel:AddControl( "Checkbox", { Label = "Maintenir pour viser", Command = "rpw_binoculars_hold" } )endhook.Add("AddToolMenuCategories", "RPW.Binoculars.Category", function()	spawnmenu.AddToolCategory("Options", "ProjetPatate", "Projet Patate")end)hook.Add( "PopulateToolMenu", "rpw_PopulateOptionsMenu_Binoculars", function()	spawnmenu.AddToolMenuOption( "Options", "ProjetPatate", "RPW_Binoculars", "Jumelles", "", "", rpw_PopulateOptionsMenu_Binoculars )end )
end

