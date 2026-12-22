-- oink.industries
-- lua source: addons/pp_equipment/lua/autorun/000_pp_model_registration_compat.lua
if SERVER then AddCSLuaFile() end
PPModelRegistrationCompat = PPModelRegistrationCompat or {}
local C = PPModelRegistrationCompat
if player_manager.AddValidModel ~= C.wrapper then
    local original = player_manager.AddValidModel
    C.wrapper = function(name, model, title, category)
        if name == "912" and isstring(model) and string.lower(model) == "models/cultist/scp/scp_912.mdl"
            and isnumber(title) then
            title = nil
            if category == "00000000" then category = nil end
        end
        return original(name, model, title, category)
    end
    player_manager.AddValidModel = C.wrapper
end

