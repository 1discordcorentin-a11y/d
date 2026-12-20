-- oink.industries
-- lua source: addons/[glide]nitro/lua/glide/autoload/nitrous.lua
-- Files under `lua/glide/autoload/` runs after
-- all Glide files have been included.
AddCSLuaFile( "glide/autoload/nitrous.lua" )

-- You can safely access the `Glide` global table in here.
--Glide.Print( "Hello from the %s extension!", "example" )

--[[----------------------------------------
Example: Add panel on the extensions page
------------------------------------------]]

-- To show a custom panel on the Config. "Extensions" tab,
-- add a function to the "GlideConfigExtensions" list.
-- Replace `MyAddonExample` with the name of your addon.
-- list.Set( "GlideConfigExtensions", "Circular Functions", function( config, panel )

--     -- `config` is a alias to `Glide.Config`.
--     -- It has some functions that you can use to
--     -- populate the panel with your own settings.

--     config.CreateButton( panel, "A button", function()
--         chat.AddText( "Button pressed!" )
--     end )

--     config.CreateToggle( panel, "A toggle", false, function( value )
--         chat.AddText( "Toggle value: " .. tostring( value ) )
--     end )

--     config.CreateHeader( panel, "Custom header" )

--     config.CreateSlider(
--         panel,
--         "A slider",
--         5, -- start value
--         1, -- min. value
--         10, -- max. value
--         2, -- number of decimal digits
--         function( value )
--             chat.AddText( "Slider value: " .. tostring( value ) )
--         end
--     )

--     local options = {
--         "Option 1", "Option 2", "Option 3"
--     }

--     local selectedOption = 2

--     config.CreateCombo( panel, "A combo box", options, selectedOption, function( index )
--         chat.AddText( "Selected option: " .. options[index] )
--     end )
-- end )


--[[----------------------------------------
Example: Custom input groups and actions
------------------------------------------]]

-- You can create a new input group like this:
--Glide.SetupInputGroup( "example_controls" )

-- Then, add a input action to be triggered when a key is pressed like this:

Glide.AddInputAction( "land_controls", "use_nitrous", KEY_LALT )

local ALLOWED_CLASSES = {
    'base_glide_car',
    'base_glide_bike',
    'base_glide_tank',
    'base_glide_motorcycle',
}

local SUBCLASSES_CLASSES = {
    'base_glide_motorcycle',
    'base_glide_tank',
}

-- local CONVARS = {
--     ['glide_cf_nitrous_power'] = {
--         isReplicated = true,
--         isArchived = true,
--         default = 5,
--         min = 1,
--         max = 10,
--         description = "The power multiplier for nitrous."
--     },
--     ['glide_cf_nitrous_depletion_rate'] = {
--         isReplicated = true,
--         isArchived = true,
--         default = 0.5,
--         min = 0.01,
--         max = 1,
--         description = "The rate at which nitrous depletes when in use."
--     },
--     ['glide_cf_nitrous_regen_rate'] = {
--         isReplicated = true,
--         isArchived = true,
--         default = 0.1,
--         min = 0.01,
--         max = 1,
--         description = "The rate at which nitrous regenerates when not in use."
--     },
--     ['glide_cf_nitrous_regen_delay'] = {
--         isReplicated = true,
--         isArchived = true,
--         default = 2,
--         min = 0.1,
--         max = 10,
--         description = "The delay before nitrous starts regenerating after use."
--     },
--     ['glide_cf_nitrous_burst'] = {
--         isReplicated = true,
--         isArchived = true,
--         default = false,
--         min = 0,
--         max = 1,
--         description = "Enable nitrous burst mode."
--     }
-- }

-- local DEPLETION_RATE = 0.5
-- local REGEN_RATE = 0.1
-- local REGEN_DELAY = 2
-- local PITCH_CHANGE_FREQUENCY = 1 -- change for faster shift in pitch
-- local PITCH_MULTIPLIER = 0.2 -- multiplier for pitch when nitrous in use :^)
-- local BURST = false

local function createCV( name, default, min, max, flags, description )
    if CLIENT then
        return CreateClientConVar( name, default, game.SinglePlayer(), false, description, min or 0, max or 1 )
    else
        return CreateConVar( name, default, flags or { FCVAR_REPLICATED }, description, min or 0, max or 1 ) 
    end
end

local TOGGLE_NITROUS = CreateConVar( "glide_cf_nitrous_toggle", 1,  { FCVAR_REPLICATED }, "Включить/выключить закись азота.", 0, 1 )
local POWER = CreateConVar( "glide_cf_nitrous_power", 3,  {FCVAR_REPLICATED }, "Множитель мощности закиси азота.", 1, 10 )
local DEPLETION_RATE = CreateConVar( "glide_cf_nitrous_depletion_rate", 0.01,  { FCVAR_REPLICATED }, "Скорость расхода закиси азота при использовании.", 0.01, 1 )
local REGEN_RATE = CreateConVar( "glide_cf_nitrous_regen_rate", 1,  { FCVAR_REPLICATED }, "Скорость восстановления закиси азота, когда она не используется.", 0.01, 1 )
local REGEN_DELAY = CreateConVar( "glide_cf_nitrous_regen_delay", 0,  { FCVAR_REPLICATED }, "Задержка перед началом восстановления закиси азота после использования.", 0.1, 10 )
local BURST = CreateConVar( "glide_cf_nitrous_burst", 0,  { FCVAR_REPLICATED }, "Включить режим рывка (burst) для закиси азота.", 0, 1 )
local SETTING_OVERRIDE = CreateConVar( "glide_cf_nitrous_setting_override", 1,  { FCVAR_REPLICATED }, "Если включено, серверные настройки закиси азота применяются ко всем машинам и не могут быть изменены, пока не будет отключено.", 0, 1 )

local TOGGLE_HEALTH_BAR = CreateClientConVar( "glide_cf_toggle_health_bar", 1, true, false, "Включить индикатор здоровья." )
local CRITICAL_DAMAGE_NOTIFICATION = CreateClientConVar( "glide_cf_critical_damage_notification", 1, true, false, "Включить уведомление о критическом повреждении." )
local CRITICAL_DAMAGE_MUTE = CreateClientConVar( "glide_cf_critical_damage_mute", 0, true, false, "Отключить звук при критическом повреждении." )
local TAILLIGHT_EFFECTS = CreateClientConVar( "glide_cf_nitrous_taillight_effects", 0, true, false, "Включить эффекты задних фонарей при использовании закиси азота." )

local PITCH_MULTIPLIER = 0.2 -- multiplier for pitch when nitrous in use :^)
local COLOR = Color(35, 204, 255)

local clmp = math.Clamp
    
local STARTSOUND = "glide_nitrous/nitrous_burst.wav"
local LOOPINGSOUND = "glide_nitrous/nitrous_active.wav"
local ENDSOUND = "glide_nitrous/nitrous_activation_whine.wav"
local EMPTYSOUND = "glide_nitrous/nitrous_empty.wav"

local READYBURSTSOUND = "glide_nitrous/nitrous_burst/ready/ready.wav"

--THESE SOUNDS MUST BE A TABLE
local STARTBURSTSOUND = {
    "glide_nitrous/nitrous_burst/start1.wav",
    "glide_nitrous/nitrous_burst/start2.wav",
    "glide_nitrous/nitrous_burst/start3.wav",
    "glide_nitrous/nitrous_burst/start4.wav",
    "glide_nitrous/nitrous_burst/start5.wav",
    "glide_nitrous/nitrous_burst/start6.wav",
    "glide_nitrous/nitrous_burst/start7.wav",
    "glide_nitrous/nitrous_burst/start8.wav"
}
local STARTBURSTANNOTATIONSOUND = {
    "glide_nitrous/nitrous_burst/annotation/startannotation1a.wav",
    "glide_nitrous/nitrous_burst/annotation/startannotation2a.wav",
    "glide_nitrous/nitrous_burst/annotation/startannotation3a.wav",
    "glide_nitrous/nitrous_burst/annotation/startannotation4a.wav",
    "glide_nitrous/nitrous_burst/annotation/startannotation5a.wav",
    "glide_nitrous/nitrous_burst/annotation/startannotation6a.wav",
    "glide_nitrous/nitrous_burst/annotation/startannotation7a.wav",
    "glide_nitrous/nitrous_burst/annotation/startannotation8a.wav",
    "glide_nitrous/nitrous_burst/annotation/startannotation9a.wav",
    "glide_nitrous/nitrous_burst/annotation/startannotation10a.wav"
}

local CRITICALDAMAGESOUND = "glide_healthbar/criticaldamage.wav"

if SERVER then
    util.AddNetworkString( "glide_cf_update_convar" )
    
    function updateConvar( convarName, convarValue )
        local convar = GetConVar( convarName )
        if not convar then return end
        
        convar:SetString( convarValue )
    end
    
    net.Receive( "glide_cf_update_convar", function( len, ply )
        if not ply:IsSuperAdmin() then return end
        
        local convarName = net.ReadString()
        local convarValue = net.ReadString()
        
        updateConvar( convarName, convarValue )
    end )
end

local function returnIsBurst( self )
    local result
    if SETTING_OVERRIDE:GetBool() then
        result = BURST:GetBool()
    else
        if self.NitrousBurst ~= nil then
            result = self.NitrousBurst
        else
            result = BURST:GetBool()
        end
    end
    
    return result
end

local function getNitrousAmount( self )
    local remainingAmount = self:GetNWFloat( 'NitrousAmount' )
    local isInUse = self:GetNWBool( 'NitrousInUse' )
    
    local dt = FrameTime()
    
    -- a vehicle could've overridden the static values :^)
    local depRate = ( SETTING_OVERRIDE:GetBool() and DEPLETION_RATE:GetFloat() ) or ( self.NitrousDepletionRate or DEPLETION_RATE:GetFloat() )
    local regRate = ( SETTING_OVERRIDE:GetBool() and REGEN_RATE:GetFloat() ) or ( self.NitrousRegenRate or REGEN_RATE:GetFloat() )
    local regDelay = ( SETTING_OVERRIDE:GetBool() and REGEN_DELAY:GetFloat() ) or ( self.NitrousRegenDelay or REGEN_DELAY:GetFloat() )
    
    return clmp( remainingAmount + (( isInUse and -( (depRate / 2) * dt )) or ( (CurTime() - self._nitrousLastUse > regDelay and ( (regRate / 2) * dt )) or 0 )), 0, 1 )
end

local function canUseNitrous( self, used )
    local isBurst = returnIsBurst( self )
    
    local inUse = self:GetNWBool( 'NitrousInUse' )
    local nitrousAmount = self:GetNWFloat( 'NitrousAmount' )
    
    if isBurst and nitrousAmount < 1 then return false end
    if not inUse and nitrousAmount <= 0 then return false end
    
    return true
end

function CFtoggleNitrous( self, bool, force )
    if self.NitrousEnabled == false then return end

    local inUse = self:GetNWBool( "NitrousInUse" )
    if bool == inUse then return end
    
    local emptysound = self.NitrousEmptySound or EMPTYSOUND
    
    local allowedToUse = force or canUseNitrous( self, bool )
    if not allowedToUse then return false end
    
    self._nitrousLastUse = CurTime()
    self:SetNWBool( "NitrousInUse", bool )
    
    local minTorque, maxTorque = self:GetMinRPMTorque(), self:GetMaxRPMTorque()
    local forwardTractionMax = self:GetForwardTractionMax()
    local sideTractionMin, sideTractionMax = self:GetSideTractionMin(), self:GetSideTractionMax()
    
    local pwr = ( SETTING_OVERRIDE:GetBool() and POWER:GetInt() ) or ( self.NitrousPower or POWER:GetInt() )
    
    self:SetMinRPMTorque( ( bool and minTorque * pwr ) or minTorque / pwr )
    self:SetMaxRPMTorque( ( bool and maxTorque * pwr ) or maxTorque / pwr )
    
    self:SetForwardTractionMax( ( bool and forwardTractionMax * pwr ) or forwardTractionMax / pwr )
    
    self:SetSideTractionMin( ( bool and sideTractionMin * pwr ) or sideTractionMin / pwr )
    self:SetSideTractionMax( ( bool and sideTractionMax * pwr ) or sideTractionMax / pwr )
    
    -- UV spikestrips support,
    -- We only update wheel params IF they're not bursted, otherwise it will reset the traction before they're reinflated :^)
    
    local canUpdateWheels = true 
    
    for _, v in pairs( self.wheels ) do
        if v.bursted then canUpdateWheels = false break end
    end
    
    if canUpdateWheels then self:UpdateWheelParameters() end
    
    return true
end

if CLIENT then
    
    cffunctions = true
    
    net.Receive( "cfnitrouscolor", function()
        local ent = net.ReadEntity()
        local r = net.ReadInt(9)
        local g = net.ReadInt(9)
        local b = net.ReadInt(9)
        local NitrousBurst = net.ReadBool()
        local NitrousEnabled = net.ReadBool()
        
        if IsValid(ent) then
            ent.NitrousColor = Color(r, g, b)
            ent.NitrousBurst = NitrousBurst
            ent:SetNWBool( 'NitrousEnabled', NitrousEnabled )
        end
    end)
    
    local size, x, y
    local nitrousAmount, hp = 0.1, 0.1
    
    local userInformed = false
    local userDepletionInformed = false
    local userCriticalDamageInformed = true --Prevent the sound playing when getting in the first time
    local userBurstNitrousReadyInformed = true --Prevent the sound playing when getting in the first time
    
    local function init( ent )
        if not ent.IsGlideVehicle then return end
        if not table.HasValue( ALLOWED_CLASSES, ent.BaseClass.ClassName ) then return end
        -- PrintTable(ent.stream)
        
        local oldParticleThink = ent.OnUpdateMisc
        local oldInputHandler = ent.OnSeatInput
        local glideBaseClass = ent.BaseClass
        local oldHUDDraw = ent.DrawVehicleHUD
        
        local startsound = ent.NitrousStartSound or STARTSOUND
        local loopingsound = ent.NitrousLoopingSound or LOOPINGSOUND
        local endsound = ent.NitrousEndSound or ENDSOUND
        
        local startburstsound = ent.NitrousStartBurstSound and ent.NitrousStartBurstSound[math.random(1, #ent.NitrousStartBurstSound)] or STARTBURSTSOUND[math.random(1, #STARTBURSTSOUND)]
        local startburstannotationsound = ent.NitrousStartBurstAnnotationSound and ent.NitrousStartBurstAnnotationSound[math.random(1, #ent.NitrousStartBurstAnnotationSound)] or STARTBURSTANNOTATIONSOUND[math.random(1, #STARTBURSTANNOTATIONSOUND)]
        
        ent.NitrousSounds = {}
        
        ent.NitrousSounds.Active = ent:CreateLoopingSound( "nitrousActive", loopingsound, 0, ent )
        ent.NitrousSounds.Active:PlayEx( 0, 100 )
        
        local vehiclePitch = 0
        local vehiclePitchTween = 0
        
        ent._usesSubclass = table.HasValue( SUBCLASSES_CLASSES, glideBaseClass.ClassName )
        
        local function onNitrous( self, bool )
            local pitchmultiplier = self.NitrousPitchMultiplier or PITCH_MULTIPLIER

            if self.stream and bool ~= (self._pitchChanged or false) then
                -- print(self.stream._changed)
                self._pitchChanged = bool
                vehiclePitch = (bool and vehiclePitch + pitchmultiplier) or vehiclePitch - pitchmultiplier
            end
            
            if not bool and not ent._lastUseNitrous then return end
            
            ent.NitrousSounds.Active:ChangeVolume( (bool and 1 or 0) )
            
            local burst = returnIsBurst( ent )
            
            if ent._lastUseNitrous ~= bool and bool then
                if burst then
                    ent:EmitSound( startburstsound, 75, 100, 1 )
                    ent:EmitSound( startburstannotationsound, 75, 100, 1 )
                else
                    ent:EmitSound( startsound, 75, 100, 1 )
                end
            end
            
            if ent._lastUseNitrous and not bool then
                ent:EmitSound( endsound, 75, 100, 1 )
            end
            
            if TAILLIGHT_EFFECTS:GetBool() then
                if ent.LightSprites then
                    for _, light in ipairs(ent.LightSprites) do
                        if light.type == "taillight" and light.offset then
                            local pos = ent:LocalToWorld(light.offset)
                            local emitter = ParticleEmitter(pos)
                            if not emitter then continue end
                            
                            local p = emitter:Add("effects/laser_tracer", pos)
                            if p then
                                -- p:SetVelocity(light.dir and light.dir * -50 or Vector(0, 0, 0))
                                p:SetVelocity(Vector(0, 0, 0))
                                p:SetLifeTime(0)
                                p:SetDieTime(0.2)
                                p:SetStartAlpha(255)
                                p:SetEndAlpha(0)
                                p:SetStartSize(5)
                                p:SetEndSize(5)
                                if light.color then
                                    p:SetColor(light.color.r, light.color.g, light.color.b)
                                else
                                    p:SetColor(255, 0, 0)
                                end
                                p:SetRoll(math.Rand(0, 360))
                            end
                            
                            emitter:Finish()
                        end
                    end
                end 
            end
            
            ent._lastUseNitrous = bool
            for _, v in ipairs( self.ExhaustOffsets ) do
                emit = true
                
                if v.ifBodygroupId then
                    emit = self:GetBodygroup( v.ifBodygroupId ) == ( v.ifSubModelId or 0 )
                end
                
                if emit then
                    
                    local eff = EffectData()
                    
                    local pos = self:LocalToWorld( v.pos )
                    local dir = -self:LocalToWorldAngles( v.ang or v.angle or Angle() ):Forward()
                    
                    local color = self.NitrousColor or COLOR
                    
                    --I'm crying rn
                    --LOL -aux
                    eff:SetRadius(color.r)
                    eff:SetHitBox(color.g)
                    eff:SetMaterialIndex(color.b)
                    
                    eff:SetOrigin( pos )
                    eff:SetStart( pos + dir * 10 )
                    eff:SetScale( 0.8 )
                    eff:SetFlags( 0 )
                    eff:SetColor( 1 )
                    eff:SetEntity( self )
                    
                    util.Effect( ( bool and "glide_nitrous" ) or "glide_tracer", eff )
                end
            end
        end
        
        function ent:OnUpdateMisc()
            local nitrousInUse = self:GetNWBool( "NitrousInUse" )
            -- if nitrousInUse then
            --     LocalPlayer():PrintMessage( HUD_PRINTCENTER , "Nitrous is in use!" )
            -- end

            if game.SinglePlayer() and gui.IsGameUIVisible() then return end
            
            onNitrous( self, nitrousInUse )
            oldParticleThink( self )
            
            if not self.stream then 
                vehiclePitch = 0
                vehiclePitchTween = 0
            else
                if vehiclePitch == 0 and self.stream.pitch > 0 then
                    -- print("STREAM PITCH:", self.stream.pitch)
                    vehiclePitch = self.stream.pitch
                    vehiclePitchTween = self.stream.pitch
                end
                
                local pitchmultiplier = self.NitrousPitchMultiplier or PITCH_MULTIPLIER
                
                if vehiclePitch > 0 then
                    vehiclePitchTween = Glide.ExpDecay( vehiclePitchTween, vehiclePitch, pitchmultiplier, FrameTime() )
                    self.stream.pitch = vehiclePitchTween
                end
                --print(vehiclePitchTween)
            end
        end
        
        function ent:DrawVehicleHUD( screenW, screenH )
            oldHUDDraw( self, screenW, screenH )
            
            local playerListWidth = ( self._usesSubclass and glideBaseClass.BaseClass.BaseClass.DrawVehicleHUD( self, screenW, screenH ) ) or ( glideBaseClass.BaseClass.DrawVehicleHUD( self, screenW, screenH ) or 1 )
            if not Glide.Config.showHUD then return end
            
            local GlideNitrousNoti, GlideNitrousEmptyNoti
            
            if not userInformed then
                userInformed = true
                -- if not ent.userInformed then
                -- ent.userInformed = true
                local notitext, notikeytext
                
                local nitrousNoti = "glide.nitrous.noti"
                local pbNoti = "glide.speedbreaker.noti"
                local bothNoti = "glide.nitrousandspeedbreaker.noti"
                
                notitext = nitrousNoti

                local key = Glide.Config:GetInputActionButton( "use_nitrous", "land_controls" )
                
                local nitrouskeyName = (key and input.GetKeyName(key)) or "NOT SET"
                local nitrouskeyString = "[ <color=61,183,255>" .. nitrouskeyName .. "</color> ] - " .. language.GetPhrase("glide.input.use_nitrous")
                local pbkeyName = "REPLACEME"
                local pbkeyString = "[ <color=61,183,255>" .. pbkeyName .. "</color> ] - " .. language.GetPhrase("glide.input.use_speedbreaker")
                
                if notitext == bothNoti then
                    notikeytext = nitrouskeyString .. "\n" .. pbkeyString
                elseif notitext == nitrousNoti then
                    notikeytext = nitrouskeyString
                elseif notitext == pbNoti then
                    notikeytext = pbkeyString
                end
                
                -- if nitrouskeyName or pbkeyName then
                if nitrouskeyName then
                    Glide.Notify( {
                        text = language.GetPhrase(notitext) .. "\n\n" .. notikeytext,
                        icon = "glide_nitrous/NOS_ICON.png",
                        lifetime = 7.5,
                        immediate = true
                    } )
                end
            end
            
            if self:GetNWFloat( 'NitrousAmount' ) <= 0 and not userDepletionInformed then
                userDepletionInformed = true
                Glide.Notify( {
                    text = language.GetPhrase("glide.nitrous.noti.empty"),
                    icon = "glide_nitrous/NOS_ICON.png",
                    lifetime = 10,
                    immediate = true
                } )
            end
            
            size = math.floor( screenH * 0.3 )
            x = screenW - size - playerListWidth - math.floor( screenH * 0.01 )
            y = screenH - size - math.floor( screenH * 0.03 )
            
            local dt = FrameTime()
            local r = size * 0.5
            
            --print(math.sin( RealTime() ))
            local engineHealth = self:GetEngineHealth()
            
            local function GetHealthColor()
                local red = 0
                local green = 0
                local blue = 0
                
                if hp > 0.5 then
                    local t = (hp - 0.5) / 0.5
                    red = 255 * (1 - t)
                    green = 255
                    blue = 0
                else
                    local t = hp / 0.5
                    red = 255
                    green = 255 * t
                    blue = 0
                end
                
                local alphablink = hp < .25 and 255 * (math.floor(RealTime()*4)==math.Round(RealTime()*4) and 1 or 0) or hp < .5 and 255 * math.abs( math.sin( RealTime() * (10 - (hp * 2)) )) or 255
                
                return math.floor(red), math.floor(green), math.floor(blue), alphablink
            end
            
            local criticaldamagesound = self.CriticalDamageSound or CRITICALDAMAGESOUND
            local readyburstsound = self.NitrousReadyBurstSound or READYBURSTSOUND
            
            if hp < .25 then
                if not userCriticalDamageInformed and CRITICAL_DAMAGE_NOTIFICATION:GetBool() then
                    userCriticalDamageInformed = true
                    
                    if not CRITICAL_DAMAGE_MUTE:GetBool() then
                        surface.PlaySound( criticaldamagesound )
                    end
                    
                    if UV_UI and UV_UI.general.events.CenterNotification then -- if Unit Vehicles UI
                        UV_UI.general.events.CenterNotification({
                            text = "#glide.noti.criticaldamage",
                            color = Color(255, 0, 0),
                            immediate = true,
                            critical = true,
                        })
                    else
                        Glide.Notify( {
                            text = "<color=255,0,0>" .. language.GetPhrase("glide.noti.criticaldamage") .. "</color>",
                            icon = "glide_nitrous/GENERIC_ALERT.png",
                            lifetime = 5,
                            immediate = true
                        } )
                    end
                end
            else
                if userCriticalDamageInformed then
                    userCriticalDamageInformed = nil
                end
            end
            
            local burst = returnIsBurst( ent )
            
            if burst then
                if self:GetNWFloat( 'NitrousAmount' ) < 1 then
                    userBurstNitrousReadyInformed = false
                else
                    if not userBurstNitrousReadyInformed then
                        userBurstNitrousReadyInformed = true 
                        surface.PlaySound( readyburstsound )
                    end
                end
            end
            
            local nitrouscolor = burst and self:GetNWFloat( 'NitrousAmount' ) < 1 and Color( 255, 255, 255) or Color( 35, 204, 255)
            
            -- Nitrous
            if TOGGLE_NITROUS:GetBool() and self:GetNWBool( 'NitrousEnabled' ) then
                Glide.DrawOutlinedCircle( r, x + r, y + r, size * 0.04, Color( 30, 30, 30, 220 ), 0, 270 )
                nitrousAmount = Glide.ExpDecay( nitrousAmount, math.Clamp( self:GetNWFloat( 'NitrousAmount' ) , 0, 1 ), 20, dt )
                Glide.DrawOutlinedCircle( r * 0.985, x + r, y + r, size * 0.025, nitrouscolor, 0, 361 - ( 90 * nitrousAmount ) ) 
            end
            
            -- Health
            if TOGGLE_HEALTH_BAR:GetBool() then
                Glide.DrawOutlinedCircle( r, x + r, y + r, size * 0.04, Color( 30, 30, 30, 220 ), -180, 90 )
                hp = Glide.ExpDecay( hp, math.Clamp( engineHealth , 0, 1 ), 20, dt )
                Glide.DrawOutlinedCircle( r * 0.985, x + r, y + r, size * 0.025, Color(GetHealthColor()), -271 + (90 * hp), 90 )
            end
        end
        
        return true
    end
    
    if game.SinglePlayer() then
        hook.Add("OnEntityCreated", "GlideNitrous", function(ent)
            timer.Simple(0, function()
                init( ent )
            end)
        end)
    else
        -- OnEntityCreated does not properly work in multiplayer, so we are resorting to a timer that loops through Glide entities.
        timer.Create( "GlideNitrous", 1, 0, function()
            for _, ent in ents.Iterator() do
                if ent.IsGlideVehicle and not ent._clientInitialized then
                    local initalized = init( ent )
                    ent._clientInitialized = initalized
                end
            end
        end )
    end
    
    list.Set( "GlideConfigExtensions", "#glide.settings.circularfunc", function( config, panel )
        
        -- `config` is a alias to `Glide.Config`.
        -- It has some functions that you can use to
        -- populate the panel with your own settings.
        
        config.CreateHeader( panel, "#glide.settings.circularfunc.client" )
        
        -- config.CreateButton( panel, "A button", function()
        --     chat.AddText( "Button pressed!" )
        -- end )
        
        config.CreateToggle( panel, "#glide.settings.cf.criticalnoti", CRITICAL_DAMAGE_NOTIFICATION:GetBool(), function( value )
            RunConsoleCommand( "glide_cf_critical_damage_notification", value and "1" or "0" )
        end )
        
        config.CreateToggle( panel, "#glide.settings.cf.criticalnoti.mute", CRITICAL_DAMAGE_MUTE:GetBool(), function( value )
            RunConsoleCommand( "glide_cf_critical_damage_mute", value and "1" or "0" )
        end )
        
        config.CreateToggle( panel, "#glide.settings.cf.nitroreareffect", TAILLIGHT_EFFECTS:GetBool(), function( value )
            RunConsoleCommand( "glide_cf_nitrous_taillight_effects", value and "1" or "0" )
        end )
        
        config.CreateToggle( panel, "#glide.settings.cf.healthbar", TOGGLE_HEALTH_BAR:GetBool(), function( value )
            RunConsoleCommand( "glide_cf_toggle_health_bar", value and "1" or "0" )
        end )
        
        if LocalPlayer():IsSuperAdmin() then
            
            config.CreateHeader( panel, "#glide.settings.circularfunc.server" )
            
            config.CreateToggle( panel, "#glide.settings.cf.togglenitro", TOGGLE_NITROUS:GetBool(), function( value )
                net.Start( "glide_cf_update_convar" )
                net.WriteString( "glide_cf_nitrous_toggle" )
                net.WriteString( value and "1" or "0" )
                net.SendToServer()
            end )
            
            config.CreateToggle( panel, "#glide.settings.cf.nitrousoverride", SETTING_OVERRIDE:GetBool(), function( value )
                net.Start( "glide_cf_update_convar" )
                net.WriteString( "glide_cf_nitrous_setting_override" )
                net.WriteString( value and "1" or "0" )
                net.SendToServer()
            end )
            
            config.CreateSlider(panel,"#tool.cfnitrouseditor.settings.power", POWER:GetFloat(), 1, 10, 2, function( value )
                net.Start( "glide_cf_update_convar" )
                net.WriteString( "glide_cf_nitrous_power" )
                net.WriteString( value )
                net.SendToServer()
            end)
            config.CreateSlider(panel,"#tool.cfnitrouseditor.settings.depletionrate", DEPLETION_RATE:GetFloat(), 0.01, 1, 2, function( value )
                net.Start( "glide_cf_update_convar" )
                net.WriteString( "glide_cf_nitrous_depletion_rate" )
                net.WriteString( value )
                net.SendToServer()
            end)
            config.CreateSlider(panel,"#tool.cfnitrouseditor.settings.regenrate", REGEN_RATE:GetFloat(), 0.01, 1, 2, function( value )
                net.Start( "glide_cf_update_convar" )
                net.WriteString( "glide_cf_nitrous_regen_rate" )
                net.WriteString( value )
                net.SendToServer()
            end)
            config.CreateSlider(panel,"#tool.cfnitrouseditor.settings.regendelay", REGEN_DELAY:GetFloat(), 0.1, 10, 1, function( value )
                net.Start( "glide_cf_update_convar" )
                net.WriteString( "glide_cf_nitrous_regen_delay" )
                net.WriteString( value )
                net.SendToServer()
            end)
            config.CreateToggle( panel, "#tool.cfnitrouseditor.settings.burst", BURST:GetBool(), function( value )
                net.Start( "glide_cf_update_convar" )
                net.WriteString( "glide_cf_nitrous_burst" )
                net.WriteString( value and "1" or "0" )
                net.SendToServer()
            end )
            
        end
    end )
end

if SERVER then
    
    cffunctions = true
    
    util.AddNetworkString( "cfnitrouscolor" )
    
    function CFRefillNitrous(ent)
        if ent:GetNWFloat( 'NitrousAmount' ) then
            ent:SetNWFloat( 'NitrousAmount', 1 )
        end
    end
    
    hook.Add("OnEntityCreated", "GlideNitrous", function(ent)
        timer.Simple(0, function()
            if not ent.IsGlideVehicle then return end
            if not table.HasValue( ALLOWED_CLASSES, ent.BaseClass.ClassName ) then return end
            
            --local oldParticleThink = ent.OnUpdateParticles
            local oldInputHandler = ent.OnSeatInput
            local onPostThink = ent.OnPostThink
            
            ent._nitrousLastUse = CurTime()
            ent:SetNWFloat( 'NitrousAmount', 1 )
            ent:SetNWBool( 'NitrousEnabled', (ent.NitrousEnabled == nil and true or ent.NitrousEnabled) )
            --ent:SetNWBool( 'NitrousEnabled', (ent.NitrousEnabled == nil and true or ent.NitrousEnabled) )
            
            local physObj = ent:GetPhysicsObject()
            
            function ent:OnPostThink( dt, selfTbl )
                onPostThink( self, dt, selfTbl )
                if not TOGGLE_NITROUS:GetBool() or not physObj:IsMotionEnabled() then CFtoggleNitrous( self, false ) return end
                
                local engineOn = self:IsEngineOn()
                local braking = self:IsBraking()
                local newAmount = getNitrousAmount( self )
                if newAmount ~= self:GetNWFloat( 'NitrousAmount' ) and engineOn then self:SetNWFloat( 'NitrousAmount', newAmount ) end
                if newAmount <= 0 or braking or not engineOn then CFtoggleNitrous( self, false, true ) end
            end
            
            function ent:OnSeatInput( seatIndex, action, pressed )
                if action == "use_nitrous" and TOGGLE_NITROUS:GetBool() then
                    local result = CFtoggleNitrous( self, pressed )
                    if pressed and result == false then
                        self:EmitSound('glide_nitrous/nitrous_empty.wav')
                    end
                else
                    oldInputHandler( self, seatIndex, action, pressed )
                end
            end
        end)
    end)
end

-- To make this new input group work, on the SERVER side of your vehicle's class,
-- you should add this function:
-- function ENT:GetInputGroups( seatIndex )
--     return { "general_controls", "aircraft_controls", "example_controls" }
-- end

-- -- If you're sitting on the vehicle, exit and then enter it again. When the
-- -- spacebar key is pressed, `ENT:OnSeatInput` should now receive a "drop_bomb" action.
-- function ENT:OnSeatInput( seatIndex, action, pressed )
--     if action == "drop_bomb" then
--         -- Do your own thing here.
--     else
--         -- Otherwise let the base class handle this.
--         BaseClass.OnSeatInput( self, seatIndex, action, pressed )
--     end
-- end
