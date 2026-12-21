-- oink.industries
-- lua source: lua/entities/entity_fishing_rod/cl_init.lua
include("shared.lua")

local rope_material = Material("cable/rope")

local function drawHint(text, x, y, color, centered)
	return draw.BeautyText(text, "FishingMod.Hint", "FishingMod.Hint_shadow", x, y, color, .5, centered and .5 or 0)
end

function ENT:Draw()
	if IsValid(self:GetBobber()) then
		render.SetMaterial(rope_material)
		render.DrawBeam(self:LocalToWorld(Vector(40,0,0) * self.dt.rod_length), self:GetBobber():LocalToWorld(self:GetBobber().TopOffset), 0.1, 0, 0, Color(255,200,200,50))
	end

	self:DrawModel()
end

function ENT:RenderScene()
	local ply = self:GetPlayer()

	if ply then
		ply:SetAngles(Angle(0,ply:EyeAngles().y,0))
	end

	if not IsValid(self.dt.ply) then return end

	local idx = self.dt.ply:LookupBone("ValveBiped.Bip01_R_Hand")
	if not idx then return end

	local position, angles = self.dt.ply:GetBonePosition(idx)
	local new_position, new_angles = LocalToWorld(Vector(26.5-(self.dt.rod_length/13),-0.17,-44) * self.dt.rod_length, Angle(60,0,90), position, angles)
	self:SetPos(new_position)
	self:SetAngles(new_angles)
	self:SetRenderBounds(Vector(1,1,1)*-1000, Vector(1,1,1)*1000)
	self:SetModelScale(self.dt.rod_length, 0)
end

function ENT:HUDPaint()
	local ply = self:GetPlayer()
	if not ply or not fishingmod.adapter.canDrawRodHUD(ply) then return end

	local data = ply:FishingData()
	if not data then return end

	if self:GetPlayer() ~= LocalPlayer() and self:GetHook() and self:GetHook():GetPos():Distance(LocalPlayer():EyePos()) > 1500 then return end

	local xy = ((self:GetBobber() and self:GetBobber():GetPos() or Vector()) + Vector(0,0,10)):ToScreen()

	local depth = ""
	if self:GetHook() and self:GetHook():WaterLevel() >= 1 then
		depth = "\n" .. fishingmod.getPhrase("depth", math.Round((self:GetDepth()*2.54)/100*10)/10)
	end

	local catch = ""
	local hooked_entity = self:GetHook() and self:GetHook():GetHookedEntity()
	if hooked_entity and hooked_entity:WaterLevel() == 0 and hooked_entity:GetPos():Distance(LocalPlayer():EyePos()) < 500 then
		local catchData = hooked_entity:CatchData()
		if catchData then
			catch = "\n" .. fishingmod.getPhrase("hooked_catch", fishingmod.getCatchName(catchData.friendly))
		end
	end
	local y = xy.y - yscale(120)
	local _, nameHeight = drawHint(ply:Nick(), xy.x, y, color_white)
	surface.SetFont("FishingMod.Hint")
	local _, lineHeight = surface.GetTextSize("Ag")
	local gap = yscale(4)
	local barWidth, barHeight = yscale(100), lineHeight + gap
	y = y + nameHeight + gap
	draw.RoundedBox(yscale(3), xy.x - barWidth / 2, y, barWidth, barHeight, Color(18, 26, 33, 185))
	draw.RoundedBox(yscale(3), xy.x - barWidth / 2, y, barWidth * math.Clamp(data.percent / 100, 0, 1), barHeight, Color(101, 211, 145, 190))
	drawHint(tostring(math.Round(data.expleft)), xy.x, y + barHeight / 2, color_white, true)
	y = y + barHeight + gap

	local text = fishingmod.getPhrase("rod_stats", data.catches, data.level, math.Round((self:GetLength()*2.54)/100*10)/10)
	local textColor = hooked_entity and Color(101, 211, 145) or color_white

	for line in (text .. depth .. catch):gmatch("[^\n]+") do
		drawHint(line, xy.x, y, textColor)
		y = y + lineHeight + yscale(2)
	end
end

function ENT:Initialize()
	self.sound_rope = CreateSound(self, "weapons/tripwire/ropeshoot.wav")
	self.sound_rope:Play()
	self.sound_rope:ChangePitch(0, 0)

	self.sound_reel = CreateSound(self, "fishingrod/reel.wav")
	self.sound_reel:Play()
	self.sound_reel:ChangePitch(0, 0)
	self.last_length = 0

	if LocalPlayer() == self:GetPlayer() and not IsValid(fishingmod.UpgradeMenu) then
		fishingmod.UpgradeMenu = vgui.Create("Fishingmod:ShopMenu")
		fishingmod.UpgradeMenu:SetVisible(false)
	end

	self:SetupHook("RenderScene")
	self:SetupHook("HUDPaint")
end

function ENT:Think()
	local delta = self.dt.length - self.last_length

	local velocity_length = IsValid(self.dt.attach) and self.dt.attach:GetVelocity():Length() or 0
	local pitch = velocity_length/10 - 0.1
	local volume = velocity_length/1000 - 0.1
	local reel_velocity = self.dt.length - self.last_length

	local on = (delta ~= 0) and 1 or 0
	self.sound_reel:ChangePitch(math.Clamp(math.abs(100+delta*10),80,200), 0)
	self.sound_reel:ChangeVolume(on, 0)

	self.sound_rope:ChangePitch(math.Clamp(pitch, 50, 255), 0)
	self.sound_rope:ChangeVolume(math.Clamp(volume, 0, 1), 0)

	self.last_length = self.dt.length
	self:NextThink(CurTime())
	return true
end

function ENT:OnRemove()
	if LocalPlayer() == self:GetPlayer() then
		if IsValid(fishingmod.UpgradeMenu) then
			fishingmod.UpgradeMenu:Remove()
		end
	end

	self.sound_reel:Stop()
	self.sound_rope:Stop()
end

