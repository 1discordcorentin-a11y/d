-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gang_sign/cl_init.lua
include( 'shared.lua' )

surface.CreateFont("gang_sign", {
	font = "Trebuchet24",
	size = 45,
	weight = 800
})

local color_black = table.Copy(color_black)
local black = Color(30, 30, 30, 250)
local trans_black = Color(20, 20, 20, 200)
local white = Color(230, 230, 230)
local green = Color(100, 200, 100)
local red = table.Copy(DankUI.Red)
local dark_grey = Color(50, 50, 50)
local medium_grey = Color(80, 80, 80)
local light_grey = Color(100, 100, 100)
local max_dist = 250000
local math_Clamp = math.Clamp
local cam_Start3D2D = cam.Start3D2D
local cam_End3D2D = cam.End3D2D
local draw_RoundedBox = draw.RoundedBox
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawRect = surface.DrawRect
local surface_DrawOutlinedRect = surface.DrawOutlinedRect
local draw_SimpleTextOutlined = draw.SimpleTextOutlined
local draw_SimpleText = draw.SimpleText
function ENT:Draw()
    self:DrawModel()

    local Pos = self:GetPos()
    local Ang = self:GetAngles()
	
	local distance = Pos:DistToSqr(LocalPlayer():GetPos())

	if distance > max_dist then return end

	local owner = self:Getowning_ent()
	if !IsValid(owner) then return end
	if !self.GotData then
		local gang = owner:getGang()
		if gang == "" then 
			self.GotData = true
			self.NoGang = true
			return 
		end
		self.Gang = gang
		self.GangWorth = self:GetWorth() 
		self.GangLevel = self:GetLevel()
		self.Prestige = self:GetPrestige()
		self.GangMaxCount = self:GetMaxMembers() 
		self.GangMemberCount = self:GetMembers()
		-- Use the owner's replicated netvar - clients do not have full cache data for other gangs.
		local allyName = owner:GetNetVar("gangAllyName")
		self.AllianceGangName = (allyName and allyName ~= "") and allyName or nil
		self.GotData = true
		self.GangColor = table.Copy(Gangs.GetColor(self.Gang))
		self.PrestigeColor = table.Copy(Gangs.PrestigeColors[self.Prestige])
		self.PrestigeColorDarker = table.Copy(Gangs.PrestigeColors[self.Prestige])
		self.PrestigeColorDarker.a = self.PrestigeColorDarker.a - 100
		self.PrestigeColorDarkest = table.Copy(Gangs.PrestigeColors[self.Prestige])
		self.PrestigeColorDarkest.a = self.PrestigeColorDarkest.a - 200
	end
	-- Keep alliance text up-to-date if it changes after the sign was first seen.
	if !self.NoGang then
		local allyName = owner:GetNetVar("gangAllyName")
		local normalized = (allyName and allyName ~= "") and allyName or nil
		if self.AllianceGangName ~= normalized then
			self.AllianceGangName = normalized
		end
	end
	local alpha = (max_dist - distance) / 255
	local alpha_clamped = math_Clamp(alpha, 0, 255)
	black.a = math_Clamp(alpha, 0, 250)
	white.a = alpha_clamped
	if self.NoGang then
		self.GangColor = red
		self.PrestigeColor = red 
		self.PrestigeColorDarker = red 
		self.PrestigeColorDarkest = red 
	end
	self.GangColor.a = alpha_clamped
	self.PrestigeColor.a = alpha_clamped
	self.PrestigeColorDarker.a = math_Clamp(alpha, 0, 100)
	self.PrestigeColorDarkest.a = math_Clamp(alpha, 0, 50)
	green.a = alpha_clamped
	dark_grey.a = alpha_clamped
	light_grey.a = alpha_clamped
	medium_grey.a = alpha_clamped
	color_black.a = alpha_clamped

    Ang:RotateAroundAxis(Ang:Up(), 90)

    cam_Start3D2D(Pos + Ang:Up() * 1.6, Ang, 0.11)
		//canvas
		if self:GetMaterial() == "phoenix_storms/gear" then
			surface_SetDrawColor(black)
		else
			surface_SetDrawColor(trans_black)
		end
		surface_DrawRect(-215, -215, 430, 430)
		draw_RoundedBox(0,-214, -214, 428, 60, self.PrestigeColor)
		surface_SetDrawColor(self.GangColor)
		surface_DrawOutlinedRect(-215, -215, 430, 430)
		surface_DrawOutlinedRect(-215, -215, 430, 60)
		draw_SimpleTextOutlined(self.NoGang and "No gang" or self.Gang, "gang_sign", 0, -210, self.GangColor, TEXT_ALIGN_CENTER, nil, 1, color_black)
		if !self.NoGang then
			draw_SimpleTextOutlined("Prestige " .. self.Prestige, "GModToolName", 0, -135, self.PrestigeColor, TEXT_ALIGN_CENTER, nil, 1, color_black)
			draw_SimpleTextOutlined("Level " .. self.GangLevel, "GModToolName", 0, -55, self.PrestigeColor, TEXT_ALIGN_CENTER, nil, 1, color_black)
			if self.AllianceGangName then
				draw_RoundedBox(0, -214, 35, 428, 60, self.PrestigeColorDarkest)
				draw_SimpleTextOutlined("Alliance: " .. self.AllianceGangName, "gang_sign", 0, 40, white, TEXT_ALIGN_CENTER, nil, 1, color_black)

				draw_RoundedBox(0, -214, 95, 428, 60, self.PrestigeColorDarker)
				draw_SimpleTextOutlined(DarkRP.formatMoney(self.GangWorth), "gang_sign", 0, 100, green, TEXT_ALIGN_CENTER, nil, 1, color_black)

				draw_RoundedBox(0, -214, 154, 428, 60, self.PrestigeColor)
				draw_SimpleTextOutlined(self.GangMemberCount .. "/" .. self.GangMaxCount .. " members", "gang_sign", 0, 160, white, TEXT_ALIGN_CENTER, nil, 1, color_black)
			else
				-- no alliance: expand wealth + members panels to fill the space
				draw_RoundedBox(0, -214, 35, 428, 90, self.PrestigeColorDarker)
				draw_SimpleTextOutlined(DarkRP.formatMoney(self.GangWorth), "gang_sign", 0, 55, green, TEXT_ALIGN_CENTER, nil, 1, color_black)

				draw_RoundedBox(0, -214, 125, 428, 90, self.PrestigeColor)
				draw_SimpleTextOutlined(self.GangMemberCount .. "/" .. self.GangMaxCount .. " members", "gang_sign", 0, 145, white, TEXT_ALIGN_CENTER, nil, 1, color_black)
			end
		end
    cam_End3D2D()
end
