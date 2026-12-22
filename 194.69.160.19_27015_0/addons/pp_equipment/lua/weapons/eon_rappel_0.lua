-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/eon_rappel.lua
local PLUGIN = PLUGIN

AddCSLuaFile()

if (CLIENT) then
    SWEP.PrintName = "Corde de rappel"
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

SWEP.Category = "Projet Patate"
SWEP.Author = "wowm0d"
SWEP.Instructions = "Clic gauche : attacher ou couper la corde."

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.IsEonRappel = true

SWEP.ViewModelFOV = 45
SWEP.ViewModelFlip = false
SWEP.AnimPrefmrp = "rpg"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

SWEP.ViewModel = Model("models/weapons/c_arms_animations.mdl")
SWEP.WorldModel = ""

SWEP.UseHands = false

SWEP.IsAlwaysLowered  = true
SWEP.FireWhenLowered = true
SWEP.HoldType = "passive"

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
    if not ( IsFirstTimePredicted() ) then
        return
    end

    local ply = self:GetOwner()
    if not ( IsValid(ply) ) then
        return
    end

    if ( ply:GetMoveType() == MOVETYPE_NOCLIP ) then
        return
    end

    if not ( SERVER ) then
        return
    end

    if (ply:GetNWBool("IsRappeling", false)) then
        ply:RemoveRope()
    else
        local eyeTrace = ply:GetEyeTrace()
        if ( eyeTrace.Hit and math.Round(eyeTrace.HitPos:Distance(ply:GetPos()), 0) < RappelGetData("maxDistance", 300) ) then
            local traceEnt = eyeTrace.Entity
            local hitWorld = eyeTrace.HitWorld == true or (isfunction(eyeTrace.HitWorld) and eyeTrace:HitWorld())
            if ( IsValid(traceEnt) and traceEnt:IsPlayer() ) then
                return
            end
            if not hitWorld and not IsValid(traceEnt) then
                return
            end

            local rope = ply:CreateRope(eyeTrace.HitPos)

            if not ( IsValid(rope) ) then
                return
            end

            if hitWorld then

                ply:SetNWEntity("RappelEntity", game.GetWorld())
                return
            end

            rope:SetParent(traceEnt, 0)
            local localAnchor = traceEnt:WorldToLocal(eyeTrace.HitPos)
			-- Une ancienne cible ne doit jamais couper la corde suivante.
			local timerID = "pp/rappel/anchor/" .. rope:EntIndex()
			local previous = eyeTrace.HitPos
			rope:CallOnRemove(timerID, function() timer.Remove(timerID) end)
			timer.Create(timerID, engine.TickInterval(), 0, function()
				if not IsValid(ply) or ply.PPRappelActive ~= rope then
					timer.Remove(timerID)
					return
				end
				if not IsValid(traceEnt) or traceEnt:IsPlayer() or not IsValid(rope) then
					timer.Remove(timerID)
					ply:RemoveRope()
					return
				end

				local anchor = traceEnt:LocalToWorld(localAnchor)
				if previous:DistToSqr(anchor) < 0.25 then return end
				previous = anchor
				rope:SetKeyValue("EndOffset", tostring(anchor))
				ply:SetNWVector("RappelPos", anchor)
			end)

            ply:SetNWEntity("RappelEntity", traceEnt)
        end
    end
end

function SWEP:SecondaryAttack()
end

