-- oink.industries
-- lua source: addons/personal_spawn_pad_2072879129/lua/entities/personal-spawn-pad/cl_init.lua
include("shared.lua")

local Beam1 = Material("models/props_combine/portalball001_sheet")
local color_white = Color(255, 255, 255, 255)

function ENT:Draw()
	self:DrawModel()

	local Vector1 = self:GetPos()
	local Vector2 = Vector1 + Vector(0, 0, 30) -- "height"
	
	render.SetMaterial(Beam1)
	render.DrawBeam(Vector1, Vector2, 9, 0, 0.9, color_white)
end

-- Кэшируем шрифт один раз вне хуков
surface.CreateFont("Arialf", {
	font = "Arial", 
	antialias = true, 
	size = 35,
	extended = true
})

local LocalPlayer = LocalPlayer
local draw = draw
local ScrW = ScrW
local ScrH = ScrH

hook.Add("HUDPaint", "Ironclad_SpawnPadText", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local tr = ply:GetEyeTrace()
	local visible_entity = tr.Entity

	if IsValid(visible_entity) and visible_entity:GetClass() == "personal-spawn-pad" then
		-- Используем DistToSqr для максимальной производительности (~316 юнитов)
		if ply:GetPos():DistToSqr(visible_entity:GetPos()) < 100000 then
			local ownerName = visible_entity:GetNWString("SpawnPadOwner", "Unknown")
			draw.DrawText(
				ownerName .. "'s Spawn Pad",
				"Arialf",
				ScrW() / 2,
				ScrH() / 2 + 150,
				color_white,
				TEXT_ALIGN_CENTER
			)
		end
	end
end)
