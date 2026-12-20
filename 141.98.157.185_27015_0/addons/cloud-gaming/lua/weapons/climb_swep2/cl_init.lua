-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/climb_swep2/cl_init.lua
include("shared.lua")

SWEP.PrintName       = "Climb SWEP 3"
SWEP.Slot             = 0
SWEP.SlotPos         = 4
SWEP.DrawAmmo         = false
SWEP.DrawCrosshair     = false

local MaxJumps = 3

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
