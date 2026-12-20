-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc/cl_qmenu.lua
local blacklistedTools = {
    ["trails"] = true,
    ["paint"] = true,
    ["wheel"] = true,
    ["thruster"] = true,
    ["physprop"] = true,
    ["hoverball"] = true,
    ["emitter"] = true,
    ["dynamite"] = true,
    ["balloon"] = true,
    ["duplicator"] = true,
    ["winch"] = true,
    ["slider"] = true,
    ["rope"] = true,
    ["pulley"] = true,
    ["muscle"] = true,
    ["motor"] = true,
    ["hydraulic"] = true,
    ["elastic"] = true,
    ["ballsocket"] = true,
    ["axis"] = true,
}

local blacklistedCategories = {
    ["#spawnmenu.tools.posing"] = true,
}

local function customQMenu()
    if not IsValid(g_SpawnMenu) or not IsValid(g_SpawnMenu.ToolMenu) then return end

    local tools = table.Copy(spawnmenu.GetTools())

    for k, v in pairs(tools) do
        if v.Label ~= "#spawnmenu.tools_tab" then continue end

        local newItems = {}
        for i = 1, #v.Items do
            local category = v.Items[i]
            if not category or blacklistedCategories[category.Text] then continue end

            local newCategory = {
                Text = category.Text,
                ItemName = category.ItemName,
            }

            for j = 1, #category do
                local tool = category[j]
                if istable(tool) and tool.ItemName and not blacklistedTools[tool.ItemName] then
                    table.insert(newCategory, tool)
                end
            end

            if #newCategory > 0 then
                table.insert(newItems, newCategory)
            end
        end

        tools[k].Items = newItems
    end

    local toolMenu = g_SpawnMenu.ToolMenu
    local old = {}

    for _, item in pairs(toolMenu.Items) do
        table.insert(old, item)
    end

    table.Empty(toolMenu.Items)
    table.Empty(toolMenu.tabScroller.Panels)
    toolMenu.ToolPanels = {}
    toolMenu.m_pActiveTab = nil

    for _, item in pairs(old) do
        if IsValid(item.Tab) then item.Tab:Remove() end
        if IsValid(item.Panel) then item.Panel:Remove() end
    end

    for strName, pTable in pairs(tools) do
        toolMenu:AddToolPanel(strName, pTable)
    end

    toolMenu.tabScroller:InvalidateLayout(true)
    toolMenu:InvalidateLayout(true)
end

-- Spawn menu is created on OnGamemodeLoaded, and again on spawnmenu_reload / language change.
hook.Add("SpawnMenuCreated", "qmenuCustomisation", customQMenu)
hook.Add("PostReloadToolsMenu", "qmenuCustomisation", customQMenu)

local function removeOldTabls()
    if LocalPlayer():IsSuperAdmin() then return end
     for k, v in pairs( g_SpawnMenu.CreateMenu.Items ) do
        if (v.Tab:GetText() == language.GetPhrase("spawnmenu.category.npcs") or 
            v.Tab:GetText() == language.GetPhrase("spawnmenu.category.entities") or 
            v.Tab:GetText() == language.GetPhrase("spawnmenu.category.weapons") or 
            v.Tab:GetText() == language.GetPhrase("spawnmenu.category.vehicles") or 
            v.Tab:GetText() == language.GetPhrase("spawnmenu.category.postprocess") or
            v.Tab:GetText() == language.GetPhrase("spawnmenu.category.dupes") or
            v.Tab:GetText() == language.GetPhrase("spawnmenu.category.saves")) then
            g_SpawnMenu.CreateMenu:CloseTab( v.Tab, true )
            removeOldTabls()
        end
    end
end
hook.Add("SpawnMenuOpen", "blockmenutabs", removeOldTabls)

