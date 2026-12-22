-- oink.industries
-- lua source: lua/autorun/client/proplist.lua

for i = 1, 128 do
    surface.CreateFont("MCG.Font.Bold" .. i, {
        font = "Roboto",
        size = i,
        weight = 1000,
        antialias = true,
        extended = true
    })

    surface.CreateFont("MCG.Font" .. i, {
        font = "Roboto",
        size = i,
        weight = 400,
        antialias = true,
        extended = true
    })

    surface.CreateFont("MCG.Font" .. i .. ".Shadow", {
        font = "Roboto",
        size = i,
        weight = 1000,
        antialias = true,
        extended = true,
        blursize = 8
    })
end

local function ScreenScale(size)
    return size * (ScrH() / 480.0)
end

function GetFontBold(size)
    size = math.floor(math.Clamp(ScreenScale(size), 1, 128))

    return "MCG.Font.Bold" .. size
end

function GetFont(size)
    size = math.floor(math.Clamp(ScreenScale(size), 1, 128))

    return "MCG.Font" .. size
end

--[[
addons/mod/lua/autorun/client/cl_proplist.lua
--]]

    local PANEL = {}

    function PANEL:Init()
        self.PanelList = vgui.Create("DPanelList", self)
        self.PanelList:SetPadding(4)
        self.PanelList:SetSpacing(2)
        self.PanelList:EnableVerticalScrollbar(true)
        self:BuildList()
    end

    local function AddComma(n)
        local sn = tostring(n)
        sn = string.ToTable(sn)
        local tab = {}

        for i = 0, #sn - 1 do
            if i % 3 == #sn % 3 and not (i == 0) then
                table.insert(tab, ",")
            end

            table.insert(tab, sn[i + 1])
        end

        return string.concat("", tab)
    end

    function PANEL:BuildList()
        self.PanelList:Clear()


        for CategoryName, v in SortedPairs(PropWhiteList) do
            local Category = vgui.Create("DCollapsibleCategory", self)
            self.PanelList:AddItem(Category)
            Category:SetExpanded(false)
            Category:SetLabel(CategoryName)
            Category:SetCookieName("EntitySpawn." .. CategoryName)
            local Content = vgui.Create("DPanelList")
            Category:SetContents(Content)
            Content:EnableHorizontal(true)
            Content:SetDrawBackground(false)
            Content:SetSpacing(2)
            Content:SetPadding(2)
            Content:SetAutoSize(true)
            number = 1

            for k, v in pairs(PropWhiteList[CategoryName]) do

                local Icon = vgui.Create("SpawnIcon", self)
                local Model = v

                Icon:SetModel(v)

                Icon.DoClick = function()
                    RunConsoleCommand("gm_spawn", Model)
                end

                local lable = vgui.Create("DLabel", Icon)
                lable:SetFont("DebugFixedSmall")
                lable:SetTextColor(color_black)
                lable:SetText(Model)
                lable:SetContentAlignment(5)
                lable:SetWide(self:GetWide())
                lable:AlignBottom(-42)
                Content:AddItem(Icon)
                number = number + 1
            end
        end

        self.PanelList:InvalidateLayout()
    end

    function PANEL:PerformLayout()
        self.PanelList:StretchToParent(0, 0, 0, 0)
    end

    local CreationSheet = vgui.RegisterTable(PANEL, "Panel")

    local function CreateContentPanel()
        local ctrl = vgui.CreateFromTable(CreationSheet)

        return ctrl
    end

    local function RemoveSandboxTabs()
    	local AccsesGroup = {"superadmin","superadmin_d", "qmenu+"}
        --[[
        local tabstoremove = {
                language.GetPhrase("spawnmenu.content_tab"),
                language.GetPhrase("spawnmenu.category.npcs"),
                language.GetPhrase("spawnmenu.category.entities"),
                language.GetPhrase("spawnmenu.category.weapons"),
                language.GetPhrase("spawnmenu.category.vehicles"),
                language.GetPhrase("spawnmenu.category.postprocess"),
                language.GetPhrase("spawnmenu.category.dupes"),
                language.GetPhrase("spawnmenu.category.saves")
        }
        --]]
        local tabstoremoveSup = {
                language.GetPhrase("spawnmenu.content_tab"),
                language.GetPhrase("spawnmenu.category.npcs"),
                language.GetPhrase("spawnmenu.category.entities"),
                language.GetPhrase("spawnmenu.category.vehicles"),
                language.GetPhrase("spawnmenu.category.weapons"),
                language.GetPhrase("spawnmenu.category.postprocess"),
                language.GetPhrase("spawnmenu.category.dupes"),
                language.GetPhrase("spawnmenu.category.saves")
        }

        local tabstoremoveSups = {

                language.GetPhrase("spawnmenu.category.entities"),

        }
        --[[
        local tabstoremoveQMENU_MAN = {
            language.GetPhrase("spawnmenu.category.npcs"),
            language.GetPhrase("spawnmenu.category.entities"),
            language.GetPhrase("spawnmenu.category.vehicles"),
            language.GetPhrase("spawnmenu.category.postprocess"),
            language.GetPhrase("spawnmenu.category.dupes"),
            language.GetPhrase("spawnmenu.category.saves")
        }
        ]]


        if LocalPlayer():HasConfigAccess("qmenu_exception") then

            return
        end

        --[[
        if LocalPlayer():GetUserGroup( ) == "qmenu" then
            for k, v in pairs(g_SpawnMenu.CreateMenu.Items) do
                if table.HasValue(tabstoremoveQMENU_MAN, v.Tab:GetText()) then
                    g_SpawnMenu.CreateMenu:CloseTab(v.Tab, true)
                    RemoveSandboxTabs()
                end
            end
            return
        end
        ]]

        local tabs = {}
        if(LocalPlayer():HasAccess("d") or (LocalPlayer():GetNetVar("mb_products") or {})["qmenu"]) then
            table.insert(tabs,"Списки создаваемого")
            table.insert(tabs,"Оружие")
        end
        if(LocalPlayer():GetNWBool("MB_VehicleAccess")) then
            table.insert(tabs,"Транспорт")
        end

        for k,v in ipairs(tabstoremoveSup) do
            if(table.HasValue(tabs,v)) then
                table.RemoveByValue(tabstoremoveSup,v)
            end
        end

        for k, v in pairs(g_SpawnMenu.CreateMenu.Items) do
            if(LocalPlayer():HasAccess("*") or LocalPlayer():HasAccess("i") or (LocalPlayer():GetNetVar("mb_products") or {})["qmenu+"]) then return end
            if ( LocalPlayer():HasConfigAccess("event_props") or ( eventmenu and eventmenu.IsEventer( LocalPlayer() ) ) or ( LocalPlayer():GetNetVar( "mb_products" ) or {} )["propexpand"] ) and v.Tab:GetText() == language.GetPhrase("spawnmenu.content_tab") then continue end
            if table.HasValue(tabstoremoveSup, v.Tab:GetText()) then
                g_SpawnMenu.CreateMenu:CloseTab(v.Tab, true)
                RemoveSandboxTabs()
            end
        end

        for k, v in pairs(g_SpawnMenu.CreateMenu.Items) do
            if(LocalPlayer():HasAccess("*")) then return end
            if ( LocalPlayer():HasConfigAccess("event_props") or ( eventmenu and eventmenu.IsEventer( LocalPlayer() ) ) or ( LocalPlayer():GetNetVar( "mb_products" ) or {} )["propexpand"] ) and v.Tab:GetText() == language.GetPhrase("spawnmenu.content_tab") then continue end
            if table.HasValue(tabstoremoveSups, v.Tab:GetText()) then
                g_SpawnMenu.CreateMenu:CloseTab(v.Tab, true)
                RemoveSandboxTabs()
            end
        end

        --[[
        if table.HasValue(AccsesGroup, LocalPlayer():GetUserGroup()) or LocalPlayer():IsSuperAdmin() then
            if !LocalPlayer():IsSuperAdmin() and LocalPlayer():GetUserGroup() != "superadmin_d" then
                for k, v in pairs(g_SpawnMenu.CreateMenu.Items) do
                    if table.HasValue(tabstoremoveSup, v.Tab:GetText()) then
                        g_SpawnMenu.CreateMenu:CloseTab(v.Tab, true)
                        RemoveSandboxTabs()
                    end
                end
            end
        else
            for k, v in pairs(g_SpawnMenu.CreateMenu.Items) do
               -- if table.HasValue(tabstoremove, v.Tab:GetText()) then
                if v.Tab:GetText() != "Разрешенные пропы" then
                    g_SpawnMenu.CreateMenu:CloseTab(v.Tab, true)
                    RemoveSandboxTabs()
                end
            end
        end
        ]]
    end

    hook.Add("SpawnMenuOpen", "blockmenutabs", RemoveSandboxTabs)

    local function BunkMenu()
        return
    end

    spawnmenu.AddCreationTab("Разрешенные пропы", CreateContentPanel, "icon16/application_view_tile.png", 4)

