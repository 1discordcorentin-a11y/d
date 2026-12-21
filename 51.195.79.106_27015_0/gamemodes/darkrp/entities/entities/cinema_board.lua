-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/cinema_board.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.RenderGroup = RENDERGROUP_OPAQUE

ENT.PrintName = "Cinema Board"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Title")
	self:NetworkVar("Float", 0, "Duration")
end

if SERVER then
	local function syncBoard(ent, metadata)
		ent:SetTitle(metadata and metadata.title or "")
		ent:SetDuration(metadata and metadata.duration or 0)
	end

	local function getCinemaMedia()
		local screen = RestVideo and RestVideo.Screens and RestVideo.Screens:GetCinema()
		return screen and screen:GetPublicMedia()
	end

	local function syncBoards()
		local metadata = getCinemaMedia()
		for _, ent in ipairs(ents.FindByClass("cinema_board")) do
			syncBoard(ent, metadata)
		end
	end

	function ENT:Initialize()
		self:SetModel("models/hunter/plates/plate3x6.mdl")
		self:SetMaterial("phoenix_storms/pack2/black")
		self:DrawShadow(false)

		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:PhysWake()

		timer.Simple(0, function()
			if IsValid(self) then syncBoard(self, getCinemaMedia()) end
		end)
	end

	hook.Add("RestVideoMediaChanged", "CinemaBoard", function(screen, metadata)
		local cinema = RestVideo and RestVideo.Screens and RestVideo.Screens:GetCinema()
		if screen ~= cinema and metadata ~= nil then return end

		syncBoards()

		-- Disposal may notify before the registry selects the next cinema.
		if metadata == nil then timer.Simple(0, syncBoards) end
	end)

	hook.Add("MFPostInitEntities", "CinemaBoard", syncBoards)
	hook.Add("RestVideoScreensChanged", "CinemaBoard", syncBoards)
end

if CLIENT then
	local width, height = 800, 400
	local mat

	local function updateRT() end

	hook.AddRun("InitPostEntity", "CinemaRT", function()
		local RT = GetRenderTarget("CinemaRT", width, height, false)

		mat = CreateMaterial("CinemaRT_Mat", "UnlitGeneric", {
			["$basetexture"] = RT,
			["$detail"] = "effects/rgb",
			["$detailscale"] = 70,
			["$envmap"] = "env_cubemap",
			["$envmaptint"] = "[0.2 0.25 0.3]",
		})

		mat:SetTexture("$basetexture", RT)

		local bg = Material"models/props_lab/warp_sheet"
		local ent = ClientsideModel("models/dav0r/camera.mdl")
		ent:SetNoDraw(true)

		local letters = {
			"C", "I", "N", "E", "F", "L", "E", "X"
		}

		surface.CreateFont("CineflexLogo", {
			size = 52,
			font = "Impact",
			--antialias = true,
		})

		updateRT = function(title, duration)
			render.PushRenderTarget(RT)
				render.Clear(0, 0, 0, 255, true, true)

				local pos = Vector(math.sin(RealTime())*90, math.cos(RealTime())*90, math.sin(RealTime())*-90)

				cam.Start3D(pos, (-pos):Angle(), 90, 0, 0, width, height)
					render.SetMaterial(bg)
					render.DrawBox(Vector(), Angle(0, 45, 45), Vector(-1, -1, -1) * -256, Vector(1, 1, 1) * -256, color_white)

					render.SetColorMaterial()

					for i = 0, 32 do
						render.DrawSphere(Vector(math.sin(i*0.5) * 30, math.cos(i*0.5) * 30, (i-16) * 10), 5, 16, 16, Color(255, 255, 255, 5))
					end
				cam.End3D()

				cam.Start3D(Vector(), Angle(), 90 + math.sin(RealTime()) * 3, 0, 0, width, height)
					ent:SetRenderOrigin(Vector(64, 45, -15))
					ent:SetRenderAngles(Angle(0, 0, 0))
					ent:DrawModel()
					ent:SetRenderOrigin(Vector(64, -51, -15))
					ent:SetupBones()
					ent:DrawModel()
				cam.End3D()

				cam.Start2D()
					surface.SetDrawColor(255, 255, 255, 5)
					--surface.DrawRect(ScrW()/2 - 16, 0, 32, ScrH())
					--surface.DrawRect(16, 16, ScrW() - 32, ScrH() - 32)
					surface.SetFont("CineflexLogo")
					local tw, th = surface.GetTextSize("CINEFLEX")
					tw = tw * 2.9
					local ow = ScrW()/2 - tw/2
					local oh = 32

					for i, v in ipairs(letters) do
						--[[
						local w, h = surface.GetTextSize(v)

						surface.SetTextColor(255, 0, 0)
						surface.SetTextPos(ow, oh + math.sin(RealTime()*10 + i) * 10)
						surface.DrawText(v)
						]]


						local w, h = draw.SimpleTextOutlined(v, "CineflexLogo", ow, oh + math.sin(RealTime()*10 + i) * 10, Color(255, 32, 32), nil, nil, 3, color_black)

						ow = ow + w * 3
					end



					if title ~= "" then
						draw.SimpleText(title, "DermaLarge", ScrW()/2, ScrH()/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
						draw.SimpleText(duration > 0 and nxshop.NiceTime(duration) or "Unknown duration", "DermaLarge", ScrW()/2, ScrH()/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
					else
						draw.SimpleText("Cinema is free!", "DermaLarge", ScrW()/2, ScrH()/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				cam.End2D()
			render.PopRenderTarget()
		end
	end)

	function ENT:Initialize()
	end

	local scale = .3565
	local nextRender = -math.huge
	function ENT:Draw(mode)
		self:DrawModel()

		if not mat then return end

		if SysTime() >= nextRender and mode == 1 then
			updateRT(self:GetTitle(), self:GetDuration())
			nextRender = SysTime() + 1/60
		end

		local pl = LocalPlayer()
		cam.Start3D2D(self:LocalToWorld(Vector(0, 0, 1.8)), self:LocalToWorldAngles(Angle(0, -90, 0)), scale)
			surface.SetDrawColor(color_white)
			surface.SetMaterial(mat)
			surface.DrawTexturedRectUV(-142.6/scale + 10, -71.42/scale + 10, 142.6/scale * 2 - 20, 71.42/scale * 2 - 20, -0.017, -0.015, 1.017, 1.015)
		cam.End3D2D()
	end
end

