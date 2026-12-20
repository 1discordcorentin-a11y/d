-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_fed/cl_init.lua
include("shared.lua")

SWEP.PrintName       = "Fed"
SWEP.Slot             = 0
SWEP.SlotPos         = 4
SWEP.DrawAmmo         = false
SWEP.DrawCrosshair     = false

local MaxJumps = 3


local blue = Color( 60, 60, 158, 250 )
local red = Color(220, 65, 65, 220)
local grey = Color( 20, 20, 20, 150 )

local pink1 = Color(225, 181, 229, 255)
local pink2 = Color(225, 181, 229, 122)
local HSVToColor = HSVToColor
local math_Round = math.Round
local math_Clamp = math.Clamp

function SWEP:DrawHUD()
    local Jumps = LocalPlayer():GetNetVar("climbJumps") or 0
    local width, height = 300, 30
    local x, y = ScrW() / 2, ScrH() * 0.95


    // Draw Jump-Monitor
    draw.RoundedBox(4, x - width / 2, y, width, height, pink2)
    if (MaxJumps - Jumps) > 0 then 
        draw.RoundedBox(4, x - width / 2, y, width * (MaxJumps - Jumps) / MaxJumps, height, pink1)
    end
    draw.DrawText("Jumps: "..(MaxJumps - Jumps).." of "..MaxJumps, "dank_ui.20", x - width / 2 + 10, y, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local vel = math_Round(LocalPlayer():GetVelocity():Length())
    draw.DrawText(vel, "dank_ui.20", x + width / 2 - 10, y, HSVToColor(1, 1, math_Clamp(vel * 0.24, 0, 360)), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local powerW = self:GetPower() * 3
	local w, h = 300, 30
	local x = math.floor( ScrW() / 2 - w / 2 )
	y = y - 40
	draw.RoundedBox( 0, x, y, w, h, grey )
	draw.RoundedBox( 0, x + 1, y + 1, powerW - 2, h - 2, blue )
	draw.SimpleText( powerW / 3, "Trebuchet24", ScrW() / 2, y + 3, powerW > 50 and color_white or red, TEXT_ALIGN_CENTER )
end

function SWEP:DrawWorldModel() 
    return false 
end

function SWEP:PrimaryAttack()
    return true
end

function SWEP:SecondaryAttack()
    return true
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end
