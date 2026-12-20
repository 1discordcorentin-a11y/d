-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/locker_holder/cl_init.lua
include("shared.lua")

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
    self:DrawModel()
end
