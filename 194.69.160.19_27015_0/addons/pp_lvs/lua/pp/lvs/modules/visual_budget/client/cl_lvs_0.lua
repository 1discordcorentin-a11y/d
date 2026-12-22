-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/visual_budget/client/cl_lvs.lua
return function(P)
assert(P==PPClientPerformance and P.Ready==true,"performance_owner_unavailable")
local function wrap(ent,name,callback)
    if not isfunction(ent[name]) then return end
    ent.PPLVSVisualBindings=ent.PPLVSVisualBindings or {}
    local previous=ent.PPLVSVisualBindings[name]
    if previous and ent[name]==previous.wrapper and previous.owner==P then return end
    local original=previous and ent[name]==previous.wrapper and previous.original or ent[name]
    local fn=function(self,...)
        if PPClientPerformance~=P or P.Ready~=true then return original(self,...) end
        return callback(original,self,...)
    end
    ent.PPVisualWrapped=ent.PPVisualWrapped or {}
    ent.PPVisualWrapped[name]=fn
    ent.PPLVSVisualBindings[name]={owner=P,original=original,wrapper=fn}
    ent[name]=fn
end
function P.InstallLVS(ent)
    if not IsValid(ent) then return end
    local class = ent:GetClass()
    if ent.LVS and isfunction(ent.GetHP) then
        P.Vehicles[ent] = true
        for _, name in ipairs({"DoVehicleFX", "DoExhaustFX", "DoExhaustBackFire"}) do
            wrap(ent, name, function(original, self, ...)
                if P.AllowFX(self, name) then return original(self, ...) end
            end)
        end

    elseif class == "lvs_wheeldrive_wheel" then
        wrap(ent, "CalcWheelEffects", function(original, self, ...)
            if P.AllowFX(self, "wheel", 0.04) then return original(self, ...) end
            if P.Distance(self)>6000^2 and self.StopWheelEffects then self:StopWheelEffects() end
        end)
    elseif class == "lvs_wheeldrive_lighthandler" then
        local function allowed(self)
            if not P.Enabled:GetBool() or P.Level == 0 then return true end
            local base = self:GetBase()
            return IsValid(base) and (P.OwnVehicle(base) or
                (P.Distance(base) < 2500^2 and (base.PPVisualRank or 999) <= (P.Level == 2 and 3 or 6)))
        end
        wrap(ent, "GetProjectedTexture", function(original, self, id)
            if not allowed(self) then self:RemoveProjectedTexture(id) return end
            local proj = original(self, id)
            if IsValid(proj) then
                self.PPVisualShadowRequests = self.PPVisualShadowRequests or {}
                if self.PPVisualShadowRequests[id] == nil and isfunction(proj.GetEnableShadows) then
                    self.PPVisualShadowRequests[id] = proj:GetEnableShadows()
                end
                local requested = self.PPVisualShadowRequests[id]
                if requested ~= nil then
                    proj:SetEnableShadows(requested and (not P.Enabled:GetBool() or P.Level==0 or P.OwnVehicle(self:GetBase())))
                end
            end
            return proj
        end)
        wrap(ent, "CreateProjectedTexture", function(original, self, id, mat, col, brightness, shadows, ...)
            if not allowed(self) then return end
            self.PPVisualShadowRequests = self.PPVisualShadowRequests or {}
            self.PPVisualShadowRequests[id] = shadows == true

            return original(self, id, mat, col, brightness,
                shadows and (not P.Enabled:GetBool() or P.Level == 0 or P.OwnVehicle(self:GetBase())), ...)
        end)
    end
end
hook.Add("OnEntityCreated", "PP.VisualBudget.LVS", function(ent)
    timer.Simple(0, function() P.InstallLVS(ent) end)
end)
local function refresh()
    local sorted, distances = {}, {}
    for ent in pairs(P.Vehicles) do
        if IsValid(ent) then
            sorted[#sorted + 1] = ent
            distances[ent] = P.Distance(ent)
        else
            P.Vehicles[ent] = nil
        end
    end
    table.sort(sorted, function(a, b) return distances[a] < distances[b] end)
    P.VehicleCount = #sorted
    for rank, ent in ipairs(sorted) do
        ent.PPVisualRank = rank
        local simplify = P.Enabled:GetBool() and P.Level > 0 and distances[ent] > 1800^2 and not P.OwnVehicle(ent)
        if simplify and not ent.PPVisualLOD then
            ent.PPVisualLOD = {lod = isfunction(ent.GetLOD) and ent:GetLOD() or -1, shadow = not ent:IsEffectActive(EF_NOSHADOW)}
            ent:SetLOD(P.Level == 2 and 2 or 1)
            if ent.PPVisualLOD.shadow then ent:DrawShadow(false) end
        elseif not simplify and ent.PPVisualLOD then
            ent:SetLOD(ent.PPVisualLOD.lod)
            if ent.PPVisualLOD.shadow then ent:DrawShadow(true) end
            ent.PPVisualLOD = nil
        end
    end
end
timer.Create("PP.VisualBudget.LVS", 0.5, 0, refresh)

timer.Create("PP.VisualBudget.Discovery", 5, 0, function()
    for _,ent in ipairs(ents.GetAll()) do P.InstallLVS(ent) end
end)
hook.Add("InitPostEntity", "PP.VisualBudget.LVS", function()
    for _,ent in ipairs(ents.GetAll()) do P.InstallLVS(ent) end
end)

return true
end

