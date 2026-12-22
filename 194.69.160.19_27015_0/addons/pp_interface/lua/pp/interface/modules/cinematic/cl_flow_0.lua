-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/cinematic/cl_flow.lua
local I, config = PPIntroduction, PPIntroduction.Config
I.Allowed = false
local escapePending, resumeAt = false, 0
local ink, soft = Color(240, 240, 240), Color(210, 210, 210)
surface.CreateFont("PPIntroduction.Text", {font = "Roboto", size = 22, weight = 500, extended = true})
surface.CreateFont("PPIntroduction.Title", {font = "Roboto", size = 30, weight = 600, extended = true})

local errors = {
    incompatible = "Ce lecteur ne prend pas en charge les vidéos locales.\nEssayez une branche Chromium à jour.",
    resource = "Le film manque dans les contenus du serveur.\nVérifiez leur téléchargement puis réessayez.",
    timeout = "Le lecteur ne répond plus.\nVous pouvez réessayer ou continuer.",
    decode = "La lecture vidéo a échoué.\nVous pouvez réessayer ou continuer."
}
local labels = {[false] = "C · Activer les sous-titres", [true] = "C · Masquer les sous-titres"}
local finish, probe, startMedia

function I.IsActive() return I.Current ~= nil end
function I.IsPauseMenuBlocked() return I.IsActive() or escapePending or RealTime() < resumeAt end
local function releaseEscape()
    gui.HideGameUI()
    if input.IsKeyDown(KEY_ESCAPE) then return end
    escapePending = false
    resumeAt = RealTime() + .15
    hook.Remove("Think", "PPIntroduction.Escape")
end

function I.Stop(reason)
    local s = I.Current
    if not s then return end
    if reason then finish(reason) return end
    if input.IsKeyDown(KEY_ESCAPE) then
        escapePending = true
        hook.Add("Think", "PPIntroduction.Escape", releaseEscape)
    end
    I.Current = nil
    hook.Remove("Think", "PPIntroduction.Hold")
    hook.Remove("HUDShouldDraw", "PPIntroduction.HUD")
    hook.Remove("PlayerBindPress", "PPIntroduction.Input")
    hook.Remove("StartCommand", "PPIntroduction.Movement")
    hook.Remove("EntityEmitSound", "PPIntroduction.GameSound")
    I.ClosePlayer()
    if IsValid(I.Frame) then I.Frame:Remove() end
    I.Frame, I.Overlay = nil, nil
    if IsValid(s.parent) and not I.ShuttingDown then
        s.parent:SetVisible(true)
        if s.parent.PPFocus then s.parent.PPFocus() else s.parent:RequestFocus() end
    end
end

function I.ResumeMenu()
    if not I.Allowed or I.IsActive() then return end
    local list = I.DeferredList
    I.DeferredList = nil
    if list and Aden_DC and Aden_DC.ClientSideMenu then Aden_DC.ClientSideMenu:OpenMenu(list) end
    if PPChar and PPChar.MaybeOpenCharacterList then PPChar.MaybeOpenCharacterList() end
end

local function sendResult(reason, s)
    net.Start("PPIntroduction.Result")
    net.WriteString(s.version)
    net.WriteUInt(s.serial, 32)
    net.WriteString(reason)
    net.SendToServer()
end

finish = function(reason)
    local s = I.Current
    if not s or s.finished then return end
    s.finished = true
    I.StoppedSerial = s.serial or I.StoppedSerial
    I.Stop()
    if s.done then s.done(reason, s) else I.ResumeMenu() end
end

local function skipReason(s)
    if s.errorKind == "incompatible" then return "incompatible" end
    return s.errorKind and "error_skip" or "skip"
end

local function positionButtons(s)
    local w = math.min(540, ScrW() - 48)
    for index, button in ipairs(s.buttons or {}) do
        button:SetSize(w, 42)
        button:SetPos((ScrW() - w) / 2, ScrH() / 2 + 30 + (index - 1) * 52)
    end
end

local function showError(s, kind)
    if I.Current ~= s or s.errorKind then return end
    s.errorKind, s.holdStart, s.started = kind, nil, false
    I.ClosePlayer()
    local function retry()
        if I.Current ~= s or not s.errorKind then return end
        for _, button in ipairs(s.buttons) do button:Remove() end
        s.buttons, s.errorKind, s.cues = nil, nil, nil
        probe(s)
    end
    s.buttons = {
        PP.UI.Button(I.Frame, "Réessayer", retry, "primary"),
        PP.UI.Button(I.Frame, "Retour aux personnages", function()
            if I.Current == s then finish(skipReason(s)) end
        end)
    }
    for _, button in ipairs(s.buttons) do button:SetZPos(20) end
    positionButtons(s)
end

local function paintOverlay(_, w, h)
    local s = I.Current
    if not s then return end
    if s.errorKind then
        draw.SimpleText("Cinématique indisponible", "PPIntroduction.Title", w/2, h/2-90, ink, TEXT_ALIGN_CENTER)
        draw.DrawText(errors[s.errorKind] or errors.decode, "PPIntroduction.Text", w/2, h/2-40, soft, TEXT_ALIGN_CENTER)
    elseif not s.started then
        draw.SimpleText("Préparation du film…", "PPIntroduction.Text", w/2, h/2, ink, TEXT_ALIGN_CENTER)
    end
    if s.started and RealTime() >= s.labelUntil and (s.holdProgress or 0) <= 0 then return end
    local width = math.min(340, w-40)
    local x, y = w-width-24, h-88
    local showLabel = s.cues and s.started and RealTime() < s.labelUntil
    surface.SetDrawColor(0, 0, 0, 190)
    surface.DrawRect(x, y, width, 58)
    if showLabel then
        surface.DrawRect(x, y-34, width, 34)
        draw.SimpleText(labels[s.caption], "PPIntroduction.Text", x+width/2, y-11, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    draw.SimpleText("Maintenir Échap pour passer", "PPIntroduction.Text", x+width/2, y+29, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    surface.SetDrawColor(210, 210, 210, 255)
    surface.DrawRect(x+16, y+44, (width-32)*(s.holdProgress or 0), 4)
end

local function frame()
    local f = vgui.Create("DPanel")
    f:SetSize(ScrW(), ScrH())
    f:SetPos(0, 0)
    f:SetZPos(32767)
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f.Paint = function(_, w, h)
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, w, h)
    end
    I.Frame = f
    local overlay = vgui.Create("DPanel", f)
    overlay:SetSize(ScrW(), ScrH())
    overlay:SetPos(0, 0)
    overlay:SetZPos(10)
    overlay:SetMouseInputEnabled(false)
    overlay:SetKeyboardInputEnabled(false)
    overlay.Paint = paintOverlay
    I.Overlay = overlay
end

startMedia = function(s, panel, profile)
    if I.Current ~= s then return end
    s.profile, s.started, s.attempt = profile, false, s.attempt + 1
    s.remaining[profile] = nil
    local attempt = s.attempt
    local function failure(kind)
        if I.Current ~= s or s.attempt ~= attempt or s.errorKind then return end
        local other = not s.started and I.CanPlay(s.remaining, s.capabilities)
        if other then startMedia(s, panel, other) else showError(s, kind) end
    end
    local function event(kind, value)
        if I.Current ~= s or s.attempt ~= attempt or s.errorKind then return end
        if kind == "playing" then
            s.waiting = nil
            if s.started then return end
            s.started, s.labelUntil = true, RealTime() + 6
            if s.caption then I.SetCaptions(s, true) end
        elseif kind == "waiting" and s.started and not s.waiting then
            local token = {}
            s.waiting = token
            timer.Simple(config.StartTimeout, function()
                if s.waiting == token then failure("timeout") end
            end)
        elseif kind == "ended" then finish("ended")
        elseif kind == "nocaptions" then s.cues, s.caption = false, false
        elseif kind == "error" then failure(tonumber(value) == 4 and "incompatible" or "decode") end
    end
    if not I.PlayProfile(s, panel, profile, event) then failure("decode") return end
    timer.Simple(config.StartTimeout, function()
        if not s.started then failure("timeout") end
    end)
end

probe = function(s)
    local film = config.Films[s.version]
    s.attempt = s.attempt + 1
    s.remaining, s.waiting, s.started = {}, nil, false
    for name, def in pairs(film.profiles) do
        if file.Exists(def.path, "GAME") then s.remaining[name] = def end
    end
    if not next(s.remaining) then showError(s, "resource") return end
    I.ProbeCapabilities(function(capabilities, panel)
        if I.Current ~= s then return end
        if not capabilities then showError(s, "timeout") return end
        s.capabilities = capabilities
        local name = I.CanPlay(s.remaining, capabilities)
        if not name then
            showError(s, (capabilities.vp8 or capabilities.vp9) and "resource" or "incompatible")
            return
        end
        startMedia(s, panel, name)
    end)
end

local function controls()
    gui.HideGameUI()
    local s = I.Current
    if not s then return end
    local now, focused = RealTime(), system.HasFocus()
    local down = input.IsKeyDown(KEY_C)
    if s.started and s.cues and focused and down and not s.captionDown then
        I.SetCaptions(s, not s.caption)
        s.labelUntil = now + 3
    end
    s.captionDown = down
    s.holdProgress = I.HoldProgress(s, input.IsKeyDown(KEY_ESCAPE), focused, now)
    if s.holdProgress >= 1 then finish(skipReason(s)) end
end

function I.Begin(mode, version, serial, done, parent)
    if not config.Films[version] then return false end
    I.Stop()
    local s = {mode = mode, version = version, serial = serial, done = done, parent = parent,
        caption = false, captionDown = input.IsKeyDown(KEY_C), attempt = 0}
    I.Current = s
    local menu = Aden_DC and Aden_DC.ClientSideMenu
    if IsValid(parent) then
        parent:SetVisible(false)
    elseif menu and IsValid(menu.frame) and isfunction(menu.exitMenu) then
        menu:exitMenu()
    end
    frame()
    hook.Add("Think", "PPIntroduction.Hold", controls)
    hook.Add("HUDShouldDraw", "PPIntroduction.HUD", function() return false end)
    hook.Add("PlayerBindPress", "PPIntroduction.Input", function() return true end)
    hook.Add("StartCommand", "PPIntroduction.Movement", function(ply, cmd)
        if ply == LocalPlayer() then cmd:ClearButtons() cmd:ClearMovement() end
    end)
    hook.Add("EntityEmitSound", "PPIntroduction.GameSound", function(data)
        data.Volume = (tonumber(data.Volume) or 1) * .15
        return true
    end)
    probe(s)
    return true
end

function I.DeferMenu(list)
    if I.Allowed and not I.IsActive() then I.DeferredList = nil return false end
    I.DeferredList = istable(list) and list or {}
    return true
end

-- Le menu conserve son état et sa sélection. Aucun aller-retour ni écriture de compte.
function I.ConfirmReplay(parent, version)
    version = version or config.Version
    local film = config.Films[version]
    if not film or I.IsActive() or not I.Allowed or not IsValid(parent) then return end
    if version == config.WakeVersion and not I.WakeUnlocked then return end
    local function play()
        if I.IsActive() or not I.Allowed or not IsValid(parent) then return end
        local menu = Aden_DC and Aden_DC.ClientSideMenu
        if menu and IsValid(menu.frame) and menu.frame.Pending then return end
        I.Begin("replay", version, nil, nil, parent)
    end
    return PP.UI.ConfirmOverlay(parent, "Revoir « " .. film.title .. " »",
        "Voulez-vous revoir cette cinématique ?", "Revoir", play)
end

net.Receive("PPIntroduction.State", function()
    local version, serial = net.ReadString(), net.ReadUInt(32)
    local status, message = net.ReadString(), net.ReadString()
    if not config.Films[version] or serial < (I.LastSerial or 0) or serial <= (I.ReleasedSerial or 0) then return end
    if status ~= "play" and status ~= "released" then return end
    I.LastSerial = serial
    if status == "released" then
        I.ReleasedSerial, I.Allowed = serial, true
        I.Stop()
        if message ~= "" and notification then notification.AddLegacy(message, NOTIFY_HINT, 8) end
        I.ResumeMenu()
        return
    end
    if serial == I.StoppedSerial or I.Current and I.Current.serial == serial then return end
    I.Allowed = false
    if version == config.WakeVersion then I.WakeUnlocked = true end
    I.Begin(version == config.Version and "initial" or "cadet", version, serial, sendResult)
end)

hook.Add("InitPostEntity", "PPIntroduction.Ready", function()
    local function ready()
        if I.LastSerial or I.ShuttingDown then timer.Remove("PPIntroduction.LocalPlayer") return end
        if not IsValid(LocalPlayer()) then return end
        net.Start("PPIntroduction.Ready")
        net.SendToServer()
    end
    timer.Create("PPIntroduction.LocalPlayer", 2, 10, ready)
    ready()
end)
hook.Add("OnPauseMenuShow", "PPIntroduction.Pause", function()
    if I.IsPauseMenuBlocked() then return false end
end)
hook.Add("OnScreenSizeChanged", "PPIntroduction.Resize", function()
    if not I.Current then return end
    for _, panel in pairs({I.Frame, I.PlayerPanel, I.Overlay}) do
        if IsValid(panel) then panel:SetSize(ScrW(), ScrH()) end
    end
    positionButtons(I.Current)
end)
hook.Add("ShutDown", "PPIntroduction.Stop", function() I.ShuttingDown = true I.Stop() end)

