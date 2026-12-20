-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weed_plant/cl_init.lua
include('shared.lua')

local color_white = Color(255, 255, 255)
local color_black = Color(0, 0, 0)

local scales_adjust = {
	[1] = -50,
	[1.25] = -60,
	[1.5] = -70
}

local scale_to_seeds = {
	[1] = 1,
	[1.25] = 2,
	[1.5] = 3
}

local pharm_ready = Color(120, 255, 160, 255)
local pharm_grow = Color(200, 200, 120, 255)

function ENT:Draw()
	self.Entity:DrawModel()

	local pos = self:GetPos()
	local ang = self:GetAngles()
	local distance = pos:DistToSqr(LocalPlayer():GetPos())

	if distance > 160000 then return end
	color_white.a = 400 - (distance / 400)
	color_black.a = 400 - (distance / 400)

	local endTime = self.GetGrowEndTime and self:GetGrowEndTime() or 0
	local timeLeft = math.max(0, endTime - CurTime())
	local growing = self:GetStage() > 0 and self:GetStage() < 8 and timeLeft > 0
	local timeText = string.format("%d:%02d", math.floor(timeLeft / 60), math.floor(timeLeft % 60))

	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	cam.Start3D2D(self:GetPos() + ang:Right() * scales_adjust[self:GetModelScale()], ang, 0.1)
		draw.SimpleTextOutlined(self:GetStage() == 0 and "Plant pot" or self:GetStage() == 8 and "Ready to harvest!" or "Growing...", "GModToolName", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
		draw.SimpleTextOutlined((self.Automated && "[A] " || "") .. "Seeds " .. self:GetSeeds() .. "/" .. scale_to_seeds[self:GetModelScale()], "GModToolName", 0, 70, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
		if growing then
			draw.SimpleTextOutlined(timeText, "GModToolName", 0, 140, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
		end
	cam.End3D2D()

	ang:RotateAroundAxis(ang:Up(), 180)
	ang:RotateAroundAxis(ang:Forward(), 180)
	cam.Start3D2D(self:GetPos() + ang:Right() * scales_adjust[self:GetModelScale()], ang, 0.1)
		draw.SimpleTextOutlined(self:GetStage() == 0 and "Plant pot" or self:GetStage() == 8 and "Ready to harvest!" or "Growing...", "GModToolName", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
		draw.SimpleTextOutlined((self.Automated && "[A] " || "") .. "Seeds " .. self:GetSeeds() .. "/" .. scale_to_seeds[self:GetModelScale()], "GModToolName", 0, 70, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
		if growing then
			draw.SimpleTextOutlined(timeText, "GModToolName", 0, 140, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
		end
	cam.End3D2D()
end

local menu

local function AddButton(fr, y, think, click)
	local btn = vgui.Create("DButton", fr)
	btn:SetSize(fr:GetWide() - 20, 40)
	btn:SetPos(10, y)
	btn.Think = think
	btn.DoClick = click
	return btn
end

local function DiscountedPrice(ent, price)
	local discountPercent = hook.Run("DarkRP.PriceDiscount", LocalPlayer(), ent, "entity")
	if discountPercent then
		return math.Round(price - (price * discountPercent))
	end
	return price
end

net.Receive("WeedPot.Menu", function()
	local ent = net.ReadEntity()
	if !IsValid(ent) then return end

	if IsValid(menu) then menu:Remove() end
	local fr = vgui.Create("dank_ui.frame")
	menu = fr
	fr:SetSize(260, 150)
	fr:Center()
	fr:SetTitle("Weed Pot")

	AddButton(fr, 40, function(btn)
		if !IsValid(ent) then fr:Close() return end
		if ent.Automated then
			local cap = (scale_to_seeds[ent:GetModelScale()] || 1) * 3
			if ent:GetSeeds() >= cap then
				btn:SetText("Seeds full")
				btn:SetEnabled(false)
			else
				btn:SetText("Buy Seed - " .. DarkRP.formatMoney(DiscountedPrice(ent, ent.SeedPrice)))
				btn:SetEnabled(true)
			end
		elseif ent:GetStage() != 0 then
			btn:SetText(ent:GetStage() == 8 && "Ready to harvest" || "Growing...")
			btn:SetEnabled(false)
		else
			btn:SetText("Buy Seed - " .. DarkRP.formatMoney(DiscountedPrice(ent, ent.SeedPrice)))
			btn:SetEnabled(true)
		end
	end, function()
		net.Start("WeedPot.Buy")
		net.WriteEntity(ent)
		net.WriteUInt(0, 1)
		net.SendToServer()
	end)

	AddButton(fr, 90, function(btn)
		if !IsValid(ent) then fr:Close() return end
		if ent:GetModelScale() >= 1.5 then
			btn:SetText("Grow Formula - Max size")
			btn:SetEnabled(false)
		elseif ent:GetStage() != 0 then
			btn:SetText("Grow Formula - Empty pot only")
			btn:SetEnabled(false)
		else
			btn:SetText("Buy Grow Formula - " .. DarkRP.formatMoney(DiscountedPrice(ent, ent.GrowPrice)))
			btn:SetEnabled(true)
		end
	end, function()
		net.Start("WeedPot.Buy")
		net.WriteEntity(ent)
		net.WriteUInt(1, 1)
		net.SendToServer()
	end)
end)

