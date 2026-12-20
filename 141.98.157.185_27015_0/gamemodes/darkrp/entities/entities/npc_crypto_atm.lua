-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_crypto_atm.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Crypto ATM"
ENT.Author = "roast"
ENT.Base = "base_useable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true
ENT.TitleOffset = 300

ENT.Model = "models/props_wasteland/controlroom_monitor001b.mdl"
ENT.ModelScale = 1
ENT.Name = "Crypto"

if SERVER then
	if Crypto and Crypto.Menu then
		function ENT:AcceptInput(name, activator, caller, data)
			if caller.TokensSpam && caller.TokensSpam > CurTime() then
				return
			end
			caller.TokensSpam = CurTime() + 1
			Crypto.Menu(caller, self)
		end
		Cloud.NPC.Register("crypto_atm", Vector(2395.871338, -2648.899902, -140), Angle(0, 0, 0), "Beach")
		Cloud.NPC.Register("crypto_atm", Vector(-1528.224976, -7615.865234, -140), Angle(0, 90, 0), "Station")
		Cloud.NPC.Register("crypto_atm", Vector(-2925.562500, -1197.703613, -140), Angle(0, 0, 0), "Bank")
	end
end

if CLIENT then
	local math_sin = math.sin
	local CurTime = CurTime
	local Lerp = Lerp
	local math_Round = math.Round
	local color_white = color_white
	local color_black = color_black
	local draw_SimpleTextOutlined = draw.SimpleTextOutlined
	local surface_SetDrawColor = surface.SetDrawColor
	local surface_DrawRect = surface.DrawRect
	local draw_WebImage = draw.WebImage
	local col2= Color(40, 40, 40)
	local col = Color(70, 70, 70)
	local url = "https://s2.coinmarketcap.com/static/img/coins/64x64/1.png"
	function ENT:Draw()
		self:DrawModel()
		if not Crypto then return end

		local Pos = self:GetPos()
		local Ang = self:GetAngles()
		
		local dist = Pos:DistToSqr(LocalPlayer():GetPos())
		if (dist > 40000) then return end

		Ang:RotateAroundAxis(Ang:Up(), 90)
		Ang:RotateAroundAxis(Ang:Forward(), 103)
		cam.Start3D2D((Pos + Ang:Up() * 16.3) - Ang:Right() * 11, Ang, 0.11)
			surface_SetDrawColor(DankUI.Panel)
			surface_DrawRect(-100, 55, 205, 165)
			surface_SetDrawColor(col2)
			surface_DrawRect(-100, 55, 205, 165)
			col.a = 127.5 + math_sin(CurTime()) * 127.5
			surface_SetDrawColor(col)
			surface_DrawRect(-100 + 20, 55 + 20, 205 - 40, 165 - 40)
			local y = 55 + (165 - (64 + 70))
			draw_WebImage(url, -100 + (205/2 - 32), y, 64, 64)
			draw_SimpleTextOutlined("Buy | Sell", "dank_ui.medium", 0, y + 64 + 25, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
			draw_SimpleTextOutlined(self.Name, "npc_overhead", 0, math_sin(CurTime() * 2) * 20 - 75, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_LEFT, 1, color_black)			
		cam.End3D2D()
	end
end
