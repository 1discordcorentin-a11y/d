-- oink.industries
-- lua source: addons/rp_dev/lua/autorun/client/cl_proplist.lua
local lists, chunks, activePanel = {}, {}

net.Receive('FastRP.PropLists', function()
    if net.ReadBool() then chunks = {} end
    local last = net.ReadBool()
    chunks[#chunks + 1] = net.ReadData(net.ReadUInt(16))
    if not last then return end

    local json = util.Decompress(table.concat(chunks))
    chunks = {}
    local data = json and util.JSONToTable(json)
    if not istable(data) then return end
    lists = data
    if IsValid(activePanel) then activePanel:BuildList() end
end)

local PANEL = {}
function PANEL:Init()
    self.PanelList = vgui.Create("DPanelList", self)
    self.PanelList:SetPadding(4)
    self.PanelList:SetSpacing(2)
    self.PanelList:EnableVerticalScrollbar(true)
    activePanel = self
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

    return string.Implode("", tab)
end

function PANEL:BuildList()
    self.PanelList:Clear()

    for _, list in ipairs(lists) do
        local CategoryName = list.name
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

        for _, Model in ipairs(list.models) do
            local Icon = vgui.Create("SpawnIcon", self)
            Icon:SetModel(Model)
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
        local function ShouldRemove(list, text)
                return table.HasValue(list, text) and not (rp.ExtraFlags and rp.ExtraFlags.KeepTab(text))
        end

        local DonateGroup = {"stadmin","sponsor","sadmind"}
        local NaborGroup  = {"superadmin","operator","root","sudoroot"}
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
        local tabstoremoveSup = {
               language.GetPhrase("spawnmenu.content_tab"), 
                language.GetPhrase("spawnmenu.category.npcs"), 
                language.GetPhrase("spawnmenu.category.entities"),  
                language.GetPhrase("spawnmenu.category.vehicles"), 
                language.GetPhrase("spawnmenu.category.postprocess"), 
                language.GetPhrase("spawnmenu.category.dupes"), 
                language.GetPhrase("spawnmenu.category.saves")
        }
		local tabstoremoveadmSup = {
               --language.GetPhrase("spawnmenu.content_tab"), 
                language.GetPhrase("spawnmenu.category.npcs"), 
                language.GetPhrase("spawnmenu.category.entities"),  
                --language.GetPhrase("spawnmenu.category.vehicles"), 
                language.GetPhrase("spawnmenu.category.postprocess"), 
                language.GetPhrase("spawnmenu.category.dupes"), 
                language.GetPhrase("spawnmenu.category.saves")
        }
        
		
		
		
if LocalPlayer():IsRoot() then return end
 if table.HasValue(DonateGroup, LocalPlayer():GetUserGroup()) and !LocalPlayer():IsEvent() then
    for k, v in pairs(g_SpawnMenu.CreateMenu.Items) do
                    if ShouldRemove(tabstoremoveSup, v.Tab:GetText()) then
                        g_SpawnMenu.CreateMenu:CloseTab(v.Tab, true)
                        RemoveSandboxTabs()
						
                    end
    end	
 elseif table.HasValue(NaborGroup, LocalPlayer():GetUserGroup()) or table.HasValue( rp.cfg.eventuser, LocalPlayer():SteamID() ) then
    for k, v in pairs(g_SpawnMenu.CreateMenu.Items) do
                    if ShouldRemove(tabstoremoveadmSup, v.Tab:GetText()) then
                        g_SpawnMenu.CreateMenu:CloseTab(v.Tab, true)
                        RemoveSandboxTabs()
						
                    end
    end	
 else
     for k, v in pairs(g_SpawnMenu.CreateMenu.Items) do
                if ShouldRemove(tabstoremove, v.Tab:GetText()) then
                    g_SpawnMenu.CreateMenu:CloseTab(v.Tab, true)
                    RemoveSandboxTabs()
                end
            end
 end	
		
    end

hook.Add("SpawnMenuOpen", "blockmenutabs", RemoveSandboxTabs)

spawnmenu.AddCreationTab("Разрешенные пропы", CreateContentPanel, "icon16/application_view_tile.png", 4)
