-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_signals.lua
local UI=PP.UI
local H=UI.HUD
local S=UI.Scale
local function pack(...) return {n=select("#",...),...} end
local starts = {biometrics=12, identity=24, compass=36, ammo=40, voice=32, notifications=38,
    weapons=42, pickups=42, deathnotices=40, crosshair=39, ["PP.HUD.Crosshair"]=39, target=41, damage=43, squad=29,
    ["PP.Camouflage.StatusHUD"]=28, PPPathfinder_HUD=31, SpectrePackHUD=34,
    ["RDV.DEFCON.HUD"]=38, ["aradio:HUD"]=30, ["PP.SquadView.HUD"]=33,
    ["PPCharacterIntro.Draw"]=25}
local phases = {"Erreur 04", "Analyse", "Récupération", "Redémarrage", "Synchronisation"}
local cyberPhase = {}
local cyberMatrix = Matrix()
local cyberOffset = Vector()

local function phaseOf(name)
    local phase = cyberPhase[name]
    if not phase then
        phase = (tonumber(util.CRC(name)) or 0) % 97
        cyberPhase[name] = phase
    end
    return phase
end

local EMP_ORDER = {biometrics = 0, compass = 1, identity = 2, ammo = 3}
local EMP_STEP, EMP_FADE = 0.24, 0.36
local EMP_REBOOT = EMP_STEP * 3 + EMP_FADE
local empMatrix, empOffset = Matrix(), Vector()

function UI.DrawEMPModule(name, fn, ...)
	local order = EMP_ORDER[name]
	if not order then return end
	local left = PPGM.EMP.LocalUntil() - CurTime()
	local elapsed = EMP_REBOOT - left - order * EMP_STEP
	if elapsed >= EMP_FADE then return fn(...) end

	local reduced = UI.ReducedMotion and UI.ReducedMotion()
	local step = math.floor(RealTime() * 12)
	local phase = (step + order * 7) % 17
	local boot = math.Clamp(elapsed / EMP_FADE, 0, 1)
	local pulse = phase < 3 or elapsed >= 0 and boot < 0.4
	local alpha = surface.GetAlphaMultiplier()
	local opacity = reduced and 0.48 or pulse and 0.56 or 0.19
	local shift = pulse and not reduced
	if shift then
		local direction = (step + order) % 2 == 0 and 1 or -1
		empOffset:SetUnpacked(direction * S(4) * (1 - boot), 0, 0)
		empMatrix:SetTranslation(empOffset)
		cam.PushModelMatrix(empMatrix, true)
	end
	surface.SetAlphaMultiplier(alpha * Lerp(boot, opacity, 1))
	local ok, err = xpcall(fn, debug.traceback, ...)
	surface.SetAlphaMultiplier(alpha)
	if shift then cam.PopModelMatrix() end
	if not ok then ErrorNoHalt("[PP.UI IEM] " .. tostring(err) .. "\n") end
end

local function drawCyberSignal(name, strength, fn, ...)
    local phase = phaseOf(name)
    local tick = math.floor(RealTime() * 12)
    local cyber = PP.CyberPsychosis
    local fault = cyber and cyber.GetHUDSignal and select(2, cyber.GetHUDSignal()) or 0
    local pulse = (tick * 5 + phase) % 17
    -- Même au début de la crise, chaque module a son propre décrochage.
    local peak = math.max(fault, pulse < 4 and strength * .76 or 0)
    if peak < .025 then return fn(...) end
    local reduced = UI.ReducedMotion and UI.ReducedMotion()
    local alpha = surface.GetAlphaMultiplier()
    if not reduced then
        local direction = (phase + tick) % 2 == 0 and -1 or 1
        cyberOffset.x = S(7 + phase % 7) * peak * direction
        cyberOffset.y = S(3) * peak * ((phase + tick) % 3 - 1)
        cyberMatrix:SetTranslation(cyberOffset)
        cam.PushModelMatrix(cyberMatrix, true)
    end
    surface.SetAlphaMultiplier(alpha * (1 - peak * (reduced and .08 or pulse == 0 and .48 or .17)))
    local results = pack(xpcall(fn, debug.traceback, ...))
    surface.SetAlphaMultiplier(alpha)
    if not reduced then cam.PopModelMatrix() end
    if not results[1] then ErrorNoHalt("[PP.UI Module] " .. tostring(results[2]) .. "\n") return end
    return unpack(results, 2, results.n)
end

-- Le contenu déjà composé inclut les textures, le texte et les barres des
-- équipements différés. On ne réexécute aucun HUD pour produire les échos.
local echo = CreateMaterial("pp_ui_cyber_fragments", "UnlitGeneric", {
    ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = "1",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1"
})
local echoFrame, echoTexture

function UI.DrawCyberInterference(strength, fault)
    if strength <= 0 or fault < .055 or (UI.ReducedMotion and UI.ReducedMotion()) then return end
    local frame = FrameNumber()
    if echoFrame == frame or render.GetRenderTarget() ~= nil then return end
    local sw, sh = ScrW(), ScrH()
    local tick = math.floor(RealTime() * 14)
    local scale = math.Clamp(sh / 1080, .65, 1.8)
    local level = math.min(1, fault * 1.55)
    local margin = math.ceil((4 + 13 * fault) * scale)
    for id, bounds in pairs(H.rects) do
        if bounds.frame ~= frame or not bounds.w or not bounds.h or bounds.w < 8 or bounds.h < 6 then continue end
        local x = math.max(0, math.floor(bounds.x - margin))
        local y = math.max(0, math.floor(bounds.y - 3 * scale))
        local w = math.min(sw, math.ceil(bounds.x + bounds.w + margin)) - x
        local h = math.min(sh, math.ceil(bounds.y + bounds.h + 3 * scale)) - y
        if w <= 0 or h < 6 or w * h > sw * sh * .25 then continue end
        if echoFrame ~= frame then
            echoFrame = frame
            render.UpdateScreenEffectTexture()
            local source = render.GetScreenEffectTexture()
            if source ~= echoTexture then
                echoTexture = source
                echo:SetTexture("$basetexture", source)
            end
            surface.SetMaterial(echo)
        end
        local seed = phaseOf(tostring(id)) + tick * 13
        local count = h > 90 * scale and 5 or 3
        for i = 1, count do
            local row = seed + i * 19
            local height = math.max(1, math.floor(math.min(h / count, (3 + row % 9) * scale) * (.58 + level)))
            local top = y + math.floor(((i - 1) + (row % 13) / 13) * (h - height) / count)
            local shift = math.ceil((7 + row % 22) * scale * level) * (row % 2 == 0 and -1 or 1)
            local u, v, right, bottom = x / sw, top / sh, (x + w) / sw, (top + height) / sh
            surface.SetDrawColor(255, 58, 84, 226 * level)
            surface.DrawTexturedRectUV(x + shift, top, w, height, u, v, right, bottom)
            surface.SetDrawColor(79, 212, 255, 170 * level)
            surface.DrawTexturedRectUV(x - shift * .55, top + 1, w, height, u, v, right, bottom)
        end
    end
end

function UI.ModuleBoot(name, elapsed)
    local hash = tonumber(util.CRC(tostring(name))) or 0
    local start = starts[name] or (16 + hash % 25)
    local progress = math.Clamp((elapsed-start)/14, 0, 1)
    return start, progress, phases[math.min(5, 1+math.floor(progress*5))]
end

function UI.SignalFraction(fraction,color)
    local state=UI.ActiveSignal
    if not state or not state.diagnostic then return fraction end
    local tint=UI.Color(color or "text")
    if math.max(tint.r,tint.g,tint.b)<=100 then return fraction end
    local factor=state.divine and Lerp(state.strength,1,math.max(.1,state.progress)) or state.progress
    return fraction*factor
end

local function fitSignal(text,width)
    if surface.GetTextSize(text)<=width then return text end
    local chars={}
    for _,code in utf8.codes(text) do chars[#chars+1]=utf8.char(code) end
    while #chars>0 do
        table.remove(chars)
        local candidate=table.concat(chars)
        if surface.GetTextSize(candidate)<=width then return candidate end
    end
    return ""
end
function UI.DrawSignalModule(data,fn,...)
    local name=tostring(data.name or "")
    local strength=math.Clamp(tonumber(data.strength) or 0,0,1)
    if strength<=0 or UI.ActiveSignal then return fn(...) end
    local elapsed,printing,context=data.elapsed or 0,data.printing,data.context
    if context == "cyber" then return drawCyberSignal(name, strength, fn, ...) end

    local start, progress, label = UI.ModuleBoot(name, elapsed)
    local divine=context=="divine" or context=="angel"
    local downed = context == "downed" or context == "angel" or context == "recovery" or context == "raven" or divine
    if downed then
        local errors = {"Erreur / signal", "Liaison instable", "Données corrompues", "Alerte vitale"}
        if context=="raven" then
            errors={"Source inconnue","Derrière vous","Intégrité compromise","Ce n'est pas une panne","Ne répondez pas"}
        elseif divine then
            errors={"Présence bienveillante","Influence dissipée","Récupération","Reprise de contrôle","Intégrité rétablie"}
            if context=="angel" then
                errors={"Signal fragmenté","Âme reconnue","Reconstruction","Souffle rétabli","Harmonie retrouvée"}
            end
        end
        label = errors[1 + (math.floor(RealTime()/2) + (tonumber(util.CRC(name)) or 0)) % #errors]
        progress = 0.15 + 0.3 * math.abs(math.sin(RealTime()*0.7))
        if divine then
            progress=math.Clamp(elapsed/60,0,1)
            label=errors[math.min(#errors,1+math.floor(progress*#errors))]
        end
    end
    if printing and elapsed < start then return end
    local boot = printing and progress < 1
    local glitch = math.sin(math.floor(RealTime()*11)*6.4+(tonumber(util.CRC(name)) or 0)%17) > 1-strength*0.55
    local matrix = Matrix()
    matrix:SetTranslation(Vector(glitch and math.sin(RealTime()*43)*9*strength or 0, 0, 0))
    local alpha = surface.GetAlphaMultiplier()
    local oldText, oldColor, oldRect = surface.DrawText, surface.SetDrawColor, surface.DrawRect
    local oldTextColor=surface.SetTextColor
    local previousSignal,previousPrimitive = UI.ActiveSignal,UI.SignalPrimitive
    UI.ActiveSignal = {name=name,progress=progress,strength=strength,divine=divine,diagnostic=boot or downed,data=data}
    cam.PushModelMatrix(matrix, true)
    surface.SetAlphaMultiplier(alpha * (glitch and Lerp(strength,1,divine and .8 or .55) or (boot and 0.78 or 1)))
    if boot or downed then
        local n = 0
        local replacements = {}
        surface.DrawText = function(text)
            local original = tostring(text or "")

            local width, height = surface.GetTextSize(original)
            local key = original .. ":" .. width .. ":" .. height
            if replacements[key] ~= nil then return oldText(replacements[key]) end
            n = n + 1

            if n % 5 ~= 1 and (not divine or strength>.15 and n%5<=math.ceil(strength*4)) then
                local value = downed and label or label .. " " .. math.floor(progress*100) .. "%"
                value = fitSignal(value,width)
                text = value
            end
            replacements[key] = text
            return oldText(text)
        end
        surface.SetDrawColor = function(r,g,b,a)
            if istable(r) then r,g,b,a = r.r,r.g,r.b,r.a end

            if math.max(r or 0,g or 0,b or 0) > 100 then
                if divine then return oldColor(Lerp(strength,r or 0,255),Lerp(strength,g or 0,208),Lerp(strength,b or 0,95),a or 255) end
                local tint=UI.Color((downed or progress<.2) and "danger" or "amber")
                return oldColor(Lerp(strength,r or 0,tint.r),Lerp(strength,g or 0,tint.g),Lerp(strength,b or 0,tint.b),a or 255)
            end
            return oldColor(r,g,b,a)
        end
        surface.DrawRect = function(x,y,w,h)
            if not UI.SignalPrimitive and h > 2 and h <= 12 and w > 60 and w < ScrW()*0.8 then
                w = w*(divine and Lerp(strength,1,math.max(.1,progress)) or progress)
            end
            return oldRect(x,y,w,h)
        end
    end
    if divine then
        surface.SetTextColor=function(r,g,b,a)
            if istable(r) then r,g,b,a=r.r,r.g,r.b,r.a end

            if math.max(r or 0,g or 0,b or 0) < 65 then return oldTextColor(r,g,b,a or 255) end
            return oldTextColor(Lerp(strength,r or 0,255),Lerp(strength,g or 0,220),Lerp(strength,b or 0,135),a or 255)
        end
    end
    local args = pack(...)
    local results = pack(xpcall(function() return fn(unpack(args,1,args.n)) end, debug.traceback))
    surface.DrawText, surface.SetDrawColor, surface.DrawRect = oldText, oldColor, oldRect
    surface.SetTextColor=oldTextColor
    surface.SetAlphaMultiplier(alpha)
    cam.PopModelMatrix()
    UI.ActiveSignal = previousSignal
    UI.SignalPrimitive = previousPrimitive
    if not results[1] then ErrorNoHalt("[PP.UI Module] "..tostring(results[2]).."\n") return end
    return unpack(results,2,results.n)
end

function UI.DrawOverlay(fn,...)
    local args=pack(...)
    cam.Start2D()
    local alpha=surface.GetAlphaMultiplier()
    surface.SetAlphaMultiplier(1)
    local results=pack(xpcall(function() return fn(unpack(args,1,args.n)) end,debug.traceback))
    surface.SetAlphaMultiplier(alpha)
    cam.End2D()
    if not results[1] then ErrorNoHalt("[PP.UI Overlay] "..tostring(results[2]).."\n") return end
    return unpack(results,2,results.n)
end

local medicalShape={{},{},{},{},{}}

-- Le compte à rebours évolue sans changer les retours à la ligne.
-- Ne garder que la dernière disposition, jamais une entrée par distance.
local medicalLayout
local function medicalRows(data, width, accent)
    local titleRole = data.titleRole or "medium"
    local titleFont, bodyFont = UI.Font(titleRole), UI.Font("body")
    local labelFont, footerFont = UI.Font("micro"), UI.Font("caption")
    local scale = UI.ScaleFactor()
    local last = medicalLayout
    if last and last.width == width and last.scale == scale and last.accent == accent
        and last.titleRole == titleRole and last.titleFont == titleFont and last.bodyFont == bodyFont
        and last.labelFont == labelFont and last.footerFont == footerFont
        and last.label == data.label and last.title == data.title
        and last.detail == data.detail and last.footer == data.footer then
        return last.rows, last.bottom
    end

    local rows, cy = {}, S(14)
    local function add(text, role, color)
        if not text or text == "" then return end
        local lines, lineH = UI.Wrap(text, role, width)
        rows[#rows + 1] = {lines = lines, lineH = lineH, role = role, color = color, top = cy}
        cy = cy + #lines * lineH + S(5)
    end
    add(data.label, "micro", accent)
    add(data.title, titleRole, "text")
    add(data.detail, "body", "text")
    add(data.footer, "caption", "secondary")
    medicalLayout = {
        width = width, scale = scale, accent = accent, titleRole = titleRole,
        titleFont = titleFont, bodyFont = bodyFont, labelFont = labelFont, footerFont = footerFont,
        label = data.label, title = data.title, detail = data.detail, footer = data.footer,
        rows = rows, bottom = cy,
    }
    return rows, cy
end

function H.MedicalAlert(id,data)
    local w=math.min(S(650),ScrW()-S(48))
    local accent=data.color or "cyan"
    local tint=UI.Color(accent)
    local rows,cy=medicalRows(data,w-S(71),accent)
    local control=data.timer or data.action
    local progress=data.progress~=nil or data.waiting
    local h=cy+S(10)+(control and S(27) or 0)+(progress and S(10) or 0)
    local x=(ScrW()-w)/2
    local y=math.max(S(12),math.min(ScrH()*(data.position or .65),ScrH()*(data.maxBottom or 1)-h-S(12)))
    local right,bottom,cut=x+w,y+h,S(14)
    local a,b,c,d,e=unpack(medicalShape)
    a.x,a.y=x,y b.x,b.y=right,y c.x,c.y=right,bottom-cut
    d.x,d.y=right-cut,bottom e.x,e.y=x,bottom
    draw.NoTexture()
    surface.SetDrawColor(UI.Themes.decoration.medical)
    surface.DrawPoly(medicalShape)
    surface.SetDrawColor(tint.r,tint.g,tint.b,132)
    surface.DrawLine(x,y,right,y)
    surface.DrawLine(right,y,right,bottom-cut)
    surface.DrawLine(right,bottom-cut,right-cut,bottom)
    surface.DrawLine(x,bottom,right-cut,bottom)
    H.Fill(x,y,S(5),h,accent,215)
    if data.icon=="alert" and H.AlertGlyph then
        H.AlertGlyph(x+S(8),y+S(10),tint,230)
    else
        UI.DrawIcon(data.icon or "health",x+S(16),y+S(15),S(24),tint)
    end
    local left=x+S(53)
    for _,row in ipairs(rows) do
        for i,line in ipairs(row.lines) do
            H.Text(line,row.role,left,y+row.top+(i-1)*row.lineH,row.color,nil,nil,true)
        end
    end
    if data.timer then
        if data.timerLabel then H.Text(data.timerLabel,"caption",left,y+cy+S(4),"secondary",nil,nil,true) end
        H.Text(data.timer,"mono",right-S(20),y+cy+S(4),accent,TEXT_ALIGN_RIGHT,nil,true)
    elseif data.action then
        H.Text(data.action,"body",left,y+cy+S(4),accent,nil,nil,true)
    end
    if progress then
        local trackWidth=w-S(76)
        if data.waiting then
            local beam=trackWidth*.20
            local sweep=(RealTime()*.56)%1
            H.Fill(left,bottom-S(10),trackWidth,S(2),accent,68)
            H.Fill(left+(trackWidth-beam)*sweep,bottom-S(10),beam,S(2),accent,218)
        else
            H.Bar(left,bottom-S(10),trackWidth,S(2),data.progress,accent)
        end
    end
    local bounds={x=x,y=y,w=w,h=h,frame=FrameNumber()}
    H.rects[id]=bounds
    return bounds
end

function H.ReprintFlow(data)
    local phase=data.phase
    if phase==1 then
        surface.SetDrawColor(0,0,0,220) surface.DrawRect(0,0,ScrW(),ScrH())
        return H.MedicalAlert("reprint",{label="Protocole Lazare",title="Réimpression en attente",
            detail="Toutes les capsules sont occupées.",
            footer=data.queue and data.queue>0 and "Position dans la file · "..tostring(data.queue) or nil,
            icon="clock",color="amber",waiting=true})
    end
    if phase==3 then
        return H.MedicalAlert("reprint",{label="Protocole Lazare",title="Nouveau corps prêt",
            detail="Utilisez la capsule pour sortir.",timerLabel="Expulsion de sécurité",
            timer=tostring(data.remaining or 0).." s",icon="door",color="success",progress=data.progress})
    end
    if phase==4 then
        if (data.strength or 0)<=0 then return end
        return H.MedicalAlert("reprint",{label="Protocole Lazare",title="Récupération sensorielle",
            timer=tostring(data.remaining or 0).." s",icon="health",position=.57,progress=data.progress})
    end
    if phase~=2 then return end
    local fraction=math.Clamp(data.progress or 0,0,1)
    local summary=string.format("Corps %03d%% · Conscience %03d%%",fraction*100,math.Clamp((fraction-.5)*2,0,1)*100)
    local bounds=H.MedicalAlert("reprint",{label="Protocole Lazare",title=data.label or "Reconstruction",
        detail=data.status,footer=summary,timer=tostring(data.remaining or 0).." s",
        icon="health",progress=fraction})
    surface.SetDrawColor(UI.Color("text",6*(data.strength or 0)))
    for yy=0,ScrH(),6 do surface.DrawRect(0,yy,ScrW(),1) end
    surface.SetDrawColor(UI.Color("text",12*(data.strength or 0)))
    surface.DrawRect(0,(RealTime()*54)%ScrH(),ScrW(),1)
    return bounds
end

