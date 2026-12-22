-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_notarget.lua
if not sam or not sam.command then return end
sam.command.set_category("Projet Patate")
sam.command.new("notarget")
    :SetPermission("notarget", "admin")
    :AddArg("player", {optional = true})
    :Help("Bascule l'immunité au ciblage NPC. Sans cible : soi-même. Retaper pour désactiver.")
    :OnExecute(function(ply, targets)
        for _, target in ipairs(targets) do
            local enabled = not target:GetNWBool("PP_StaffNoTarget", false)
            PPStaffSafety.SetNoTarget(target, enabled)
            sam.player.send_message(ply, "{T} : ciblage NPC {S}.", {T = {target}, S = enabled and "désactivé" or "rétabli"})
        end
    end)
:End()

