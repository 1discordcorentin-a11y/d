-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_squad_signals.lua
local UI=PP.UI
local H,W,S=UI.HUD,UI.World,UI.Scale

local roles = {
    square={"officer","officer_medic"}, triangle={"nco","nco_medic"},
    circle={"ranker","ranker_medic"}, spectre={"spectre","spectre_medic"}, paw={"k9","k9"}
}
function H.ServiceMarker(shape,medical,x,y)
    local art = UI.Modern or UI
    local key = (roles[shape] or roles.circle)[medical and 2 or 1]
    local size = math.Clamp(math.Round(S(19)),16,26)
    local left, top = math.Round(x-size*.5), math.Round(y-size*.5)
    art.DrawSquadGlyph(key,left,top+1,size,UI.Color("background",185))
    art.DrawSquadGlyph(key,left,top,size,UI.Color("text"))
end

-- Les positions et les couleurs changent à chaque image. La coupure du
-- nom en lignes ne dépend que du texte et des métriques de la police.
local labels, count = {}, 0
local function resetLabels()
    labels, count = {}, 0
end
hook.Add("PP.UI.LayoutChanged", "PP.SquadSignals.Labels", resetLabels)
hook.Add("OnReloaded", "PP.SquadSignals.Labels", resetLabels)
local function nameLines(name, width)
    if not isstring(name) or #name > 256 then return UI.Wrap(name, "micro", width) end
    local entry = labels[name]
    local font, spacing = UI.Font("micro"), S(3)
    if entry and entry.font == font and entry.width == width and entry.spacing == spacing
        and entry.wrap == UI.Wrap and entry.fonts == UI.FontCache then return entry.lines, entry.height end
    local lines, height = UI.Wrap(name, "micro", width)
    if not entry then
        if count >= 256 then resetLabels() end
        count = count + 1
    end
    labels[name] = {width = width, font = font, spacing = spacing, lines = lines, height = height,
        wrap = UI.Wrap, fonts = UI.FontCache}
    return lines, height
end
function H.SquadMember(name,screen,color,shape,medical)
    if not screen or not screen.visible then return end
    local width=math.min(S(250),ScrW()-S(40))
    local lines,lh=nameLines(name,width)
    local x=math.Clamp(screen.x,width/2+S(12),ScrW()-width/2-S(12))
    local y=math.Clamp(screen.y, #lines*lh+S(16),ScrH()-S(25))
    for i,line in ipairs(lines) do H.Text(line,"micro",x,y-(#lines-i+1)*lh,color or "text",TEXT_ALIGN_CENTER) end
    H.ServiceMarker(shape,medical,x,y+11)
    return {x=x-width/2,y=y-#lines*lh,w=width,h=#lines*lh+20}
end

function H.SquadPing(label,name,screen,distance,enemy)
    if not screen or not screen.visible then return end
    return H.WorldMarker(screen,label,(name or "").." · "..distance.." m",enemy and "danger" or "text",enemy and "squad_comm_enemy" or "squad_comm_ping")
end

-- Les messages proviennent du catalogue fixe des communications.
local bubbles = {}
hook.Add("PP.UI.LayoutChanged", "PP.SquadSignals.Bubbles", function() bubbles = {} end)
local function paintRequest(message, icon, alpha)
    local box = bubbles[message]
    if not box or box.fonts ~= UI.FontCache then
        local width = math.Clamp(UI.Measure(message, "worldSmall") + 52, 140, 320)
        local lines, lh = UI.Wrap(message, "worldSmall", width - 48)
        box = {width = width, height = math.max(38, #lines * lh + 18), lines = lines, lh = lh, fonts = UI.FontCache}
        bubbles[message] = box
    end
    local left = -box.width * .5
    UI.Surface(left, -box.height * .5, box.width, box.height, "background", 175)
    local tint = UI.Color("text", math.Clamp(alpha or 255, 0, 255))
    UI.DrawIcon(icon or "radio", left + 10, -11, 22, tint)
    for i, line in ipairs(box.lines) do
        UI.Text(line, "worldSmall", left + 40, (i - 1 - #box.lines * .5) * box.lh, tint)
    end
end

function W.CommunicationBubble(pos, angles, scale, message, icon, alpha)
    cam.Start3D2D(pos, angles, scale)
    local ok, err = xpcall(paintRequest, debug.traceback, message, icon, alpha)
    cam.End3D2D()
    if not ok then error(err, 0) end
end

function UI.SquadBroadcast(title,args)
    return {UI.Color("secondary"),title,UI.Color("muted")," » ",UI.Color("text"),unpack(args)}
end

function UI.CommandNotice(label,duration,icon)
    local modern=UI.Modern or UI
    local G=modern.Graphite
    local panel=modern.Canvas()
    panel:SetMouseInputEnabled(false) panel:SetKeyboardInputEnabled(false)
    local start=CurTime()
    duration=math.max(2,tonumber(duration) or 6)
    panel.PerformLayout=function(p)
        local width=math.min(S(620),ScrW()-S(48))
        p.PPLines,p.PPLineH=modern.Wrap(label,"medium",width-S(48))
        p:SetSize(width,S(52)+#p.PPLines*p.PPLineH)
        p:SetPos((ScrW()-width)/2,ScrH()*.3)
    end
    panel:InvalidateLayout(true)
    panel.Think=function(p)
        local elapsed=CurTime()-start
        if elapsed>=duration then p:Remove() return end
        local fade=math.Clamp(math.min(elapsed,duration-elapsed),0,1)
        p:SetAlpha(math.floor(fade*255))
        if p.PPResolution~=ScrW()..":"..ScrH() then
            p.PPResolution=ScrW()..":"..ScrH() p:InvalidateLayout(true)
        end
    end
    panel:SetAlpha(0)
    panel.Paint=function(p,w,h)
        G.Dialog(w,h)
        local hasIcon = icon and modern.DrawSquadGlyph(icon,S(24),S(11),S(17),G.Text)
        modern.Text("Ordre d’escouade","micro",S(hasIcon and 48 or 24),S(12),G.Muted)
        for i,line in ipairs(p.PPLines) do modern.Text(line,"medium",S(24),S(34)+(i-1)*p.PPLineH,G.Text) end
    end
    return panel
end

