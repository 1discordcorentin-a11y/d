-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/cg_billboard.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Billboard"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = false

ENT.Model = "models/props/cs_assault/Billboard.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Image")
end

if SERVER then
	function ENT:Initialize()
		self:SetModel(self.Model)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)

		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:EnableMotion(false)
		end
	end
end

if CLIENT then
	local draw_WebImage = draw.WebImage
	local math_Clamp = math.Clamp
	local math_floor = math.floor
	local LocalPlayer = LocalPlayer
	local CurTime = CurTime

	local MAX_DISTANCE = 2236
	local FADE_DISTANCE = 500

	local CYCLE_TIME = 30
	local IMAGE_FADE_TIME = 2

	local imageCache = {}

	local function GetImages(str)
		local images = imageCache[str]
		if not images then
			images = string.Explode("|", str)
			imageCache[str] = images
		end
		return images
	end

	local DRAW_OFFSET = Vector(1, -111, 58)
	local DRAW_WIDTH = 554
	local DRAW_HEIGHT = 290
	local DRAW_SCALE = 0.4

	local drawColor = Color(255, 255, 255, 255)

	function ENT:Draw()
		self:DrawModel()

		local imageString = self:GetImage()
		if imageString == "" then return end

		local distance = LocalPlayer():GetPos():Distance(self:GetPos())
		if distance > MAX_DISTANCE then return end

		local baseAlpha = math_Clamp((MAX_DISTANCE - distance) / FADE_DISTANCE, 0, 1) * 255

		local baseAngles = self:GetAngles()
		local drawAngles = self:GetAngles()
		drawAngles:RotateAroundAxis(baseAngles:Forward(), 90)
		drawAngles:RotateAroundAxis(baseAngles:Up(), 90)

		local images = GetImages(imageString)
		local count = #images
		local index = 0
		local blend = 0
		if count > 1 then
			local time = CurTime()
			index = math_floor(time / CYCLE_TIME) % count
			blend = math_Clamp(((time % CYCLE_TIME) - (CYCLE_TIME - IMAGE_FADE_TIME)) / IMAGE_FADE_TIME, 0, 1)
		end

		cam.Start3D2D(self:LocalToWorld(DRAW_OFFSET), drawAngles, DRAW_SCALE)
			if blend > 0 then
				drawColor.a = baseAlpha
				draw_WebImage(images[(index + 1) % count + 1], 0, 0, DRAW_WIDTH, DRAW_HEIGHT, drawColor)
			end

			drawColor.a = baseAlpha * (1 - blend)
			draw_WebImage(images[index + 1], 0, 0, DRAW_WIDTH, DRAW_HEIGHT, drawColor)
		cam.End3D2D()
	end
end

