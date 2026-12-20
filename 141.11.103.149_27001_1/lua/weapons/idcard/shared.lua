-- oink.industries
-- lua source: lua/weapons/idcard/shared.lua
-- Addon's original -> http://steamcommunity.com/sharedfiles/filedetails/?id=927058207&searchtext=french+card
-- Modification par moi même -> http://steamcommunity.com/id/gauthierplus

if SERVER then
	AddCSLuaFile("shared.lua")
end

if CLIENT then
	SWEP.PrintName = "Carte d'identité"
	SWEP.Slot = 2
	SWEP.SlotPos = 2
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
end

SWEP.Author = "Vukein"
SWEP.Instructions = "Gardez cette carte en main pour la montrer aux autres joueurs."
SWEP.Contact = "https://steamcommunity.com/id/vukein/"
SWEP.Purpose = ""

SWEP.HoldType = "pistol";
SWEP.WorldModel = ""

SWEP.AnimPrefix	 = "pistol"
SWEP.Category = "Carte d'identité"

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

function SWEP:Initialize() self:SetHoldType("pistol") end
function SWEP:CanPrimaryAttack ( ) return false; end
function SWEP:CanSecondaryAttack ( ) return false; end

function SWEP:DrawWorldModel()
end

function SWEP:PreDrawViewModel(vm)
    return true
end

if CLIENT then

surface.CreateFont( "vukein_font", {
	font = "Roboto",
	size = 20,
	weight = 500,
	antialias = true,
} )

surface.CreateFont( "ssvukein_font", {
	font = "Roboto",
	size = 16,
	weight = 500,
	antialias = true,
} )

surface.CreateFont( "vukein_font_bis", {
	font = "Roboto",
	size = 15,
	weight = 450,
	antialias = true,
} )

surface.CreateFont( "vukein_font_yn", {
	font = "Roboto",
	size = 28,
	weight = 500,
	antialias = true,
} )

surface.CreateFont( "vukein_font_bis2", {
	font = "Roboto",
	size = 15,
	weight = 450,
	antialias = true,
} )

surface.CreateFont( "vukein_font_bis3", {
	font = "Roboto",
	size = 18,
	weight = 500,
	antialias = true,
} )

local VUMat = Material("carteid/carte_sully.png")

function SWEP:DrawHUD()
	local LW, LH = 500, 250
	local W,H = ScrW()-LW-5, ScrH()-LH-5
	
	local LP = LocalPlayer()
	LP.PIcon = LP.PIcon or vgui.Create( "ModelImage")
	LP.PIcon:SetSize(146,144)
	LP.PIcon:SetModel(LP:GetModel())
					
	surface.SetMaterial(VUMat)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(W, H, LW, LH)

	LP.PIcon:SetPos(W+25,H+71)
	LP.PIcon:SetPaintedManually(false)
	LP.PIcon:PaintManual()
	LP.PIcon:SetPaintedManually(true)		

	local TextW,TextH = W+175, H + 75
	
	draw.SimpleText("Name :", "vukein_font", TextW, TextH, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText(LP:Nick(), "vukein_font", TextW, TextH+17, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText("Size :", "vukein_font", TextW, TextH+40, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText("1.80m", "vukein_font", TextW+60, TextH+40, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText("Place of Birt :", "vukein_font", TextW, TextH+65, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText("NEW YORK. U.S.A.", "vukein_font", TextW+105, TextH+65, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText("Nationality :", "vukein_font", TextW, TextH+90, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText("USA", "vukein_font", TextW+93, TextH+90, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText("Signature :", "vukein_font", TextW, TextH+115, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	surface.SetDrawColor( 255, 255, 255, 255 ) 
	surface.SetMaterial( Material( "carteid/signature.png" ) )
	surface.DrawTexturedRect( TextW+110, TextH+104, 110, 60 )		

	local DIS = 0
	local CS = 5 
	local LicenseW, LicenseH = W+325, H+90

end


hook.Add("PreDrawTranslucentRenderables", "DrawDICards", function()
	local LPlayer = LocalPlayer()
	for k,v in pairs(player.GetAll()) do
		local CurWep = v:GetActiveWeapon()
		if v != LPlayer and IsValid(CurWep) and v:GetActiveWeapon():GetClass() == "idcard" and v:HasWeapon("idcard") then
			if LPlayer:GetPos():Distance(v:GetPos()) > 1000 then return end
			v.PIcon = v.PIcon or vgui.Create( "ModelImage")
			v.PIcon:SetSize(90,93)
			v.PIcon:SetModel(v:GetModel())
			
			local boneindex = v:LookupBone("ValveBiped.Bip01_R_Hand")
			if boneindex then	
				local HPos, HAng = v:GetBonePosition(boneindex)
				
				HAng:RotateAroundAxis(HAng:Forward(), -90)
				HAng:RotateAroundAxis(HAng:Right(), -90)
				HAng:RotateAroundAxis(HAng:Up(), 5)
				HPos = HPos + HAng:Up()*4 + HAng:Right()*-5 + HAng:Forward()*1
				
				cam.Start3D2D(HPos, HAng, 1)
					surface.SetMaterial(VUMat)
					surface.SetDrawColor(255, 255, 255, 255)
					surface.DrawTexturedRect(0, 0, 15, 8)
				cam.End3D2D()
				cam.Start3D2D(HPos, HAng, .05)
					v.PIcon:SetPos(12,45)
					v.PIcon:SetPaintedManually(false)
					v.PIcon:PaintManual()
					v.PIcon:SetPaintedManually(true)					
					
					local TextW = 105
					
					--draw.SimpleText(v:Nick(), "vukein_font_bis", TextW, 50, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					--draw.SimpleText("Ville de naissance :", "vukein_font_bis2", TextW, 68, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					--draw.SimpleText("Atlas City", "vukein_font_bis", TextW+100, 68, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					--draw.SimpleText("Nationalité :", "vukein_font_bis", TextW, 75, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					--draw.SimpleText("Française", "vukein_font_bis", TextW+90, 75, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

					draw.SimpleText("Name :", "ssvukein_font", TextW, 47, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					draw.SimpleText(v:Nick(), "vukein_font_bis", TextW, 60, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					draw.SimpleText("Size :", "vukein_font_bis", TextW, 75, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					draw.SimpleText("1.80m", "vukein_font_bis", TextW+50, 75, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					draw.SimpleText("Place of Birt :", "vukein_font_bis2", TextW, 93, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					draw.SimpleText("NEW YORK. U.S.A.", "vukein_font_bis2", TextW+80, 93, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					draw.SimpleText("Nationality :", "vukein_font_bis", TextW, 110, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					draw.SimpleText("USA", "vukein_font_bis", TextW+65, 110, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					draw.SimpleText("Signature :", "ssvukein_font", TextW, 130, Color( 0, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

					surface.SetDrawColor( 255, 255, 255, 255 ) 
					surface.SetMaterial( Material( "carteid/signature.png" ) )
					surface.DrawTexturedRect( TextW+80, 104, 90, 45 )		

					local LicenseW = 225
					local DIS = 35
					local CS = 40 

				cam.End3D2D()
				
			end		
		end
	end
end)
end
