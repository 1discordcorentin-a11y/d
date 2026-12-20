-- oink.industries
-- lua source: addons/ch_garbage_system/lua/weapons/ch_garbage_trash_bag/shared.lua
if SERVER then
	AddCSLuaFile( "shared.lua" )
end

if CLIENT then
	SWEP.PrintName			= CH_GarbageSystem.Config.Lang["Trash Bag"][CH_GarbageSystem.Config.Language]
	SWEP.Slot 				= 3
	SWEP.SlotPos 			= 3
	SWEP.DrawAmmo			= false
	SWEP.DrawCrosshair		= true
	SWEP.SwayScale			= 0
	SWEP.BobScale			= 0
end

SWEP.Author 				= "Crap-Head"
SWEP.Instructions 			= CH_GarbageSystem.Config.Lang["Left Click: Pick up trash from the ground or empty the bag in a bin or dumpster."][CH_GarbageSystem.Config.Language]

SWEP.ViewModelFOV			= 77
SWEP.ViewModel			 	= Model( "models/craphead_scripts/trash/weapons/v_trashbag.mdl" )
SWEP.WorldModel			 	= Model( "models/craphead_scripts/trash/weapons/w_trashbag.mdl" )

SWEP.Spawnable 				= true
SWEP.AdminOnly 				= true
SWEP.Category 				= "Garbage System by Crap-Head"

SWEP.UseHands 				= true
SWEP.ViewModelFlip      	= false

SWEP.Primary.Range			= 90
SWEP.Primary.Recoil			= 4.6
SWEP.Primary.Damage			= 2
SWEP.Primary.Cone			= 0.02
SWEP.Primary.NumShots		= 1

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false	
SWEP.Primary.Ammo			= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

function SWEP:SetupDataTables()
	self:NetworkVar( "Int", 0, "MaxWorth" )
	self:NetworkVar( "Int", 1, "CurrentWorth" )
end

function SWEP:Initialize()
	local ply = self:GetOwner()

	self:SetWeaponHoldType( "slam" )
	
	self:SetMaxWorth( CH_GarbageSystem.Config.TrashEntityMaxWorth[ self:GetClass() ] )
	self:SetCurrentWorth( 0 )
end

function SWEP:Deploy()
	local ply = self:GetOwner()

	return true
end

function SWEP:Holster( wep )
	if not IsFirstTimePredicted() then
		return
	end
	
	return true
end

local trash_bag_table = {
	["ch_garbage_small_trashbag"] = true,
	["ch_garbage_medium_trashbag"] = true,
	["ch_garbage_large_trashbag"] = true,
}

function SWEP:PrimaryAttack()
	if CLIENT then
		return
	end

	self:SetNextPrimaryFire( CurTime() + 2 )
	self:SetNextSecondaryFire( CurTime() + 2 )
	
	local ply = self:GetOwner()
 	local trace = util.GetPlayerTrace( ply )
 	local tr = util.TraceLine( trace )
	local ent = tr.Entity
	
	if not IsValid( ent ) then
		return
	end
	
	if ( ply:GetPos() - tr.HitPos ):Length() > self.Primary.Range then
		return
	end

	if CH_GarbageSystem.Trash[ ent:GetClass() ] then
		if self:GetCurrentWorth() == self:GetMaxWorth() then
			DarkRP.notify( ply, 1, CH_GarbageSystem.Config.NotificationTime, CH_GarbageSystem.Config.Lang["Trash bag is full and cannot hold any more trash."][CH_GarbageSystem.Config.Language] )
			return
		end
		
		local vm = ply:GetViewModel()
		vm:SendViewModelMatchingSequence( vm:LookupSequence( "grab" ) )
		
		-- Calculate worth
		local worth = math.Round( math.Rand( CH_GarbageSystem.Trash[ ent:GetClass() ].Worth[1], CH_GarbageSystem.Trash[ ent:GetClass() ].Worth[2] ) )
		
		-- Overwrite worth for some entities
		if ent:GetClass() == "ch_garbage_trash" then
			worth = ent:GetCurrentWorth()
		elseif trash_bag_table[ ent:GetClass() ] then
			worth = ent:GetCurrentWorth()
		end

		-- Update worth of trash bag
		local new_worth = math.Clamp( self:GetCurrentWorth() + worth, 0, self:GetMaxWorth() )
		self:SetCurrentWorth( new_worth )
		
		ent:Remove()
	elseif ent:GetClass() == "ch_garbage_trash_bin" then
		if ent:GetCurrentWorth() == ent:GetMaxWorth() then
			DarkRP.notify( ply, 1, CH_GarbageSystem.Config.NotificationTime, CH_GarbageSystem.Config.Lang["Trash bin is full and cannot hold any more trash."][CH_GarbageSystem.Config.Language] )
			return
		end
		
		if self:GetCurrentWorth() <= 0 then
			DarkRP.notify( ply, 1, CH_GarbageSystem.Config.NotificationTime, CH_GarbageSystem.Config.Lang["You cannot throw empty trash bags into this."][CH_GarbageSystem.Config.Language] )
			return
		end
		
		-- Empty trash bag into the bin
		ent:CH_GARBAGE_AddTrash( ply, self, self:GetCurrentWorth() )
	elseif ent:GetClass() == "ch_garbage_trash_dumpster" then
		if ent:GetCurrentWorth() == ent:GetMaxWorth() then
			DarkRP.notify( ply, 1, CH_GarbageSystem.Config.NotificationTime, CH_GarbageSystem.Config.Lang["Trash dumpster is full and cannot hold any more trash."][CH_GarbageSystem.Config.Language] )
			return
		end
		
		if self:GetCurrentWorth() <= 0 then
			DarkRP.notify( ply, 1, CH_GarbageSystem.Config.NotificationTime, CH_GarbageSystem.Config.Lang["You cannot throw empty trash bags into this."][CH_GarbageSystem.Config.Language] )
			return
		end
		
		-- Empty trash bag into the dumpster
		ent:CH_GARBAGE_AddTrash( ply, self, self:GetCurrentWorth() )
	elseif CH_GarbageSystem.Config.CollectingGivesTrashbagSWEP and ent:GetClass() == "prop_vehicle_jeep" and ent:GetModel() == CH_GarbageSystem.Config.GarbageTruckModel then
		if self:GetCurrentWorth() <= 0 then
			DarkRP.notify( ply, 1, CH_GarbageSystem.Config.NotificationTime, CH_GarbageSystem.Config.Lang["You cannot throw empty trash bags into this."][CH_GarbageSystem.Config.Language] )
			return
		end
		
		-- Give XP
		if IsValid( ply ) and CH_GarbageSystem.Config.TrashIntoDumpsterOrBinXP > 0 then
			local amount = ( CH_GarbageSystem.Config.RewardPercentageXP > 0 and math.Clamp( self:GetCurrentWorth() / 100 * CH_GarbageSystem.Config.RewardPercentageXP, 0, CH_GarbageSystem.Config.TrashIntoDumpsterOrBinXP ) ) or CH_GarbageSystem.Config.TrashIntoDumpsterOrBinXP
			CH_GarbageSystem.LevelSupport( ply, amount )
		end
		
		if IsValid( ply ) then
			-- bLogs support
			hook.Run( "CH_GarbageSystem_BLogs_TrashItem", ply, self:GetClass(), self:GetCurrentWorth() )
		end
		
		-- Pay garbage collector that empties bag
		local to_pay = math.Round( ( self:GetCurrentWorth() * CH_GarbageSystem.Config.EmptyGarbagePercentage ) / 100 )
		local donator_bonus = 0
		
		if CH_GarbageSystem.Config.EnableDonatorBonus then
			donator_bonus = math.Round( ( to_pay * ply:CH_GarbageSystem_DonatorBonus() ) - to_pay )

			to_pay = math.Round( to_pay * ply:CH_GarbageSystem_DonatorBonus() )
		end
		
		ply:addMoney( to_pay )

		DarkRP.notify( ply, 1, CH_GarbageSystem.Config.NotificationTime, CH_GarbageSystem.Config.Lang["Trash emptied into your truck. You've received"][CH_GarbageSystem.Config.Language] .." ".. DarkRP.formatMoney( to_pay ) )
		
		if donator_bonus > 0 then
			DarkRP.notify( ply, 2, CH_GarbageSystem.Config.NotificationTime, DarkRP.formatMoney( donator_bonus ) .." ".. CH_GarbageSystem.Config.Lang["received as a donator bonus."][CH_GarbageSystem.Config.Language] )
		end

		-- Strip trash bag weapon or 0 value
		if CH_GarbageSystem.Config.StripWeaponOnEmpty then
			ply:StripWeapon( "ch_garbage_trash_bag" )
			
			if ply.CH_GarbageSystem_StartWeapon != "" and ply:HasWeapon( ply.CH_GarbageSystem_StartWeapon ) then
				ply:SelectWeapon( ply.CH_GarbageSystem_StartWeapon )
			end
		else
			self:SetCurrentWorth( 0 )
		end
	end
end

function SWEP:SecondaryAttack()
	self:PrimaryAttack()
end

-- Draw water in can
if CLIENT then
	function SWEP:PostDrawViewModel( vm, wep, ply )
		if ( IsValid( vm ) ) then
			local ComPos = vm:GetPos()
			ComPos = ComPos + vm:GetForward() * 12 + vm:GetRight() * 1.5 + vm:GetUp() * -1.5
			local ComAng = vm:GetAngles()
			
			ComAng:RotateAroundAxis( ComAng:Forward(), 90 )
			ComAng:RotateAroundAxis( ComAng:Right(), 90 )

			local bag_worth = self:GetCurrentWorth()
			local max_worth = self:GetMaxWorth()
			
			cam.Start3D2D( ComPos, ComAng, 0.008 )

				if bag_worth then
					draw.SimpleTextOutlined( "Now: ".. DarkRP.formatMoney( bag_worth ), "CH_GARBAGE_TrashMedium", 85, 80, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
			
					draw.RoundedBox( 8, -54, 108, 258, 9, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
					draw.RoundedBox( 8, -50, 111, 250, 3, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white )

					draw.SimpleTextOutlined( "Max: ".. DarkRP.formatMoney( max_worth ), "CH_GARBAGE_TrashMedium", 85, 140, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
				end
			cam.End3D2D()
		end
	end
end

local mat_crosshair = Material( "materials/craphead_scripts/ch_garbage_system/closebtn.png" )
local size = 16

function SWEP:DoDrawCrosshair( x, y )
	surface.SetDrawColor( color_white )
	surface.SetMaterial( mat_crosshair )
	surface.DrawTexturedRect( x - ( size / 2 ), y - ( size / 2 ), size, size )
	return true
end
