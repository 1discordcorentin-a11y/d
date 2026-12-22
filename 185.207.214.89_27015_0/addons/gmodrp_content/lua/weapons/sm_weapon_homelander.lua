-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/sm_weapon_homelander.lua
﻿AddCSLuaFile()

SWEP.PrintName = 'Глазики'
SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Spawnable = true

SWEP.GodDelay = 10
SWEP.GodLength = 3

SWEP.DamageMin = 90
SWEP.DamageMax = 120

SWEP.BeamHold = SWEP.BeamHold or 0.10

SWEP.FireSounds = {
  Sound( 'ambient/energy/weld1.wav' ),
  Sound( 'ambient/energy/weld2.wav' )
}

SWEP.GodBlockSounds = {
  Sound( 'npc/fast_zombie/claw_miss1.wav' ),
  Sound( 'npc/fast_zombie/claw_miss2.wav' )
}

SWEP.GodToggleSounds = {
  Sound( 'ambient/energy/zap1.wav' ),
  Sound( 'ambient/energy/zap2.wav' ),
  Sound( 'ambient/energy/zap3.wav' ),
}

SWEP.FlySpeed = 900
SWEP.FlyVerticalSpeed = 600
SWEP.FlyBoostMultiplier = 1.6
SWEP.FlyToggleWindow = 0.3

if CLIENT then
  SWEP.Beams = {}
end

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = 'none'

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = 'none'

function SWEP:Initialize()
  self:SetNextFire( 0 )
  self:SetHoldType( 'normal' )
end

function SWEP:SetupDataTables()
  self:NetworkVar( 'Float', 0, 'NextFire' )
  self:NetworkVar( 'Float', 1, 'NextMessage' )
  self:NetworkVar( 'Float', 2, 'NextGodToggle' )
  self:NetworkVar( 'Float', 3, 'NextGodReset' )
end

function SWEP:EnableFlight( owner )
  if CLIENT then
    return
  end

  owner = owner or self:GetOwner()
  if not IsValid( owner ) then
    return
  end

  local state = owner.__HomelanderFlightState
  if state then
    local storedWeapon = state.weapon
    if IsValid( storedWeapon ) and storedWeapon ~= self then
      return
    end

    if ( storedWeapon ~= nil ) and ( not IsValid( storedWeapon ) ) then
      owner.__HomelanderFlightState = nil
      state = nil
    end
  end

  if not state then
    owner.__HomelanderFlightState = {
      weapon = self,
      moveType = owner:GetMoveType(),
      gravity = owner:GetGravity()
    }
    state = owner.__HomelanderFlightState
  else
    state.weapon = self
    state.moveType = state.moveType or owner:GetMoveType()
    state.gravity = state.gravity or owner:GetGravity()
  end

  owner:SetMoveType( MOVETYPE_FLY )
  owner:SetGravity( 0 )
  owner:SetGroundEntity( NULL )
  owner:SetLocalVelocity( vector_origin )

  self.LastOwner = owner
  self.FlightActive = true
  self.LastJumpTap = nil
end

function SWEP:DisableFlight( owner )
  if CLIENT then
    return
  end

  owner = owner or self:GetOwner() or self.LastOwner
  if not IsValid( owner ) then
    self.FlightActive = nil
    return
  end

  local state = owner.__HomelanderFlightState
  local hadFlight = false

  if state and state.weapon == self then
    owner:SetMoveType( state.moveType or MOVETYPE_WALK )

    local gravity = state.gravity
    if gravity == nil then
      gravity = 0
    end

    owner:SetGravity( gravity )
    owner.__HomelanderFlightState = nil
    hadFlight = true
  elseif self.FlightActive then
    owner:SetMoveType( MOVETYPE_WALK )
    owner:SetGravity( 0 )
    hadFlight = true
  end

  if hadFlight then
    owner:SetLocalVelocity( owner:GetVelocity() * 0.25 )
  end

  self.LastOwner = owner
  self.FlightActive = nil
  self.LastJumpTap = nil
  self.JumpKeyDown = nil
end


function SWEP:ProcessFlightToggle( owner )
  local curTime = CurTime()
  local jumpDown = owner:KeyDown( IN_JUMP )

  if jumpDown and not self.JumpKeyDown then
    local lastTap = self.LastJumpTap or 0

    if ( curTime - lastTap ) <= self.FlyToggleWindow then
      if self.FlightActive then
        self:DisableFlight( owner )
      else
        self:EnableFlight( owner )
      end

      self.LastJumpTap = nil
    else
      self.LastJumpTap = curTime
    end
  elseif not jumpDown and self.LastJumpTap and ( curTime - self.LastJumpTap ) > self.FlyToggleWindow then
    self.LastJumpTap = nil
  end

  self.JumpKeyDown = jumpDown
end

function SWEP:UpdateFlightMovement()
  if CLIENT then
    return
  end

  local owner = self:GetOwner()
  if not IsValid( owner ) then
    return
  end

  local aim = owner:EyeAngles()
  local desired = Vector()

  if owner:KeyDown( IN_FORWARD ) then
    desired = desired + aim:Forward()
  end

  if owner:KeyDown( IN_BACK ) then
    desired = desired - aim:Forward()
  end

  if owner:KeyDown( IN_MOVELEFT ) then
    desired = desired - aim:Right()
  end

  if owner:KeyDown( IN_MOVERIGHT ) then
    desired = desired + aim:Right()
  end

  if owner:KeyDown( IN_JUMP ) then
    desired = desired + vector_up
  end

  if owner:KeyDown( IN_DUCK ) then
    desired = desired - vector_up
  end

  local targetVelocity = Vector()
  if desired:LengthSqr() > 0 then
    desired:Normalize()

    local multiplier = owner:KeyDown( IN_SPEED ) and self.FlyBoostMultiplier or 1

    local horizontal = Vector( desired.x, desired.y, 0 )
    if horizontal:LengthSqr() > 0 then
      horizontal:Normalize()
      horizontal:Mul( self.FlySpeed * multiplier )
      targetVelocity.x = horizontal.x
      targetVelocity.y = horizontal.y
    end

    if desired.z ~= 0 then
      targetVelocity.z = math.Clamp( desired.z, -1, 1 ) * self.FlyVerticalSpeed
    end
  else
    local currentVelocity = owner:GetVelocity() * 0.85
    if currentVelocity:LengthSqr() <= 1 then
      currentVelocity = vector_origin
    end

    targetVelocity = currentVelocity
  end

  owner:SetLocalVelocity( targetVelocity )
end

function SWEP:HandleFlight()
  if CLIENT then
    return
  end

  local owner = self:GetOwner()
  if not IsValid( owner ) then
    if self.FlightActive then
      self:DisableFlight()
    end

    self.LastJumpTap = nil
    self.JumpKeyDown = nil
    return
  end

  if owner:GetActiveWeapon() ~= self then
    if self.FlightActive then
      self:DisableFlight( owner )
    end

    self.LastJumpTap = nil
    self.JumpKeyDown = nil
    return
  end

  if not owner:Alive() then
    if self.FlightActive then
      self:DisableFlight( owner )
    end

    self.LastJumpTap = nil
    self.JumpKeyDown = nil
    return
  end

  self:ProcessFlightToggle( owner )

  if not self.FlightActive then
    return
  end

  self:UpdateFlightMovement()
end

function SWEP:Think()
  if SERVER then
    self:HandleFlight()
  end

  local base = self.BaseClass
  if base and base.Think then
    return base.Think( self )
  end
end

function SWEP:Deploy()
  if SERVER then
    local owner = self:GetOwner()
    if IsValid( owner ) then
      self:DisableFlight( owner )
    else
      self.LastJumpTap = nil
      self.JumpKeyDown = nil
    end
  end

  return true
end

function SWEP:Holster()
  if SERVER then
    self:DisableFlight( self:GetOwner() )
  end

  return true
end

function SWEP:OnDrop()
  if SERVER then
    self:DisableFlight( self.LastOwner )
  end
end

function SWEP:OnRemove()
  if SERVER then
    self:DisableFlight( self.LastOwner )
  end
end
function SWEP:FireBeam( trace )
  local hitPos = trace.HitPos
  local owner = self:GetOwner()

  if CLIENT then
    local startPos
    local attId = owner:LookupAttachment( 'eyes' )
    --[[if not self.NextBeamAdd or CurTime() > self.NextBeamAdd then
        self.NextBeamAdd = CurTime() + 0.05
      if attId ~= nil then
        startPos = owner:GetAttachment( attId )
        startPos = startPos.Pos
      else
        startPos = owner:GetShootPos()
      end

      self.Beams[#self.Beams + 1] = {
        StartPos = startPos,
        EndPos = trace.HitPos,
        LifeTime = CurTime() + 1
      }
    end]]
  end

  if SERVER then
    util.BlastDamage( self, owner, hitPos, 32, math.random( self.DamageMin, self.DamageMax ) )
    EmitSound( self.FireSounds[math.random( #self.FireSounds )], hitPos, 1, CHAN_AUTO, 1, 75, 0, 100 )

  end
  self:SetNW2Float('HL_FireUntil', CurTime() + self.BeamHold)

  local eff do
    eff = EffectData()
    eff:SetOrigin( hitPos )

    util.Effect( 'cball_explode', eff )
  end
end

function SWEP:PrimaryAttack()
  if CurTime() < self:GetNextFire() then
    return
  end

  local owner = self:GetOwner()
  self:FireBeam( owner:GetEyeTrace() )
  self:SetNextFire( CurTime() + 0.05 )
end

function SWEP:Reload()
  if CLIENT then
    return
  end

  local owner = self:GetOwner()
  if CurTime() >= self:GetNextGodToggle() then
    self:SetNextGodToggle( CurTime() + self.GodDelay )
    self:SetNextGodReset( CurTime() + self.GodLength )

    owner:EmitSound( self.GodToggleSounds[math.random( #self.GodToggleSounds )] )

    if CurTime() >= self:GetNextMessage() then
      owner:ChatPrint( 'Бессмертие активировано' )
      self:SetNextMessage( CurTime() + 1 )
    end
  else
    if CurTime() >= self:GetNextMessage() then
      owner:ChatPrint( 'Бессмертие ещё не откатилось' )
      self:SetNextMessage( CurTime() + 1 )
    end
  end
end

function SWEP:PreDrawViewModel() return true end
function SWEP:DrawWorldModel() end
function SWEP:SecondaryAttack() end

if SERVER then
  hook.Add( 'EntityTakeDamage', 'CresterScaleDamage', function( client, dmg )
    local wep = client:IsPlayer() and client:GetActiveWeapon() or nil
    if ( not IsValid( wep ) ) or ( wep:GetClass() ~= 'sm_weapon_homelander' ) then
      return
    end
    if CurTime() > wep:GetNextGodReset() then
      return
    end
    dmg:ScaleDamage( 0 )
    client:EmitSound( wep.GodBlockSounds[math.random( #wep.GodBlockSounds )] )
  end )

  local function ResetHomelanderFlight( ply )
    if not IsValid( ply ) then
      return
    end

    for _, weapon in ipairs( ply:GetWeapons() ) do
      if IsValid( weapon ) and weapon:GetClass() == 'sm_weapon_homelander' and weapon.DisableFlight then
        weapon:DisableFlight( ply )
      end
    end
  end

  hook.Add( 'PlayerDeath', 'CresterSuperman::ResetFlight', ResetHomelanderFlight )
  hook.Add( 'PlayerDisconnected', 'CresterSuperman::ResetFlightDisconnect', ResetHomelanderFlight )
end

if CLIENT then
  surface.CreateFont( 'CresterSuperman', {
    font = 'Roboto Condensed',
    size = 22,
    extended = true,
    antialias = true,
    weight = 500
  } )

  local COLOR_BEAM_START = Color( 255, 0, 0 )
  local COLOR_BEAM_END = Color( 255, 255, 255 )
  local COLOR_HUD_BOX = Color( 0, 160, 255 )

  local FONT_TEXT = 'CresterSuperman'
  local MAT_LASER = Material( 'sprites/redlaser1' )

  local ColorAlpha = ColorAlpha
  local CurTime = CurTime
  local ipairs = ipairs
  local next = next

  local SetColorMaterial = render.SetColorMaterial
  local SetMaterial = render.SetMaterial
  local StartBeam = render.StartBeam
  local AddBeam = render.AddBeam
  local EndBeam = render.EndBeam

  local FindByClass = ents.FindByClass
  local tableRemove = table.remove

  local beamWeapons = {}
  local function trackBeamWeapon(ent)
    if IsValid(ent) and ent:GetClass() == 'sm_weapon_homelander' then beamWeapons[ent] = true end
  end

  hook.Add( 'OnEntityCreated', 'CresterSuperman::Track', trackBeamWeapon )
  hook.Add( 'NetworkEntityCreated', 'CresterSuperman::Track', trackBeamWeapon )
  hook.Add( 'EntityRemoved', 'CresterSuperman::Track', function(ent)
    beamWeapons[ent] = nil
  end )

  for _, wep in ipairs(FindByClass('sm_weapon_homelander')) do
    beamWeapons[wep] = true
  end

  hook.Add( 'PostDrawOpaqueRenderables', 'CresterSuperman::DrawBeams', function()
    if not next(beamWeapons) then return end
    local curTime = CurTime()
    local prepared = false

        for wep in pairs(beamWeapons) do
            if not IsValid(wep) then continue end
            local untilTime = wep:GetNW2Float('HL_FireUntil', 0)
            if curTime > untilTime then continue end

            local ply = wep:GetOwner()
            if not IsValid(ply) then continue end

            if not prepared then
                prepared = true
                SetColorMaterial()
                SetMaterial( MAT_LASER )
            end

            local startPos
            local attId = ply:LookupAttachment('eyes')
            if attId and attId > 0 then
                local att = ply:GetAttachment(attId)
                startPos = att and att.Pos or ply:EyePos()
            else
                startPos = ply:EyePos()
            end

            local dir = ply:EyeAngles():Forward()
            local tr = util.TraceLine({
                start = startPos,
                endpos = startPos + dir * (wep.BeamRange or 8192),
                filter = ply,
                mask = MASK_SHOT
            })
            local hitPos = tr.HitPos

            local alpha = math.Clamp((untilTime - curTime) * 255 / (wep.BeamHold or 0.1), 0, 255)
            local w = wep.BeamWidth or 2

            render.StartBeam(2)
                render.AddBeam(startPos, w, 0, ColorAlpha(COLOR_BEAM_START, alpha))
                render.AddBeam(hitPos,   w, 1, ColorAlpha(COLOR_BEAM_END,   alpha))
            render.EndBeam()
        end
  end )

  hook.Add( 'HUDPaint', 'CresterSuperman::DrawGodInfo', function()
    local wep = LocalPlayer():GetActiveWeapon()
    if ( not IsValid( wep ) ) or ( wep:GetClass() ~= 'sm_weapon_homelander' ) then
      return
    end

    local nextGodToggle = wep:GetNextGodToggle()
    local nextGodReset = wep:GetNextGodReset()

    local text = {}
    if CurTime() > nextGodToggle then
      text.activate = 'Нажмите клавишу R для активации бессмертия'
    else
      if CurTime() < nextGodReset then
        text.reset = string.format( 'Бессмертие закончится через %s сек', math.ceil( nextGodReset - CurTime() ) )
      elseif CurTime() < nextGodToggle then
        text.toggle = string.format( 'Бессмертие откатится через %s сек', math.ceil( nextGodToggle - CurTime() ) )
      end
    end

    local x = ScrW() / 2
    local y = ( ScrH() / 2 ) + 300

    for _, str in pairs( text ) do
      surface.SetFont( FONT_TEXT )
      local tw, th = surface.GetTextSize( str )
      tw = tw + 32
      th = th + 16

      draw.RoundedBox( 16, x - ( tw / 2 ), y - ( th / 2 ), tw, th, ColorAlpha( COLOR_HUD_BOX, 100 ) )
      draw.RoundedBox( 16, x - ( tw / 2 ) + 3, y - ( th / 2 ) + 3, tw - 6, th - 6, ColorAlpha( color_black, 230 ) )
      draw.SimpleText( str, FONT_TEXT, x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

      y = y + th + 16
    end
  end )
end

