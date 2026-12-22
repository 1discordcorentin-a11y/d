-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_pause_menu.lua
PP = PP or {}
PP.HUD = PP.HUD or {}

local UI = PP.UI.Modern or PP.UI
local S = UI.Scale
local G = UI.Graphite
local activeMenu, pendingPauseMenu
local nativeMenuRequested = false
local verticalShade = Material("vgui/gradient-d", "smooth")
local palette = UI.Themes.menu
local panelEdge, brandTint, cardFace = palette.line, palette.accent, palette.raised
local controls = UI.Themes.controls
local quietText, navyInk, titleColor = palette.secondary, palette.ink, palette.text
local navBackground = palette.background
local modelAmbient = Color(155, 168, 186)
local modelKey = Color(249, 236, 218)
local modelTop = Color(195, 220, 245)
local modelTeal = Color(89, 185, 185)
local modelBlue = Color(86, 124, 191)
local previewRefreshInterval = 0.25
local menuOpenDuration = 0.28
local menuCloseDuration = 0.20
local initialMenuAssets = {"PreloadMenuAtmosphere", "PreloadPersonalizationIcons", "PreloadDailyRewardMaterials", "PreloadPauseNavigationIcons"}
local pauseMouseIcon = Material("pp_ui/pause/left_mouse.png", "smooth")
local sessionPaper, sessionMuted, sessionAmber = palette.text, palette.secondary, palette.amber
local sessionInk, sessionDanger = palette.ink, palette.danger
local sessionTabActive, sessionTabHovered, sessionTabIdle = palette.hover, palette.raised, palette.surface
local sessionLights = {
    ambient = Color(143, 143, 139), top = Color(216, 215, 209), front = Color(248, 231, 212),
    left = Color(131, 135, 140), right = Color(124, 120, 115),
}
local quad = {{}, {}, {}, {}}
local function usesGraphite(key)
    return key ~= "player_select"
end

hook.Add("InitPostEntity", "PP.HUD.PrepareMenuMaterials", function()
    local index = 0
    timer.Create("PP.HUD.PrepareMenuMaterials", .075, #initialMenuAssets, function()
        index = index + 1
        local prepare = UI[initialMenuAssets[index]]
        if prepare then prepare() end
    end)
end)

function PP.HUD.IsPauseMenuOpen()
    return IsValid(activeMenu) and activeMenu:IsVisible()
end

function PP.HUD.IsPauseCinematicVisible()
    return PP.HUD.IsPauseMenuOpen() and activeMenu.PPGraphiteScene == true
end

function PP.HUD.YieldPauseToShowroom(showroom)
    local pause = activeMenu
    if not IsValid(pause) or not IsValid(showroom) or UI.IsWindowClosing(pause) then return end
    pause.PPShowroom = showroom
    pause.PPPreview:StopDrag()
    pause:SetVisible(false)
    hook.Add("Think", "PP.HUD.ResumePauseShowroom", function()
        if IsValid(pause) and pause == activeMenu and IsValid(pause.PPShowroom) then return end
        hook.Remove("Think", "PP.HUD.ResumePauseShowroom")
        if not IsValid(pause) or pause ~= activeMenu then return end
        pause.PPShowroom = nil
        if PPIntroduction and PPIntroduction.IsPauseMenuBlocked and PPIntroduction.IsPauseMenuBlocked() then
            pause:Remove()
            return
        end
        pause:SetVisible(true)
        pause:MoveToFront()
        pause:RequestFocus()
    end)
end

function PP.HUD.GetPauseMenuLayout(screenW, screenH)
    local scale = math.Clamp(math.min(screenW / 1600, screenH / 1080), UI.Config.MinimumScale, UI.Config.MaximumScale)
    local function px(value) return math.floor(value * scale + .5) end
    local margin = math.max(math.min(px(98), math.floor(screenW * .052)), math.floor((screenW - px(1800)) / 2))
    local header = px(86)
    local compact = screenW < px(1000)
    local footer = screenH - px(compact and 63 or 100)
    local column = compact and screenW - margin * 2 or math.min(px(628), math.floor(screenW * .329))
    local previewH = compact and math.Clamp(math.floor(screenH * .26), px(92), px(215)) or footer - header
    local contentTop = header + px(compact and 12 or 40)
    local previewX = compact and margin or margin + column + px(28)
    local previewY = compact and contentTop or header - px(9)
    return {
        width = screenW, height = screenH, x = margin, y = contentTop, header = header, footer = footer,
        sidebar = column, top = contentTop + (compact and previewH + px(10) or 0), compact = compact,
        previewX = previewX, previewY = previewY, previewH = compact and previewH or screenH - previewY,
        previewW = compact and column or screenW - previewX,
    }
end

local function sessionLayout(w, h)
    local layout = PP.HUD.GetPauseMenuLayout(w, h)
    layout.x = math.min(S(90), math.floor(w * .047))
    layout.compact = w < S(1000)
    layout.header, layout.footer, layout.backX, layout.backY, layout.backW, layout.backH = G.MenuLayout(w, h)
    layout.y = layout.header + S(layout.compact and 11 or 42)
    layout.sidebar = layout.compact and w - layout.x * 2 or math.min(S(668), math.floor(w * .35))
    layout.previewX = layout.compact and layout.x or layout.x + layout.sidebar + S(16)
    layout.previewY = layout.compact and layout.y or layout.header + S(8)
    layout.previewW = layout.compact and layout.sidebar or w - layout.previewX
    if not layout.compact then layout.previewH = layout.footer - layout.previewY end
    layout.top = layout.y + (layout.compact and layout.previewH + S(9) or 0)
    return layout
end

local function closeMenu(after)
    pendingPauseMenu = nil
    if not IsValid(activeMenu) or UI.IsWindowClosing(activeMenu) then return end
    activeMenu.PPWindowClosing = true
    activeMenu.PPPreview:StopDrag()
    UI.SuspendWindowInputs(activeMenu)
    UI.Sound("close")
    if UI.ReducedMotion() then
        activeMenu:Remove()
        if isfunction(after) then after() end
        return
    end
    activeMenu.PPCloseStarted = SysTime()
    activeMenu.PPCloseAlpha = activeMenu:GetAlpha()
    activeMenu.PPAfterClose = after
end

local function unavailable()
    notification.AddLegacy("Ce réglage est indisponible.", NOTIFY_ERROR, 4)
end

local function external(resolve)
    return function()
        local callback = resolve()
        if not isfunction(callback) then unavailable() return end
        callback()
    end
end

local function mountView(resolve)
    return function(parent)
        local callback = resolve()
        if isfunction(callback) then return callback(parent) end
        UI.Empty(parent, "Cet écran est indisponible.")
    end
end

local function styledText(text, size, weight, x, y, color, ax, ay)
    return draw.SimpleText(text, UI.Font(size, weight), x, y, UI.Color(color or "text"),
        ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

local function styledWidth(text, size, weight)
    surface.SetFont(UI.Font(size, weight))
    return surface.GetTextSize(text)
end

local sessionFont = UI.GraphiteFont

local function rect(x, y, w, h, color)
    surface.SetDrawColor(color)
    surface.DrawRect(x, y, w, h)
end

local function diagonal(x, y, w, h, slant)
    quad[1].x, quad[1].y = x, y
    quad[2].x, quad[2].y = x + w, y
    quad[3].x, quad[3].y = x + w - slant, y + h
    quad[4].x, quad[4].y = x - slant, y + h
    draw.NoTexture()
    surface.DrawPoly(quad)
end

local function paintSessionHeading(w, compact)
    if not compact then
        rect(S(3), S(1), S(5), S(17), sessionAmber)
        rect(S(12), S(1), S(5), S(17), sessionAmber)
        draw.SimpleText("E N  P A U S E", UI.Font(16, 600), S(30), 0, sessionMuted)
    end
    draw.SimpleText("Menu principal", sessionFont(compact and 42 or 69), 0, S(compact and 0 or 17), sessionPaper)
    local y = S(compact and 59 or 119)
    draw.SimpleText("N A V I G A T I O N", UI.Font(16, 600), 0, y - S(10), sessionMuted)
    surface.SetDrawColor(palette.line.r, palette.line.g, palette.line.b, 150)
    surface.DrawLine(S(185), y, w - S(19), y)
    surface.DrawLine(w - S(19), y, w - S(14), y - S(5))
end

local function menuIcon(icon, x, y, size, tint)
    if UI.DrawPauseNavigationIcon(icon, x, y, size, tint) then return end
    if icon == "community" and UI.DrawPersonalizationIcon("community", x, y, size, tint) then return end
    UI.DrawIcon(icon == "daily" and "crate" or icon == "returnToGame" and "play" or icon, x, y, size, tint)
end

local function paintSessionCard(p, w, h)
    local entry = p.Entry
    local focus = p.NavPage.Selected == p.NavIndex and p.NavPage.Active
    local danger = entry.kind == "danger"
    p.PPHighlight = UI.Approach(p.PPHighlight or 0, focus and 1 or 0, 24)
    local emphasis = p.PPHighlight
    G.Row(0, 0, w, h, emphasis, danger)

    local ink = emphasis > .5 and sessionInk or danger and sessionDanger or sessionPaper
    local detailInk = emphasis > .5 and sessionInk or sessionMuted
    local middle = h * .5
    local iconSize = math.min(S(37), h - S(12))
    local iconX = S(56) - iconSize * .5
    local iconY = middle - iconSize * .5
    local iconTint = danger and sessionDanger or emphasis > .5 and controls.selected or controls.icon
    menuIcon(entry.icon, iconX, iconY, iconSize, iconTint)
    surface.SetDrawColor(ink.r, ink.g, ink.b, 119)
    surface.DrawLine(S(106), middle - S(18), S(106), middle + S(18))
    local inset = S(133)
    if p.PPGraphiteWidth ~= w then
        p.PPGraphiteWidth = w
        p.PPGraphiteTitle = sessionFont(29)
        surface.SetFont(p.PPGraphiteTitle)
        if surface.GetTextSize(entry.label) > w - inset - S(40) then p.PPGraphiteTitle = sessionFont(23) end
        p.PPGraphiteDetail = UI.Font(17, 510)
        if entry.detail then
            surface.SetFont(p.PPGraphiteDetail)
            if surface.GetTextSize(entry.detail) > w - inset - S(37) then p.PPGraphiteDetail = UI.Font(14, 510) end
        end
    end
    if entry.detail and w >= S(390) and h > S(48) then
        draw.SimpleText(entry.label, p.PPGraphiteTitle, inset, middle - S(10), ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(entry.detail, p.PPGraphiteDetail, inset, middle + S(14), detailInk, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText(entry.label, p.PPGraphiteTitle, inset, middle, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    UI.DrawIcon("glass_next", w - S(42), middle - S(13), S(26), iconTint)
    return true
end

local function paintCard(panel, w, h)
    local card = panel.Entry
    local focus = panel.NavPage.Selected == panel.NavIndex and panel.NavPage.Active
    local danger = card.kind == "danger"
    local color = danger and sessionDanger or focus and navyInk or titleColor
    local detailColor = focus and navyInk or quietText
    local target = focus and 1 or panel:IsHovered() and .52 or 0
    panel.PPHover = UI.ReducedMotion() and target or UI.Approach(panel.PPHover or 0, target, 20)
    G.Row(0, 0, w, h - S(2), panel.PPHover, danger)
    local iconSize = S(28)
    local middle = (h - S(2)) / 2
    local tint = danger and sessionDanger or focus and controls.selected or controls.icon
    menuIcon(card.icon, S(22), middle - iconSize / 2, iconSize, tint)

    local inset, gutter = S(75), S(35)
    local width = math.max(S(42), w - inset - gutter)
    local label = panel.PPActionLabel or card.label
    if panel.PPTextWidth ~= width or panel.PPTextLabel ~= label then
        panel.PPTextWidth, panel.PPTextLabel = width, label
        local title = styledWidth(label, 24, 720) > width and 21 or 24
        panel.PPCardFont = title
        panel.PPTitleLines = UI.Wrap(label, title, width)
        local _, titleHeight = styledWidth("Ag", title, 720)
        panel.PPTitleHeight = titleHeight
        panel.PPDetailLines = UI.Wrap(card.detail or "", 16, width)
        local _, detailHeight = styledWidth("Ag", 16, 500)
        panel.PPDetailHeight = detailHeight
    end
    local titleCount = math.min(#panel.PPTitleLines, 2)
    local detailCount = card.detail and titleCount == 1 and math.min(1, #panel.PPDetailLines) or 0
    local textHeight = titleCount * panel.PPTitleHeight + detailCount * panel.PPDetailHeight
    local y = math.max(S(6), middle - textHeight / 2)
    for i = 1, titleCount do
        styledText(panel.PPTitleLines[i], panel.PPCardFont, 720, inset, y, color)
        y = y + panel.PPTitleHeight
    end
    for i = 1, detailCount do
        styledText(panel.PPDetailLines[i], 16, 500, inset, y, detailColor)
        y = y + panel.PPDetailHeight
    end
    UI.DrawIcon("glass_next", w - S(33) + S(3) * panel.PPHover, middle - S(10), S(20), tint)
end

local function settingAction(body, label, detail, icon, action)
    local button = UI.ActionButton(body, label, detail, icon, action)
    button:Dock(TOP)
    button:SetTall(S(62))
    button:DockMargin(0, 0, S(6), S(8))
    return button
end

local function settingsPage(parent)
    local body = UI.Scroll(parent)
    body:Dock(FILL)
    return body
end

local settingsTabs = {
    {key = "controls", label = "Commandes", icon = "keyboard"},
    {key = "display", label = "Affichage", icon = "options_hud"},
    {key = "colors", label = "Couleurs", icon = "settings_detail_colors"},
    {key = "audio", label = "Audio", icon = "audio"},
    {key = "game", label = "Difficulté", icon = "npc_difficulty"},
    {key = "performance", label = "Performances", icon = "client_performance"},
    {key = "buddies", label = "Accès aux objets", icon = "buddies"},
}

local function drawSettingsIcon(icon, x, y, size, tint)
    if not UI.DrawPauseNavigationIcon(icon, x, y, size, tint) then
        UI.DrawIcon(icon, x, y, size, tint)
    end
end

function UI.PauseSection(body, title, icon)
    local box = UI.FormSection(body)
    box:DockPadding(S(20), S(10), S(20), S(14))
    box:DockMargin(0, 0, S(7), S(13))
    box.PPExtraHeight = S(10) + S(14)
    box.Paint = function(_, w, h)
        UI.Surface(0, 0, w, h, "line", 110)
        UI.Surface(1, 1, w - 2, h - 2, "background")
    end
    local heading = UI.Canvas(box)
    heading:Dock(TOP)
    heading:SetTall(S(47))
    heading:DockMargin(0, 0, 0, S(12))
    heading.Paint = function(_, w, h)
        if icon then drawSettingsIcon(icon, 0, S(8), S(23), controls.settings) end
        draw.SimpleText(title, sessionFont(29), icon and S(36) or 0, S(20), sessionPaper,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        UI.Divider(0, h - 2, w, 130)
    end
    return box
end

local function paintSettingsTab(p, w, h, label, active, icon)
    local focus = active and 1 or p:IsHovered() and 0.4 or 0
    p.TabEmphasis = UI.ReducedMotion() and focus or UI.Approach(p.TabEmphasis or 0, focus, 18)
    G.Row(0, 0, w, h, p.TabEmphasis)
    local color = active and sessionInk or sessionPaper
    local labelWidth = styledWidth(label, 18, 660)
    local showIcon = icon and w >= labelWidth + S(54)
    if showIcon then drawSettingsIcon(icon, S(13), (h - S(20)) * .5, S(20), active and controls.selected or controls.settings) end
    local size = w < labelWidth + S(14) and 15 or 18
    if not showIcon and styledWidth(label, size, 660) > w - S(10) then
        if p.PPTabHint ~= label then p:SetTooltip(label) p.PPTabHint = label end
        if icon and w >= S(28) then
            drawSettingsIcon(icon, (w - S(20)) * .5, (h - S(20)) * .5, S(20), active and controls.selected or controls.settings)
            return true
        end
    end
    styledText(label, size, 660, showIcon and S(44) or w * .5, h * .5, color,
        showIcon and TEXT_ALIGN_LEFT or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return true
end

function UI.PauseTabs(parent, entries)
    local tabs = UI.Tabs(parent, entries)
    for i, button in ipairs(tabs.PPButtons) do
        local entry = entries[i]
        button.Paint = function(p, w, h)
            return paintSettingsTab(p, w, h, entry.label, tabs.PPSelected == (entry.id or i), entry.icon)
        end
    end
    return tabs
end

local function createSettingsTabs(parent, active, go)
    local tabs = UI.Canvas(parent)
    local buttons = {}
    for _, entry in ipairs(settingsTabs) do
        local button = UI.Button(tabs, "", function() go(entry.key) end)
        buttons[#buttons + 1] = button
        button.Paint = function(p, w, h)
            return paintSettingsTab(p, w, h, entry.label, active == entry.key, entry.icon)
        end
    end
    tabs.PerformLayout = function(_, w, h)
        local gap = S(8)
        local width = math.floor((w - gap * (#buttons - 1)) / #buttons)
        for i, button in ipairs(buttons) do
            button:SetPos((i - 1) * (width + gap), 0)
            button:SetSize(width, h)
        end
    end
    return tabs
end

local function mountDisplay(parent)
    local body = settingsPage(parent)
    local motion = UI.CheckRow(UI.PauseSection(body, "Transitions", "options_hud"), "Réduire les animations des menus",
        function(value) RunConsoleCommand("pp_ui_reduce_motion", value and "1" or "0") end)
    motion:SetChecked(UI.ReducedMotion())
	local sensitivity = GetConVar("pp_tablet_sensitivity")
	if sensitivity then
		local section = UI.PauseSection(body, "Tablette interactive", "options_hud")
		local slider = UI.Range(section, "Sensibilité du curseur (%)", 20, 300, sensitivity:GetInt(), {decimals = 0})
		slider.OnValueChanged = function(_, value)
			RunConsoleCommand("pp_tablet_sensitivity", tostring(value))
		end
	end
    UI.OpenHUDSettings(UI.PauseSection(body, "Taille et position", "options_hud"), true)

    local visibility = UI.PauseSection(body, "Visibilité", "options_hud")
    local getOptions = PPChar and PPChar.HUDVisibilityControls
    local rows = {}
    for _, option in ipairs(getOptions and getOptions() or {}) do
        local row = UI.CheckRow(visibility, option.label, option.write)
        row:SetChecked(option.read())
        rows[#rows + 1] = {panel = row, read = option.read}
    end
    local function refresh()
        for _, entry in ipairs(rows) do entry.panel:SetChecked(entry.read()) end
    end
    hook.Add("PPChar.HUDMasterChanged", visibility, refresh)
    hook.Add("PPChar.HUDOptionChanged", visibility, refresh)
    return body
end

local pauseVolumes = {
    {"Effets sonores de la radio", "pp_radio_effects_volume"},
    {"Musique de la boîte de nuit", "zld_cl_musicvolume"},
    {"Volume des tirs", "arc9_shot_volume"},
    {"Volume général des véhicules LVS", "pp_lvs_volume"},
    {"Alertes vocales des véhicules", "pp_collision_voice_volume"},
}

local function mountAudio(parent)
    local body = settingsPage(parent)
    local sounds = UI.PauseSection(body, "Volumes", "audio")
    for _, setting in ipairs(pauseVolumes) do
        local volume = GetConVar(setting[2])
        if volume then UI.VolumeControl(sounds, setting[1], volume) end
    end
    local board = AdminSoundboard
    if board and board.BuildAudioSettings then
        local serverSounds = UI.PauseSection(body, "Sons du serveur", "audio")
        board:BuildAudioSettings(serverSounds)
        if board.CanManageLibrary and board:CanManageLibrary() then
            settingAction(serverSounds, "Bibliothèque audio", "Gérer les sons du serveur", "settings_detail_library",
                function() parent.PPOpenPage("soundboard") end)
        end
    end
    return body
end

local function mountDifficulty(parent)
    local body = settingsPage(parent)
    if PPNPCDifficulty and PPNPCDifficulty.OpenMenu then
        PPNPCDifficulty.OpenMenu(UI.PauseSection(body, "Difficulté des PNJ", "npc_difficulty"), true)
    end
    return body
end

local function makeEntries(cfg, frame, showPage)
    local function go(key) return function() showPage(key) end end
    return {
        session = {
            title = "Menu principal",
            entries = {
                {label = "Reprendre la partie", icon = "returnToGame", kind = "primary",
                    action = function() closeMenu() end},
                {label = "Personnages", detail = "Choisir ou personnaliser votre personnage",
                    icon = "identity", target = "player_select", action = go("player_select")},
                {label = "Compétences", detail = "Débloquer et équiper une compétence", icon = "skills",
                    target = "skills", action = go("skills")},
                {label = "Collection Workshop", detail = "Contenus requis par le serveur", icon = "workshop",
                    action = function()
                        gui.OpenURL(tostring(cfg.WorkshopURL or "https://steamcommunity.com/sharedfiles/filedetails/?id=3415691369"))
                    end},
                {label = "Récompenses quotidiennes", detail = "Consulter les cadeaux et les rattrapages", icon = "daily",
                    target = "daily", action = go("daily")},
                {label = "Communauté", detail = "Discord et liaison du compte", icon = "community",
                    target = "community", action = go("community")},
                {label = "Paramètres", detail = "Commandes, affichage, audio et jeu", icon = "options",
                    target = "options", action = go("options")},
                {label = "Aide", detail = "Avertissements et assistance staff", icon = "support_ticket",
                    target = "help", action = go("help")},
                {label = "Se déconnecter", detail = "Quitter la session actuelle", icon = "disconnect", kind = "danger",
                    action = function()
                        if IsValid(frame.DisconnectConfirmation) then return end
                        frame.DisconnectConfirmation = UI.ConfirmOverlay(frame, "Quitter le serveur ?",
                            "Votre session de jeu va être fermée.", "Se déconnecter",
                            function() RunConsoleCommand("disconnect") end)
                        if UI.StylePausePanel then UI.StylePausePanel(frame.DisconnectConfirmation) end
                    end},
            },
        },
        skills = {
            title = "Compétences", previous = "session", full = true, smoothScene = true, navigationHelp = true,
            mount = mountView(function() return PP.PassiveSkills and PP.PassiveSkills.OpenMenu end),
        },
        daily = {
            title = "Récompenses quotidiennes", previous = "session", full = true, smoothScene = true,
            mount = mountView(function() return UI.MountDailyRewards end),
        },
        options = {
            title = "Paramètres", previous = "session",
            entries = {
                {label = "Commandes", detail = "Touches du serveur et ordres d’escouade", icon = "keyboard",
                    target = "controls", action = go("controls")},
                {label = "Affichage des HUD", detail = "Visibilité, position et tablette", icon = "options_hud",
                    target = "display", action = go("display")},
				{label = "Couleurs", detail = "Personnaliser chaque interface", icon = "settings_detail_colors",
					target = "colors", action = go("colors")},
                {label = "Audio", detail = "Radio, musique et sons du serveur", icon = "audio",
                    target = "audio", action = go("audio")},
                {label = "Difficulté", detail = "Choisir la difficulté des PNJ", icon = "npc_difficulty",
                    target = "game", action = go("game")},
                {label = "Performances client", detail = "Ajuster les réglages graphiques et le rendu", icon = "client_performance",
                    target = "performance", action = go("performance")},
                {label = "Accès aux objets", detail = "Choisir qui peut utiliser ou manipuler vos objets", icon = "buddies",
                    target = "buddies", action = go("buddies")},
                {label = "Menu Garry’s Mod", detail = "Réglages et menu du jeu", icon = "gmod_menu",
                    action = function()
                        closeMenu(function() nativeMenuRequested = true gui.ActivateGameUI() end)
                    end},
            },
        },
        controls = {
            title = "Commandes", previous = "options", settings = true,
            mount = mountView(function() return PPChar and PPChar.OpenAllControlSettings end),
        },
		colors = {title = "Couleurs", previous = "options", settings = true, mount = function(parent)
			local body = settingsPage(parent)
			UI.Themes.Editor(UI.PauseSection(body, "Couleurs du thème", "settings_detail_colors"), "menu")
			return body
		end},
        display = {title = "Affichage des HUD", previous = "options", settings = true, mount = mountDisplay},
        audio = {title = "Audio", previous = "options", settings = true, mount = mountAudio},
        game = {title = "Difficulté", previous = "options", settings = true, mount = mountDifficulty},
        performance = {
            title = "Performances client", previous = "options", settings = true,
            mount = mountView(function() return IFB_FR and IFB_FR.BuildPerformancePanel end),
        },
        buddies = {
            title = "Accès aux objets", previous = "options", settings = true,
            mount = mountView(function() return gProtect and gProtect.BuildBuddiesPanel end),
        },
        soundboard = {
            title = "Bibliothèque audio", previous = "audio",
            mount = mountView(function()
                local board = AdminSoundboard
                if board and board.BuildPausePanel then return function(parent) return board:BuildPausePanel(parent) end end
            end),
        },
        help = {
            title = "Aide", previous = "session",
            entries = {
                {label = "Avertissements staff", detail = "Consulter vos avertissements", icon = "warnings",
                    target = "staff_warnings", action = go("staff_warnings")},
                {label = "Assistance staff", detail = "Créer un ticket ou consulter le staff connecté", icon = "support_ticket",
                    target = "staff_support", action = go("staff_support")},
            },
        },
        staff_support = {
            title = "Assistance staff", previous = "help",
            mount = mountView(function() return PP.HUD.OpenSupportMenu end),
        },
        staff_warnings = {
            title = "Avertissements staff", previous = "help", full = true,
            mount = mountView(function() return PPWarnings and PPWarnings.MountMenu end),
        },
        player_select = {
            title = "Personnages", previous = "session", full = true, fullBleed = true,
            mount = mountView(function() return UI.MountCharacters end),
        },
        community = {
            title = "Communauté", previous = "session",
            entries = {
                {label = "Discord", detail = "Communauté Projet Patate", icon = "discord", action = function()
                    gui.OpenURL(tostring(cfg.DiscordURL or "https://discord.gg/hC2bS8VWtB"))
                end},
                {label = "Lier mon compte Discord", detail = "Valider le code personnel reçu du bot", icon = "discord_link",
                    visible = function() return PPDiscordLink and PPDiscordLink.CanLink and PPDiscordLink.CanLink() end,
                    action = external(function() return PPDiscordLink and PPDiscordLink.OpenMenu end)},
                {label = "Délier mon compte Discord", detail = "Arrêter la synchronisation avec Discord", icon = "discord_link", kind = "danger",
                    visible = function() return PPDiscordLink and PPDiscordLink.CanUnlink and PPDiscordLink.CanUnlink() end,
                    action = function()
                        if IsValid(frame.UnlinkConfirmation) then return end
                        local unlink = PPDiscordLink and PPDiscordLink.PrepareUnlink and PPDiscordLink.PrepareUnlink()
                        if not isfunction(unlink) then unavailable() return end
                        frame.UnlinkConfirmation = UI.ConfirmOverlay(frame, "Délier votre compte Discord ?",
                            "La synchronisation s’arrêtera et les rôles attribués par la liaison seront retirés. Votre VIP actuel et votre progression seront conservés.",
                            "Délier le compte", unlink)
                        if UI.StylePausePanel then UI.StylePausePanel(frame.UnlinkConfirmation) end
                    end},
            },
        },
    }
end

local function cameraFor(preview)
    local model = preview:GetEntity()
    if not IsValid(model) then return end
    local mins, maxs = model:GetModelRenderBounds()
    local scale = model:GetModelScale()
    local span = (maxs - mins) * scale
    local center = (mins + maxs) * (scale * .5)
    local fullBody = preview.IsCanine or span.z < math.max(span.x, span.y) * .8
    local aimHeight = preview.Compact and .72 or preview.Graphite and .81 or .79
    local look = Vector(0, 0, fullBody and center.z or (mins.z * scale + span.z * aimHeight))
    local aspect = preview:GetWide() / math.max(1, preview:GetTall())
    local distanceFactor = fullBody and 1.65 or preview.Compact and .95 or preview.Graphite and .70 or .66
    local distance = math.max(18, span.z * math.max(1, aspect) * distanceFactor)
    if fullBody then distance = math.max(distance, math.max(span.x, span.y) * 1.7) end
    preview:SetLookAt(look)
    preview:SetCamPos(look + Vector(distance, 0, span.z * (fullBody and .05 or .012)))
end

local function copyUniform(preview, ent, player)
    local uniform = PPChar and PPChar.Uniform
    if not uniform or not uniform.Snapshot or not uniform.ApplySnapshot then return end
    local snapshot = uniform.Snapshot(player)
    local previous = preview.Uniform
    if not previous or previous.look ~= snapshot.look then
        uniform.ApplySnapshot(ent, snapshot)
        preview.Uniform = snapshot
    end
end

local function copyMaterials(preview, ent, player)
    local material = player:GetMaterial() or ""
    if preview.AppliedMaterial ~= material then
        ent:SetMaterial(material)
        preview.AppliedMaterial = material
    end
    if preview.MaterialCount == 0 then preview.MaterialCount = math.min(#player:GetMaterials(), 32) end
    local applied = preview.AppliedSubMaterials
    for slot = 0, preview.MaterialCount - 1 do
        local value = player:GetSubMaterial(slot) or ""
        if (applied[slot] or "") ~= value then
            ent:SetSubMaterial(slot, value ~= "" and value or nil)
            applied[slot] = value ~= "" and value or nil
        end
    end
end

local function createPreview(parent)
    local preview = UI.Create("DModelPanel", parent)
    preview.Yaw = -23
    preview:SetFOV(40)
    preview:SetAmbientLight(modelAmbient)
    preview:SetDirectionalLight(BOX_TOP, modelTop)
    preview:SetDirectionalLight(BOX_FRONT, modelKey)
    preview:SetDirectionalLight(BOX_LEFT, modelTeal)
    preview:SetDirectionalLight(BOX_RIGHT, modelBlue)
    preview:SetKeyboardInputEnabled(false)
    UI.BindHorizontalDrag(preview, function(p, offset)
        p.Yaw = math.NormalizeAngle(p.Yaw + offset * .45)
    end, function(p) return IsValid(p:GetEntity()) end)
    preview.LayoutEntity = function(p, ent)
        if p.LastYaw ~= p.Yaw then
            ent:SetAngles(Angle(0, p.Yaw, 0))
            p.LastYaw = p.Yaw
        end
        if p.HasIdle then p:RunAnimation() end
    end
    UI.ZoomablePortrait(preview)
    UI.PreviewMask(preview)
    return preview
end

local function loadPreviewModel(preview, player, path)
	local ent = UI.SetPortraitModel(preview, path)
    preview.Path, preview.Uniform, preview.LastYaw = path, nil, nil
    if not IsValid(ent) then return end
	preview.ResolvedPath = ent:GetModel()
    preview.BodyGroups = player:GetBodyGroups()
    preview.MaterialCount = math.min(#player:GetMaterials(), 32)
    preview.AppliedMaterial, preview.AppliedSubMaterials = "", {}
    preview.PlayerColor = player:GetPlayerColor()
    ent.GetPlayerColor = function() return preview.PlayerColor end
    local idle = ent:LookupSequence("idle_all_01")
    if idle < 0 then idle = ent:LookupSequence("idle") end
    if idle < 0 then idle = ent:SelectWeightedSequence(ACT_IDLE) end
    preview.HasIdle = idle >= 0
    if preview.HasIdle then ent:ResetSequence(idle) end
    return ent
end

local function syncPreview(preview)
    preview.Synced = true
    local player = LocalPlayer()
    local info = IsValid(player) and PPChar and PPChar.GetPlayerCharacterInfo and PPChar.GetPlayerCharacterInfo(player)
    local identity = info and ((tonumber(info.id) or 0) > 0 or info.is_temp == true)
    local path = identity and player:GetModel()
    if not path or path == "" then
        preview:StopDrag()
        preview.Name, preview.Detail = nil, nil
        preview:SetVisible(false)
        return
    end

    local ent = preview:GetEntity()
    local newModel = preview.Path ~= path or not IsValid(ent) or ent:GetModel() ~= preview.ResolvedPath
    if newModel then ent = loadPreviewModel(preview, player, path) end
    preview:SetVisible(IsValid(ent))
    if not IsValid(ent) then
        preview.Name, preview.Detail = nil, nil
        return
    end

    local name = info.display_name or ""
    preview.Name = name ~= "" and name or player:Nick()
    local specialization = info.specialization_name or ""
    preview.Detail = specialization ~= "" and specialization or info.branch_name
    local scale = player:GetModelScale()
    local updateCamera = newModel or ent:GetModelScale() ~= scale or preview.IsCanine ~= info.is_k9
    preview.IsCanine = info.is_k9
    if updateCamera then ent:SetModelScale(scale, 0) end
    if ent:GetSkin() ~= player:GetSkin() then ent:SetSkin(player:GetSkin()) end
    for _, group in ipairs(preview.BodyGroups) do
        local value = player:GetBodygroup(group.id)
        if ent:GetBodygroup(group.id) ~= value then ent:SetBodygroup(group.id, value) end
    end
    preview.PlayerColor = player:GetPlayerColor()
    preview:SetColor(ColorAlpha(player:GetColor(), 255))
    copyUniform(preview, ent, player)
    copyMaterials(preview, ent, player)
    if updateCamera then cameraFor(preview) end
end

local function paintPortrait(_, w, h)
    local x, y = w * .51, h * .39
    local radius = math.min(w, h) * .46
    surface.DrawCircle(x, y, radius, palette.blue.r, palette.blue.g, palette.blue.b, 19)
    surface.DrawCircle(x, y, radius * .86, palette.blue.r, palette.blue.g, palette.blue.b, 11)
end

local function paintPortraitLabel(p, w, h)
    local preview = p.Preview
    local compact = p.Compact
    if not preview.Synced then return end
    if not preview.Name then
        UI.Text("Aucun personnage actif", "caption", w * .5, h * .5, "secondary", TEXT_ALIGN_CENTER)
        return
    end
    local margin = p.LabelInset
    local stripW = math.min(w, S(compact and 330 or 530)) - margin
    local role = compact and 22 or 34
    local title = preview.Name
    if p.Name ~= title or p.WrapW ~= stripW then
        p.Name, p.WrapW = title, stripW
        p.Title = UI.Wrap(title, role, stripW)
    end
    local lineCount = math.min(compact and 1 or 2, #p.Title)
    local detail = not compact and preview.Detail and preview.Detail ~= ""
    local labelY = p.LabelBottom - S(20) - lineCount * S(role + 1) - (detail and S(23) or 0)
    local endX = w - margin
    surface.SetDrawColor(palette.accent.r, palette.accent.g, palette.accent.b, 180)
    surface.DrawLine(endX - S(29), labelY - S(7), endX, labelY - S(7))
    styledText("PERSONNAGE ACTIF", 16, 710, endX, labelY, brandTint, TEXT_ALIGN_RIGHT)
    local nameY = labelY + S(20)
    for i = 1, lineCount do
        styledText(p.Title[i], role, 750, endX, nameY, titleColor, TEXT_ALIGN_RIGHT)
        nameY = nameY + S(role + 1)
    end
    if detail then
        styledText(preview.Detail, 17, 510, endX, nameY, quietText, TEXT_ALIGN_RIGHT)
    end
end

local function paintSessionPortrait(p, w, h)
    local preview = p.Preview
    if not preview.Name or not preview:IsVisible() then return end
    local inset = S(p.Compact and 14 or 47)
    local right = w - inset
    local bottom = h - S(p.Compact and 12 or 32)
    local width = math.min(S(630), w - 2 * inset)
    local name = preview.Name
    if p.PPName ~= name or p.PPNameWidth ~= width then
        p.PPName, p.PPNameWidth = name, width
        local role = p.Compact and 22 or 33
        surface.SetFont(sessionFont(role))
        if surface.GetTextSize(name) > width then role = p.Compact and 18 or 25 end
        p.PPNameRole = role
        p.PPNameLines = UI.Wrap(name, role, width)
    end
    local lines = p.PPNameLines
    local count = math.min(#lines, 2)
    local lineHeight = S(p.PPNameRole - 1)
    local detail = not p.Compact and preview.Detail and preview.Detail ~= ""
    local y = bottom - lineHeight * count - (detail and S(24) or 0)
    draw.SimpleText("PERSONNAGE ACTIF", UI.Font(16, 600), right - S(16), y - S(21), sessionMuted, TEXT_ALIGN_RIGHT)
    surface.SetDrawColor(sessionAmber)
    diagonal(right - S(5), y - S(20), S(5), S(15), S(6))
    for i = 1, count do
        draw.SimpleText(lines[i], sessionFont(p.PPNameRole), right, y, sessionPaper, TEXT_ALIGN_RIGHT)
        y = y + lineHeight
    end
    if detail then
        draw.SimpleText(preview.Detail, UI.Font(18, 530), right, y + S(4), sessionMuted, TEXT_ALIGN_RIGHT)
        surface.SetDrawColor(palette.amber.r, palette.amber.g, palette.amber.b, 139)
        surface.DrawLine(right - S(265), y + S(13), right - S(130), y + S(13))
    end
end

local function paintLeftMouse(x, y)
    if not pauseMouseIcon:IsError() then
        surface.SetMaterial(pauseMouseIcon)
        surface.SetDrawColor(palette.white.r, palette.white.g, palette.white.b, 255)
        surface.DrawTexturedRect(x - S(5), y - S(2), S(32), S(32))
        return
    end
    UI.DrawPointer(x + S(4), y, "hand", S(25))
end

local function paintSessionChrome(layout, preview, w, h, page, root, hovered)
    local compact = layout.compact
    local footer = layout.footer
    local location = root and "M E N U   /   P A U S E" or "MENU  /  " .. page.title
    G.MenuHeader(w, layout.header, location)
    G.MenuFooter(w, h, footer)

    local y = layout.backY + layout.backH * .5
    local x = G.PaintMenuBack(layout.backX, y, hovered and G.Amber or sessionPaper)
    if not page.mount or page.navigationHelp then G.PaintMenuNavigation(x, y, compact) end
    if not page.mount and not compact and preview:IsVisible() then
        local labelFont = UI.Font(17, 570)
        local caption = "Maintenez et glissez pour tourner"
        local right = w - S(57)
        surface.SetFont(labelFont)
        paintLeftMouse(right - surface.GetTextSize(caption) - S(44), y - S(13))
        draw.SimpleText(caption, labelFont, right, y, sessionPaper, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

local function keycap(text, x, y)
    local width = math.max(S(37), styledWidth(text, 15, 700) + S(20))
    local height = S(34)
    draw.RoundedBox(S(7), x, y - height / 2, width, height, panelEdge)
    draw.RoundedBox(S(6), x + 1, y - height / 2 + 1, width - 2, height - 2, cardFace)
    styledText(text, 15, 700, x + width / 2, y, titleColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return x + width
end

function PP.HUD.OpenPauseMenu()
    if PPIntroduction and PPIntroduction.IsPauseMenuBlocked and PPIntroduction.IsPauseMenuBlocked() then return false end
    if IsValid(activeMenu) then closeMenu() return end

    gui.HideGameUI()
    local cfg = PP.HUD.Config.PauseMenu or {}
    local frame = UI.Create("DFrame")
    activeMenu = frame
    frame:SetPos(0, 0)
    frame:SetTitle("")
    frame:SetDraggable(false)
    frame:SetSizable(false)
    frame:ShowCloseButton(false)
    frame:SetDeleteOnClose(true)
    frame.PPWindowOptions = {animate = false}

    local backdrop = UI.Canvas(frame)
    local preview = createPreview(backdrop)
    preview:SetVisible(false)
    frame.PPPreview, backdrop.Preview = preview, preview
    local viewport = UI.Canvas(frame)
    viewport:SetZPos(1)
    local chrome = UI.Canvas(frame)
    chrome:SetZPos(2)
    chrome:SetMouseInputEnabled(false)
    chrome:SetKeyboardInputEnabled(false)
    local footerBack = UI.Button(frame, "Retour", function()
        if not UI.IsWindowClosing(frame) and not IsValid(frame.DisconnectConfirmation)
            and not IsValid(frame.UnlinkConfirmation) then frame:PPEscapeNavigate() end
    end)
    footerBack:SetZPos(3)
    footerBack:SetKeyboardInputEnabled(false)
    footerBack.Paint = function() return true end

    local panel, transition, previous, sceneTransition
    local routeState = {}
    local pageKey = "session"
    frame.PPGraphiteScene = true
    local layout
    local entered = SysTime()
    local nextPreview = entered
    local showPage
    local function openPage(key)
        if key == "daily" and UI.OpenPreparedDailyRewards then
            local origin = panel
            return UI.OpenPreparedDailyRewards(origin or frame, function()
                if IsValid(frame) and activeMenu == frame and panel == origin
                    and not UI.IsWindowClosing(frame) then showPage("daily", true) end
            end)
        end
        showPage(key == "player" and "help" or key, true)
    end
    local pages = makeEntries(cfg, frame, openPage)
    frame.PPSelectPage = function(key)
        if not pages[key] or not frame:IsVisible() or UI.IsWindowClosing(frame) then return false end
        openPage(key)
        return pageKey == key
    end

    backdrop.Paint = function(p, w, h)
        if not usesGraphite(pageKey) then paintPortrait(p, w, h) end
    end
    backdrop.PaintOver = function(p, w, h)
        if usesGraphite(pageKey) then
            paintSessionPortrait(p, w, h)
        else
            paintPortraitLabel(p, w, h)
        end
    end

    frame.OnRemove = function()
        if IsValid(preview) then preview:StopDrag() end
        if activeMenu == frame then activeMenu = nil end
    end

    frame.Paint = function(p, w, h)
        p.PPBackdropPainted = true
        local dimmed = sceneTransition and sceneTransition.dim or usesGraphite(pageKey) and pages[pageKey].mount ~= nil
        G.Backdrop(w, h, dimmed)
    end

    chrome.Paint = function(_, w, h)
        if usesGraphite(pageKey) then
            paintSessionChrome(layout, preview, w, h, pages[pageKey], pageKey == "session", footerBack:IsHovered())
            return
        end
        surface.SetDrawColor(navBackground)
        surface.DrawRect(0, 0, w, layout.header)
        surface.SetDrawColor(palette.background.r, palette.background.g, palette.background.b, layout.compact and 232 or 97)
        surface.DrawRect(0, layout.footer, w, h - layout.footer)
        surface.SetMaterial(verticalShade)
        surface.SetDrawColor(palette.surface.r, palette.surface.g, palette.surface.b, 173)
        surface.DrawTexturedRect(0, layout.footer, w, h - layout.footer)
        UI.Divider(0, layout.header, w, 110)
        UI.Divider(layout.x, layout.footer, w - layout.x * 2, 112)
        local titleX, titleY = layout.x, layout.header / 2
        if UI.HUDTheme then
            local size = math.min(S(layout.compact and 50 or 72), layout.header - S(10))
            UI.HUDTheme.DrawLogo(layout.x, titleY - size / 2, size, 255, "pause")
            titleX = titleX + size + S(13)
        end
        local serverName = string.upper(PP.HUD.Config.ServerName or "Projet Patate")
        local brandSize = layout.compact and 23 or 33
        styledText(serverName, brandSize, 760, titleX, titleY, titleColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if not layout.compact then
            styledText(pages[pageKey].title, 15, 720, w * .5, titleY, quietText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if frame.PPBalance then
            local balanceX = w - layout.x
            local iconSize = S(23)
            local balanceW = styledWidth(frame.PPBalance, 22, 740)
            local boostX = balanceX - balanceW - S(layout.compact and 9 or 42)
            if UI.HUD and UI.HUD.SalaryBoosts then
                UI.HUD.SalaryBoosts(boostX, titleY, w * .5 + S(135), sessionAmber)
            end
            if not layout.compact then
                G.CreditsIcon(balanceX - balanceW - S(34), titleY, iconSize)
            end
            styledText(frame.PPBalance, 22, 740, balanceX, titleY, "amber", TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        local keyY = layout.footer + S(layout.compact and 30 or 37)
        local x = keycap("ÉCHAP", layout.x, keyY) + S(12)
        styledText("Retour", 17, 500, x, keyY, quietText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if pages[pageKey].mount then return end
        x = keycap("↑ ↓", x + S(76), keyY) + S(12)
        if not layout.compact then
            styledText("Naviguer", 17, 500, x, keyY, quietText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + S(106)
        end
        x = keycap("ENTRÉE", x, keyY) + S(12)
        if not layout.compact then
            styledText("Sélectionner", 17, 500, x, keyY, quietText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if preview:IsVisible() then
                styledText("Maintenez et glissez pour tourner", 17, 500, w - layout.x, keyY,
                    quietText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            UI.Divider(layout.x, h - S(23), w - layout.x * 2, 87)
        end
    end

    local transitionMask = UI.Canvas(frame)
    transitionMask:SetZPos(50)
    transitionMask:SetMouseInputEnabled(false)
    transitionMask:SetKeyboardInputEnabled(false)
    transitionMask.Paint = function(_, w, h)
        local alpha = frame.PPShadeAlpha or 255
        if alpha <= 0 then return end
        surface.SetDrawColor(palette.background.r, palette.background.g, palette.background.b, alpha)
        surface.DrawRect(0, 0, w, h)
    end

    local function placeViewport()
        local page = pages[pageKey]
        local embedded = page.mount ~= nil
        if page.fullBleed then
            viewport:SetPos(0, 0)
            viewport:SetSize(layout.width, layout.height)
            backdrop:SetVisible(false)
            chrome:SetVisible(false)
            footerBack:SetVisible(false)
            preview:StopDrag()
            return
        end
        chrome:SetVisible(true)
        footerBack:SetVisible(usesGraphite(pageKey))
        if usesGraphite(pageKey) then
            footerBack:SetPos(layout.backX, layout.backY)
            footerBack:SetSize(layout.backW, layout.backH)
        end
        local top = embedded and layout.header + S(14) or layout.top
        local width = embedded and layout.width - layout.x * 2 or layout.sidebar
        viewport:SetPos(layout.x, top)
        local bottomInset = pageKey == "session" and not layout.compact and 43 or 13
        viewport:SetSize(width, math.max(1, layout.footer - top - S(bottomInset)))
        backdrop:SetVisible(not embedded)
        if not sceneTransition then backdrop:SetAlpha(255) end
        preview:SetMouseInputEnabled(not embedded)
        if embedded then preview:StopDrag() end
    end

    local function placePage(page)
        local w, h = viewport:GetSize()
        page:SetSize(w, h)
        if page.PPContent then
            local contentW = page.FullContent and w or math.min(w, S(1040))
            local height = page.FullBleed and 0 or S(116)
            if IsValid(page.PPSettingsTabs) then
                page.PPSettingsTabs:SetPos(0, height)
                page.PPSettingsTabs:SetSize(contentW, S(45))
                height = height + S(60)
            end
            page.PPContent:SetPos(0, height)
            page.PPContent:SetSize(contentW, math.max(1, h - height))
            return
        end
        local scroller = page.PPScroll
        local root = not page.ParentKey
        local headerH = S(root and (layout.compact and 76 or 155) or 109)
        scroller:SetPos(0, headerH)
        scroller:SetSize(w, math.max(1, h - headerH))
        local gap = S(root and 7 or 9)
        local rows = math.max(1, math.min(9, #page.Cards))
        local cardH = math.max(S(53), math.min(S(73), math.floor((h - headerH - gap * (rows - 1)) / rows)))
        local y = 0
        local usable = w - (root and S(2) or S(9))
        for _, card in ipairs(page.Cards) do
            card.PPTextWidth = nil
            card.PPGraphiteWidth = nil
            card:SetPos(0, y)
            card:SetSize(usable, cardH)
            y = y + cardH + gap
        end
        scroller:InvalidateLayout()
    end

    local function selectCard(page, index, scroll)
        page.Selected = index
        local card = page.Cards[index]
        if scroll and IsValid(card) then page.PPScroll:ScrollToChild(card) end
    end

    local function createPage(key)
        local config = pages[key]
        local page = UI.Canvas(viewport)
        page.Cards = {}
        page.ParentKey = config.previous
        page.FullContent = config.full
        page.FullBleed = config.fullBleed
        local graphite = usesGraphite(key)
        page.Active = true
        page.Paint = function(_, w)
            if page.FullBleed then return end
            if key == "session" then paintSessionHeading(w, layout.compact) return end
            if graphite then
                draw.SimpleText(config.title, sessionFont(layout.compact and 37 or 56), 0, S(43), sessionPaper)
                surface.SetDrawColor(palette.line.r, palette.line.g, palette.line.b, 125)
                surface.DrawLine(0, S(101), w - S(9), S(101))
                return
            end
            local rootWide = not page.ParentKey and not layout.compact
            local titleY = page.ParentKey and S(47) or rootWide and S(21) or 0
            local titleRole = rootWide and 72 or 48
            if styledWidth(config.title, titleRole, 790) > w - S(10) then titleRole = 38 end
            if rootWide then styledText("EN PAUSE", 16, 700, 0, 0, brandTint) end
            styledText(config.title, titleRole, 790, 0, titleY, titleColor)
            local dividerY = S(page.ParentKey and 101 or layout.compact and 68 or 113)
            if rootWide then
                local label = "NAVIGATION"
                styledText(label, 15, 700, 0, dividerY - S(6), quietText)
                local indent = styledWidth(label, 15, 700) + S(14)
                UI.Divider(indent, dividerY + S(2), w - indent - S(9), 130)
            else
                UI.Divider(0, dividerY, w - S(9), 130)
            end
        end
        if page.ParentKey and not page.FullBleed then
            local back = UI.Button(page, "", function() openPage(page.ParentKey) end)
            back:SetKeyboardInputEnabled(false)
            back:SetPos(0, 0)
            back:SetSize(S(132), S(38))
            page.PPBackButton = back
            back.Paint = function(p, w, h)
                local hovered = p:IsHovered()
                G.Row(0, 0, w, h, hovered and .55 or .07)
                local color = graphite and (hovered and sessionInk or sessionPaper) or (hovered and navyInk or titleColor)
                local middle = math.floor(h / 2)
                UI.DrawIcon("back", S(12), middle - S(10), S(20), hovered and controls.selected or controls.icon)
                styledText("Retour", 21, 690, S(42), h / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                return true
            end
        end
        if config.mount then
            if config.settings then page.PPSettingsTabs = createSettingsTabs(page, key, openPage) end
            local host = UI.Canvas(page)
            host.PPOpenPage = openPage
            host.PPFocus = function() frame:RequestFocus() end
            if key == "performance" then host.PPClose = function() openPage(config.previous) end end
            if page.FullBleed then
                host.PPBack = function() openPage(page.ParentKey) end
                host.PPCloseCharacterMenu = closeMenu
            end
            page.PPContent = host
            placePage(page)
            page.PPEmbeddedView = config.mount(host)
            if graphite and (config.settings or key == "soundboard") then
                -- Palette alone does not theme native controls and detached Derma dropdowns.
                G.StylePanel(host)
            elseif graphite and UI.StylePausePanel then
                UI.StylePausePanel(host)
            end
            return page
        end
        page.PPScroll = UI.Scroll(page)
        for _, entry in ipairs(config.entries or {}) do
            if not entry.visible or entry.visible() then
                local card = UI.Create("DButton", page.PPScroll:GetCanvas())
                card:SetText("")
                card:SetKeyboardInputEnabled(false)
                card.Entry = entry
                card.NavPage, card.NavIndex = page, #page.Cards + 1
                if not graphite then card:SetTooltip(entry.label) end
                card.Paint = graphite and paintSessionCard or paintCard
                card.OnCursorEntered = function(p)
                    if page.Active then selectCard(page, p.NavIndex, false) end
                end
                card.DoClick = function(p)
                    if not page.Active or UI.IsWindowClosing(frame)
                        or IsValid(frame.DisconnectConfirmation) or IsValid(frame.UnlinkConfirmation) then return end
                    selectCard(page, p.NavIndex, false)
                    UI.Sound("select")
                    entry.action(p)
                end
                page.Cards[#page.Cards + 1] = card
            end
        end
        placePage(page)
        return page
    end

    showPage = function(key, animate)
        if not pages[key] or UI.IsWindowClosing(frame) then return end
        if key == pageKey and IsValid(panel) and animate then return end
        animate = animate and not UI.ReducedMotion()
        local direction = pages[pageKey].previous == key and -1 or 1
        local oldKey = pageKey
        if IsValid(panel) and IsValid(panel.PPScroll) then
            local chosen = panel.Cards[panel.Selected]
            local entry = IsValid(chosen) and chosen.Entry
            routeState[oldKey] = {
                selected = entry and (entry.target or entry.label),
                scroll = panel.PPScroll:GetVBar():GetScroll(),
            }
        end
        local changesSkin = usesGraphite(oldKey) ~= usesGraphite(key)
        local changesViewport = changesSkin or pages[oldKey].mount ~= nil or pages[key].mount ~= nil
        local blendScene = animate and (oldKey == "session" and pages[key].smoothScene
            or key == "session" and pages[oldKey].smoothScene)
        if blendScene then
            local dim = sceneTransition and sceneTransition.dim or (pages[oldKey].mount and 1 or 0)
            sceneTransition = {dim = dim, fromDim = dim, toDim = pages[key].mount and 1 or 0,
                fromPortrait = backdrop:IsVisible() and backdrop:GetAlpha() or 0, toPortrait = key == "session" and 255 or 0}
            backdrop:SetAlpha(sceneTransition.fromPortrait)
        else
            sceneTransition = nil
        end
        if IsValid(previous) then previous:Remove() end
        local outgoing = panel
        if changesViewport and IsValid(outgoing) then
            outgoing:Remove()
            outgoing = nil
        end
        pageKey = key
        frame.PPGraphiteScene = usesGraphite(key)
        if changesSkin then
            preview:StopDrag()
            frame:RefreshLayout()
        else
            placeViewport()
        end
        previous, panel = outgoing, createPage(key)
        frame.PPNavigation = panel
        if oldKey ~= key then frame:RequestFocus() end
        local selected = 1
        local state = routeState[key]
        local target = state and state.selected or direction == -1 and oldKey
        local found
        for index, card in ipairs(panel.Cards) do
            if (card.Entry.target or card.Entry.label) == target then
                selected, found = index, true
                break
            end
        end
        UI.RestoreScroll(panel.PPScroll, found and state and state.scroll)
        selectCard(panel, selected, not state and direction == -1)
        if not animate then
            if IsValid(previous) then previous:Remove() end
            previous, transition = nil, nil
            panel:SetPos(0, 0)
            return
        end
        if IsValid(previous) then
            previous.Active = false
            UI.SuspendWindowInputs(previous)
        end
        transition = {
            started = SysTime(),
            travel = blendScene and 0 or direction * S(changesViewport and 9 or 26),
            duration = changesViewport and .18 or .25,
            startAlpha = blendScene and 255 or 185,
        }
        panel:SetAlpha(transition.startAlpha)
        panel:SetPos(transition.travel, 0)
    end

    function frame:RefreshLayout()
        local graphite = usesGraphite(pageKey)
        layout = graphite and sessionLayout(ScrW(), ScrH()) or PP.HUD.GetPauseMenuLayout(ScrW(), ScrH())
        self:SetSize(layout.width, layout.height)
        placeViewport()
        backdrop:SetPos(layout.previewX, layout.previewY)
        backdrop:SetSize(layout.previewW, layout.previewH)
        backdrop.Compact, backdrop.WrapW = layout.compact, nil
        backdrop.LabelInset = layout.compact and S(12) or layout.x
        backdrop.LabelBottom = math.min(layout.previewH, layout.footer - layout.previewY) - S(17)
        preview:SetPos(0, 0)
        preview:SetSize(layout.previewW, layout.previewH)
        preview.Compact = layout.compact
        if preview.Graphite ~= graphite then
            preview.Graphite = graphite
            preview:SetAmbientLight(graphite and sessionLights.ambient or modelAmbient)
            preview:SetDirectionalLight(BOX_TOP, graphite and sessionLights.top or modelTop)
            preview:SetDirectionalLight(BOX_FRONT, graphite and sessionLights.front or modelKey)
            preview:SetDirectionalLight(BOX_LEFT, graphite and sessionLights.left or modelTeal)
            preview:SetDirectionalLight(BOX_RIGHT, graphite and sessionLights.right or modelBlue)
        end
        cameraFor(preview)
        chrome:SetSize(layout.width, layout.height)
        transitionMask:SetSize(layout.width, layout.height)
        if IsValid(panel) then placePage(panel) end
        if IsValid(previous) then placePage(previous) end
    end

    frame.PPEscapeNavigate = function()
        local view = IsValid(panel) and panel.PPEmbeddedView
        if IsValid(view) and isfunction(view.BackOrLeave) and view:BackOrLeave() then return true end
        local parent = pages[pageKey].previous
        if parent then openPage(parent) else closeMenu() end
        return true
    end
    frame.OnKeyCodePressed = function(p, key)
        if key == KEY_ESCAPE then UI.HandleEscape() return end
        if not IsValid(panel)
            or IsValid(p.DisconnectConfirmation) or IsValid(p.UnlinkConfirmation) or UI.IsWindowClosing(p) then return end
        local view = panel.PPEmbeddedView
        if IsValid(view) and view.OnKeyCodePressed and view:OnKeyCodePressed(key) then return end
        local focus = vgui.GetKeyboardFocus()
        if IsValid(focus) and focus.GetUpdateOnType and focus.IsEditing and focus:IsEditing() then return end
        if #panel.Cards == 0 then return end
        if key == KEY_UP or key == KEY_DOWN then
            local direction = key == KEY_UP and -1 or 1
            selectCard(panel, (panel.Selected - 1 + direction) % #panel.Cards + 1, true)
            UI.Sound("select")
        elseif key == KEY_ENTER or key == KEY_PAD_ENTER then
            local card = panel.Cards[panel.Selected]
            if IsValid(card) then card:DoClick() end
        end
    end

    local function readBalance()
        local balance = PP.HUD.GetRequisitionPoints and PP.HUD.GetRequisitionPoints()
        frame.PPBalance = balance and string.Comma(balance, " ") .. " PR" or nil
    end

    local frameThink = frame.Think
    frame.Think = function(p)
        if frameThink then frameThink(p) end
        local now = SysTime()
        local graphite = usesGraphite(pageKey)
        if p.PPCloseStarted then
            local fraction = math.Clamp((now - p.PPCloseStarted) / menuCloseDuration, 0, 1)
            p.PPShadeAlpha = graphite and 0 or 255 * fraction ^ 2
            if graphite then p:SetAlpha(p.PPCloseAlpha * (1 - fraction ^ 2)) end
            if fraction == 1 then
                local callback = p.PPAfterClose
                p:Remove()
                if isfunction(callback) then callback() end
            end
            return
        end
        local opening = UI.ReducedMotion() and 1 or math.Clamp((now - entered) / menuOpenDuration, 0, 1)
        local shadeAlpha = 255 * (1 - opening) ^ 3
        p.PPShadeAlpha = graphite and 0 or shadeAlpha
        local alpha = graphite and 255 - shadeAlpha or 255
        if p:GetAlpha() ~= math.floor(alpha + .5) then p:SetAlpha(math.floor(alpha + .5)) end
        preview:CheckDrag()
        if p.PPBackdropPainted and now >= nextPreview then
            nextPreview = now + previewRefreshInterval
            if not pages[pageKey].mount then syncPreview(preview) end
            readBalance()
        end
        if not transition then return end
        local fraction = UI.ReducedMotion() and 1 or math.Clamp((now - transition.started) / transition.duration, 0, 1)
        local motion = 1 - (1 - fraction) ^ 3
        local travel = transition.travel
        panel:SetPos(travel * (1 - motion), 0)
        panel:SetAlpha(transition.startAlpha + (255 - transition.startAlpha) * motion)
        if sceneTransition then
            sceneTransition.dim = Lerp(motion, sceneTransition.fromDim, sceneTransition.toDim)
            backdrop:SetAlpha(Lerp(motion, sceneTransition.fromPortrait, sceneTransition.toPortrait))
        end
        if IsValid(previous) then
            previous:SetPos(-travel * .6 * motion, 0)
            previous:SetAlpha(255 * (1 - motion))
        end
        if fraction == 1 then
            if IsValid(previous) then previous:Remove() end
            previous, transition = nil, nil
            if sceneTransition then
                sceneTransition = nil
                backdrop:SetVisible(pages[pageKey].mount == nil)
                backdrop:SetAlpha(255)
            end
        end
    end
    frame:RefreshLayout()
    frame:SetAlpha(UI.ReducedMotion() and 255 or 0)
    frame.PPShadeAlpha = 0
    showPage("session", false)
    readBalance()
    frame.PPRefreshLink = function()
        if pageKey == "community" then showPage("community", false) end
    end
    frame:MakePopup()
    if UI.PrepareDailyRewards then UI.PrepareDailyRewards() end
    UI.Sound("open")
    if PPDiscordLink and PPDiscordLink.RequestState then PPDiscordLink.RequestState() end
    return true
end

function PP.HUD.OpenPauseMenuPage(key)
    if not IsValid(activeMenu) and PP.HUD.OpenPauseMenu() ~= true then return false end
    return IsValid(activeMenu) and activeMenu.PPSelectPage and activeMenu.PPSelectPage(key) or false
end

hook.Add("PPDiscordLink.StateChanged", "PP.HUD.PauseLinkState", function()
    if IsValid(activeMenu) and not UI.IsWindowClosing(activeMenu) then activeMenu.PPRefreshLink() end
end)
hook.Add("OnScreenSizeChanged", "PP.HUD.PauseLayout", function()
    if IsValid(activeMenu) then activeMenu:RefreshLayout() end
end)
hook.Add("OnPauseMenuShow", "PP.HUD.ReplacePauseMenu", function()
    if PPIntroduction and PPIntroduction.IsPauseMenuBlocked and PPIntroduction.IsPauseMenuBlocked() then return false end
    if nativeMenuRequested or gui.IsGameUIVisible() then return end
    if UI.HandleEscape() then return false end
    if echat and echat.IsOpened and echat:IsOpened() then return false end
    pendingPauseMenu = UI.WindowSerial or 0
    return false
end)
hook.Add("Think", "PP.HUD.NativePauseClosed", function()
    if IsValid(activeMenu) and gui.IsGameUIVisible() then closeMenu() end
    if nativeMenuRequested and not gui.IsGameUIVisible() then nativeMenuRequested = false end
    if pendingPauseMenu == nil then return end
    if (PPIntroduction and PPIntroduction.IsPauseMenuBlocked and PPIntroduction.IsPauseMenuBlocked())
        or gui.IsGameUIVisible() or gui.IsConsoleVisible()
        or (echat and echat.IsOpened and echat:IsOpened())
        or pendingPauseMenu ~= (UI.WindowSerial or 0) then
        pendingPauseMenu = nil
        return
    end
    if input.IsKeyDown(KEY_ESCAPE) then return end
    pendingPauseMenu = nil
    PP.HUD.OpenPauseMenu()
end)

return true

