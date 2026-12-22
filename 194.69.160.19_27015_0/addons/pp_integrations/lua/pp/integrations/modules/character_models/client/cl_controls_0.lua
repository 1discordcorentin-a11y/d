-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/character_models/client/cl_controls.lua
PPChar = PPChar or {}
local binding = CreateClientConVar("pp_radial_key", tostring(KEY_G), true, false, "Touche du menu radial Projet Patate")
local controlBindings
function PPChar.GetRadialKey()
    local key = binding:GetInt()
    if key < KEY_0 or key > KEY_LAST or key == KEY_ESCAPE or key == KEY_BACKQUOTE then return KEY_G end
    return key
end
function PPChar.SetRadialKey(key)
    key = tonumber(key)
    if not key or key < KEY_0 or key > KEY_LAST or key == KEY_ESCAPE or key == KEY_BACKQUOTE then return false end
    for id in pairs(controlBindings) do
        if PPChar.GetControlKey(id)==key then return false end
    end
    RunConsoleCommand("pp_radial_key", tostring(math.floor(key)))
    return true
end
function PPChar.GetRadialKeyName()
    return string.upper(input.GetKeyName(PPChar.GetRadialKey()) or "G")
end

controlBindings={
    radio_mic=CreateClientConVar("pp_radio_mic_key",tostring(KEY_O),true,false,"Touche micro radio (0 : aucune)"),
    radio_audio=CreateClientConVar("pp_radio_audio_key",tostring(KEY_P),true,false,"Touche son radio (0 : aucune)"),
    radio_tx=CreateClientConVar("pp_radio_tx_key",tostring(KEY_I),true,false,"Touche de bascule entre les deux radios"),
	utility_pack=CreateClientConVar("pp_utility_pack_key","0",true,false,"Touche de bascule du propulseur"),
    eyes=CreateClientConVar("pp_eyes_key","0",true,false,"Touche des implants oculaires (0 : touche Zoom actuelle)"),
}
local controlDefaults={radial=KEY_G,radio_mic=KEY_O,radio_audio=KEY_P,radio_tx=KEY_I,eyes=0,utility_pack=0}
local generalKeys={{"radial","Menu radial"},{"radio_mic","Micro de la radio"},{"radio_audio","Son de la radio"},
    {"radio_tx","Radio utilisée pour parler"},{"eyes","Implants oculaires"},{"utility_pack","Activer ou désactiver le propulseur"}}
local squadGroups={
    {title="Communications", config="Communications", request="RequestCommunication"},
    {title="Ordres", config="Commands", request="RequestCommand"}
}
local squadControls,squadByAction,squadByKey={},{},{}
local radioDefaultsMigrated=CreateClientConVar("pp_radio_key_defaults_v1","0",true,false)
function PPChar.GetControlKey(id)
    if id=="radial" then return PPChar.GetRadialKey() end
    local cv=controlBindings[id] local key=cv and cv:GetInt() or 0
    if key<KEY_0 or key>KEY_LAST or key==KEY_ESCAPE or key==KEY_BACKQUOTE then return 0 end
    return key
end
function PPChar.GetSquadActionKey(group,action)
    local controls=squadByAction[group]
    return controls and PPChar.GetControlKey(controls[action]) or 0
end

local function rebuildSquadKeys()
    local reserved={}
    for _,item in ipairs(generalKeys) do reserved[PPChar.GetControlKey(item[1])]=true end
    local actions={}
    for _,entry in ipairs(squadControls) do
        local key=PPChar.GetControlKey(entry[1])
        if key~=0 and not reserved[key] then
            if actions[key]==nil then actions[key]=entry else actions[key]=false end
        end
    end
    squadByKey=actions
end

local oldPingBindings = {
	["Ping (Normal)"] = "Hotkeys.Escouades - Désigner une position",
	["Ping (Enemy)"] = "Hotkeys.Escouades - Désigner un ennemi",
}

local function importPingKey(control, action)
	local key = oldPingBindings[action]
	if not key or control:GetInt() ~= 0 or cookie.GetNumber("pp.import." .. key, 0) ~= 0 then return end
	local saved = cookie.GetNumber(key, 0)
	if saved < KEY_0 or saved > KEY_LAST or saved == KEY_ESCAPE or saved == KEY_BACKQUOTE then return end
	control:SetInt(saved)
	cookie.Set("pp.import." .. key, "1")
end

local function registerSquadControls()
    if not SquadSystem or not SquadSystem.Config then return end
    for _,entry in ipairs(squadControls) do
        local id=entry[1]
        cvars.RemoveChangeCallback(controlBindings[id]:GetName(),"PPChar.SquadKeys")
        controlBindings[id],controlDefaults[id]=nil,nil
    end
    squadControls,squadByAction={},{}
    for _,group in ipairs(squadGroups) do
        local commands=SquadSystem.Config[group.config] or {}
        local ids={}
        for action in pairs(commands) do ids[#ids+1]=action end
        table.sort(ids,function(a,b)
            local left,right=commands[a].label or a,commands[b].label or b
            if left==right then return a<b end
            return left<right
        end)
        local controls={}
        for _,action in ipairs(ids) do
            local id="squad_"..string.lower(group.config).."_"..util.CRC(action)
            local label=commands[action].label or action
            controlBindings[id]=CreateClientConVar("pp_"..id,"0",true,false,"Touche d’escouade")
			if group.config == "Communications" then importPingKey(controlBindings[id], action) end
            controlDefaults[id]=0
            controls[action]=id
            squadControls[#squadControls+1]={id,label,title=group.title,request=group.request,action=action}
            cvars.AddChangeCallback(controlBindings[id]:GetName(),rebuildSquadKeys,"PPChar.SquadKeys")
        end
        squadByAction[group.config]=controls
    end
    rebuildSquadKeys()
end

cvars.AddChangeCallback(binding:GetName(),rebuildSquadKeys,"PPChar.SquadKeys")
for _,cv in pairs(controlBindings) do cvars.AddChangeCallback(cv:GetName(),rebuildSquadKeys,"PPChar.SquadKeys") end
hook.Add("SquadSystem.Loaded","PPChar.SquadKeys",registerSquadControls)
timer.Simple(0,registerSquadControls)
function PPChar.GetEyeControlKey()
    local key=PPChar.GetControlKey("eyes")
    if key~=0 then return key end
    local name=input.LookupBinding("+zoom")
    return name and input.GetKeyCode(name) or 0
end
function PPChar.IsEyeControlBind(bind)
    return PPChar.GetControlKey("eyes")==0 and isstring(bind) and bind:lower():find("+zoom",1,true)~=nil
end
local eyesHeld
local eyesButton
local function eyeActor(ply)
    local critical=PP_Core and PP_Core.Critical
    local actor=critical and critical.OwnActor and critical.ActorKey and critical.ActorKey(critical.OwnActor)
    if not actor then actor=PP_Augmentations and PP_Augmentations.CharacterID and PP_Augmentations.CharacterID(ply) or 0 end
    local eye=PP_Augmentations and PP_Augmentations.EyeID and PP_Augmentations.EyeID(ply) or 0
    return tostring(actor)..":"..tostring(eye)
end
local function controlInputBlocked(ply)
    if system and system.HasFocus and not system.HasFocus() then return true end
    if PPChar.CapturingControl or PPChar.CapturingRadialKey or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return true end
    local focus=vgui.GetKeyboardFocus()
    if IsValid(focus) and focus.GetClassName and focus:GetClassName()=="DTextEntry" then return true end
    return vgui.CursorVisible() and not (PPReprint and PPReprint.IsDownedHUD and PPReprint.IsDownedHUD(ply))
end
hook.Add("PlayerButtonDown","PPChar.SquadKeys",function(ply,key)
    local action=squadByKey[key]
    if not action or ply~=LocalPlayer() or not IsFirstTimePredicted() or controlInputBlocked(ply) then return end
    if not ply:Alive() or not ply.GetSquad or not ply:GetSquad() then return end
    if action.request=="RequestCommand" and (not ply.IsSquadLeader or not ply:IsSquadLeader()) then return end
    local squads=SquadSystem
    if squads and isfunction(squads[action.request]) then squads[action.request](squads,action.action) end
end)
local packKeyHeld
hook.Add("PlayerButtonDown", "pp/controls/toggle-pack", function(ply, key)
	local binding = PPChar.GetControlKey("utility_pack")
	if ply ~= LocalPlayer() or binding == 0 or key ~= binding or packKeyHeld == key then return end
	if not IsFirstTimePredicted() or controlInputBlocked(ply) then return end
	packKeyHeld = key
	hook.Run("PP.Equipment.TogglePack", ply)
end)

hook.Add("PlayerButtonUp", "pp/controls/toggle-pack", function(ply, key)
	if ply == LocalPlayer() and key == packKeyHeld then packKeyHeld = nil end
end)

local function cancelEyeControl()
    if not eyesHeld then return end
    local ply=eyesHeld.ply
    eyesHeld=nil
    hook.Run("PP.Eyes.ControlCancelled",ply)
end
local function eyeHoldValid()
    if not eyesHeld then return false end
    if eyesHeld.ply~=LocalPlayer() or not IsValid(eyesHeld.ply) or controlInputBlocked(eyesHeld.ply)
        or eyesHeld.key~=PPChar.GetEyeControlKey() or eyesHeld.binding~=PPChar.GetControlKey("eyes")
        or eyesHeld.actor~=eyeActor(eyesHeld.ply) then cancelEyeControl() return false end
    return true
end
function PPChar.AdmitEyeControl(ply,pressed)
    if not pressed then eyesHeld=nil return true end
    local key=PPChar.GetEyeControlKey()
    if ply~=LocalPlayer() or not IsValid(ply) or not key or key<=0 or controlInputBlocked(ply) then cancelEyeControl() return false end
    eyesHeld={ply=ply,key=key,binding=PPChar.GetControlKey("eyes"),actor=eyeActor(ply)}
    return true
end
function PPChar.IsEyeControlDown()
    return eyeHoldValid() and input.IsButtonDown(eyesHeld.key) or false
end
hook.Add("PlayerButtonDown","PPChar.EyeControl",function(ply,key)
    if ply~=LocalPlayer() or eyesButton or PPChar.GetControlKey("eyes")==0 or key~=PPChar.GetEyeControlKey() or controlInputBlocked(ply) then return end
    eyesButton={ply=ply,key=key}
    hook.Run("PP.Eyes.Control",ply,true)
end)
hook.Add("PlayerButtonUp","PPChar.EyeControl",function(ply,key)
    if not eyesButton or ply~=eyesButton.ply or key~=eyesButton.key then return end
    eyesButton=nil
    PPChar.AdmitEyeControl(ply,false)
    hook.Run("PP.Eyes.Control",ply,false)
end)
hook.Add("Think","PPChar.EyeControl",function()
	if packKeyHeld and not input.IsButtonDown(packKeyHeld) then packKeyHeld = nil end
    if eyesHeld then eyeHoldValid() end
    if eyesButton and not input.IsButtonDown(eyesButton.key) then
        local ply=eyesButton.ply
        eyesButton=nil
        PPChar.AdmitEyeControl(ply,false)
        hook.Run("PP.Eyes.Control",ply,false)
    end
end)
hook.Add("PP_Critical_ActorChanged","PPChar.EyeControl",function(ply) if ply==LocalPlayer() then cancelEyeControl() end end)
function PPChar.SetControlKey(id,key)
    if id=="radial" then return PPChar.SetRadialKey(key) end
    local cv=controlBindings[id] key=tonumber(key)
    if not cv or not key or (key~=0 and (key<KEY_0 or key>KEY_LAST or key==KEY_ESCAPE or key==KEY_BACKQUOTE)) then return false end

    for other in pairs(controlBindings) do
        if other~=id and key~=0 and PPChar.GetControlKey(other)==key then return false end
    end
    if key~=0 and key==PPChar.GetRadialKey() then return false end
    if id=="eyes" and cv:GetInt()~=math.floor(key) then cancelEyeControl() end
    RunConsoleCommand(cv:GetName(),tostring(math.floor(key))) return true
end
local function migrateRadioDefaults()
    if radioDefaultsMigrated:GetBool() then return end
    for _,id in ipairs({"radio_mic","radio_audio"}) do
        if controlBindings[id]:GetInt()==0 then PPChar.SetControlKey(id,controlDefaults[id]) end
    end
    RunConsoleCommand(radioDefaultsMigrated:GetName(),"1")
end
timer.Simple(0,migrateRadioDefaults)
local function openKeySettings(title,keys,parent)
    if not PP or not PP.UI then return end
    local UI=IsValid(parent) and (PP.UI.Modern or PP.UI) or PP.UI
    local embedded=IsValid(parent)
    local f=embedded and UI.Canvas(parent) or UI.Graphite.Frame(title,650,630)
    if embedded then f:Dock(FILL) end
    local scroll=UI.Scroll(f)
    scroll:Dock(FILL)
    local canvas=scroll:GetCanvas()
    f.OnRemove=function() PPChar.CapturingRadialKey=false PPChar.CapturingControl=nil end
    f.BackOrLeave=function()
        if not PPChar.CapturingControl then return end
        PPChar.CapturingControl=nil
        PPChar.CapturingRadialKey=false
        return true
    end
    f.OnKeyCodePressed=function(_,key)
        local id=PPChar.CapturingControl
        if not id then if key==KEY_ESCAPE and not embedded then UI.HandleEscape() end return end
        if key==KEY_ESCAPE then return f:BackOrLeave() end
        if PPChar.SetControlKey(id,key) then PPChar.CapturingControl=nil PPChar.CapturingRadialKey=false
        else notification.AddLegacy("Touche réservée ou déjà utilisée.",NOTIFY_ERROR,3) end
        return true
    end
    UI.Label(canvas,"Cliquez sur une commande pour changer sa touche. Un clic droit rétablit sa valeur par défaut.","body","secondary")
    local S=UI.Scale
    local section
    local group=canvas
    local edge=UI.Themes.menu.line
    local face=UI.Themes.menu.raised
    for _,item in ipairs(keys) do
        local id,label=item[1],item[2]
        if item.title and item.title~=section then
            section=item.title
            if embedded then
                group=UI.FormSection(canvas)
                group:DockMargin(0,0,S(7),S(13))
                group:DockPadding(S(16),S(9),S(16),S(8))
                group.PPExtraHeight=S(9)+S(8)
                group.Paint=function(_,w,h)
                    if UI.PaintPalette then
                        UI.Surface(0,0,w,h,"line",110)
                        UI.Surface(1,1,w-2,h-2,"background")
                        return
                    end
                    draw.RoundedBox(S(12),0,0,w,h,edge)
                    draw.RoundedBox(S(11),1,1,w-2,h-2,face)
                end
            end
            UI.Section(group,section)
        end
        local button=UI.Button(group,label,function()
            PPChar.CapturingControl=id PPChar.CapturingRadialKey=true
            if embedded and parent.PPFocus then parent.PPFocus() else f:RequestFocus() end
        end)
        button:Dock(TOP)
        button:DockMargin(0,0,S(5),S(7))
        button:SetTall(S(62))
        button.Paint=function(p,w,h)
            local capturing=PPChar.CapturingControl==id
            local key=PPChar.GetControlKey(id)
            local zoom=id=="eyes" and key==0 and PPChar.GetEyeControlKey() or 0
            if p.PPBindingKey~=key or p.PPZoomKey~=zoom or p.PPListening~=capturing or p.PPRowWidth~=w then
                p.PPBindingKey,p.PPZoomKey,p.PPListening,p.PPRowWidth=key,zoom,capturing,w
                local name=key>0 and string.upper(input.GetKeyName(key) or tostring(key)) or "Non assignée"
                if id=="eyes" and key==0 then
                    local zoomName=zoom>0 and input.GetKeyName(zoom)
                    name=zoomName and ("Zoom ("..string.upper(zoomName)..")") or "Zoom"
                end
                if capturing then name="Touche… · Échap annule" end
                p.PPKeyLabel=name
                p.PPKeyWidth=math.max(S(52),UI.Measure(name,"body")+S(26))
                p.PPNameLines,p.PPLineHeight=UI.Wrap(label,"medium",math.max(S(40),w-p.PPKeyWidth-S(54)))
                p:SetTall(math.max(S(62),#p.PPNameLines*p.PPLineHeight+S(20)))
            end
            if UI.PaintPalette then
                UI.Surface(0,0,w,h,capturing and "amber" or "line",capturing and 200 or 105)
                UI.Surface(1,1,w-2,h-2,capturing and "hover" or p:IsHovered() and "raised" or "surface")
            elseif embedded then
                draw.RoundedBox(S(9),0,0,w,h,capturing and UI.Color("cyan") or edge)
                draw.RoundedBox(S(8),1,1,w-2,h-2,UI.Color(capturing and "hover" or p:IsHovered() and "raised" or "surface"))
            else
                UI.Surface(0,0,w,h,capturing and "hover" or p:IsHovered() and "raised" or "surface")
            end
            local color=capturing and "cyan" or "secondary"
            local chipX=w-p.PPKeyWidth-S(14)
            local chipH=S(36)
            local chipY=math.floor((h-chipH)/2)
            UI.Surface(chipX,chipY,p.PPKeyWidth,chipH,color,capturing and 190 or 95)
            UI.Surface(chipX+1,chipY+1,p.PPKeyWidth-2,chipH-2,"background",255)
            UI.Text(p.PPKeyLabel,"body",chipX+p.PPKeyWidth/2,h/2,capturing and "cyan" or "text",TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            local top=(h-#p.PPNameLines*p.PPLineHeight)/2
            for i,line in ipairs(p.PPNameLines) do UI.Text(line,"medium",S(18),top+(i-1)*p.PPLineHeight,"text") end
            return true
        end
        button.DoRightClick=function()
            if not PPChar.SetControlKey(id,controlDefaults[id]) then
                notification.AddLegacy("Cette touche est déjà utilisée.",NOTIFY_ERROR,3)
            end
        end
    end
    return f
end

function PPChar.OpenControlSettings(parent)
    return openKeySettings("Touches · Projet Patate",generalKeys,parent)
end

function PPChar.OpenSquadControlSettings(parent)
    registerSquadControls()
    return openKeySettings("Touches d’escouade",squadControls,parent)
end

function PPChar.OpenAllControlSettings(parent)
    registerSquadControls()
    local keys={}
    for i,item in ipairs(generalKeys) do
        keys[i]=i==1 and {item[1],item[2],title="Touches du serveur"} or item
    end
    for _,item in ipairs(squadControls) do keys[#keys+1]=item end
    return openKeySettings("Commandes",keys,parent)
end

