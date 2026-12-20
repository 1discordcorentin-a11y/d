-- oink.industries
-- lua source: addons/m9k/lua/weapons/unclen8_mg3/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("unclen8_mg3")					-- must be the name of your swep
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
SWEP.Category				= "Uncle Nate's Weapons"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "Rheinmetall MG3"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 3				-- Slot in the weapon selection menu
SWEP.SlotPos				= 67			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "ar2"		-- how others view you carrying the weapon

SWEP.ViewModelFOV			= 75
SWEP.ViewModelFlip			= true
SWEP.ViewModel				= "models/weapons/tfa_cso2/c_mg3.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/tfa_cso2/w_mg3.mdl"	-- Weapon world model
SWEP.Base				= "bobs_lmg_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false
SWEP.UseHands				= true
SWEP.VMPos = Vector(0,-0.5,0) --The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
SWEP.VMAng = Vector(0,0,0) --The viewmodel angular offset, constantly.   Subtract this from any other modifications to viewmodel angle.
SWEP.VMPos_Additive = false --Set to false for an easier time using VMPos. If true, VMPos will act as a constant delta ON TOP OF ironsights, run, whateverelse

SWEP.LMG = true
SWEP.Primary.Sound			= Sound("tfa_cso2_mg3.1")		-- Script that calls the primary fire sound
SWEP.Primary.SilencedSound = Sound("weapons/remington r5/galil_suppressed_fp.wav")
SWEP.Primary.RPM			= 750		-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 75
SWEP.Primary.DefaultClip		= 75
SWEP.Primary.KickUp			= 0.4
SWEP.Primary.KickDown			= 0.4
SWEP.Primary.KickHorizontal		= 0.2
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "ar2"

SWEP.Secondary.IronFOV			= 65		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 25
SWEP.Primary.Spread		= 0.03
SWEP.Primary.IronAccuracy = 0.03

SWEP.CanBeSilenced		= false
SWEP.SelectiveFire		= false

-- Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector(9.479, 0.202, 1.919)
SWEP.IronSightsAng = Vector(0, 0, -6.475)
SWEP.SightsPos = Vector(9.479, 0.202, 1.919)
SWEP.SightsAng = Vector(0, 0, -6.475)
SWEP.RunSightsPos = Vector(-2, -3, -1)
SWEP.RunSightsAng = Vector(-11.869, -35.129, 16.056)
SWEP.DeployDelay = 1.3
SWEP.DeploySlowAnim = true
SWEP.ReloadMultiply = .4
SWEP.RunSpeed = 150
SWEP.WalkSpeed = 120


--Crotch Gun Fix
SWEP.Offset = {
Pos = {
Up = -0.8,
Right = 0.5,
Forward = 3,
},
Ang = {
Up = 0,
Right = -5,
Forward = 177,
}
}

function SWEP:DrawWorldModel( )
        local hand, offset, rotate

        local pl = self:GetOwner()

        if IsValid( pl ) then
                        local boneIndex = pl:LookupBone( "ValveBiped.Bip01_R_Hand" )
                        if boneIndex then
                                local pos, ang = pl:GetBonePosition( boneIndex )
                                pos = pos + ang:Forward() * self.Offset.Pos.Forward + ang:Right() * self.Offset.Pos.Right + ang:Up() * self.Offset.Pos.Up

                                ang:RotateAroundAxis( ang:Up(), self.Offset.Ang.Up)
                                ang:RotateAroundAxis( ang:Right(), self.Offset.Ang.Right )
                                ang:RotateAroundAxis( ang:Forward(),  self.Offset.Ang.Forward )

                                self:SetRenderOrigin( pos )
                                self:SetRenderAngles( ang )
                                self:DrawModel()
                        end
        else
                self:SetRenderOrigin( nil )
                self:SetRenderAngles( nil )
                self:DrawModel()
        end
end
