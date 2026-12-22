-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_gprotect.lua
timer.Simple(0, function()
    if gProtect and gProtect.RegisterSAMPermissions then gProtect.RegisterSAMPermissions() end
end)

