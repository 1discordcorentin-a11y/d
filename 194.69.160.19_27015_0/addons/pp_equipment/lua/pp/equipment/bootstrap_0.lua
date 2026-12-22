-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/bootstrap.lua
if SERVER then
    AddCSLuaFile("pp/equipment/bootstrap.lua")
    AddCSLuaFile("pp/equipment/modules/shields/entries/ballistic_shields_loader.lua")
    AddCSLuaFile("pp/equipment/modules/avatar/ik/entries/client/cl_pp_ik_stability.lua")
    AddCSLuaFile("pp/equipment/modules/shield_generator/entries/client/cl_pp_shield_visibility.lua")
    AddCSLuaFile("pp/equipment/modules/shield_generator/entries/client/hexa_shield_color.lua")
    AddCSLuaFile("pp/equipment/modules/camouflage/entries/client/pp_camouflage_render.lua")
    AddCSLuaFile("pp/equipment/modules/rappel/entries/client/rappel_eon_client.lua")
    AddCSLuaFile("pp/equipment/modules/compat/runtime/entries/client/zz_pp_runtime_fixes_client.lua")
    AddCSLuaFile("pp/equipment/modules/shield_generator/entries/coral_shield_selector.lua")
    AddCSLuaFile("pp/equipment/modules/camouflage/entries/pp_camouflage.lua")
    AddCSLuaFile("pp/equipment/modules/police/baton/entries/pp_electric_baton.lua")
    AddCSLuaFile("pp/equipment/modules/police/restraints/entries/projet_patate_police.lua")
	AddCSLuaFile("pp/equipment/modules/police/sh_subject.lua")
	AddCSLuaFile("pp/equipment/modules/police/cl_blindfold.lua")
	AddCSLuaFile("pp/equipment/modules/police/cl_face_restraints.lua")
    AddCSLuaFile("pp/equipment/modules/rappel/entries/rappel_eon_shared.lua")
    AddCSLuaFile("pp/equipment/modules/binoculars/entries/rpw_binoculars_pack_autorun.lua")
    AddCSLuaFile("pp/equipment/modules/avatar/legs/entries/sh_legs.lua")
    AddCSLuaFile("pp/equipment/modules/avatar/legs/entries/sh_legs_compat.lua")
    AddCSLuaFile("pp/equipment/modules/hands/entries/sh_perfecthands_compats.lua")
    AddCSLuaFile("pp/equipment/modules/avatar/draconic/entries/sh_pp_draconic_guard.lua")
    AddCSLuaFile("pp/equipment/modules/avatar/draconic/entries/sh_pp_draconic_light.lua")
    AddCSLuaFile("pp/equipment/modules/police/search/entries/sh_pp_fouille.lua")
    AddCSLuaFile("pp/equipment/modules/avatar/legs/entries/sh_vmenu.lua")
    AddCSLuaFile("pp/equipment/modules/avatar/legs/entries/sh_vmenu_legs.lua")
    AddCSLuaFile("pp/equipment/modules/posture/sit/entries/sitanywhere.lua")
    AddCSLuaFile("pp/equipment/modules/compat/runtime/entries/zz_pp_runtime_fixes.lua")
end
return function(entry)
    if entry=="autorun/ballistic_shields_loader.lua" then
        local execute=include("pp/equipment/modules/shields/entries/ballistic_shields_loader.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/ballistic_shields_loader.lua",0) end
        return execute()
    elseif entry=="autorun/client/cl_pp_ik_stability.lua" then
        local execute=include("pp/equipment/modules/avatar/ik/entries/client/cl_pp_ik_stability.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/client/cl_pp_ik_stability.lua",0) end
        return execute()
    elseif entry=="autorun/client/cl_pp_shield_visibility.lua" then
        local execute=include("pp/equipment/modules/shield_generator/entries/client/cl_pp_shield_visibility.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/client/cl_pp_shield_visibility.lua",0) end
        return execute()
    elseif entry=="autorun/client/hexa_shield_color.lua" then
        local execute=include("pp/equipment/modules/shield_generator/entries/client/hexa_shield_color.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/client/hexa_shield_color.lua",0) end
        return execute()
    elseif entry=="autorun/client/pp_camouflage_render.lua" then
        local execute=include("pp/equipment/modules/camouflage/entries/client/pp_camouflage_render.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/client/pp_camouflage_render.lua",0) end
        return execute()
    elseif entry=="autorun/client/rappel_eon_client.lua" then
        local execute=include("pp/equipment/modules/rappel/entries/client/rappel_eon_client.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/client/rappel_eon_client.lua",0) end
        return execute()
    elseif entry=="autorun/client/zz_pp_runtime_fixes_client.lua" then
        local execute=include("pp/equipment/modules/compat/runtime/entries/client/zz_pp_runtime_fixes_client.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/client/zz_pp_runtime_fixes_client.lua",0) end
        return execute()
    elseif entry=="autorun/coral_shield_selector.lua" then
        local execute=include("pp/equipment/modules/shield_generator/entries/coral_shield_selector.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/coral_shield_selector.lua",0) end
        return execute()
    elseif entry=="autorun/pp_camouflage.lua" then
        local execute=include("pp/equipment/modules/camouflage/entries/pp_camouflage.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/pp_camouflage.lua",0) end
        return execute()
    elseif entry=="autorun/pp_electric_baton.lua" then
        local execute=include("pp/equipment/modules/police/baton/entries/pp_electric_baton.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/pp_electric_baton.lua",0) end
        return execute()
    elseif entry=="autorun/projet_patate_police.lua" then
        local execute=include("pp/equipment/modules/police/restraints/entries/projet_patate_police.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/projet_patate_police.lua",0) end
		local loaded = execute()
		include("pp/equipment/modules/police/sh_subject.lua")
		if SERVER then
			include("pp/equipment/modules/police/sv_blindfold.lua")
		else
			include("pp/equipment/modules/police/cl_blindfold.lua")
			include("pp/equipment/modules/police/cl_face_restraints.lua")
		end

		return loaded
    elseif entry=="autorun/rappel_eon_shared.lua" then
        local execute=include("pp/equipment/modules/rappel/entries/rappel_eon_shared.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/rappel_eon_shared.lua",0) end
        return execute()
    elseif entry=="autorun/rpw_binoculars_pack_autorun.lua" then
        local execute=include("pp/equipment/modules/binoculars/entries/rpw_binoculars_pack_autorun.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/rpw_binoculars_pack_autorun.lua",0) end
        return execute()
    elseif entry=="autorun/server/coral_shield_hooks.lua" then
        local execute=include("pp/equipment/modules/shield_generator/entries/server/coral_shield_hooks.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/server/coral_shield_hooks.lua",0) end
        return execute()
    elseif entry=="autorun/server/rappel_eon_server.lua" then
        local execute=include("pp/equipment/modules/rappel/entries/server/rappel_eon_server.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/server/rappel_eon_server.lua",0) end
        return execute()
    elseif entry=="autorun/server/sv_pp_sit_integration.lua" then
        local execute=include("pp/equipment/modules/posture/sit/entries/server/sv_pp_sit_integration.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/server/sv_pp_sit_integration.lua",0) end
        return execute()
    elseif entry=="autorun/sh_legs.lua" then
        local execute=include("pp/equipment/modules/avatar/legs/entries/sh_legs.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/sh_legs.lua",0) end
        return execute()
    elseif entry=="autorun/sh_legs_compat.lua" then
        local execute=include("pp/equipment/modules/avatar/legs/entries/sh_legs_compat.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/sh_legs_compat.lua",0) end
        return execute()
    elseif entry=="autorun/sh_perfecthands_compats.lua" then
        local execute=include("pp/equipment/modules/hands/entries/sh_perfecthands_compats.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/sh_perfecthands_compats.lua",0) end
        return execute()
    elseif entry=="autorun/sh_pp_draconic_guard.lua" then
        local execute=include("pp/equipment/modules/avatar/draconic/entries/sh_pp_draconic_guard.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/sh_pp_draconic_guard.lua",0) end
        return execute()
    elseif entry=="autorun/sh_pp_draconic_light.lua" then
        local execute=include("pp/equipment/modules/avatar/draconic/entries/sh_pp_draconic_light.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/sh_pp_draconic_light.lua",0) end
        return execute()
    elseif entry=="autorun/sh_pp_fouille.lua" then
        local execute=include("pp/equipment/modules/police/search/entries/sh_pp_fouille.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/sh_pp_fouille.lua",0) end
        return execute()
    elseif entry=="autorun/sh_vmenu.lua" then
        local execute=include("pp/equipment/modules/avatar/legs/entries/sh_vmenu.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/sh_vmenu.lua",0) end
        return execute()
    elseif entry=="autorun/sh_vmenu_legs.lua" then
        local execute=include("pp/equipment/modules/avatar/legs/entries/sh_vmenu_legs.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/sh_vmenu_legs.lua",0) end
        return execute()
    elseif entry=="autorun/sitanywhere.lua" then
        local execute=include("pp/equipment/modules/posture/sit/entries/sitanywhere.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/sitanywhere.lua",0) end
        return execute()
    elseif entry=="autorun/zz_pp_runtime_fixes.lua" then
        local execute=include("pp/equipment/modules/compat/runtime/entries/zz_pp_runtime_fixes.lua")
        if not isfunction(execute) then error("PP equipment incomplete entry: autorun/zz_pp_runtime_fixes.lua",0) end
        return execute()
    end
    error("PP equipment unknown entry: "..tostring(entry),0)
end

