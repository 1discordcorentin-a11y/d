-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/entries/client/cl_pp_shield_visibility.lua
return function(...)
PPShieldVisual=PPShieldVisual or {}
function PPShieldVisual.OpacityFromLight(light)
    local brightness=math.Clamp(math.max(light.x,light.y,light.z),0,1)
    return .25+.4*math.sqrt(brightness)
end
function PPShieldVisual.Visibility(entity,pos)

    if (entity.PPShieldNextLight or 0)<=RealTime() then
        entity.PPShieldNextLight=RealTime()+.25
        entity.PPShieldLightTarget=PPShieldVisual.OpacityFromLight(render.GetLightColor(pos))
    end
    local target=entity.PPShieldLightTarget or .4
    entity.PPShieldLight=Lerp(1-math.exp(-FrameTime()*5),entity.PPShieldLight or target,target)
    return entity.PPShieldLight
end

end

