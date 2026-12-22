-- oink.industries
-- lua source: addons/gmodrp_levels/lua/levels/cl_levels.lua
CreateClientConVar("gmodrp_hud_levels", "1", true, false)

local config = LEVELS.config

LEVELS.config.colors = {
    frame_background = color_black:WithAlpha(0.92),
    accent = HexToColor('AAEA59'),
    passive = color_white:WithAlpha(0.3),
    background = HexToColor('121212'),
    border = color_white:WithAlpha(0.1),
    none = color_black:WithAlpha(0),
    donate = HexToColor('EAC159')

}

LEVELS.config.materials = {
    close = WebMaterial('gmodrpref/main/icons/close.png', 'smooth'),
    card_back = WebMaterial('levels/card_back.png', 'smooth'),
    active_back = WebMaterial('levels/active_back.png', 'smooth'),
    arrow = WebMaterial('levels/arrow.png', 'smooth'),
    lock = WebMaterial('levels/lock.png', 'smooth'),
    claimed = WebMaterial('levels/claimed.png', 'smooth'),
    [0] = WebMaterial('levels/0.png', 'smooth'),
    [10] = WebMaterial('levels/10.png', 'smooth'),
    [20] = WebMaterial('levels/20.png', 'smooth'),
    [30] = WebMaterial('levels/30.png', 'smooth'),
    [40] = WebMaterial('levels/40.png', 'smooth'),
    [50] = WebMaterial('levels/50.png', 'smooth'),
    [60] = WebMaterial('levels/60.png', 'smooth'),
    [70] = WebMaterial('levels/70.png', 'smooth'),
    [80] = WebMaterial('levels/80.png', 'smooth'),
    [90] = WebMaterial('levels/90.png', 'smooth'),
    [100] = WebMaterial('levels/100.png', 'smooth')
}

function LEVELS:GetLevelIcon(level)
    local a = math.min(math.floor(level / 10), 10)
    return config.materials[a * 10] or config.materials[100]
end

if IsValid(LEVEL_FRAME) then
    LEVEL_FRAME:Remove()
end

-- pcall(function()
--     LEVEL_FRAME = vgui.Create('levels.frame')
-- end)

concommand.Add('levels_menu', function()
    if IsValid(LEVEL_FRAME) then LEVEL_FRAME:Remove() end
    LEVEL_FRAME = vgui.Create('levels.frame')
end)

hook.Add('PlayerButtonDown', 'GmodRP.Levels.Open', function(ply, key)
    if ply ~= LocalPlayer() or key ~= KEY_L or not IsFirstTimePredicted() then return end
    if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) then return end
    RunConsoleCommand('levels_menu')
end)

