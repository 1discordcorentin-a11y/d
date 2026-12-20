-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/cp_locker/cl_init.lua
include("shared.lua")

local orange = Color(255,140,0, 255)
local dark_bg = Color(30,30,30,200)

local math_sin = math.sin
local CurTime = CurTime
local Lerp = Lerp
local math_Round = math.Round
local color_white = color_white
local color_black = color_black
local draw_SimpleTextOutlined = draw.SimpleTextOutlined
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawOutlinedRect = surface.DrawOutlinedRect
local surface_DrawRect = surface.DrawRect
local black = Color(30, 30, 30, 220)

local convar = GetConVar("cg_thirdperson")
function ENT:Draw()
	if LocalPlayer():GetNetVar("carrying") && LocalPlayer():GetNetVar("carrying") == self && !convar:GetBool() then return end
    self:DrawModel()
    local Pos = self:GetPos()
    local Ang = self:GetAngles()
	
	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	if (dist > 20000) then return end
	Hints.AddEnt(self)
end
