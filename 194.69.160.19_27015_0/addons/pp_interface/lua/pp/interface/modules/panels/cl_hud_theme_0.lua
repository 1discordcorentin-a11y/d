-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_hud_theme.lua
PP = PP or {}
PP.HUD = PP.HUD or {}
PP.UI.HUDTheme = PP.UI.HUDTheme or {}
PP.HUD.Theme = PP.UI.HUDTheme

local T = PP.HUD.Theme

local U = PP.UI.Modern or PP.UI
T.Colors = {
    Black=U.Color("background"), BlackSoft=U.Color("surface"), BlackGlass=U.Color("background",150), BlackGlassSoft=U.Color("background",75),
    White=U.Color("text"), WhiteMuted=U.Color("secondary"), Cyan=U.Color("accent"), CyanDim=U.Color("muted"), CyanSoft=U.Color("white",20),
    CyanSurplus=U.Color("cyan"), OrangeSurplus=U.Color("amber"), PurpleSurplus=U.Themes.decoration.surplus,
    Amber=U.Color("secondary"), AmberDim=U.Color("muted"), AmberSoft=U.Color("white",18),
    Red=U.Color("danger"), RedSoft=U.Color("danger",35), Green=U.Color("success"), GreenSurplus=U.Color("success"), GreenSoft=U.Color("success",35),
    Transparent=U.Color("transparent")
}

T.Sounds = {
    Open = "buttons/lightswitch2.wav",
    Close = "buttons/button16.wav",
    Tick = "buttons/blip1.wav",
    Alert = "buttons/button10.wav"
}

function T.CreateFonts()
    local uiFont = U.Config.Font
    local scale = U.ScaleFactor()
    local function scaled(size) return math.floor(size * scale + 0.5) end

    surface.CreateFont("PP_HUD_XS", { font = uiFont, size = scaled(14), weight = 500, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_SM", { font = uiFont, size = scaled(17), weight = 550, antialias = true, extended = true })
    for size = 17, 5, -1 do
        surface.CreateFont("PP_HUD_IDENTITY_NAME_" .. size, { font = uiFont, size = scaled(size), weight = 550, antialias = true, extended = true })
    end
    surface.CreateFont("PP_HUD_MD", { font = uiFont, size = scaled(22), weight = 650, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_LG", { font = uiFont, size = scaled(30), weight = 800, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_COMPASS", { font = uiFont, size = scaled(18), weight = 800, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_COMPASS_CARDINAL", { font = uiFont, size = scaled(23), weight = 750, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_COMPASS_DEGREE", { font = "Consolas", size = scaled(16), weight = 500, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_COMPASS_HEADING", { font = "Consolas", size = scaled(17), weight = 700, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_OVERHEAD", { font = uiFont, size = scaled(16), weight = 700, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_OVERHEAD_3D", { font = uiFont, size = scaled(44), weight = 750, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_OVERHEAD_3D_STATUS", { font = uiFont, size = scaled(28), weight = 650, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_OVERHEAD_3D_BRANCH", { font = uiFont, size = scaled(25), weight = 650, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_OVERHEAD_3D_DESC", { font = uiFont, size = scaled(20), weight = 520, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_MONO", { font = "Consolas", size = scaled(16), weight = 500, antialias = true, extended = true })
    for size = 7, 16 do
        surface.CreateFont("PP_HUD_MONEY_" .. size, { font = "Consolas", size = scaled(size), weight = 500, antialias = true, extended = true })
    end
    surface.CreateFont("PP_HUD_MONO_BIG", { font = "Consolas", size = scaled(24), weight = 700, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_SCORE", { font = uiFont, size = scaled(18), weight = 600, antialias = true, extended = true })
    surface.CreateFont("PP_HUD_CHAT", { font = uiFont, size = scaled(16), weight = 500, antialias = true, extended = true })
end
hook.Add("Initialize", "PP.HUD.CreateFonts", T.CreateFonts)
hook.Add("OnScreenSizeChanged", "PP.HUD.RecreateFonts", T.CreateFonts)
T.CreateFonts()

local hudAliases = {
    Black="background", BlackSoft="surface", BlackGlass="background", BlackGlassSoft="background",
    White="text", WhiteMuted="secondary", Cyan="accent", CyanDim="muted", CyanSoft="white",
    Amber="secondary", AmberDim="muted", AmberSoft="white",
    CyanSurplus="cyan", OrangeSurplus="amber", Red="danger", RedSoft="danger",
    Green="success", GreenSurplus="success", GreenSoft="success"
}
function T.Color(name, fallback)
    local color = T.Colors[name] or fallback or color_white
    local role = hudAliases[name]
    if role and U.HUD and U.HUD.ResolveColor then
        local base = U.Colors[role]
        local value = base.a == color.a and base or Color(base.r, base.g, base.b, color.a)
        return U.HUD.ResolveColor(role, value)
    end
    return color
end

function T.Alpha(col, alpha)
    col = col or color_white
    return Color(col.r, col.g, col.b, alpha or col.a or 255)
end

function T.PlayFileSound(snd, volume, pitch, level)
    if not PP.HUD.Config.Visual.SoundEnabled then return end
    if not snd then return end

    volume = tonumber(volume) or 0.18
    pitch = tonumber(pitch) or 100
    level = tonumber(level) or 42

    if IsValid(LocalPlayer()) then
        LocalPlayer():EmitSound(snd, level, pitch, math.Clamp(volume, 0, 1), CHAN_AUTO)
    else
        surface.PlaySound(snd)
    end
end

function T.PlaySound(key, volume, pitch)
    return T.PlayFileSound(T.Sounds[key], volume, pitch, 42)
end

function PP_PlayInteractionSound(soundPath, volume, pitch)
    return T.PlayFileSound(soundPath, volume, pitch, 42)
end

function T.DrawOutlinedBox(x,y,w,h,bg,border,radius)
    U.Surface(x,y,w,h,"background",math.min(bg and bg.a or 115,150))
end
function T.DrawReadableBox(x,y,w,h,bg,border,radius)
    U.Surface(x,y,w,h,"surface",math.Clamp(bg and bg.a or 225,150,245))
end
function T.DrawCornerBrackets() end

function T.DrawSeparator(x, y, w, col, alpha)
    col = col or T.Color("CyanDim")
    surface.SetDrawColor(col.r, col.g, col.b, alpha or 42)
    surface.DrawLine(x, y, x + w, y)
end

function T.DrawText(text, font, x, y, col, ax, ay)
    draw.SimpleText(text or "", font or "PP_HUD_SM", x, y, col or T.Color("White"), ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

function T.DrawShadowText(text, font, x, y, col, ax, ay)
    draw.SimpleText(text or "", font or "PP_HUD_SM", x + 1, y + 1, U.Color(U.Themes.hud.black, 210), ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
    draw.SimpleText(text or "", font or "PP_HUD_SM", x, y, col or T.Color("White"), ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

function T.DrawBar(x, y, w, h, frac, fill, label, value, maxValue)
    frac = math.Clamp(frac or 0, 0, 1)
    fill = fill or T.Color("Cyan")

    surface.SetDrawColor(U.Color(U.Themes.hud.white, 18))
    surface.DrawLine(x, y + h, x + w, y + h)
    surface.SetDrawColor(fill.r, fill.g, fill.b, 205)
    surface.DrawRect(x, y + h - 3, w * frac, 3)

    local txt = label or ""
    if value ~= nil and maxValue ~= nil then
        txt = txt .. "  " .. tostring(value) .. " / " .. tostring(maxValue)
    elseif value ~= nil then
        txt = txt .. "  " .. tostring(value)
    end
    T.DrawShadowText(txt, "PP_HUD_XS", x, y + h / 2, T.Color("White"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function T.DrawScanlines() end

local upperMap = {
    ["à"] = "À", ["á"] = "Á", ["â"] = "Â", ["ã"] = "Ã", ["ä"] = "Ä", ["å"] = "Å",
    ["æ"] = "Æ", ["ç"] = "Ç", ["è"] = "È", ["é"] = "É", ["ê"] = "Ê", ["ë"] = "Ë",
    ["ì"] = "Ì", ["í"] = "Í", ["î"] = "Î", ["ï"] = "Ï", ["ñ"] = "Ñ", ["ò"] = "Ò",
    ["ó"] = "Ó", ["ô"] = "Ô", ["õ"] = "Õ", ["ö"] = "Ö", ["ù"] = "Ù", ["ú"] = "Ú",
    ["û"] = "Û", ["ü"] = "Ü", ["ý"] = "Ý", ["ÿ"] = "Ÿ", ["œ"] = "Œ"
}

function T.Upper(text)
    local str = tostring(text or "")
    for lower, upper in pairs(upperMap) do
        str = string.gsub(str, lower, upper)
    end
    return string.upper(str)
end

local function UTF8Chars(str)
    local chars = {}
    str = tostring(str or "")

    local i = 1
    while i <= #str do
        local byte = string.byte(str, i) or 0
        local length = 1

        if byte >= 240 then
            length = 4
        elseif byte >= 224 then
            length = 3
        elseif byte >= 192 then
            length = 2
        end

        chars[#chars + 1] = string.sub(str, i, i + length - 1)
        i = i + length
    end

    return chars
end

function T.FitText(text, font, maxWidth)
    surface.SetFont(font)
    local str = tostring(text or "")
    if surface.GetTextSize(str) <= maxWidth then return str end

    local ellipsis = "..."
    local chars = UTF8Chars(str)
    for i = #chars, 1, -1 do
        local candidate = table.concat(chars, "", 1, i) .. ellipsis
        if surface.GetTextSize(candidate) <= maxWidth then return candidate end
    end
    return ellipsis
end

function T.WrapText(text, font, maxWidth)
    text = tostring(text or "")
    maxWidth = math.max(1, tonumber(maxWidth) or 1)
    surface.SetFont(font)
    local lines, line = {}, ""
    local function append(word)
        local candidate = line == "" and word or line .. " " .. word
        if surface.GetTextSize(candidate) <= maxWidth then line = candidate return end
        if line ~= "" then lines[#lines + 1] = line line = "" end
        for _, char in ipairs(UTF8Chars(word)) do
            if line ~= "" and surface.GetTextSize(line .. char) > maxWidth then
                lines[#lines + 1] = line line = ""
            end
            line = line .. char
        end
    end
    for paragraph in (text .. "\n"):gmatch("(.-)\n") do
        for word in paragraph:gmatch("%S+") do append(word) end
        lines[#lines + 1] = line
        line = ""
    end
    local _, height = surface.GetTextSize("Ag")
    return lines, math.max(1, height + 2)
end

function T.DrawChevron(x, y, size, col, right)
    surface.SetDrawColor(col or T.Color("Cyan"))
    if right then
        surface.DrawLine(x, y, x + size, y + size / 2)
        surface.DrawLine(x + size, y + size / 2, x, y + size)
    else
        surface.DrawLine(x + size, y, x, y + size / 2)
        surface.DrawLine(x, y + size / 2, x + size, y + size)
    end
end

function T.DrawLogo(x, y, size, alpha, context)
    if context ~= "pause" then return end
    if not T.Logo then
        T.Logo = Material(PP.HUD.Config.Visual.LogoMaterial or "pp_brand/logo.png", "smooth")
    end
    if T.Logo and not T.Logo:IsError() then
        surface.SetMaterial(T.Logo)
        surface.SetDrawColor(255, 255, 255, alpha or 210)
        surface.DrawTexturedRect(x, y, size, size)
    else
        T.DrawText(PP.HUD.Config.ServerAbbreviation or "PP", "PP_HUD_MD", x + size / 2, y + size / 2, T.Color("Amber"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

