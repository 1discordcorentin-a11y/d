-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/weapons/weapon_rpt_finebook/shared.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/

AddCSLuaFile()

SWEP.PrintName = "Fine Book"
SWEP.Author = "Kobralost"
SWEP.Purpose = ""

SWEP.Slot = 0
SWEP.SlotPos = 4

SWEP.Spawnable = true

SWEP.Category = "Realistic Police"

SWEP.ViewModel = Model( "models/realistic_police/finebook/c_notebook.mdl" )
SWEP.WorldModel = Model("models/realistic_police/finebook/w_notebook.mdl")
SWEP.ViewModelFOV = 75
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"
SWEP.DrawAmmo = false

SWEP.HitDistance = 125
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

function SWEP:Deploy()
	local Owner = self:GetOwner()

	self:SendWeaponAnim( ACT_VM_DRAW )
	self:SetNextPrimaryFire( CurTime() + self:SequenceDuration() )
	-- Play the idle animation next the primary attack
	timer.Create("rpt_animation"..self:GetOwner():EntIndex(), self:SequenceDuration(), 1, function()	
		if IsValid(self) && IsValid(Owner) then 		
			if Owner:GetActiveWeapon() == self then
				self:SendWeaponAnim( ACT_VM_IDLE )
			end 
		end 
	end ) 
end 

function SWEP:PrimaryAttack()
	local Owner = self:GetOwner()

	Owner.AntiSpam = Owner.AntiSpam or CurTime()
	if Owner.AntiSpam > CurTime() then return end 
	Owner.AntiSpam = CurTime() + 1 

	if SERVER then 
		Owner.WeaponRPT["Fine"] = Owner:GetEyeTrace().Entity
		
		if IsValid(Owner.WeaponRPT["Fine"]) then 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

			-- Check if the entity is a vehicle or a player 
			if Owner.WeaponRPT["Fine"]:IsPlayer() or Realistic_Police.IsVehicle(Owner.WeaponRPT["Fine"]) then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a44959cdfc90fd50eb394e27e47f1a3ee73aa3103c6127417360e260f42f9bc

				-- Check if the Police Man is near the entity 
				if Owner:GetPos():DistToSqr(Owner.WeaponRPT["Fine"]:GetPos()) < 400^2 then 

					-- Check if the player can add a fine 
					if not Realistic_Police.JobCanAddFine[team.GetName(Owner:Team())] then 
						Realistic_Police.SendNotify(Owner, Realistic_Police.GetSentence("noGoodJob"))
						return 
					end 

					-- Check if the Player can have a fine 
					if Owner.WeaponRPT["Fine"]:IsPlayer() then 
						if Realistic_Police.JobCantHaveFine[team.GetName(Owner.WeaponRPT["Fine"]:Team())] then 
							Realistic_Police.SendNotify(Owner, Realistic_Police.GetSentence("userCantReceiveFine"))
							return 
						end 
					end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a0c4b63763c6e2371636b05178eeeea74bd9af5300d20527dfb3b5fb1057670

					-- Check if this type of vehicle can have a fine 
					if Realistic_Police.IsVehicle(Owner.WeaponRPT["Fine"]) then
						local vehicleClass = Realistic_Police.GetVehicleClass(Owner.WeaponRPT["Fine"])

						if Realistic_Police.VehicleCantHaveFine[vehicleClass] then 
							Realistic_Police.SendNotify(Owner, Realistic_Police.GetSentence("vehicleCantHaveFine"))
							return
						end 
					end

					-- Send information about the type of the entity if it's a player or a vehicle 	
					local RPTCheck = nil 
					if Owner.WeaponRPT["Fine"]:IsPlayer() then 
						Owner.WeaponRPT["Fine"]:Freeze(true)
						RPTCheck = false 
					else 
						RPTCheck = true 
					end 

					-- Remove the Unfreeze timer of the player 
					if timer.Exists("rpt_stungun_unfreeze"..Owner.WeaponRPT["Fine"]:EntIndex()) then 
						timer.Remove("rpt_stungun_unfreeze"..Owner.WeaponRPT["Fine"]:EntIndex()) 
					end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5157d923f067c31c8a8bade97c4eb89b2a760d4d68dd053ca862a8a92a1e5e38

					net.Start("RealisticPolice:Open") 
						net.WriteString("OpenFiningMenu")
						net.WriteBool(RPTCheck)
					net.Send(Owner)
				end 
			end 
		end 
	end 
end 

function SWEP:SecondaryAttack() end 

