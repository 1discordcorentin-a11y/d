-- oink.industries
-- lua source: addons/advanced_weapon_license_v1.1.6/lua/weapons/weapon_awl_license/shared.lua
/*
    Addon id: 298e22d1-de1d-4fc5-8779-0cba05488946
    Version: v1.1.6 (stable)
*/

AddCSLuaFile("shared.lua")

SWEP.PrintName = "Weapon License"
SWEP.Slot = 2
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5ad33aec4aac76d05cffc36a7a7e0a7f0c48faf25ae23d1dbc1e3cf2df0c5a25

SWEP.Author = "Kobralost"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d432b1b59ec095486fc9652104f727d9eaf6412226d18f96dc4abe2260c4844

SWEP.HoldType = "pistol";
SWEP.WorldModel = "models/hunter/plates/plate.mdl"

SWEP.AnimPrefix	 = "pistol"
SWEP.Category = "Advanced Weapon License"

SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92f345c3b4728531517fbf8e1718d13d5ea191821e27d5e5c74797e367c212bd

local AWLModel
if CLIENT then
	function SWEP:DrawHUD()
		local ply = LocalPlayer()
		if not IsValid(ADLBaseFrame) && not ply:InVehicle() && not ply:ShouldDrawLocalPlayer() then 
			local W, H = ScrW(), ScrH()
	
			surface.SetMaterial(AWLicense.Materials["card"])
			surface.SetDrawColor(AWLicense.Colors["white"])
			surface.DrawTexturedRect(W-W*0.29, H-H*0.26, W*0.285, H*0.245)
	
			AWLModel = AWLModel or vgui.Create( "ModelImage" )
			AWLModel:SetSize(W*0.285*0.24, H*0.245*0.49)
			AWLModel:SetPos(W*0.73, H*0.808)
			AWLModel:SetModel(ply:GetModel())
			
			AWLModel:SetPaintedManually(false)
			AWLModel:PaintManual()
			AWLModel:SetPaintedManually(true)	
	
			draw.SimpleText(AWLicense.GetSentence("namelicense"), "awl_font_1", W*0.854, H*0.7455, AWLicense.Colors["whitegray220"], TEXT_ALIGN_CENTER)
			draw.SimpleText("ID : "..ply:SteamID64(), "awl_font_3", W*0.8, H*0.81, AWLicense.Colors["black"], TEXT_ALIGN_LEFT)
			draw.SimpleText(string.upper(ply:Name()), "awl_font_3", W*0.8, H*0.84, AWLicense.Colors["black"], TEXT_ALIGN_LEFT)
	
			for i=1, 4 do 
				surface.SetMaterial(AWLicense.Theory[i]["Icon"])
				surface.SetDrawColor(AWLicense.Colors["white"])
				surface.DrawTexturedRect(i<3 and W*0.8 or W*0.903, H*0.828 + (i<3 and i*H*0.045 or i*H*0.045 - H*0.089), W*0.025, W*0.025)
				
				draw.DrawText(AWLicense.CheckLicense(AWLicense.Theory[i]["Name"], "practice") and "☑" or "☒", "awl_font_4", i<3 and W*0.835 or W*0.94, H*0.833 + (i<3 and i*H*0.045 or i*H*0.045 - H*0.089), AWLicense.CheckLicense(AWLicense.Theory[i]["Name"], "practice") and AWLicense.Colors["green"] or AWLicense.Colors["red"], TEXT_ALIGN_LEFT) 
			end 
		end 
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5ad33aec4aac76d05cffc36a7a7e0a7f0c48faf25ae23d1dbc1e3cf2df0c5a25

	AWLicense.PlayerToDraw = AWLicense.PlayerToDraw or {}
	function SWEP:DrawWorldModel()
		AWLicense.PlayerToDraw[self:GetOwner()] = true
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92f345c3b4728531517fbf8e1718d13d5ea191821e27d5e5c74797e367c212bd

	local function drawCard(self)
		local v = self

		v.ADLPModel2 = v.ADLPModel2 or vgui.Create( "ModelImage" )
		v.ADLPModel2:SetSize(60,60)
		v.ADLPModel2:SetModel(v:GetModel())
		 
		local AdlBone = v:LookupBone("ValveBiped.Bip01_R_Hand")
		if AdlBone then	
			local HandPos, HandAng = v:GetBonePosition(AdlBone)
			
			HandAng:RotateAroundAxis(HandAng:Forward(), -90)
			HandAng:RotateAroundAxis(HandAng:Right(), -90)
			HandAng:RotateAroundAxis(HandAng:Up(), 5)
			HandPos = HandPos + HandAng:Up()*4 + HandAng:Right()*-5 + HandAng:Forward()*1
			
			cam.Start3D2D(HandPos, HandAng, 0.05)
				surface.SetMaterial(AWLicense.Materials["card"])
				surface.SetDrawColor(AWLicense.Colors["white"])
				surface.DrawTexturedRect(0, 0, 250, 130)

				draw.DrawText(AWLicense.GetSentence("namelicense"), "awl_font_5", 125, 5, AWLicense.Colors["white"], TEXT_ALIGN_CENTER)
				draw.DrawText("ID : "..(v:SteamID64() or ""), "awl_font_6", 75, 38, AWLicense.Colors["black"], TEXT_ALIGN_LEFT)
				draw.DrawText(v:Name(), "awl_font_5", 75, 53, AWLicense.Colors["black"], TEXT_ALIGN_LEFT)

				v.ADLPModel2:SetPos(12,38)
				v.ADLPModel2:SetPaintedManually(false)
				v.ADLPModel2:PaintManual()
				v.ADLPModel2:SetPaintedManually(true)	
				surface.SetDrawColor(AWLicense.Colors["white"])

				for i=1, 4 do 
					surface.SetMaterial(AWLicense.Theory[i]["Icon"])
					surface.DrawTexturedRect(i<3 and 75 or 175, i<3 and 45+i*25 or 45+i*25-50, 25, 25)
					
					draw.DrawText(AWLicense.CheckLicense(AWLicense.Theory[i]["Name"], "practice", v) and "☑" or "☒", "awl_font_3", i<3 and 108 or 205, i<3 and 45+i*25 or 45+i*25-50, AWLicense.CheckLicense(AWLicense.Theory[i]["Name"], "practice", v) and AWLicense.Colors["green"] or AWLicense.Colors["red"], TEXT_ALIGN_LEFT) 
				end 
			cam.End3D2D()
		end

		AWLicense.PlayerToDraw[v] = nil
	end

	hook.Add("PreDrawEffects", "AWLicense:PostPlayerDraw", function(viewmodel, ply)
		for k, v in pairs(AWLicense.PlayerToDraw) do
			local ply = k 

			if IsValid(ply) && ply:IsPlayer() then 
				drawCard(ply)
			end
		end
	end)
else 
	function SWEP:PrimaryAttack()
		local ply = self:GetOwner()
		local ent = ply:GetEyeTrace().Entity 
		if not AWLicense.ActivateCheck then return end 

		if IsValid(ent) && ent:IsPlayer() then 
			net.Start("AWL:License")
				net.WriteEntity(ply)
			net.Send(ent)
		end 
	end
end

function SWEP:Initialize() self:SetHoldType("pistol") end
function SWEP:CanSecondaryAttack() return false end
function SWEP:CanPrimaryAttack() return false end
function SWEP:PreDrawViewModel() return true end

