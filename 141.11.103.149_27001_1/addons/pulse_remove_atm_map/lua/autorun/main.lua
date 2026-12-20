-- oink.industries
-- lua source: addons/pulse_remove_atm_map/lua/autorun/main.lua
if SERVER then
    hook.Add("InitPostEntity", "RemoveMapAtms", function()
        timer.Simple(1, function()
            local props = ents.FindByModel("models/unioncity2/props_unioncity/atm_machine.mdl")
            
            for _, ent in ipairs(props) do
                if IsValid(ent) then
                    ent:Remove()
                end
            end
            
            print("[Nettoyage] ATMs de la map supprimés.")
        end)
    end)
end


