-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gang_credit_printer/cl_init.lua
include("shared.lua")

ENT.Rand = 2
ENT.NextRand = CurTime() + 3

local green = Color(0, 220, 0)
local red = Color(220, 0, 0)
local orange = Color(255,140,0, 255)
local green2 = Color(0, 128, 0, 255)
local green3 = Color(0, 100, 255, 255)
local turq =Color(0, 128, 128, 255) 
local purp = Color(128, 128, 0, 255)
local next_use = CurTime()
local PRINT_SECONDS = 3.6
local LAND_SECONDS = 3
local MAX_PILE = 8
local FAN_DEGREES_PER_SECOND = 540
local SCREEN_CORNER = Vector(18.518, -10.9, 63.761)
local SCREEN_ANGLE = Angle(0, 90, 78)
local SCREEN_SCALE = 0.033
local SCREEN_W, SCREEN_H = 576, 352
local header_text = Color(18, 18, 18)
local dim_text = Color(150, 150, 150)
local disabled_text = Color(120, 120, 120)
local coin_icon = Material("cg/credit_printer/cp_icon")
local UNPAINTED = Vector(0.3, 0.31, 0.34)

surface.CreateFont("gang_credit_printer",{
	font = "Roboto",
	weight = 900,
	size = 75
})

local convar = GetConVar("cg_thirdperson")

function ENT:GetPlayerColor()
	local color = self:GetColor()
	if color.r == 255 && color.g == 255 && color.b == 255 then return UNPAINTED end
	return Vector(color.r / 255, color.g / 255, color.b / 255)
end

function ENT:PrintElapsed()
	local elapsed = CurTime() - self:GetLastPrint()
	if self:GetCredits() > 0 && elapsed >= 0 && elapsed < PRINT_SECONDS then return elapsed end
end

function ENT:ShownCredits(elapsed)
	if elapsed && elapsed < LAND_SECONDS then return self:GetCredits() - 1 end
	return self:GetCredits()
end

function ENT:Animate(elapsed)
	local fan1 = self:LookupBone("fan1")
	if !fan1 then return end
	local pile = math.min(elapsed && self:GetCredits() - 1 || self:GetCredits(), MAX_PILE)
	self:SetBodygroup(self:FindBodygroupByName("pile"), pile)
	local sequence = self:LookupSequence(elapsed && "print" .. pile || "idle")
	if self:GetSequence() != sequence then
		self:ResetSequence(sequence)
		self:SetPlaybackRate(0)
	end
	self:SetCycle(elapsed && elapsed / PRINT_SECONDS || 0)
	local spin = Angle(0, 0, CurTime() * FAN_DEGREES_PER_SECOND % 360)
	self:ManipulateBoneAngles(fan1, spin)
	self:ManipulateBoneAngles(self:LookupBone("fan2"), spin)
	self:InvalidateBoneCache()
end

function ENT:PrintSeconds()
	return self:GetCPU() && self.Time * 0.85 || self.Time
end

function ENT:RateText()
	local seconds = self:PrintSeconds()
	if seconds < 60 then return "1 credit every " .. seconds .. " sec" end
	return "1 credit every " .. math.Round(seconds / 60) .. " min"
end

function ENT:DrawScreenHeader(name, color, elapsed)
	surface.SetDrawColor(DankUI.CloudBlue)
	surface.DrawRect(0, 0, SCREEN_W, 40)
	draw.SimpleText("Credit Printer", "dank_ui.20", 18, 20, header_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(elapsed && "PRINTING" || "ONLINE", "dank_ui.small", SCREEN_W - 18, 20, header_text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(name, "dank_ui.medium", SCREEN_W / 2, 70, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawScreenCredits(credits)
	local label = credits == 1 && "1 credit" || credits .. " credits"
	surface.SetFont("dank_ui.large")
	local width = surface.GetTextSize(label)
	local left = SCREEN_W / 2 - (width + 68) / 2
	if !coin_icon:IsError() then
		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(coin_icon)
		surface.DrawTexturedRect(left, 99, 54, 54)
	end
	draw.SimpleText(label, "dank_ui.large", left + 68, 126, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(self:RateText(), "dank_ui.20", SCREEN_W / 2, 172, dim_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawScreenTimer()
	local time_left = math.max(self:GetNextPrint() - CurTime(), 0)
	local fill = math.Clamp(1 - time_left / self:PrintSeconds(), 0, 1) * 400
	draw.RoundedBox(8, 88, 192, 400, 16, DankUI.Panel)
	if fill >= 16 then
		draw.RoundedBox(8, 88, 192, fill, 16, DankUI.CloudBlue)
	end
	draw.SimpleText("Next credit in " .. Cloud.TimeLeftString(time_left), "dank_ui.small", SCREEN_W / 2, 226, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawScreenFooter(credits)
	draw.RoundedBox(22, SCREEN_W / 2 - 124, 246, 248, 44, credits > 0 && green2 || DankUI.Panel)
	draw.SimpleText(credits > 0 && "Press E to withdraw" || "No credits yet", "dank_ui.20", SCREEN_W / 2, 268, credits > 0 && color_white || disabled_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawRect(24, 306, SCREEN_W - 48, 2)
	draw.SimpleText("Health " .. self:Health() .. " / 5000", "dank_ui.small", SCREEN_W / 2, 330, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawScreen(name, color, elapsed)
	local credits = self:ShownCredits(elapsed)
	surface.SetDrawColor(DankUI.Background)
	surface.DrawRect(0, 0, SCREEN_W, SCREEN_H)
	self:DrawScreenHeader(name, color, elapsed)
	self:DrawScreenCredits(credits)
	self:DrawScreenTimer()
	self:DrawScreenFooter(credits)
end

function ENT:DrawTranslucent(flags)
	if LocalPlayer():GetNetVar("carrying") && LocalPlayer():GetNetVar("carrying") == self && !convar:GetBool() then return end
	render.SetColorModulation(1, 1, 1)
	self:DrawModel(flags)
end

function ENT:Draw(flags)
	if LocalPlayer():GetNetVar("carrying") && LocalPlayer():GetNetVar("carrying") == self && !convar:GetBool() then return end
	local elapsed = self:PrintElapsed()
	self:Animate(elapsed)
	render.SetColorModulation(1, 1, 1)
    self:DrawModel(flags)

    local Pos = self:GetPos()
	
	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	if (dist > 50000) then return end

	Hints.AddEnt(self)

	local name = self:GetGangID() && Gangs.Cache.GetName(self:GetGangID())

	local color = Gangs.GetColor(name)

	if !name then return end

	cam.Start3D2D(self:LocalToWorld(SCREEN_CORNER), self:LocalToWorldAngles(SCREEN_ANGLE), SCREEN_SCALE)
		self:DrawScreen(name, color, elapsed)
	cam.End3D2D()
end

local total_time = Cloud.DevMode && 25 || Cloud.QAMode && 15 || 300 
net.Receive('Gang.Printer.Withdraw', function()
	if net.ReadBit() == 1 then
		local ent = net.ReadEntity()
		local credits = ent:GetCredits()

		DankUI.LoadingCircle(total_time)

		Gangs.Notify("Withdrawing " .. credits .. " credits from the printer. This will take " .. Cloud.TimeLeftString(total_time) .. ".")
	else
		DankUI.RemoveLoardingCircle()
	end
end)
