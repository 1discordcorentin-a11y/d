-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/compat/runtime/cl_menu.lua
local R=PPRuntimeFixes
function R.MenuCursorEntered(option)
    local menu=option.ParentMenu
    if not IsValid(menu) or not isfunction(menu.OpenSubMenu) then
        menu=isfunction(option.GetMenu) and option:GetMenu() or nil
    end
    if not IsValid(menu) or not isfunction(menu.OpenSubMenu) then
        menu=option:GetParent()
        for _=1,16 do
            if not IsValid(menu) then return end
            if isfunction(menu.OpenSubMenu) then break end
            menu=menu:GetParent()
        end
    end
    if IsValid(menu) and isfunction(menu.OpenSubMenu) then
        option.ParentMenu=menu
        menu:OpenSubMenu(option,option.SubMenu)
    end
end
function R.InstallMenus()
    for _,name in ipairs({"DMenuOption","DMenuOptionCVar"}) do
        local control=vgui.GetControlTable(name)
        if control then control.OnCursorEntered=R.MenuCursorEntered end
    end
end
hook.Add("InitPostEntity","PP.RuntimeFixes.Menus",R.InstallMenus)
hook.Add("OnReloaded","PP.RuntimeFixes.Menus",R.InstallMenus)
R.InstallMenus()

