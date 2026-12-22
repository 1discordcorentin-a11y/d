-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_devices.lua
local UI=PP.UI
local H=UI.HUD
local S=UI.Scale

function UI.BeaconEditor(data,onSubmit)
    data=data or {}
    local editing=data.editing==true
    local frame=data.page or UI.Graphite.Frame(data.title or "Balise GPS",560,330)
    local function submit(action)
        if not IsValid(frame) or frame.PPSubmitted then return end
        frame.PPSubmitted=true
        if onSubmit then onSubmit(action,frame.PPEntry:GetValue()) end
        if IsValid(frame) then frame:Close() end
    end
    local actions={{label=editing and "Renommer" or "Placer la balise",icon=editing and "edit" or "implant_pathfinder",
        run=function() submit(editing and "rename" or "create") end}}
    if editing then actions[#actions+1]={label="Retirer",icon="trash",kind="danger",run=function() submit("remove") end} end
    local footer=UI.ActionStrip(frame,actions) footer:Dock(BOTTOM)
    local body=UI.Scroll(frame) body:Dock(FILL)
    UI.Label(body,editing and "Nom du point" or "Nouveau point","body")
    local entry=UI.Entry(body,"Nom de la balise") entry:Dock(TOP)
    entry:SetValue(data.name or "Balise GPS")
    entry.OnEnter=function() submit(editing and "rename" or "create") end
    local hint=UI.Label(body,editing and "La modification concerne la balise visée." or "La balise sera placée sur le point actuellement visé.","caption","secondary")
    hint:DockMargin(0,S(12),0,0)
    frame.PPEntry,frame.PPButtons=entry,footer.PPButtons
    if not data.page then UI.CloseOutside(frame) end
    return frame
end

do
local UI=PP.UI.Modern or PP.UI
local S=UI.Scale
local radioColors = UI.Themes.radio
local RADIO_ON, RADIO_TX, RADIO_OFF = radioColors.success, radioColors.amber, radioColors.danger
local network = Material("pp_ui/icons/pack/delapouite_network-bars.png", "smooth mips")
local RADIO_SLASH_SHADOW=radioColors.black
local HEADPHONES={
    {4,15,4,12,5,8,7,5,10,3,14,2,18,3,21,5,23,8,24,12,24,15},
    {5,15,5,12,6,9,8,6,11,4,14,3,17,4,20,6,22,9,23,12,23,15},
    {4,14,3,15,3,21,4,22,8,22,9,21,9,15,8,14,4,14},
    {24,14,25,15,25,21,24,22,20,22,19,21,19,15,20,14,24,14},
    {6,16,6,20},{22,16,22,20}
}
local MICROPHONE={
    {14,2,16,3,17,5,17,12,16,14,14,15,12,14,11,12,11,5,12,3,14,2},
    {8,11,8,14,9,16,11,18,14,19,17,18,19,16,20,14,20,11},
    {14,19,14,23},{10,23,18,23}
}
local micSprite=Material("pp_ui/tactical/radio_micro.png","smooth")
local headsetSprite=Material("pp_ui/tactical/radio_casque_audio.png","smooth")
local radioLabel
local function radioStroke(x1,y1,x2,y2,tint,alpha)
    if PP.HUD and PP.HUD.TacticalStroke then
        PP.HUD.TacticalStroke(x1,y1,x2,y2,tint,alpha)
        return
    end
    surface.SetDrawColor(tint.r,tint.g,tint.b,alpha or tint.a)
    surface.DrawLine(x1,y1,x2,y2)
end
local function radioSymbol(sprite,paths,x,y,size,tint,muted)
    local scale=size/28
    if not sprite:IsError() then
        local tactical=PP.HUD and PP.HUD.DrawTacticalAsset
        if not tactical or not tactical(sprite,x,y,size,size,tint) then
            surface.SetMaterial(sprite) surface.SetDrawColor(tint) surface.DrawTexturedRect(x,y,size,size)
        end
    else
        for _,path in ipairs(paths) do
            for i=1,#path-2,2 do
                radioStroke(x+path[i]*scale,y+path[i+1]*scale,
                    x+path[i+2]*scale,y+path[i+3]*scale,tint)
            end
        end
    end
    if not muted then return end
    local left,top,right,bottom=x+4*scale,y+4*scale,x+24*scale,y+23*scale
    surface.SetDrawColor(RADIO_SLASH_SHADOW)
    surface.DrawLine(left-1,top,right-1,bottom)
    surface.DrawLine(left+1,top,right+1,bottom)
    radioStroke(left,top,right,bottom,tint)
end
local function getRadioLabel(channel,maxWidth)
    channel=channel or ""
    local font=UI.Font("medium")
    if radioLabel and radioLabel.channel==channel and radioLabel.font==font and radioLabel.limit==maxWidth then return radioLabel end
    local text=channel~="" and channel or "—"
    local width,lineH=UI.Measure(text,"medium")
    local lines={text}
    if width>maxWidth then
        lines,lineH=UI.Wrap(text,"medium",maxWidth)
        width=0
        for _,line in ipairs(lines) do width=math.max(width,UI.Measure(line,"medium")) end
    end
    radioLabel={channel=channel,limit=maxWidth,font=font,lines=lines,width=width,lineH=lineH}
    return radioLabel
end
function H.RadioLayout(channel)
    local pad=select(1,UI.SafeArea())
    local y=pad+S(2)
    local right=ScrW()-pad
    if PP.HUD and PP.HUD.TacticalLensPoint then right,y=PP.HUD.TacticalLensPoint(right,y) end
    local iconSize=S(30)
    local x=right-S(17)-iconSize
    local mic=x-S(40)
    local separator=mic-S(48)
    local labelRight=separator-S(16)
    local maxWidth=math.Clamp(labelRight-ScrW()*.71,S(45),S(260))
    local label=getRadioLabel(channel,maxWidth)
    local textHeight=#label.lines*label.lineH
    local labelTop=y+math.max(0,(iconSize-textHeight)/2)
    local left=labelRight-label.width
    return {x=left,y=y,w=right-left,h=math.max(S(33),textHeight),right=right,headset=x,mic=mic,iconSize=iconSize,
        separator=separator,labelRight=labelRight,labelTop=labelTop,label=label}
end
local function drawRadioStatus(muted,deaf,height,channel,noSignal,transmitting)
    local layout=H.RadioLayout(channel)
    local y=layout.y
    local connection=channel~=nil and channel~="" and not noSignal
    local micOn=connection and muted==false
    local audioOn=connection and deaf==false
    local signal = connection and RADIO_ON or RADIO_OFF
	surface.SetDrawColor(signal)
	surface.SetMaterial(network)
	surface.DrawTexturedRect(layout.mic - S(36), y + S(3), S(24), S(24))
    local micColor=micOn and (transmitting and RADIO_TX or RADIO_ON) or RADIO_OFF
    local audioColor=audioOn and RADIO_ON or RADIO_OFF
    for i,line in ipairs(layout.label.lines) do
        H.Text(line,"medium",layout.labelRight,layout.labelTop+(i-1)*layout.label.lineH, connection and radioColors.text or radioColors.secondary, TEXT_ALIGN_RIGHT, nil, true)
    end
    H.Fill(layout.separator,y+S(3),1,S(25),"text",132)
    radioSymbol(micSprite,MICROPHONE,layout.mic,y,layout.iconSize,micColor,not micOn)
    radioSymbol(headsetSprite,HEADPHONES,layout.headset,y,layout.iconSize,audioColor,not audioOn)
    layout.frame=FrameNumber()
    H.rects.tacticalRadio=layout
end

function H.RadioStatus(...)
    local motion=PP.HUD and PP.HUD.DrawWithBobbing
    if motion then return motion(drawRadioStatus,...) end
    drawRadioStatus(...)
end
end

function UI.NetworkAreaEditor(data,onAction)
    local UI=UI.Modern or UI
    local frame=UI.Graphite.Frame("Couverture radio",680,510)
    local footer=UI.ActionStrip(frame,{
        {label="Effacer les zones",icon="trash",kind="danger",run=function()
            local prompt=UI.Confirm("Effacer les zones","Retirer toutes les zones du brouillon ? La sauvegarde reste nécessaire.",function()
                if IsValid(frame) then onAction("clear") frame:Close() end
            end,"Effacer","danger")
            frame.PPChildWindow=prompt UI.Embedded.Track(frame,prompt)
        end},
        {label="Recharger",icon="refresh",run=function() onAction("reset") frame:Close() end},
        {label="Sauvegarder",icon="save",kind="primary",run=function() onAction("save") frame:Close() end}
    }) footer:Dock(BOTTOM) footer:SetZPos(1)
    local body=UI.Scroll(frame) body:Dock(FILL) body:SetZPos(2)
    UI.Label(body,"Les modifications restent locales jusqu’à la sauvegarde.","caption","secondary")
    local size=UI.Range(body,data.sizeLabel or "Taille",50,4050,data.size,{decimals=0})
    local angle=UI.Range(body,data.angleLabel or "Orientation",0,360,data.angle,{decimals=0})
    local enabled=UI.CheckRow(body,data.enabledLabel or "Réseau disponible",function(value) onAction("enabled",value) end)
    enabled:SetChecked(data.enabled)
    size.OnValueChanged=function(_,value) onAction("size",value) end
    angle.OnValueChanged=function(_,value) onAction("angle",value) end
    frame.PPSize,frame.PPAngle,frame.PPEnabled,frame.PPButtons=size,angle,enabled,footer.PPButtons
    return frame
end
function UI.World.ZoneVolume(pos,angles,mins,maxs,enabled,selected,through)
    render.DrawWireframeBox(pos,angles,mins,maxs,UI.Color(selected and "text" or enabled and "cyan" or "danger",140),through)
end

function UI.OpticsPalette()
    return {Primary=UI.Color("accent"),Amber=UI.Color("amber"),AmberDim=UI.Color("muted"),
        Ally=UI.Color("success"),Neutral=UI.Color("amber"),Hostile=UI.Color("danger"),
        Unknown=UI.Color("secondary"),Dead=UI.Color("muted"),Text=UI.Color("text"),Panel=UI.Color("background",180)}
end
function H.OpticStatus(thermal,distance)
    local mode=thermal and "Thermique" or "Pathfinder"
    local value=math.max(0,math.Round(tonumber(distance) or 0)).." m"
    local width=math.max(S(124),UI.Measure(mode,"micro")+S(26),UI.Measure(value,"mono")+S(26))
    return H.QueueEquipment("11.optique_mode",width,S(86),function(x,y,w)
        H.Text(mode,"micro",x+w/2,y+S(8),thermal and "amber" or "secondary",TEXT_ALIGN_CENTER)
        UI.DrawIcon(thermal and "thermal" or "implant_pathfinder",x+w/2-S(11),y+S(33),S(22),UI.Color(thermal and "amber" or "text"))
        H.Text(value,"mono",x+w/2,y+S(64),"text",TEXT_ALIGN_CENTER)
    end)
end
-- Toutes les optiques utilisent le même gabarit et la palette d’identification.
-- Le texte et sa mesure ne changent pas au rythme des mouvements de caméra.
local textCache, cachedCount = {}, 0
local function opticLine(value, font, cap)
    value = tostring(value or ""):gsub("[\r\n]+", " ")
    local saved = textCache[value]
    if saved and saved.font == font and saved.cap == cap then return saved end
    surface.SetFont(font)
    local text = value
    local width, height = surface.GetTextSize(text)
    if width > cap then
        local first, last = 0, utf8.len(text) or 0
        while first < last do
            local mid = math.ceil((first + last) / 2)
            if surface.GetTextSize(utf8.sub(text, 1, mid) .. "…") <= cap then first = mid
            else last = mid - 1 end
        end
        text = utf8.sub(text, 1, first) .. "…"
        width = surface.GetTextSize(text)
    end
    if cachedCount >= 384 then textCache, cachedCount = {}, 0 end
    saved = {text = text, font = font, cap = cap, width = width, height = height}
    textCache[value] = saved
    cachedCount = cachedCount + 1
    return saved
end

local function freeSpace(used, x, y, w, h, gap)
    if not used then return true end
    for _, other in ipairs(used) do
        if x < other.x + other.w + gap and x + w + gap > other.x
            and y < other.y + other.h + gap and y + h + gap > other.y then return false end
    end
    return true
end

function H.OpticTargetLayout(bounds, label, detail, viewport)
    viewport = viewport or {x=0, y=0, w=ScrW(), h=ScrH()}
    local left, top = viewport.x, viewport.y
    local right, bottom = left + viewport.w, top + viewport.h
    if not bounds or bounds.x + bounds.w < left or bounds.y + bounds.h < top
        or bounds.x > right or bounds.y > bottom then return end
    local margin, pad, lip = S(10), S(12), S(6)
    local cap = math.min(S(422), viewport.w - 2 * (margin + pad))
    if cap < S(48) then return end
    local name = opticLine(label, H.GlassFont(22, 700), cap)
    local sub = opticLine(detail, H.GlassFont(20, 700), cap)
    local width = math.min(cap, math.max(S(110), name.width, sub.width)) + 2 * pad
    local height = name.height + sub.height + 2 * lip
    local r = {w=width, h=height, name=name, sub=sub, pad=pad, lip=lip,
        left=math.Clamp(bounds.x, left+1, right-1), right=math.Clamp(bounds.x+bounds.w, left+1, right-1),
        top=math.Clamp(bounds.y, top+1, bottom-1), bottom=math.Clamp(bounds.y+bounds.h, top+1, bottom-1)}
    if viewport.h < height + 2 * margin then return r end
    local cx = (r.left + r.right) * .5
    local x = math.floor(math.Clamp(cx - width * .5, left + margin, right - width - margin))
    local above, below = r.top - height - margin, r.bottom + margin
    local used = viewport.used
    -- Quand deux joueurs sont proches, essayer sous la silhouette avant de
    -- décaler la fiche. Si la vue est saturée, garder au moins les quatre coins.
    for i = 1, 4 do
        local y = i == 1 and above or i == 2 and below or i == 3 and above - height - margin or below + height + margin
        y = math.floor(y)
        if y < top + margin or y + height > bottom - margin then continue end
        local candidate = x
        if not freeSpace(used, x, y, width, height, margin) then
            if not viewport.airborne then continue end
            -- Garder le centre de la cible sous la fiche même quand il faut
            -- contourner le viseur central ou les instruments de bord.
            local slide = math.min(S(72), math.floor(width * .36))
            if x + slide + width <= right - margin and freeSpace(used, x + slide, y, width, height, margin) then
                candidate = x + slide
            elseif x - slide >= left + margin and freeSpace(used, x - slide, y, width, height, margin) then
                candidate = x - slide
            else
                continue
            end
        end
        r.x, r.y = candidate, y
        if used then used[#used + 1] = r end
        return r
    end
    return r
end

function H.OpticTarget(bounds, label, detail, color, viewport)
    local r = H.OpticTargetLayout(bounds, label, detail, viewport)
    if not r then return end
    local tint = UI.Color(color or "secondary")
    local w, h = r.right - r.left, r.bottom - r.top
    if w >= 3 and h >= 3 then
        local line = math.max(1, S(2))
        local l = math.min(S(17), math.floor(math.min(w,h) * .35))
        surface.SetDrawColor(tint.r, tint.g, tint.b, 85)
        surface.DrawOutlinedRect(r.left, r.top, w, h, 1)
        surface.SetDrawColor(tint.r, tint.g, tint.b, 255)
        for side = 0, 1 do
            local x = side == 0 and r.left or r.right - l
            local edge = side == 0 and r.left or r.right - line
            surface.DrawRect(x, r.top, l, line)
            surface.DrawRect(x, r.bottom - line, l, line)
            surface.DrawRect(edge, r.top, line, l)
            surface.DrawRect(edge, r.bottom - l, line, l)
        end
    end
    if r.x then
        H.Fill(r.x, r.y, r.w, r.h, "background", 210)
        H.GlassCorners(r.x, r.y, r.w, r.h, S(11))
        H.GlassText(r.name.text, r.name.font, r.x + r.pad, r.y + r.lip, "text")
        H.GlassText(r.sub.text, r.sub.font, r.x + r.pad, r.y + r.lip + r.name.height, tint)
    end
    return r
end

