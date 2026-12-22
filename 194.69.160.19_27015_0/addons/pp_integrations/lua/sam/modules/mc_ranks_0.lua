-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/mc_ranks.lua
if !sam or !sam.permissions or !isfunction(sam.permissions.add) then return end

sam.permissions.add("mrs_admin", "Projet Patate", "superadmin")

if isfunction(sam.permissions.set_name) then
    sam.permissions.set_name("mrs_admin", "Administrer les grades")
end

