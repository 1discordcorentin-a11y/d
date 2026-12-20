-- oink.industries
-- lua source: addons/pulse_policeprogression/lua/pprog/cl_pprog.lua
local C = PPROG.Config

surface.CreateFont("PPROG_Small", { font = "Tahoma", size = 13, weight = 700 })
surface.CreateFont("PPROG_CardTitle", { font = "Tahoma", size = 17, weight = 800 })
surface.CreateFont("PPROG_CardLabel", { font = "Tahoma", size = 11, weight = 600 })
surface.CreateFont("PPROG_CardText", { font = "Tahoma", size = 17, weight = 700 })

--------------------------------------------------------------
-- Barre de progression (bas milieu)
--------------------------------------------------------------
local smooth = 0

hook.Add("HUDPaint", "PPROG_Bar", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not PPROG.IsPolice(lp) then return end
    if C.BarOnlyForSuperAdmin and not lp:IsSuperAdmin() then return end

    local idx = PPROG.GetRankIndex(lp)
    local rank, nextRank = PPROG.Ranks[idx], PPROG.Ranks[idx + 1]
    local sec = lp:GetNWInt("PPSeconds", 0)
    local afk = lp:GetNWBool("PPAFK", false)

    local frac, label
    if not nextRank then
        frac, label = 1, rank.name .. " - GRADE MAX"
    elseif PPROG.IsManualRank(idx) and sec >= nextRank.hours * 3600 then
        frac, label = 1, rank.name .. " termine - va sur le Discord Police"
    elseif idx >= PPROG.AutoMax() then
        frac, label = 1, rank.name .. " - promotion manuelle"
    else
        local a, b = rank.hours * 3600, nextRank.hours * 3600
        frac = math.Clamp((sec - a) / (b - a), 0, 1)
        label = rank.name .. " > " .. nextRank.name .. "  (" .. PPROG.FormatTime(sec) .. " / " .. PPROG.FormatTime(b) .. ")"
    end
    if afk then label = label .. "  [AFK - pause]" end

    smooth = Lerp(FrameTime() * 5, smooth, frac)

    local w, h = 220, 7
    local x, y = ScrW() / 2 - w / 2, ScrH() - 26
    local col = afk and Color(230, 150, 40) or Color(70, 160, 255)

    draw.SimpleTextOutlined(label, "PPROG_Small", ScrW() / 2, y - 3, Color(255, 255, 255, 220),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, Color(0, 0, 0, 200))

    draw.RoundedBox(3, x - 1, y - 1, w + 2, h + 2, Color(0, 0, 0, 200))
    draw.RoundedBox(3, x, y, w, h, Color(40, 40, 40, 200))
    if smooth > 0.01 then
        draw.RoundedBox(3, x, y, w * smooth, h, col)
    end
end)

--------------------------------------------------------------
-- Menu de gestion des grades
--------------------------------------------------------------
local frame

local function SendRank(target, idx)
    if not IsValid(target) then return end
    if not PPROG.Ranks[idx] then return end
    net.Start("PPROG_SetRank")
        net.WriteEntity(target)
        net.WriteUInt(idx, 8)
    net.SendToServer()
end

local function Refresh(list, onlyPolice)
    local selPly = list.PPSel
    list:Clear()
    for _, p in ipairs(player.GetAll()) do
        if not onlyPolice or PPROG.IsPolice(p) then
            local idx = PPROG.GetRankIndex(p)
            local line = list:AddLine(p:Nick(), team.GetName(p:Team()), PPROG.Ranks[idx].name, PPROG.FormatTime(p:GetNWInt("PPSeconds", 0)))
            line.PPPly = p
            if p == selPly then list:SelectItem(line) end
        end
    end
end

local function OpenMenu()
    if IsValid(frame) then frame:Remove() end

    frame = vgui.Create("DFrame")
    frame:SetSize(620, 460)
    frame:Center()
    frame:SetTitle("Gestion des grades - Police")
    frame:MakePopup()

    local only = vgui.Create("DCheckBoxLabel", frame)
    only:Dock(TOP)
    only:DockMargin(0, 0, 0, 5)
    only:SetText("Afficher uniquement les policiers")
    only:SetValue(true)

    local list = vgui.Create("DListView", frame)
    list:Dock(FILL)
    list:SetMultiSelect(false)
    list:AddColumn("Joueur")
    list:AddColumn("Metier")
    list:AddColumn("Grade")
    list:AddColumn("Temps police"):SetFixedWidth(90)
    list.OnRowSelected = function(_, _, line) list.PPSel = line.PPPly end

    local function Update() Refresh(list, only:GetChecked()) end
    only.OnChange = Update
    Update()

    local nextRefresh = 0
    frame.Think = function()
        if CurTime() > nextRefresh then
            nextRefresh = CurTime() + 2
            Update()
        end
    end

    local function Later() timer.Simple(0.4, function() if IsValid(frame) then Update() end end) end

    local bottom = vgui.Create("DPanel", frame)
    bottom:Dock(BOTTOM)
    bottom:SetTall(70)
    bottom:DockMargin(0, 5, 0, 0)
    bottom.Paint = nil

    local top = vgui.Create("DPanel", bottom)
    top:Dock(TOP)
    top:SetTall(30)
    top.Paint = nil

    local up = vgui.Create("DButton", top)
    up:Dock(LEFT)
    up:SetWide(300)
    up:SetText("^ Promouvoir (+1 grade)")
    up.DoClick = function()
        local p = list.PPSel
        if not IsValid(p) then return end
        SendRank(p, PPROG.GetRankIndex(p) + 1)
        Later()
    end

    local down = vgui.Create("DButton", top)
    down:Dock(RIGHT)
    down:SetWide(300)
    down:SetText("v Retrograder (-1 grade)")
    down.DoClick = function()
        local p = list.PPSel
        if not IsValid(p) then return end
        SendRank(p, PPROG.GetRankIndex(p) - 1)
        Later()
    end

    local row = vgui.Create("DPanel", bottom)
    row:Dock(BOTTOM)
    row:SetTall(30)
    row.Paint = nil

    local combo = vgui.Create("DComboBox", row)
    combo:Dock(FILL)
    combo:SetValue("Choisir un grade...")
    for i = #PPROG.Ranks, 1, -1 do
        combo:AddChoice(PPROG.Ranks[i].name, i)
    end

    local set = vgui.Create("DButton", row)
    set:Dock(RIGHT)
    set:SetWide(200)
    set:SetText("Definir ce grade")
    set.DoClick = function()
        local p = list.PPSel
        local _, idx = combo:GetSelected()
        if not IsValid(p) or not idx then return end
        SendRank(p, idx)
        Later()
    end
end

net.Receive("PPROG_OpenMenu", OpenMenu)

--------------------------------------------------------------
-- Carte de police
--------------------------------------------------------------
local card

net.Receive("PPROG_ShowCard", function()
    local name = net.ReadString()
    local rankIdx = net.ReadUInt(8)
    local badge = net.ReadString()
    local model = net.ReadString()
    local rankName = PPROG.Ranks[rankIdx] and PPROG.Ranks[rankIdx].name or "?"

    if IsValid(card) then card:Remove() end

    card = vgui.Create("DPanel")
    card:SetSize(320, 160)
    card:SetPos(ScrW() - 320 - 20, ScrH() - 160 - 20)
    card:SetMouseInputEnabled(false)
    card:SetKeyboardInputEnabled(false)
    card.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(212, 175, 55))
        draw.RoundedBox(8, 2, 2, w - 4, h - 4, Color(18, 26, 48))
        draw.RoundedBoxEx(8, 2, 2, w - 4, 28, Color(30, 60, 130), true, true, false, false)
        draw.SimpleText("POLICE DEPARTMENT", "PPROG_CardTitle", w / 2, 16, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.RoundedBox(4, 12, 40, 94, 108, Color(10, 14, 28))

        draw.SimpleText("NOM", "PPROG_CardLabel", 118, 40, Color(150, 160, 190))
        draw.SimpleText(name, "PPROG_CardText", 118, 51, color_white)
        draw.SimpleText("GRADE", "PPROG_CardLabel", 118, 78, Color(150, 160, 190))
        draw.SimpleText(rankName, "PPROG_CardText", 118, 89, Color(212, 175, 55))
        draw.SimpleText("MATRICULE", "PPROG_CardLabel", 118, 116, Color(150, 160, 190))
        draw.SimpleText("#" .. badge, "PPROG_CardText", 118, 127, color_white)
    end

    local mdl = vgui.Create("DModelPanel", card)
    mdl:SetPos(12, 40)
    mdl:SetSize(94, 108)
    mdl:SetModel(model)
    mdl.LayoutEntity = function() end
    local ent = mdl.Entity
    if IsValid(ent) then
        local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
        local pos = bone and ent:GetBonePosition(bone) or Vector(0, 0, 64)
        mdl:SetLookAt(pos)
        mdl:SetCamPos(pos + Vector(22, 0, 0))
        mdl:SetFOV(40)
    end

    local dur = C.CardDuration
    local c = card
    timer.Simple(dur, function() if IsValid(c) then c:Remove() end end)
end)

