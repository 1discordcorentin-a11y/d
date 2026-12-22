-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/visual_budget/client/cl_performance_adapter.lua
local installed=setmetatable({},{__mode="k"})
local function install(owner)
    if not istable(owner) or owner~=PPClientPerformance or owner.Ready~=true or installed[owner] then return end
    for _,key in ipairs({"AllowFX","Distance","OwnVehicle"}) do if not isfunction(owner[key]) then return end end
    if not istable(owner.Vehicles) or not owner.Enabled then return end
    local factory=include("pp/lvs/modules/visual_budget/client/cl_lvs.lua")
    if not isfunction(factory) or factory(owner)~=true then error("incomplete LVS visual budget",0) end
    installed[owner]=true
end
hook.Add("PP.ClientPerformance.Ready","PP.LVS.VisualBudgetReady",install)
install(PPClientPerformance)
return true

