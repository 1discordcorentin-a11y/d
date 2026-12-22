-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/avatar/legs/entries/sh_legs_compat.lua
return function(...)
if (SERVER) then
    AddCSLuaFile("pp/equipment/modules/avatar/legs/entries/sh_legs.lua")
end

if (CLIENT) then
    hook.Add("ShouldDisableLegs", "GML::Support::Prone", function()
        if (!LocalPlayer().IsProne) then
            return
        end

        if (LocalPlayer():IsProne()) then
            return true
        end
    end)

    hook.Add("ShouldDisableLegs", "GML::Support::MorphMod", function()
        if (!pk_pills) then
            return
        end

        if (pk_pills.getMappedEnt(LocalPlayer())) then
            return true
        end
    end)

	hook.Add("ShouldDisableLegs", "GML::Support::VWallrun", function()
        if (VWallrunning) then
            return true
        end
    end)

    hook.Add("ShouldDisableLegs", "GML::Support::Mantle", function()
        if (inmantle) then
            return true
        end
	end)
end

end

