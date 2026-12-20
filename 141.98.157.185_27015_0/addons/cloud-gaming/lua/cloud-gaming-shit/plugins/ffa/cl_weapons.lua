-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/cl_weapons.lua
FFA = FFA or {}
FFA.Weapons = FFA.Weapons or {}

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

local function MakeWeaponCard(parent, wep)
    local class = wep.class
    local name = FFA.Weapons.GetWeaponName(class) or class
    local reqLevel = wep.level or 0

    local card = vgui.Create("DButton", parent)
    card:SetText("")
    card:SetCursor("hand")

    card.Paint = function(s, w, h)
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local unlocked = ply:HasFFAWeaponUnlocked(class)
        local equipped = ply:GetFFAData("selectedWeapon") == class
        local hovered = s:IsHovered()

        draw.RoundedBox(0, 0, 0, w, h, unlocked and col_panel or col_sunken)
        if hovered and unlocked then
            draw.RoundedBox(0, 0, 0, w, h, col_hover)
        end

        local blockCol = unlocked and col_accent or col_locked
        draw.RoundedBox(0, 0, 0, 4, h, blockCol)
        draw.RoundedBox(0, 14, h / 2 - 15, 30, 30, col_sunken)
        draw.SimpleText(reqLevel, "dank_ui.small", 29, h / 2, blockCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText(FFA.FitText(name, "dank_ui.20", w - 68), "dank_ui.20", 56, 12, unlocked and col_text or col_locked, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        if unlocked then
            draw.SimpleText("Level " .. reqLevel, "dank_ui.small", 56, 44, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        else
            local lvl = ply:GetFFALevel()
            draw.SimpleText("Level " .. lvl .. " / " .. reqLevel, "dank_ui.small", 56, 44, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            local frac = math.Clamp(lvl / math.max(1, reqLevel), 0, 1)
            draw.RoundedBox(0, 56, h - 12, w - 70, 4, col_sunken)
            if frac > 0 then
                draw.RoundedBox(0, 56, h - 12, (w - 70) * frac, 4, col_locked)
            end
        end

        if equipped then
            draw.SimpleText("EQUIPPED", "dank_ui.small", w - 12, 50, col_good, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        elseif not unlocked then
            draw.SimpleText("LOCKED", "dank_ui.small", w - 12, 50, col_locked, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        elseif hovered then
            draw.SimpleText("EQUIP", "dank_ui.small", w - 12, 50, col_accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        surface.SetDrawColor(equipped and col_good or (hovered and unlocked and col_accent or col_line))
        surface.DrawOutlinedRect(0, 0, w, h)
    end

    card.DoClick = function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:InFFA() then return end

        if not ply:HasFFAWeaponUnlocked(class) then
            FFA.Notify("This weapon unlocks at level " .. reqLevel .. ".")
            surface.PlaySound("buttons/button10.wav")
            return
        end
        if ply:GetFFAData("selectedWeapon") == class then return end

        net.Start("FFA.SelectWeapon")
            net.WriteString(class)
        net.SendToServer()
        surface.PlaySound("buttons/button14.wav")
    end

    return card
end

function FFA.CreateWeaponPage(page, weapons, catName)
    local pageW, pageH = page:GetWide(), page:GetTall()
    local pad = 12

    local header = vgui.Create("DPanel", page)
    header:SetPos(pad, pad)
    header:SetSize(pageW - pad * 2, 48)
    header.Paint = function(_, w, h)
        draw.RoundedBox(0, 0, 0, w, h, col_surface)
        surface.SetDrawColor(col_line)
        surface.DrawOutlinedRect(0, 0, w, h)

        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local unlocked = 0
        for _, wep in ipairs(weapons) do
            if ply:HasFFAWeaponUnlocked(wep.class) then unlocked = unlocked + 1 end
        end

        draw.SimpleText(string.upper(catName or ""), "dank_ui.small", 16, h / 2, col_accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(unlocked .. " / " .. #weapons .. " unlocked", "dank_ui.small", 190, h / 2, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Your level: " .. ply:GetFFALevel(), "dank_ui.small", w - 16, h / 2, col_text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local scroll = vgui.Create("dank_ui.scroll", page)
    scroll:SetPos(pad, pad + 56)
    scroll:SetSize(pageW - pad * 2, pageH - (pad + 56) - pad)
    scroll:SetSpacing(6)
    scroll:SetPadding(0)

    local COLS, CARD_H, GAP = 3, 78, 6
    local row

    for i, wep in ipairs(weapons) do
        if (i - 1) % COLS == 0 then
            row = vgui.Create("DPanel", scroll)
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
            scroll:AddItem(row)
        end

        table.insert(row.cards, MakeWeaponCard(row, wep))
        row:InvalidateLayout()
    end
end

function FFA.Weapons.OpenMenu()
    if not LocalPlayer():InFFA() then return end
    if IsValid(FFA.Weapons.Menu) then FFA.Weapons.Menu:Remove() end

    local w, h = math.Clamp(ScrW() * 0.6, 780, 1280), math.Clamp(ScrH() * 0.8, 560, 900)

    FFA.Weapons.Menu = vgui.Create("dank_ui.top_menu")
    FFA.Weapons.Menu:SetSize(w, h)
    FFA.Weapons.Menu:Center()
    FFA.Weapons.Menu:SetTitle("FFA Loadout")
    if FFA.Weapons.Menu.SetGradientColor then
        FFA.Weapons.Menu:SetGradientColor(col_accent)
    end
    FFA.Weapons.Menu:MakePopup()

    local categories = FFA.Weapons.GetWeaponsByCategory()
    local firstPage = true

    for _, catName in ipairs(FFA.Config.CategoryOrder) do
        local weapons = categories[catName]
        if weapons and #weapons > 0 then
            local page = vgui.Create("DPanel")
            page:SetDrawBackground(false)
            page.Paint = function() end

            if firstPage then
                FFA.Weapons.Menu:SetLastPage(catName)
                firstPage = false
            end

            FFA.Weapons.Menu:AddPage(catName, page)
            FFA.CreateWeaponPage(page, weapons, catName)
        end
    end

    FFA.Weapons.Menu:AddExitButton()
end

concommand.Add("ffa_loadout", function()
    FFA.Weapons.OpenMenu()
end)

