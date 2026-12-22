-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/entries/client/hexa_shield_color.lua
return function(...)
local BASE_HUE = 28

local PRESETS = {
    { name = "AMBER",   hue = 28  },
    { name = "RED",     hue = 0   },
    { name = "GOLD",    hue = 48  },
    { name = "GREEN",   hue = 120 },
    { name = "CYAN",    hue = 180 },
    { name = "BLUE",    hue = 215 },
    { name = "VIOLET",  hue = 275 },
    { name = "MAGENTA", hue = 310 },
}

local COLOR_TABS={
    {id="shield",label="Émetteur",hue="hexashield_color",sat="hexashield_saturation"},
    {id="palisade",label="Palissade",hue="hexapalisade_color",sat="hexapalisade_saturation"}
}
local colorTab=1
local function ReadNumber(name,fallback,floating)
    local cv=GetConVar(name)
    if not cv then return fallback end
    return floating and cv:GetFloat() or cv:GetInt()
end
local function ApplyHue(targetHue,tab)
    RunConsoleCommand((tab or COLOR_TABS[colorTab]).hue,(targetHue-BASE_HUE)%360)
end
local function CurrentColor(tab)
    return HSVToColor((BASE_HUE+ReadNumber(tab.hue,0))%360,.85,1)
end
local function ApplyColor(tab,color)
    local hue,sat=ColorToHSV(color)
    ApplyHue(math.floor(hue),tab)
    RunConsoleCommand(tab.sat,math.floor(sat*100))
end

local colorPicker
local function OpenColorPicker()
    if not (PP and PP.UI) then return end
    if IsValid(colorPicker) then colorPicker:Remove() end
    local tab=COLOR_TABS[colorTab]
    colorPicker=PP.UI.ShieldColorWindow({
        title=tab.label.." · couleur",color=CurrentColor(tab),
        apply=function(color) ApplyColor(tab,color) end
    })
end
concommand.Add("hexashield_colors",OpenColorPicker)

local function BtnRect()
    if PP and PP.UI then return PP.UI.HUD.ShieldSettingsRect() end
    return 30,ScrH()*.34,222,46
end
local settingsPanel
local function BuildSettingsPanel()
    if not (PP and PP.UI) then return end
    local targets={}
    local presets={}
    for _,preset in ipairs(PRESETS) do presets[#presets+1]={key=preset.hue,label=preset.name} end
    for i,tab in ipairs(COLOR_TABS) do
        targets[i]={
            label=tab.label,
            description=i==1 and "Apparence du générateur portable." or "Apparence du réacteur Palissade.",
            color=function() return CurrentColor(tab) end,
            apply=function(color) ApplyColor(tab,color) end,
            fields={
                {id="hue",type="choice",label="Teinte",placeholder="Personnalisée",choices=presets,
                    read=function() return (BASE_HUE+ReadNumber(tab.hue,0))%360 end,
                    changed=function(value) ApplyHue(value,tab) end},
                {id="saturation",type="number",label="Saturation",min=0,max=100,decimals=0,
                    read=function() return ReadNumber(tab.sat,85) end,
                    changed=function(value) RunConsoleCommand(tab.sat,tostring(value)) end}
            }
        }
    end
    local effects={}
    for _,setting in ipairs({
        {"hexashield_fx_hud","Informations holographiques"},
        {"hexashield_fx_edges","Bords des panneaux"},
        {"hexashield_fx_grain","Grain"},
        {"hexashield_fx_outlines","Contours de mosaïque"},
        {"hexashield_fx_plasma","Filaments de plasma"},
        {"hexashield_fx_halo","Balayage lumineux"},
        {"hexashield_fx_particles","Particules verticales"},
        {"hexashield_fx_core","Cœur énergétique"}
    }) do
        local name=setting[1]
        effects[#effects+1]={id=name,type="toggle",label=setting[2],
            read=function() return ReadNumber(name,0)~=0 end,
            changed=function(value) RunConsoleCommand(name,value and "1" or "0") end}
    end
    return PP.UI.ShieldSettings({
        active=colorTab,selected=function(index) colorTab=index end,targets=targets,
        sections={
            {id="quality",title="Qualité",fields={
                {id="quality",type="choice",label="Niveau de détail",choices={
                    {key=-1,label="Automatique"},{key=0,label="Complet"},{key=1,label="Réduit"},{key=2,label="Minimal"}},
                    read=function()
                        local value=ReadNumber("hexashield_quality",-1)
                        return (value==-1 or value==0 or value==1) and value or 2
                    end,
                    changed=function(value) RunConsoleCommand("hexashield_quality",value) end},
                {id="refraction",type="number",label="Réfraction",min=0,max=.05,decimals=3,
                    read=function() return ReadNumber("hexashield_refraction",0,true) end,
                    changed=function(value) RunConsoleCommand("hexashield_refraction",tostring(value)) end}
            }},
            {id="effects",title="Effets",fields=effects}
        }
    })
end

local panelX, panelY
local ctxOpen   = false
local btnHover  = false
local btnLatch  = false

local function OpenSettings()
    if IsValid(settingsPanel) then
        settingsPanel:Remove()
        settingsPanel = nil
        return
    end
    settingsPanel = BuildSettingsPanel()
    if IsValid(settingsPanel) and panelX and panelY then
        settingsPanel:SetPos(panelX, panelY)
    end
end

local ctxSent = nil
local function TellServerContext(open)
    if ctxSent == open then return end
    ctxSent = open
    net.Start("HexaShield_ContextState")
    net.WriteBool(open)
    net.SendToServer()
end

hook.Add("OnContextMenuOpen", "HexaShield_SettingsOpen", function()
    ctxOpen  = true
    btnLatch = false
    TellServerContext(true)
end)

hook.Add("OnContextMenuClose", "HexaShield_SettingsClose", function()
    ctxOpen = false
    if IsValid(settingsPanel) then
        panelX, panelY = settingsPanel:GetPos()
        settingsPanel:Remove()
        settingsPanel = nil
    end

    timer.Simple(0.4, function()
        if not ctxOpen then TellServerContext(false) end
    end)
end)

local fireBlockUntil = 0

hook.Add("CreateMove", "HexaShield_HoldFireInContextMenu", function(cmd)

    if ctxOpen or vgui.CursorVisible() then

        fireBlockUntil = CurTime() + 0.4
    end
    if CurTime() >= fireBlockUntil then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "weapon_coral_shield" then return end
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
end)

hook.Remove("HUDPaint", "HexaShield_SettingsButton")

local TARGETS = { ent_coral_shield = true, ent_hexa_reactor = true }

properties.Remove("hexashield_color_pick")

end

