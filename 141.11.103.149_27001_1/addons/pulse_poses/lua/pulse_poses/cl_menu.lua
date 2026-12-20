-- oink.industries
-- lua source: addons/pulse_poses/lua/pulse_poses/cl_menu.lua
local cfg = PulsePoses.Config

local function S(n) return math.floor(n * ScrH() / 1080) end

surface.CreateFont("PulsePoses_Title", { font = "Roboto", size = S(22), weight = 500, extended = true })
surface.CreateFont("PulsePoses_Name",  { font = "Roboto", size = S(17), weight = 500, extended = true })
surface.CreateFont("PulsePoses_Btn",   { font = "Roboto", size = S(20), weight = 600, extended = true })

local COL_BG     = Color(44, 44, 48, 250)
local COL_CELL   = Color(30, 30, 33)
local COL_CELL_H = Color(46, 46, 52)

-- ------------------------------------------------------------
--  Aperçu : le modèle du joueur, figé en pose
-- ------------------------------------------------------------
local function SetupPreview(mdl, ply)
    mdl:SetModel(ply:GetModel())
    local ent = mdl.Entity
    if not IsValid(ent) then return end

    ent:SetSkin(ply:GetSkin())
    for i = 0, ply:GetNumBodyGroups() - 1 do
        ent:SetBodygroup(i, ply:GetBodygroup(i))
    end

    -- animation de base (debout, bras le long du corps)
    local seq = ent:LookupSequence("idle_all_01")
    if seq < 0 then seq = ent:LookupSequence("pose_standing_01") end
    if seq >= 0 then ent:ResetSequence(seq) end

    mdl:SetFOV(30)
    mdl:SetCamPos(Vector(142, 71, 55))
    mdl:SetLookAt(Vector(0, 0, 38))
    mdl:SetAmbientLight(Color(120, 120, 130))
    mdl:SetDirectionalLight(BOX_TOP, Color(255, 255, 255))
    mdl:SetDirectionalLight(BOX_FRONT, Color(160, 160, 170))

    function mdl:LayoutEntity(e)
        e:SetAngles(Angle(0, 0, 0))
        e:SetCycle(0)
    end
end

-- ------------------------------------------------------------
--  Menu principal
-- ------------------------------------------------------------
local menu

function PulsePoses.CloseMenu()
    if IsValid(menu) then menu:Remove() end
end

function PulsePoses.OpenMenu()
    if IsValid(menu) then menu:Remove() end
    local ply = LocalPlayer()

    local W, H = S(720), S(700)
    menu = vgui.Create("DPanel")
    menu:SetSize(W, H)
    menu:Center()
    menu:MakePopup()
    menu.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, COL_BG)
        draw.SimpleText(cfg.MenuTitle, "PulsePoses_Title", w / 2, S(26), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    menu.OnKeyCodePressed = function(s, key)
        if key == KEY_ESCAPE then s:Remove() end
    end

    -- bouton Fermer (rouge, en bas)
    local close = vgui.Create("DButton", menu)
    close:Dock(BOTTOM)
    close:DockMargin(S(30), S(10), S(30), S(10))
    close:SetTall(S(40))
    close:SetText("")
    close.Paint = function(s, w, h)
        local c = cfg.Accent
        if s:IsHovered() then c = Color(c.r + 20, c.g + 15, c.b + 15) end
        draw.RoundedBox(6, 0, 0, w, h, c)
        draw.SimpleText("Fermer", "PulsePoses_Btn", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    close.DoClick = function() menu:Remove() end

    -- zone défilante
    local scroll = vgui.Create("DScrollPanel", menu)
    scroll:Dock(FILL)
    scroll:DockMargin(S(30), S(54), S(30), 0)

    local vbar = scroll:GetVBar()
    vbar:SetWide(S(8))
    vbar.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(20, 20, 22)) end
    vbar.btnUp.Paint = function() end
    vbar.btnDown.Paint = function() end
    vbar.btnGrip.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(70, 70, 76)) end

    local gap = S(10)
    local layout = vgui.Create("DIconLayout", scroll)
    layout:Dock(FILL)
    layout:SetSpaceX(gap)
    layout:SetSpaceY(gap)

    local cw = math.floor((W - S(60) - S(8) - S(14) - gap) / 2)
    local ch = S(250)

    for i, pose in ipairs(PulsePoses.List) do
        local cell = layout:Add("DPanel")
        cell:SetSize(cw, ch)
        cell:SetMouseInputEnabled(true)
        cell:SetCursor("hand")

        cell.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, s.Hov and COL_CELL_H or COL_CELL)
            draw.SimpleText(pose.name, "PulsePoses_Name", w / 2, h - S(18), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if ply:GetNWInt("PulsePose", 0) == i then
                draw.RoundedBoxEx(0, 0, h - S(4), w, S(4), cfg.Accent, false, false, true, true)
            end
        end
        cell.OnCursorEntered = function(s) s.Hov = true end
        cell.OnCursorExited  = function(s) s.Hov = false end
        cell.OnMousePressed  = function(s, code)
            if code ~= MOUSE_LEFT then return end
            surface.PlaySound("buttons/button15.wav")
            net.Start("PulsePoses_Select")
                net.WriteUInt(i, 8)
            net.SendToServer()
            if cfg.CloseOnSelect then timer.Simple(0, PulsePoses.CloseMenu) end
        end

        local mdl = vgui.Create("DModelPanel", cell)
        mdl:Dock(FILL)
        mdl:DockMargin(0, 0, 0, S(34))
        mdl:SetMouseInputEnabled(false)
        SetupPreview(mdl, ply)
        PulsePoses.ApplyBones(mdl.Entity, pose.bones)
    end
end

-- ------------------------------------------------------------
--  Outil de réglage des angles (superadmin) : pulse_poses_tuner
-- ------------------------------------------------------------
local function OpenTuner()
    local ply = LocalPlayer()
    if not cfg.TunerGroups[ply:GetUserGroup()] and not ply:IsSuperAdmin() then
        chat.AddText(Color(255, 80, 80), "[Poses] ", color_white, "Réservé aux superadmins.")
        return
    end

    local data, current = {}, PulsePoses.TunableBones[1]

    local fr = vgui.Create("DFrame")
    fr:SetTitle("Pulse Poses - Réglage des angles")
    fr:SetSize(760, 540)
    fr:Center()
    fr:MakePopup()

    local mdl = vgui.Create("DModelPanel", fr)
    mdl:SetPos(10, 34)
    mdl:SetSize(340, 496)
    SetupPreview(mdl, ply)

    local function Refresh()
        PulsePoses.ResetBones(mdl.Entity)
        PulsePoses.ApplyBones(mdl.Entity, data)
    end

    local x, w = 365, 380

    local poseBox = vgui.Create("DComboBox", fr)
    poseBox:SetPos(x, 40)
    poseBox:SetSize(w, 24)
    poseBox:SetValue("Choisir une pose à régler")

    local boneBox = vgui.Create("DComboBox", fr)
    boneBox:SetPos(x, 74)
    boneBox:SetSize(w, 24)
    boneBox:SetValue(current)

    local sliders, loading = {}, false
    local labels = { "Pitch", "Yaw", "Roll" }

    local function Commit()
        if loading then return end
        data[current] = Angle(sliders[1]:GetValue(), sliders[2]:GetValue(), sliders[3]:GetValue())
        Refresh()
    end

    for k = 1, 3 do
        local s = vgui.Create("DNumSlider", fr)
        s:SetPos(x, 110 + (k - 1) * 40)
        s:SetSize(w, 30)
        s:SetText(labels[k])
        s:SetMin(-180)
        s:SetMax(180)
        s:SetDecimals(0)
        s:SetValue(0)
        s.OnValueChanged = function() Commit() end
        sliders[k] = s
    end

    local function LoadSliders()
        loading = true
        local a = data[current] or Angle(0, 0, 0)
        sliders[1]:SetValue(a.p)
        sliders[2]:SetValue(a.y)
        sliders[3]:SetValue(a.r)
        loading = false
    end

    for i, pose in ipairs(PulsePoses.List) do poseBox:AddChoice(pose.name, i) end
    poseBox.OnSelect = function(_, _, _, id)
        data = {}
        for name, a in pairs(PulsePoses.List[id].bones) do data[name] = Angle(a.p, a.y, a.r) end
        Refresh()
        LoadSliders()
    end

    for _, name in ipairs(PulsePoses.TunableBones) do boneBox:AddChoice(name) end
    boneBox.OnSelect = function(_, _, value)
        current = value
        LoadSliders()
    end

    local info = vgui.Create("DLabel", fr)
    info:SetPos(x, 240)
    info:SetSize(w, 80)
    info:SetWrap(true)
    info:SetText("1. Choisis une pose.\n2. Choisis un os, règle les 3 sliders (l'aperçu bouge en direct).\n3. Clique sur \"Copier le code\" et colle-le dans la pose, dans sh_config.lua.")

    local copy = vgui.Create("DButton", fr)
    copy:SetPos(x, 340)
    copy:SetSize(w, 32)
    copy:SetText("Copier le code de la pose")
    copy.DoClick = function()
        local lines = {}
        for name, a in SortedPairs(data) do
            if a.p ~= 0 or a.y ~= 0 or a.r ~= 0 then
                table.insert(lines, string.format('    ["%s"] = Angle(%d, %d, %d),', name, a.p, a.y, a.r))
            end
        end
        local code = table.concat(lines, "\n")
        SetClipboardText(code)
        print("---- bones = { ----\n" .. code .. "\n---- } ----")
        chat.AddText(Color(120, 220, 120), "[Poses] ", color_white, "Code copié dans le presse-papiers (et affiché dans la console).")
    end

    local reset = vgui.Create("DButton", fr)
    reset:SetPos(x, 382)
    reset:SetSize(w, 32)
    reset:SetText("Tout remettre à zéro")
    reset.DoClick = function()
        data = {}
        Refresh()
        LoadSliders()
    end
end

concommand.Add("pulse_poses_tuner", OpenTuner)

-- ------------------------------------------------------------
--  Vue 3e personne pendant une pose
-- ------------------------------------------------------------
local function InPose()
    local ply = LocalPlayer()
    return cfg.ThirdPerson and IsValid(ply) and ply:Alive() and ply:GetNWInt("PulsePose", 0) > 0 and not ply:InVehicle()
end

hook.Add("ShouldDrawLocalPlayer", "PulsePoses_ThirdPerson", function()
    if InPose() then return true end
end)

hook.Add("CalcView", "PulsePoses_ThirdPerson", function(ply, origin, angles, fov)
    if not InPose() then return end

    local dist = cfg.ThirdPersonDistance
    local tr = util.TraceHull({
        start  = origin,
        endpos = origin - angles:Forward() * dist,
        mins   = Vector(-6, -6, -6),
        maxs   = Vector(6, 6, 6),
        filter = ply,
    })

    return {
        origin     = tr.HitPos + tr.HitNormal * 4,
        angles     = angles,
        fov        = fov,
        drawviewer = true,
    }
end)

