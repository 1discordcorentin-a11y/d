-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/car_terminal.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.PrintName = "Car Deployment Terminal"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.ToolgunDisabled = true

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/grinchfox/rp/terminal.mdl")
		self:SetBodygroup(1, 1)
		self:PhysicsInit(SOLID_VPHYSICS)
		--self:SetCollisionGroup(COLLISION_GROUP_NONE)
		--self:SetMoveType(MOVETYPE_VPHYSICS)

		self:SetUseType(SIMPLE_USE)

		if GAMEMODE.Config.locale ~= "ru" then
			self:SetSubMaterial(0, "models/grinchfox/rp/terminal_en")
		end
	end

	function ENT:Use(ply)
		NxCarsMenu(ply, self)
	end
end

function ENT:SetupDataTables()
end

if CLIENT then
	surface.CreateFont("CarTerm", {
		font = "Arial",
		size = 100
	})

	local width = 640
	local height = 480

	local CoolCarRT, CoolCarMat

	timer.Simple(0, function()
		CoolCarRT = GetRenderTarget("CoolCarRT", width, height, false)
		CoolCarMat = Material("models/grinchfox/rp/terminal_rt")
		if not CoolCarMat:IsError() then
			CoolCarMat:SetTexture("$basetexture", CoolCarRT)
		else
			print("\n\n\nUh oh, something is catastrophically wrong with your mounted content!\n\n\n")
		end
	end)

	local entity, a, b, bones, shouldDraw, failed
	shouldDraw = true -- draw once

	local bg = Material"models/props_lab/warp_sheet"
	local bsod = Material"noiwex/parking_machine/screen"
	hook.Add("RenderScene", "CoolCarRT", function(origin, angles)
		if not (nxcars and shouldDraw) or failed then
			return
		end

		if not IsValid(entity) then
			failed = true
			local cars = {}
			for carId in pairs(nxcars) do
				if carId ~= "helicopter" then table.insert(cars, carId) end
			end

			local randomCar = list.Get("Vehicles")[table.Random(cars)]
			entity = ClientsideModel(randomCar and randomCar.Model or "models/buggy.mdl")
			failed = false
			entity:SetNoDraw(true)
			a, b = entity:GetModelBounds()
			bones = math.max(a.y, b.y) * 1.5
		end

		render.PushRenderTarget(CoolCarRT)
			render.Clear(0, 0, 0, 255, true, true)

			cam.Start3D(Vector(0, bones*2, 64), Angle(0, -90, 0), 40, 0, 0, width, height, 1, 9000)
				render.SuppressEngineLighting(true)
				render.SetLightingOrigin( entity:GetPos() )
				render.ResetModelLighting(0.3, 0.3, 0.3)


				local col = HSVToColor((CurTime() * 8)%360, 1, 1)
				render.SetColorModulation(col.r/255, col.g/255, col.b/255)
				render.SetMaterial(bg)
				render.DrawBox(Vector(), Angle(0, 45, 0), Vector(-1, -1, -1) * -bones, Vector(1, 1, 1) * -bones, color_white, false)
				entity:SetAngles(Angle(0, (RealTime() * 20)%360, 0))
				entity:DrawModel()
				render.SuppressEngineLighting(false)
			cam.End3D()

			cam.Start2D()
				draw.SimpleText(DarkRP.getPhrase("car_terminal"), "CarTerm", width/2, 8, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			cam.End2D()
		render.PopRenderTarget()

		shouldDraw = false
	end)

	local maxdist = 400 ^ 2
	function ENT:Draw()
		self:DrawModel()

		local d = DynamicLight(self:EntIndex())
		if d then
			d.pos = self:LocalToWorld(Vector(10, 0, 54))
			d.r = 200
			d.g = 200
			d.b = 255
			d.brightness = 3
			d.Decay = 0
			d.Size = 64
			d.noworld = true
			d.DieTime = CurTime() + 1
		end

		shouldDraw = shouldDraw or self:GetPos():DistToSqr(EyePos()) < maxdist
	end

	function ENT:UseClientside(pl)
		DarkRP.showCarsMenu(self)
	end
end

