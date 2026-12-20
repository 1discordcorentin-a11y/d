-- oink.industries
-- lua source: lua/autorun/frezeplayer.lua
if CLIENT then return end; if not SERVER then return end
 
hook.Add("PhysgunDrop", "admin_unfreeze_physgun", function(ply, target)
    if not ply:query("ulx physgunplayer") then
        return
    end

    if IsValid(target) and target:IsPlayer() then
        if ply:KeyPressed(IN_ATTACK2) then
            target:Lock()
            return
        end

        target:UnLock()
    end
end)

