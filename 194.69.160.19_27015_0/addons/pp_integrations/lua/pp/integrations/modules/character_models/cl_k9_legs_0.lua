-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/character_models/cl_k9_legs.lua
PP_Core = PP_Core or {}

local K9_MODELS = {
    ["models/fozer/k9_dog_germanshepherd.mdl"] = true,
    ["models/fozer/k9_dog_greatdane.mdl"] = true,
    ["models/pp/fim/k9/fim_k9_germanshepherd.mdl"] = true,
    ["models/pp/fim/k9/fim_k9_greatdane.mdl"] = true
}

hook.Add("ShouldDisableLegs", "PP_Core.DisableK9FirstPersonBody", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsPlayer() then return end

    local model = string.lower(string.Replace(tostring(ply:GetModel() or ""), "\\", "/"))
    if K9_MODELS[model] then return true end
end)

