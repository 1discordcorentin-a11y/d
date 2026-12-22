-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/navigation/sh_config.lua
local PF = PPGM.TargetClassification
PPPathfinder.Version = "2.1.2-pp"

PF.Config = PF.Config or {}
PF.Config.Access = PF.Config.Access or {
    ["delta4_reconnaissance"] = true,
    ["spectre_ghost"] = true
}

PF.Config.Battery = PF.Config.Battery or {
    MaxDuration = 60,
    RechargeTime = 60,
    CooldownResumeAt = 25
}

PF.Config.Sonar = PF.Config.Sonar or {
    Range = 30 * 52.49,
    Interval = 6,
    PulseDuration = 1.5
}

PF.Config.MaxDistanceHUD = PF.Config.MaxDistanceHUD or (100 * 52.49)
PF.Config.WaypointClasses = PF.Config.WaypointClasses or {
    ["waypoint_marker"] = true,
    ["pp_pathfinder_marker"] = true,
    ["pp_air_support_marker"] = true
}
PF.Config.WaypointClasses["waypoint_marker"] = true
PF.Config.WaypointClasses["pp_pathfinder_marker"] = true
PF.Config.WaypointClasses["pp_air_support_marker"] = true
PF.Config.WaypointSearchRadius = PF.Config.WaypointSearchRadius or 25
PF.Config.WaypointLookMaxDistance = PF.Config.WaypointLookMaxDistance or 20000
PF.Config.WaypointLookConeRadius = PF.Config.WaypointLookConeRadius or 42
PF.Config.MaxWaypointsPerPlayer = PF.Config.MaxWaypointsPerPlayer or 20
PF.Config.MaxWaypointsTotal = PF.Config.MaxWaypointsTotal or 128
PF.Config.Input = PF.Config.Input or {
    BlockUnauthorizedZoom = true,
    DoubleTapWindow = 0.30,
    HoldThermalDelay = 0.20
}
PF.Config.ZoomPassThroughModels = PF.Config.ZoomPassThroughModels or {
    ["models/sire/workingjoe.mdl"] = true
}

return true

