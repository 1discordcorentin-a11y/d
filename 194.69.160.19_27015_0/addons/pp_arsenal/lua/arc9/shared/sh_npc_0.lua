-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/shared/sh_npc.lua
hook.Add("InitPostEntity", "ARC9_NPCRegister", function()
    for _, wpn in ipairs(weapons.GetList()) do
        local tbl = weapons.Get(wpn.ClassName)

        if !tbl.ARC9 then continue end
        if tbl.NotForNPCs then continue end
        if !tbl.Spawnable then continue end

        list.Add("NPCUsableWeapons",
            {
                class = wpn.ClassName or "Missing ARC9 ClassName",
                title = wpn.PrintName or "Missing ARC9 PrintName"
            }
        )
    end
end)


