-- oink.industries
-- lua source: addons/pulse_policeprogression/lua/pprog/cl_armory.lua
local A = PPROG.Armory

surface.CreateFont("PPROG_ArmTitle", { font = "Tahoma", size = 26, weight = 800 })
surface.CreateFont("PPROG_ArmSubTitle", { font = "Tahoma", size = 15, weight = 600 })
surface.CreateFont("PPROG_ArmName", { font = "Tahoma", size = 15, weight = 700 })
surface.CreateFont("PPROG_ArmSub", { font = "Tahoma", size = 12, weight = 600 })
surface.CreateFont("PPROG_ArmBtn", { font = "Tahoma", size = 13, weight = 800 })
surface.CreateFont("PPROG_Arm3D", { font = "Tahoma", size = 60, weight = 800 })

local cooldowns = {}
local frame

local kindColors = {
    weapon = Color(70, 150, 255),
    armor  = Color(80, 200, 120),
    ammo   = Color(240, 170, 60),
    health = Color(235, 80, 80),
    entity = Color(240, 170, 60),
}
-- onglet 1 = Armes, onglet 2 = Equipement
local kindTab = { weapon = 1, armor = 2, ammo = 2, health = 2, entity = 2 }

local W, COLS, CW, CH, GAP = 760, 4, 164, 206, 10

--------------------------------------------------------------
-- Icones
--------------------------------------------------------------
local matCache = {}
local function GetIconMat(item)
    if matCache[item.key] ~= nil then return matCache[item.key] or nil end
    local cands = {}
    if item.icon then cands[#cands + 1] = item.icon end
    if item.kind == "weapon" and item.class then
        cands[#cands + 1] = "entities/" .. item.class .. ".png"
        cands[#cands + 1] = "vgui/entities/" .. item.class
    end
    local found
    for _, path in ipairs(cands) do
        local m = Material(path)
        if m and not m:IsError() then found = m break end
    end
    matCache[item.key] = found or false
    return found
end

--------------------------------------------------------------
-- Carte d'un objet
--------------------------------------------------------------
local function CreateCard(parent, item, unlocked, x, y)
    local col = kindColors[item.kind] or color_white
    local card = vgui.Create("DPanel", parent)
    card:SetPos(x, y)
    card:SetSize(CW, CH)
    card.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, unlocked and Color(30, 36, 54) or Color(22, 24, 32))
        draw.RoundedBoxEx(8, 0, 0, w, 5, unlocked and col or Color(70, 70, 80), true, true, false, false)
        draw.RoundedBox(6, 8, 12, w - 16, 100, Color(14, 18, 30))
        draw.SimpleText(item.name, "PPROG_ArmName", w / 2, 120, unlocked and color_white or Color(120, 120, 130), TEXT_ALIGN_CENTER)
        draw.SimpleText(item.desc, "PPROG_ArmSub", w / 2, 140, Color(160, 170, 195), TEXT_ALIGN_CENTER)
    end

    local mat = GetIconMat(item)
    if mat then
        local img = vgui.Create("DImage", card)
        img:SetPos(14, 16)
        img:SetSize(CW - 28, 92)
        img:SetMaterial(mat)
        img:SetKeepAspect(true)
        img:SetImageColor(unlocked and color_white or Color(80, 80, 80))
    elseif item.model and util.IsValidModel(item.model) then
        local mdl = vgui.Create("DModelPanel", card)
        mdl:SetPos(8, 12)
        mdl:SetSize(CW - 16, 100)
        mdl:SetModel(item.model)
        mdl:SetMouseInputEnabled(false)
        local ent = mdl.Entity
        if IsValid(ent) then
            local mn, mx = ent:GetRenderBounds()
            local center = (mn + mx) / 2
            local size = math.max((mx - mn):Length(), 1)
            mdl:SetFOV(40)
            mdl:SetLookAt(center)
            mdl:SetCamPos(center + Vector(size, size, size * 0.4))
            mdl.LayoutEntity = function(_, e) e:SetAngles(Angle(0, (RealTime() * 40) % 360, 0)) end
        end
        if not unlocked then mdl:SetColor(Color(70, 70, 70)) end
    end

    local rankName = PPROG.Ranks[item.rankIdx].name
    local btn = vgui.Create("DButton", card)
    btn:SetPos(10, 164)
    btn:SetSize(CW - 20, 32)
    btn:SetText("")
    btn.Paint = function(s, w, h)
        local rem = math.max(0, (cooldowns[item.key] or 0) - CurTime())
        local text, bg
        if not unlocked then
            text, bg = "Requis : " .. rankName, Color(45, 47, 58)
        elseif rem > 0 then
            text, bg = "Dans " .. math.ceil(rem) .. "s", Color(55, 60, 78)
        else
            text = "RECUPERER"
            bg = s:IsHovered() and col or ColorAlpha(col, 190)
        end
        draw.RoundedBox(6, 0, 0, w, h, bg)
        draw.SimpleText(text, "PPROG_ArmBtn", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btn.DoClick = function()
        if not unlocked then return end
        if (cooldowns[item.key] or 0) > CurTime() then return end
        surface.PlaySound("buttons/button15.wav")
        net.Start("PPROG_ArmoryTake")
            net.WriteString(item.key)
        net.SendToServer()
    end
end

--------------------------------------------------------------
-- Contenu d'un onglet
--------------------------------------------------------------
local function Populate(scroll, tab)
    scroll:Clear()
    local myRank = PPROG.GetRankIndex(LocalPlayer())
    local shownLocked = false

    for ri, rank in ipairs(PPROG.Ranks) do
        local items = {}
        for _, it in ipairs(PPROG.ArmoryItems) do
            if it.rankIdx == ri and kindTab[it.kind] == tab then items[#items + 1] = it end
        end

        if #items > 0 then
            local unlocked = ri <= myRank
            local show = unlocked
            if not unlocked and not shownLocked then
                shownLocked = true
                show = A.ShowNextRank
            end

            if show then
                local head = vgui.Create("DPanel", scroll)
                head:Dock(TOP)
                head:SetTall(26)
                head:DockMargin(0, 6, 0, 6)
                head.Paint = function(_, w, h)
                    local c = unlocked and Color(120, 170, 255) or Color(130, 130, 140)
                    draw.SimpleText(rank.name .. (unlocked and "" or "  -  verrouille"), "PPROG_ArmSubTitle", 4, h / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    surface.SetDrawColor(c.r, c.g, c.b, 60)
                    surface.DrawRect(0, h - 2, w, 1)
                end

                local rows = math.ceil(#items / COLS)
                local grid = vgui.Create("DPanel", scroll)
                grid:Dock(TOP)
                grid:SetTall(rows * (CH + GAP))
                grid.Paint = nil
                for i, it in ipairs(items) do
                    local cx = ((i - 1) % COLS) * (CW + GAP) + 2
                    local cy = math.floor((i - 1) / COLS) * (CH + GAP)
                    CreateCard(grid, it, unlocked, cx, cy)
                end
            end
        end
    end
end

--------------------------------------------------------------
-- Fenetre
--------------------------------------------------------------
local function OpenArmory()
    if IsValid(frame) then frame:Remove() end
    local lp = LocalPlayer()
    local myRank = PPROG.GetRankIndex(lp)
    local tab = 1

    frame = vgui.Create("DFrame")
    frame:SetSize(W, 560)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:MakePopup()
    frame:DockPadding(10, 74, 10, 10)
    frame.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, Color(18, 22, 34))
        draw.RoundedBoxEx(10, 0, 0, w, 64, Color(28, 60, 130), true, true, false, false)
        draw.SimpleText("ARMURERIE - POLICE DEPARTMENT", "PPROG_ArmTitle", 18, 20, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Grade : " .. PPROG.Ranks[myRank].name, "PPROG_ArmSubTitle", 20, 46, Color(212, 175, 55), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local close = vgui.Create("DButton", frame)
    close:SetPos(W - 46, 16)
    close:SetSize(30, 30)
    close:SetText("")
    close.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and Color(220, 70, 70) or Color(0, 0, 0, 90))
        draw.SimpleText("X", "PPROG_ArmBtn", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    close.DoClick = function() frame:Remove() end

    local tabs = vgui.Create("DPanel", frame)
    tabs:Dock(TOP)
    tabs:SetTall(34)
    tabs:DockMargin(0, 0, 0, 6)
    tabs.Paint = nil

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:Dock(FILL)
    local sbar = scroll:GetVBar()
    sbar:SetWide(8)
    sbar.Paint = function(_, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(0, 0, 0, 80)) end
    sbar.btnGrip.Paint = function(_, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(70, 110, 190)) end
    sbar.btnUp.Paint = nil
    sbar.btnDown.Paint = nil

    local function MakeTab(label, id)
        local b = vgui.Create("DButton", tabs)
        b:Dock(LEFT)
        b:SetWide(170)
        b:DockMargin(0, 0, 8, 0)
        b:SetText("")
        b.Paint = function(s, w, h)
            local active = tab == id
            draw.RoundedBox(6, 0, 0, w, h, active and Color(40, 80, 170) or (s:IsHovered() and Color(40, 46, 66) or Color(30, 36, 54)))
            draw.SimpleText(label, "PPROG_ArmBtn", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            tab = id
            Populate(scroll, tab)
        end
    end
    MakeTab("ARMES", 1)
    MakeTab("KEVLAR / MUNITIONS / SOINS", 2)

    Populate(scroll, tab)
end

net.Receive("PPROG_ArmoryOpen", function()
    cooldowns = {}
    for key, rem in pairs(net.ReadTable()) do
        cooldowns[key] = CurTime() + rem
    end
    OpenArmory()
end)

net.Receive("PPROG_ArmoryCD", function()
    local key = net.ReadString()
    cooldowns[key] = CurTime() + net.ReadUInt(16)
end)

