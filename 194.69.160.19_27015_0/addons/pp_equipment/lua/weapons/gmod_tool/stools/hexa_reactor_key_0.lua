-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/gmod_tool/stools/hexa_reactor_key.lua
TOOL.AddToMenu = false
TOOL.Category = "Hexa-Core"
TOOL.Name     = "#tool.hexa_reactor_key.name"

TOOL.ClientConVar["key"]    = "7"
TOOL.ClientConVar["toggle"] = "1"

TOOL.ClientConVar["radius"] = "197"

local RADIUS_CHOICES = {
    { mult = 1, value = 197, name = "Standard"   },
    { mult = 2, value = 394, name = "Large"      },
    { mult = 3, value = 591, name = "Very large" },
    { mult = 4, value = 788, name = "Huge"       },
    { mult = 5, value = 985, name = "Maximum"    },
}

TOOL.ClientConVar["profile"] = "2"

local PROFILE_CHOICES = {
    { key = 1, name = "Hardened", hint = "takes 30% less, rebuilds slower" },
    { key = 2, name = "Balanced", hint = "balanced resistance and rebuild speed"          },
    { key = 3, name = "Reactive", hint = "rebuilds 60% faster, takes more" },
}

if CLIENT then
    language.Add("tool.hexa_reactor_key.name", "Télécommande du réacteur")
    language.Add("tool.hexa_reactor_key.desc", "Configurer un réacteur Hexa-Core : touche du pavé numérique et rayon du bouclier.")
    language.Add("tool.hexa_reactor_key.0",    "Gauche pour appliquer les réglages · Droite pour retirer la touche")

    function TOOL.BuildCPanel(panel)
        local UI=PP and PP.UI
        if not UI then return end
        local function number(name,fallback)
            local cv=GetConVar(name)
            return cv and cv:GetInt() or fallback
        end
        local current=number("hexa_reactor_key_radius",197)
        local pick=RADIUS_CHOICES[1]
        for _,choice in ipairs(RADIUS_CHOICES) do
            if math.abs(choice.value-current)<math.abs(pick.value-current) then pick=choice end
        end

        if pick.value~=current then RunConsoleCommand("hexa_reactor_key_radius",tostring(pick.value)) end
        local radius,profiles={},{}
        for _,choice in ipairs(RADIUS_CHOICES) do
            radius[#radius+1]={key=choice.value,label=string.format("×%d · %s (%d unités)",choice.mult,choice.name,choice.value)}
        end
        for _,choice in ipairs(PROFILE_CHOICES) do
            profiles[#profiles+1]={key=choice.key,label=choice.name.." · "..choice.hint}
        end
        local form=UI.Tools.Form("Générateur de bouclier","Clic gauche : appliquer. Clic droit : retirer la touche.",{
            {id="key",type="key",label="Touche de commande",default=7,
                read=function() return number("hexa_reactor_key_key",7) end,
                changed=function(value) RunConsoleCommand("hexa_reactor_key_key",tostring(value)) end},
            {id="toggle",type="toggle",label="Basculer le bouclier · désactivé : maintenir la touche",
                read=function() return number("hexa_reactor_key_toggle",1)~=0 end,
                changed=function(value) RunConsoleCommand("hexa_reactor_key_toggle",value and "1" or "0") end},
            {id="radius",type="choice",label="Rayon du bouclier",choices=radius,
                read=function() return number("hexa_reactor_key_radius",pick.value) end,
                changed=function(value) RunConsoleCommand("hexa_reactor_key_radius",tostring(value)) end},
            {id="profile",type="choice",label="Profil du champ",choices=profiles,
                read=function()
                    local value=number("hexa_reactor_key_profile",2)
                    for _,choice in ipairs(PROFILE_CHOICES) do if choice.key==value then return value end end
                    return 2
                end,
                changed=function(value) RunConsoleCommand("hexa_reactor_key_profile",tostring(value)) end}
        },{
            "Le serveur fixe le rayon maximal (985 par défaut) et réserve ces réglages aux administrateurs sauf configuration contraire.",
            "Chaque profil échange résistance et vitesse de reconstruction. Coupez puis rallumez le champ pour appliquer le rayon et le profil."
        })
        panel:AddItem(form)
    end
end

local function isReactor(ent)
    return IsValid(ent) and ent:GetClass() == "ent_hexa_reactor"
end

local function denied(ent, ply)
    if not ent.CanPlayerConfigure then return false end
    if ent:CanPlayerConfigure(ply) then return false end
    ply:ChatPrint("Vous ne pouvez pas configurer ce réacteur Hexa-Core.")
    return true
end

function TOOL:LeftClick(trace)
    local ent = trace.Entity
    if not isReactor(ent) then return false end
    if CLIENT then return true end

    local ply    = self:GetOwner()
    if denied(ent, ply) then return false end

    local key    = self:GetClientNumber("key", 7)
    local toggle = self:GetClientNumber("toggle", 1) ~= 0

    if ent.hexaNumpadID then
        numpad.Remove(ent.hexaNumpadID)
        ent.hexaNumpadID = nil
    end
    if ent.hexaNumpadIDUp then
        numpad.Remove(ent.hexaNumpadIDUp)
        ent.hexaNumpadIDUp = nil
    end

    if toggle then
        ent.hexaNumpadID = numpad.OnDown(ply, key, "HexaReactorToggle", ent)
    else
        ent.hexaNumpadID = numpad.OnDown(ply, key, "HexaReactorOn", ent)
        ent.hexaNumpadIDUp = numpad.OnUp(ply, key, "HexaReactorOff", ent)
    end

    local msg = "Réacteur Hexa-Core associé à la touche du pavé numérique " .. key ..
        (toggle and " (bascule)" or " (maintien)")

    if ent.ApplyShieldRadius then
        local allowed = ent.CanConfigureField and ent:CanConfigureField(ply)
            or (ent.CanSetShieldRadius and ent:CanSetShieldRadius(ply))
        if allowed then
            local wanted = self:GetClientNumber("radius", ent.BASE_SHIELD_RADIUS or 197)
            local before = ent:GetShieldRadius()
            local final  = ent:ApplyShieldRadius(wanted)

            msg = msg .. ", rayon du bouclier " .. final
            if final ~= math.floor(wanted) then
                msg = msg .. " (valeur demandée " .. math.floor(wanted) .. ")"
            end

            local pChanged = false
            if ent.ApplyFieldProfile then
                local pBefore = ent:GetFieldProfileID()
                local pFinal  = ent:ApplyFieldProfile(self:GetClientNumber("profile", 2))
                local prof    = (CORAL_FIELD_PROFILES or {})[pFinal]
                msg = msg .. ", " .. (prof and prof.name or "?") .. " pour le profil du champ"
                pChanged = pFinal ~= pBefore
            end

            if (final ~= before or pChanged) and ent:GetDeployed() then
                msg = msg .. ". Abaissez puis relevez le champ pour appliquer les réglages"
            end
        else
            msg = msg .. ". Les réglages du champ sont réservés aux administrateurs"
        end
    end

    ply:ChatPrint(msg .. ".")
    return true
end

function TOOL:RightClick(trace)
    local ent = trace.Entity
    if not isReactor(ent) then return false end
    if CLIENT then return true end

    local ply = self:GetOwner()
    if denied(ent, ply) then return false end

    if ent.hexaNumpadID then
        numpad.Remove(ent.hexaNumpadID)
        ent.hexaNumpadID = nil
    end
    if ent.hexaNumpadIDUp then
        numpad.Remove(ent.hexaNumpadIDUp)
        ent.hexaNumpadIDUp = nil
    end

    ply:ChatPrint("La touche du réacteur Hexa-Core a été retirée.")
    return true
end

if SERVER then
    local function toggle(ply, ent)
        if not isReactor(ent) then return false end
        ent:Toggle(not ent:GetDeployed())
        return true
    end

    local function turnOn(ply, ent)
        if not isReactor(ent) then return false end
        ent:Toggle(true)
        return true
    end

    local function turnOff(ply, ent)
        if not isReactor(ent) then return false end
        ent:Toggle(false)
        return true
    end

    numpad.Register("HexaReactorToggle", toggle)
    numpad.Register("HexaReactorOn",     turnOn)
    numpad.Register("HexaReactorOff",    turnOff)
end

