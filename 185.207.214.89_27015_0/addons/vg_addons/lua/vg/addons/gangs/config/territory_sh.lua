-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/config/territory_sh.lua
local gangs = vg.addons.gangs
local config = gangs.config

config.territory = {
    enabled = true,

    wallHeight = 220,
    maxPoints = 24,

    captureTime = 180,
    minHoldTime = 80,
    protectionTime = 10 * 60,
    captureCooldown = 10 * 60,
    failCooldown = 30 * 60,

    incomeInterval = 30 * 60,
    defaultIncome = 2500,

    captureExp = 400,
    captureExpCooldown = 2 * 3600,

    flagModel = 'models/anim_flag_rework/anim_flag_rework.mdl',
    flagScale = 0.35,
    flagLabelGap = 12,
    flagLabelScale = 0.25,
    flagUseCooldown = 1,

    color = 'FFFFFF',

    map = {
        material = 'gangs/map',
        topLeft = Vector(-1728, 2672),
        bottomRight = Vector(10736, -4512),
        sourceSize = Vector(956, 551),
        crop = { x = 0, y = 29, width = 956, height = 494 },
    },
}

