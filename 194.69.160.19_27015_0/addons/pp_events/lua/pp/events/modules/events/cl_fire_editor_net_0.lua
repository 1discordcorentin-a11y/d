-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/cl_fire_editor_net.lua
local ME=PPMiniEvents
ME.ClientFirePoints={}
ME.FireEditorClient=PP_Core.Demand.BindClient("fire_editor","PPMiniEvents.FireEditorDemandV1","PPMiniEvents.FireEditorStateV1",{
    sources={"editor"},
    apply=function(value)
        local points={}
        for index,row in ipairs(value.rows or {}) do
            if index>4095 then break end
            points[index]={position=Vector(row[1],row[2],row[3]),zone=row[4],requirements=row[5]}
        end
        ME.ClientFirePoints=points
    end,
    reset=function() ME.ClientFirePoints={} end
})
function ME.SetFireEditorNeeded(needed) ME.FireEditorClient:SetNeeded("editor",needed) end

