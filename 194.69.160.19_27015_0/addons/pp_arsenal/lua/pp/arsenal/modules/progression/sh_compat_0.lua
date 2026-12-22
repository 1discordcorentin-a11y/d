-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/sh_compat.lua
PP_ARC9 = PP_ARC9 or {}
PP_ARC9.Compat = PP_ARC9.Compat or {}

function PP_ARC9.Compat.Profile()
    local base = weapons and weapons.GetStored and weapons.GetStored("arc9_base")
    if not ARC9 or not istable(base) or not istable(ARC9.Attachments) or not next(ARC9.Attachments) then
        return "pending", "base_or_registry_loading"
    end
    if not isfunction(ARC9.GetShotRange) or not isfunction(ARC9.IsAttachmentRetired)
        or not isfunction(base.BuildSubAttachments) or not isfunction(base.ReceiveWeapon) then
        return "unsupported", "optimised_contract_missing"
    end
    return "optimised"
end

