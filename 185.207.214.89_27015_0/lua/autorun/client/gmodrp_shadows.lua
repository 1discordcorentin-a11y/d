-- oink.industries
-- lua source: lua/autorun/client/gmodrp_shadows.lua
local enabled = CreateClientConVar('gmodrp_shadows', '0', true, false, 'Тени и освещение фонариком; включение снижает FPS', 0, 1)

local function applyShadows()
    local value = enabled:GetBool()
    RunConsoleCommand('r_shadows', value and '1' or '0')
    RunConsoleCommand('r_shadowmaxrendered', value and '32' or '0')
end

cvars.AddChangeCallback('gmodrp_shadows', applyShadows, 'GmodRP.Shadows')
hook.Add('InitPostEntity', 'GmodRP.Shadows', applyShadows)
timer.Simple(0, applyShadows)

