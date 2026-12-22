-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/integrations/sam/sh_categories.lua
if SERVER then AddCSLuaFile() end

local function project(category)
    return isstring(category) and category:find("Projet Patate",1,true)~=nil
end
local function toolPermission(name)
    local custom={adc_admin_tools=true,ldt_decals_decal_config=true,
        hexa_reactor_key=true,ppchar_staff_spawn_tool=true,pp_admin_rooms_manage=true,pp_training_tools=true}
    if custom[name] then return true end
    local tool=weapons.GetStored("gmod_tool")
    local definition=tool and tool.Tool and tool.Tool[name]
    return definition and (project(definition.Category) or tostring(name):find("^pp_"))
end
local function permission(name,category)
    if not sam or not sam.permissions or not sam.permissions.get then return end
    local isTool=toolPermission(name)
    if not isTool and not project(category) and not tostring(name):match("^pp")
        and name~="mrs_admin" then return end
    local wanted=isTool and "Projet Patate - Outils" or "Projet Patate"
    for _,data in ipairs(sam.permissions.get()) do
        if data.name==name then data.category=wanted return end
    end
end
local function command(_,cmd)
    if cmd and project(cmd.category) then cmd.category="Projet Patate" end
end
local function refresh()
    if not sam or not sam.permissions or not sam.command then return end
    for _,data in ipairs(sam.permissions.get()) do permission(data.name,data.category) end
    for _,cmd in ipairs(sam.command.get_commands()) do command(nil,cmd) end
end
hook.Add("SAM.AddedPermission","PP.SAM.Categories",permission)
hook.Add("SAM.PermissionModified","PP.SAM.Categories",permission)
hook.Add("SAM.CommandAdded","PP.SAM.Categories",command)
hook.Add("SAM.CommandModified","PP.SAM.Categories",command)
hook.Add("SAM.Loaded","PP.SAM.Categories",refresh)
hook.Add("InitPostEntity","PP.SAM.Categories",refresh)
hook.Add("OnReloaded","PP.SAM.Categories",refresh)
timer.Simple(0,refresh)

