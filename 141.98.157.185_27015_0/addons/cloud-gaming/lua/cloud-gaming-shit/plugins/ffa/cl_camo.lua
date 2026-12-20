-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/cl_camo.lua
FFA = FFA or {}
FFA.Camo = FFA.Camo or {}

local LocalCamoData = {}
local LocalEquippedCamos = {}

local col_text = DankUI.TextColor
local col_panel = DankUI.Panel
local col_line = DankUI.Outline
local col_surface = Color(38, 38, 38)
local col_sunken = Color(28, 28, 28)
local col_hover = Color(55, 55, 55, 110)
local col_dim = Color(150, 150, 150)
local col_accent = DankUI.CloudBlue
local col_good = Color(50, 200, 80)
local col_locked = Color(120, 120, 120)

local tierColors = {
    basic = { name = "Basic", color = Color(150, 150, 150) },
    premium = { name = "Premium", color = Color(0, 191, 255) },
    exotic = { name = "Exotic", color = Color(148, 0, 211) },
    legendary = { name = "Legendary", color = Color(255, 215, 0) },
    mastery = { name = "Mastery", color = Color(255, 0, 0) },
    ultra = { name = "Ultra", color = Color(138, 43, 226) },
    mastery_special = { name = "Special", color = Color(255, 255, 255) },
}

local tierMap = {
    [1] = "basic",
    [2] = "premium",
    [3] = "exotic",
    [4] = "legendary",
    [5] = "mastery",
    [6] = "ultra",
}

local function GetTierInfo(tier)
    local key = tierMap[tier]
    if key and tierColors[key] then
        return tierColors[key]
    end
    return tierColors.basic
end

function FFA.Camo.GetLocalWeaponKills(weaponClass)
    return LocalCamoData[weaponClass] or 0
end

function FFA.Camo.GetLocalEquippedCamo(weaponClass)
    return LocalEquippedCamos[weaponClass] or ""
end

function FFA.Camo.EquipCamo(weaponClass, camoName)
    net.Start("FFA.EquipCamo")
        net.WriteString(weaponClass)
        net.WriteString(camoName or "")
    net.SendToServer()

    if camoName and camoName ~= "" then
        LocalEquippedCamos[weaponClass] = camoName
    else
        LocalEquippedCamos[weaponClass] = nil
    end
end

local pendingMenuWeapon = nil

local function BuildPendingMenu()
    if pendingMenuWeapon == nil then return end
    local weapon = pendingMenuWeapon or nil
    pendingMenuWeapon = nil
    timer.Remove("FFA.Camo.MenuFallback")
    FFA.Camo.BuildMenu(weapon)
end

net.Receive("FFA.SyncCamoData", function()
    LocalCamoData = net.ReadTable()
    BuildPendingMenu()
end)

net.Receive("FFA.SyncEquippedCamos", function()
    LocalEquippedCamos = net.ReadTable()
end)

net.Receive("FFA.CamoKillUpdate", function()
    local weapon = net.ReadString()
    LocalCamoData[weapon] = net.ReadUInt(32)
end)

net.Receive("FFA.CamoUnlocked", function()
    local weapon = net.ReadString()
    local camoName = net.ReadString()
    local material = net.ReadString()
    local kills = net.ReadUInt(32)

    local weaponName = FFA.Weapons.GetWeaponName(weapon) or weapon

    FFA.Notify("CAMO UNLOCKED: " .. camoName .. " for " .. weaponName .. " (" .. kills .. " kills)")
    surface.PlaySound("garrysmod/save_load1.wav")
end)

local materialCache = {}

function FFA.Camo.GetMaterial(camoName)
    if not camoName or camoName == "" then return nil end

    local cached = materialCache[camoName]
    if cached ~= nil then
        return cached or nil
    end

    local camoData = FFA.Camo.GetCamoByName(camoName)
    if not camoData or not camoData.material then
        materialCache[camoName] = false
        return nil
    end

    local mat = Material(camoData.material)
    materialCache[camoName] = mat
    return mat
end

local uiMaterialCache = {}

local function GetCamoUIMaterial(camoName)
    if not camoName or camoName == "" then return nil end

    local cached = uiMaterialCache[camoName]
    if cached ~= nil then
        return cached or nil
    end

    local camoData = FFA.Camo.GetCamoByName(camoName)
    if not camoData or not camoData.material then
        uiMaterialCache[camoName] = false
        return nil
    end

    local mat = CreateMaterial("ffa_camo_ui_" .. string.gsub(camoData.material, "[^%w]", "_"), "UnlitGeneric", {
        ["$basetexture"] = camoData.material,
        ["$vertexcolor"] = 1,
        ["$vertexalpha"] = 1,
    })
    uiMaterialCache[camoName] = mat
    return mat
end

local function DrawCamoSwatch(camoName, fallbackColor, x, y, w, h, alpha)
    local mat = GetCamoUIMaterial(camoName)
    if mat then
        surface.SetDrawColor(255, 255, 255, alpha or 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(x, y, w, h)
        return
    end
    if fallbackColor then
        draw.RoundedBox(0, x, y, w, h, Color(fallbackColor.r, fallbackColor.g, fallbackColor.b, alpha or 255))
    end
end

local HAND_PATTERNS = {
    "%f[%a]hands?%f[%A]",
    "%f[%a]arms?%f[%A]",
    "glove",
    "sleeve",
    "flesh",
}

local function IsHandMaterial(path)
    local lower = string.lower(path)
    if string.find(lower, "/hands/", 1, true) then return true end

    local basename = string.match(lower, "([^/]+)$") or lower
    for _, pattern in ipairs(HAND_PATTERNS) do
        if string.find(basename, pattern) then return true end
    end
    return false
end

local gunSubMaterialCache = {}

local function GetGunSubMaterials(vm)
    local mdl = vm:GetModel() or ""
    local cached = gunSubMaterialCache[mdl]
    if cached then return cached end

    local mats = vm:GetMaterials() or {}
    if #mats == 0 then return {} end

    local list = {}
    for i, path in ipairs(mats) do
        if not IsHandMaterial(path) then
            table.insert(list, i - 1)
        end
    end

    gunSubMaterialCache[mdl] = list
    return list
end

local activeIndices = nil
local activeMaterial = nil

local function SetOverride(indices, mat)
    for _, index in ipairs(indices) do
        render.MaterialOverrideByIndex(index, mat)
    end
end

hook.Add("PreDrawViewModel", "FFA.Camo.ApplyMaterial", function(vm, ply, weapon)
    if not IsValid(ply) or not IsValid(weapon) or not IsValid(vm) then return end
    if not ply:InFFA() then return end

    local mat = FFA.Camo.GetMaterial(FFA.Camo.GetLocalEquippedCamo(weapon:GetClass()))
    if not mat then return end

    local indices = GetGunSubMaterials(vm)
    if #indices == 0 then return end

    activeIndices = indices
    activeMaterial = mat
    SetOverride(indices, mat)
end)

hook.Add("PostDrawViewModel", "FFA.Camo.ResetMaterial", function()
    if not activeIndices then return end
    SetOverride(activeIndices, nil)
    activeIndices = nil
    activeMaterial = nil
end)

hook.Add("PreDrawPlayerHands", "FFA.Camo.SkipHands", function()
    if activeIndices then
        SetOverride(activeIndices, nil)
    end
end)

hook.Add("PostDrawPlayerHands", "FFA.Camo.ResumeAfterHands", function()
    if activeIndices and activeMaterial then
        SetOverride(activeIndices, activeMaterial)
    end
end)

local CamoMenu = nil

function FFA.Camo.OpenMenu(selectedWeapon)
    if not LocalPlayer():InFFA() then
        FFA.Notify("You must be in FFA to open the camo menu!")
        return
    end

    pendingMenuWeapon = selectedWeapon or false

    net.Start("FFA.RequestCamoData")
    net.SendToServer()

    timer.Create("FFA.Camo.MenuFallback", 0.4, 1, BuildPendingMenu)
end

net.Receive("FFA.OpenCamoMenu", function()
    FFA.Camo.OpenMenu()
end)

local function SortedCamos()
    local list = {}

    for id, camo in pairs(FFA.Config.Camos) do
        table.insert(list, {
            name = camo.name,
            tier = camo.tier or 1,
            kills = camo.kills,
            color = camo.color,
        })
    end
    table.sort(list, function(a, b)
        if a.tier == b.tier then return a.kills < b.kills end
        return a.tier < b.tier
    end)

    return list
end

local function UnlockedCount(weaponClass, kills)
    local unlocked, total = 0, 0
    for _, camo in pairs(FFA.Config.Camos) do
        total = total + 1
        if kills >= camo.kills then unlocked = unlocked + 1 end
    end
    return unlocked, total
end

local function NextCamoFor(kills)
    local best, bestKills = nil, math.huge
    for _, camo in pairs(FFA.Config.Camos) do
        if camo.kills > kills and camo.kills < bestKills then
            bestKills = camo.kills
            best = camo
        end
    end
    return best
end

function FFA.Camo.BuildMenu(selectedWeapon)
    if not LocalPlayer():InFFA() then return end
    if IsValid(CamoMenu) then CamoMenu:Remove() end

    local ply = LocalPlayer()
    local frameW, frameH = 960, 640
    local pad, top, railW = 12, 40, 250

    local frame = vgui.Create("dank_ui.frame")
    frame:SetSize(frameW, frameH)
    frame:Center()
    frame:SetTitle("Camo Customization")
    frame:MakePopup()
    CamoMenu = frame

    local bodyH = frameH - top - pad
    local detailX = pad + railW + 10
    local detailW = frameW - detailX - pad

    local currentWeapon = nil
    local camoScroll = nil

    local rail = vgui.Create("DPanel", frame)
    rail:SetPos(pad, top)
    rail:SetSize(railW, bodyH)
    rail.Paint = function(_, w, h)
        draw.RoundedBox(0, 0, 0, w, h, col_surface)
        surface.SetDrawColor(col_line)
        surface.DrawOutlinedRect(0, 0, w, h)
        draw.SimpleText("WEAPONS", "dank_ui.small", 12, 15, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(col_line)
        surface.DrawRect(0, 30, w, 1)
    end

    local weaponScroll = vgui.Create("dank_ui.scroll", rail)
    weaponScroll:SetPos(0, 31)
    weaponScroll:SetSize(railW - 1, bodyH - 32)
    weaponScroll:SetSpacing(1)
    weaponScroll:SetPadding(6)

    local summary = vgui.Create("DPanel", frame)
    summary:SetPos(detailX, top)
    summary:SetSize(detailW, 72)
    summary.Paint = function(_, w, h)
        draw.RoundedBox(0, 0, 0, w, h, col_surface)
        surface.SetDrawColor(col_line)
        surface.DrawOutlinedRect(0, 0, w, h)

        if not currentWeapon then
            draw.SimpleText("Select a weapon", "dank_ui.20", 16, h / 2, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return
        end

        local name = FFA.Weapons.GetWeaponName(currentWeapon) or currentWeapon
        local kills = FFA.Camo.GetLocalWeaponKills(currentWeapon)
        local equipped = FFA.Camo.GetLocalEquippedCamo(currentWeapon)
        local unlocked, total = UnlockedCount(currentWeapon, kills)

        draw.SimpleText(FFA.FitText(name, "dank_ui.medium", w - 200), "dank_ui.medium", 16, 12, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local killsText = kills .. " kills"
        surface.SetFont("dank_ui.small")
        local killsW = surface.GetTextSize(killsText)
        draw.SimpleText(killsText, "dank_ui.small", 16, 46, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(unlocked .. " / " .. total .. " camos", "dank_ui.small", 16 + killsW + 18, 46, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        if equipped ~= "" then
            local data = FFA.Camo.GetCamoByName(equipped)
            DrawCamoSwatch(equipped, data and data.color, w - 34, 16, 18, 18)
            draw.SimpleText(equipped, "dank_ui.small", w - 42, 25, col_good, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("No camo equipped", "dank_ui.small", w - 16, 25, col_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        local nextCamo = NextCamoFor(kills)
        local barX, barY, barW, barH = w - 216, 48, 200, 10
        draw.RoundedBox(8, barX, barY, barW, barH, col_sunken)
        if nextCamo then
            local frac = math.Clamp(kills / math.max(1, nextCamo.kills), 0, 1)
            if frac > 0 then
                draw.RoundedBox(8, barX, barY, barW * frac, barH, col_accent)
            end
            draw.SimpleText(nextCamo.name .. "  " .. kills .. " / " .. nextCamo.kills, "dank_ui.small", barX - 8, barY + barH / 2, col_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        else
            draw.RoundedBox(8, barX, barY, barW, barH, col_good)
            draw.SimpleText("All camos unlocked", "dank_ui.small", barX - 8, barY + barH / 2, col_good, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    local function AddSectionHeader(scroll, label, tierColor, unlocked, total)
        local head = vgui.Create("DPanel", scroll)
        head:SetTall(30)
        head.Paint = function(_, w, h)
            if tierColor then
                draw.RoundedBox(0, 0, h / 2 - 4, 8, 8, tierColor)
                draw.SimpleText(label, "dank_ui.small", 16, h / 2, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(label, "dank_ui.small", 0, h / 2, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if unlocked then
                draw.SimpleText(unlocked .. " / " .. total, "dank_ui.small", w, h / 2, col_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            surface.SetDrawColor(col_line)
            surface.DrawRect(0, h - 1, w, 1)
        end
        scroll:AddItem(head)
        return head
    end

    local function MakeCamoCard(parent, weaponClass, camo, isMastery, requirementText)
        local card = vgui.Create("DButton", parent)
        card:SetText("")
        card:SetCursor("hand")

        card.Paint = function(s, w, h)
            local kills = FFA.Camo.GetLocalWeaponKills(weaponClass)
            local unlocked
            if isMastery then
                unlocked = ply:HasCamoUnlocked(weaponClass, camo.name)
            else
                unlocked = kills >= camo.kills
            end
            local equipped = FFA.Camo.GetLocalEquippedCamo(weaponClass) == camo.name
            local hovered = s:IsHovered()

            draw.RoundedBox(0, 0, 0, w, h, unlocked and col_panel or col_sunken)
            if hovered and unlocked then
                draw.RoundedBox(0, 0, 0, w, h, col_hover)
            end

            local alpha = unlocked and 255 or 70
            DrawCamoSwatch(camo.name, camo.color, 0, 0, 8, h, alpha)
            DrawCamoSwatch(camo.name, camo.color, 16, 14, 26, 26, alpha)

            local textX = 52
            local textW = w - textX - 84

            local nameCol = unlocked and col_text or col_locked
            draw.SimpleText(FFA.FitText(camo.name, "dank_ui.small", textW), "dank_ui.small", textX, 16, nameCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(FFA.FitText(requirementText, "dank_ui.small", textW), "dank_ui.small", textX, 34, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            if equipped then
                draw.SimpleText("EQUIPPED", "dank_ui.small", w - 12, 22, col_good, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            elseif unlocked and hovered then
                draw.SimpleText("EQUIP", "dank_ui.small", w - 12, 22, col_accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            if not unlocked and not isMastery then
                local frac = math.Clamp(kills / math.max(1, camo.kills), 0, 1)
                draw.RoundedBox(0, 52, h - 16, w - 64, 4, col_sunken)
                if frac > 0 then
                    draw.RoundedBox(0, 52, h - 16, (w - 64) * frac, 4, col_locked)
                end
            elseif not unlocked then
                draw.SimpleText("LOCKED", "dank_ui.small", w - 12, 22, col_locked, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            surface.SetDrawColor(equipped and col_good or (hovered and unlocked and col_accent or col_line))
            surface.DrawOutlinedRect(0, 0, w, h)
        end

        card.DoClick = function(s)
            local kills = FFA.Camo.GetLocalWeaponKills(weaponClass)
            local unlocked
            if isMastery then
                unlocked = ply:HasCamoUnlocked(weaponClass, camo.name)
            else
                unlocked = kills >= camo.kills
            end

            if not unlocked then
                surface.PlaySound("buttons/button10.wav")
                return
            end
            if FFA.Camo.GetLocalEquippedCamo(weaponClass) == camo.name then return end

            FFA.Camo.EquipCamo(weaponClass, camo.name)
            surface.PlaySound("buttons/button14.wav")
        end

        return card
    end

    local function BuildCamoGrid(weaponClass)
        currentWeapon = weaponClass
        if IsValid(camoScroll) then camoScroll:Remove() end

        camoScroll = vgui.Create("dank_ui.scroll", frame)
        camoScroll:SetPos(detailX, top + 80)
        camoScroll:SetSize(detailW, bodyH - 80)
        camoScroll:SetSpacing(6)
        camoScroll:SetPadding(0)

        local kills = FFA.Camo.GetLocalWeaponKills(weaponClass)

        local none = vgui.Create("DButton", camoScroll)
        none:SetTall(42)
        none:SetText("")
        none:SetCursor("hand")
        none.Paint = function(s, w, h)
            local isNone = FFA.Camo.GetLocalEquippedCamo(weaponClass) == ""
            draw.RoundedBox(0, 0, 0, w, h, s:IsHovered() and col_hover or col_panel)
            draw.SimpleText("No Camo", "dank_ui.small", 16, h / 2, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if isNone then
                draw.SimpleText("EQUIPPED", "dank_ui.small", w - 12, h / 2, col_good, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            elseif s:IsHovered() then
                draw.SimpleText("REMOVE CAMO", "dank_ui.small", w - 12, h / 2, col_accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            surface.SetDrawColor(isNone and col_good or col_line)
            surface.DrawOutlinedRect(0, 0, w, h)
        end
        none.DoClick = function()
            if FFA.Camo.GetLocalEquippedCamo(weaponClass) == "" then return end
            FFA.Camo.EquipCamo(weaponClass, "")
            surface.PlaySound("buttons/button14.wav")
        end
        camoScroll:AddItem(none)

        local byTier = {}
        for _, camo in ipairs(SortedCamos()) do
            byTier[camo.tier] = byTier[camo.tier] or {}
            table.insert(byTier[camo.tier], camo)
        end

        local tiers = {}
        for tier in pairs(byTier) do table.insert(tiers, tier) end
        table.sort(tiers)

        local COLS, CARD_H, GAP = 3, 74, 6

        for _, tier in ipairs(tiers) do
            local camos = byTier[tier]
            local info = GetTierInfo(tier)

            local unlockedInTier = 0
            for _, camo in ipairs(camos) do
                if kills >= camo.kills then unlockedInTier = unlockedInTier + 1 end
            end
            AddSectionHeader(camoScroll, info.name, info.color, unlockedInTier, #camos)

            local row
            for i, camo in ipairs(camos) do
                if (i - 1) % COLS == 0 then
                    row = vgui.Create("DPanel", camoScroll)
                    row:SetTall(CARD_H)
                    row.cards = {}
                    row.Paint = function() end
                    row.PerformLayout = function(s)
                        local w = s:GetWide()
                        local cw = math.floor((w - GAP * (COLS - 1)) / COLS)
                        for idx, c in ipairs(s.cards) do
                            c:SetSize(cw, CARD_H)
                            c:SetPos((idx - 1) * (cw + GAP), 0)
                        end
                    end
                    camoScroll:AddItem(row)
                end

                local card = MakeCamoCard(row, weaponClass, camo, false, camo.kills .. " kills")
                table.insert(row.cards, card)
                row:InvalidateLayout()
            end
        end

        AddSectionHeader(camoScroll, "Mastery", tierColors.mastery_special.color)

        local mastery = {}
        for _, m in ipairs(FFA.Config.MasteryCamos) do
            local req
            if m.name == "Silver" then
                req = m.kills .. " kills on this weapon"
            elseif m.name == "Gold" then
                req = "Silver on every weapon in this category"
            elseif m.name == "Ultimate" then
                req = "Gold on every category"
            else
                req = m.kills .. " kills"
            end
            table.insert(mastery, { camo = m, req = req })
        end
        if FFA.Config.AllWeaponsCamo then
            table.insert(mastery, {
                camo = FFA.Config.AllWeaponsCamo,
                req = FFA.Config.AllWeaponsCamo.killsPerWeapon .. " kills on every weapon",
            })
        end

        for _, entry in ipairs(mastery) do
            local host = vgui.Create("DPanel", camoScroll)
            host:SetTall(58)
            host.Paint = function() end
            host.PerformLayout = function(s)
                if IsValid(s.card) then
                    s.card:SetSize(s:GetWide(), 58)
                    s.card:SetPos(0, 0)
                end
            end
            host.card = MakeCamoCard(host, weaponClass, entry.camo, true, entry.req)
            camoScroll:AddItem(host)
            host:InvalidateLayout()
        end
    end

    local firstWeapon = nil

    for _, catName in ipairs(FFA.Config.CategoryOrder) do
        local weaponsInCat = {}
        for class, data in pairs(FFA.Config.WeaponUnlocks) do
            if data.category == catName then
                table.insert(weaponsInCat, { class = class, name = data.name, level = data.level })
            end
        end
        if #weaponsInCat > 0 then
            table.sort(weaponsInCat, function(a, b) return a.level < b.level end)

            local head = vgui.Create("DPanel", weaponScroll)
            head:SetTall(26)
            head.Paint = function(_, w, h)
                draw.SimpleText(string.upper(catName), "dank_ui.small", 2, h / 2, col_accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            weaponScroll:AddItem(head)

            for _, wep in ipairs(weaponsInCat) do
                local class = wep.class
                if not firstWeapon then firstWeapon = class end

                local btn = vgui.Create("DButton", weaponScroll)
                btn:SetTall(42)
                btn:SetText("")
                btn:SetCursor("hand")
                btn.Paint = function(s, w, h)
                    local selected = currentWeapon == class
                    local bg = col_surface
                    if selected then
                        bg = col_panel
                    elseif s:IsHovered() then
                        bg = col_hover
                    end
                    draw.RoundedBox(0, 0, 0, w, h, bg)

                    local wepKills = FFA.Camo.GetLocalWeaponKills(class)
                    local labelW = w - 44
                    draw.SimpleText(FFA.FitText(wep.name, "dank_ui.small", labelW), "dank_ui.small", 10, 9, selected and col_text or col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    draw.SimpleText(wepKills .. " kills", "dank_ui.small", 10, 24, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

                    local equipped = FFA.Camo.GetLocalEquippedCamo(class)
                    if equipped ~= "" then
                        local data = FFA.Camo.GetCamoByName(equipped)
                        DrawCamoSwatch(equipped, data and data.color, w - 26, h / 2 - 7, 14, 14)
                    end

                    if selected then
                        draw.RoundedBox(0, w - 3, 0, 3, h, col_accent)
                    end
                end
                btn.DoClick = function()
                    if currentWeapon == class then return end
                    surface.PlaySound("buttons/button14.wav")
                    BuildCamoGrid(class)
                end
                weaponScroll:AddItem(btn)
            end
        end
    end

    local startWeapon = selectedWeapon or ply:GetFFAData("selectedWeapon") or firstWeapon
    if startWeapon and FFA.Config.WeaponUnlocks[startWeapon] then
        BuildCamoGrid(startWeapon)
    elseif firstWeapon then
        BuildCamoGrid(firstWeapon)
    end
end

function FFA.Camo.CloseMenu()
    pendingMenuWeapon = nil
    timer.Remove("FFA.Camo.MenuFallback")
    if IsValid(CamoMenu) then
        CamoMenu:Remove()
    end
end

concommand.Add("ffa_camos", function()
    FFA.Camo.OpenMenu()
end)


