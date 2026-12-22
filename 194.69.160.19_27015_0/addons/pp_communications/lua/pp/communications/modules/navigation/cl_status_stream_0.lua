-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/navigation/cl_status_stream.lua
local PF=PPPathfinder
local rows={}
PF.ClientNPCStatuses={}
PF.StatusClient=PP_Core.Demand.BindClient("pathfinder","PPPF.DemandV1","PPPF.StatusV1",{
    sources={"appareil","ac130","appui"},
    apply=function(value)
        local updated=value.full and {} or table.Copy(rows)
        for _,row in ipairs(value.removed or {}) do
            if updated[row[1]] and updated[row[1]][2]==row[2] then updated[row[1]]=nil end
        end
        for _,row in ipairs(value.added or {}) do updated[row[1]]=row end
        rows=updated
        PF.ClientNPCStatuses={}
        for index,row in pairs(rows) do
            local ent=Entity(index)
            if IsValid(ent) and ent:GetCreationID()==row[2] then PF.ClientNPCStatuses[ent]={status=row[3],creation=row[2]} end
        end
    end,
    reset=function() rows={} PF.ClientNPCStatuses={} end
})

function PF.SetStatusNeeded(source,needed) PF.StatusClient:SetNeeded(source,needed) end

function PF.GetCachedNPCStatus(ent)
    if not IsValid(ent) or not PF.StatusClient:Ready() then return end
    local row=rows[ent:EntIndex()]
    if row and row[2]==ent:GetCreationID() then return row[3] end
end

function PF.DeviceStatusNeeded(state,now)
    return state.Active==true or state.TurningOn==true or state.TurningOff==true and now-(state.TurnAnimStart or 0)<=.45
end

