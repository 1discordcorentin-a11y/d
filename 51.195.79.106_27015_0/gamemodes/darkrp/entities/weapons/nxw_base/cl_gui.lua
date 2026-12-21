-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_base/cl_gui.lua
local CustomizationMenu = include("gui/CustomizationMenu.lua")

function SWEP:GetStatsText()
	local damage = self.Primary.Damage
	local pellets = self.Primary.NumShots
	local shotDamage = damage * pellets
	local shotsToKill = math.ceil(100 / shotDamage)
	local stats = {}
	local coneHip = string.format("%.2f", math.deg(math.atan(self.ConeStayHip)))
	local coneAim = string.format("%.2f", math.deg(math.atan(self.ConeStayAim or self.ConeStayHip)))
	local language = DarkRP.getLanguage()

	--[[
	if language == "ru" or language == "fr" then
		coneHip = string.gsub(coneHip, "%.", ",")
		coneAim = string.gsub(coneAim, "%.", ",")
	end
	]]

	if pellets > 1 then
		table.insert(stats, DarkRP.getPhrase("nxw_damage_volley", damage, pellets, shotDamage))
	else
		table.insert(stats, DarkRP.getPhrase("nxw_damage", damage))
	end

	table.insert(stats, DarkRP.getPhrase("nxw_shots_to_kill", shotsToKill))
	table.insert(stats, DarkRP.getPhrase("nxw_fire_rate", math.Round(60 / self.Primary.Delay, 1)))
	table.insert(stats, DarkRP.getPhrase("nxw_time_to_kill", math.Round((shotsToKill - 1) * self.Primary.Delay, 3)))
	if pellets > 1 then table.insert(stats, DarkRP.getPhrase("nxw_pellets", pellets)) end
	table.insert(stats, DarkRP.getPhrase("nxw_cone_hip", coneHip))
	table.insert(stats, DarkRP.getPhrase("nxw_cone_aim", coneAim))
	table.insert(stats, DarkRP.getPhrase("nxw_bullet_range", math.Round(self.TerminationDistance / 52.49343832021)))

	return table.concat(stats, "\n") .. "\n"
end

function SWEP:DrawDamageChart(w, h, chart)
	if w <= 0 or h <= 0 then return end

	surface.SetDrawColor(0, 0, 0, 200)
	surface.DrawRect(0, 0, w, h)

	local unitsPerMeter = 52.49343832021
	local targetMeters = math.min(self.TerminationDistance, self.FalloffEnd * 1.5) / unitsPerMeter
	local stepBase = 10 ^ math.floor(math.log10(targetMeters / 4))
	local stepRatio = targetMeters / 4 / stepBase
	local step = stepBase * (stepRatio <= 1 and 1 or stepRatio <= 2 and 2 or stepRatio <= 5 and 5 or 10)
	local maxMeters = math.min(self.TerminationDistance / unitsPerMeter, math.ceil(targetMeters / step) * step)
	local maxDistance = maxMeters * unitsPerMeter
	local damage = self.Primary.Damage * self.Primary.NumShots
	local damageMin = self.Primary.DamageMin * self.Primary.NumShots
	local minY = h * (1 - damageMin / damage)

	surface.SetFont("DermaDefault")
	surface.SetTextColor(color_white)

	for meters = 0, maxMeters, step do
		local x = w * meters / maxMeters
		surface.SetDrawColor(255, 255, 255, 20)
		surface.DrawLine(x, 0, x, h)

		local text = math.Round(meters, 1) .. "m"
		local textWidth = surface.GetTextSize(text)
		surface.SetTextPos(math.Clamp(x - textWidth / 2, 0, w - textWidth), h)
		surface.DrawText(text)
	end

	surface.SetDrawColor(255, 255, 255, 20)
	surface.DrawLine(0, minY, w, minY)

	local lastSTK
	surface.SetDrawColor(255, 100, 0, 150)
	for pixel = 0, w do
		local distance = pixel * maxDistance / w
		local mul = math.Clamp((distance - self.FalloffBegin) / (self.FalloffEnd - self.FalloffBegin), 0, 1)
		local pelletDamage = self.Primary.Damage
		if distance > self.FalloffBegin then pelletDamage = math.Round(Lerp(mul, pelletDamage, self.Primary.DamageMin)) end

		local shotDamage = pelletDamage * self.Primary.NumShots
		local stk = shotDamage > 0 and math.ceil(100 / shotDamage) or math.huge
		if lastSTK and stk ~= lastSTK then surface.DrawLine(pixel, h, pixel, h * (1 - Lerp(mul, damage, damageMin) / damage)) end
		lastSTK = stk
	end

	local beginX = math.min(w, w * self.FalloffBegin / maxDistance)
	local endX = math.min(w, w * self.FalloffEnd / maxDistance)
	local endMul = math.Clamp((maxDistance - self.FalloffBegin) / (self.FalloffEnd - self.FalloffBegin), 0, 1)
	local endDamage = Lerp(endMul, damage, damageMin)
	local endY = h * (1 - endDamage / damage)
	surface.SetDrawColor(0, 255, 255)
	surface.DrawLine(0, 0, beginX, 0)
	surface.DrawLine(beginX, 0, endX, endY)
	surface.DrawLine(endX, endY, w, endY)

	surface.SetTextPos(0, 0)
	surface.DrawText(damage)
	surface.SetTextPos(0, endY)
	surface.DrawText(math.Round(endDamage, 2))

	if not IsValid(chart) or not chart:IsHovered() then return end

	local cursorX, cursorY = chart:CursorPos()
	if cursorX < 0 or cursorX > w or cursorY < 0 or cursorY > h then return end

	local distance = cursorX / w * maxDistance
	local mul = math.Clamp((distance - self.FalloffBegin) / (self.FalloffEnd - self.FalloffBegin), 0, 1)
	local pelletDamage = self.Primary.Damage
	-- The line is continuous; hover values retain the real per-pellet rounding.
	if distance > self.FalloffBegin then pelletDamage = math.Round(Lerp(mul, pelletDamage, self.Primary.DamageMin)) end

	local shotDamage = pelletDamage * self.Primary.NumShots
	local stk = shotDamage > 0 and math.ceil(100 / shotDamage)
	local pointY = h * (1 - Lerp(mul, damage, damageMin) / damage)
	surface.SetDrawColor(255, 255, 255, 100)
	surface.DrawLine(cursorX, 0, cursorX, h)
	surface.SetDrawColor(255, 255, 255)
	surface.DrawRect(cursorX - 2, pointY - 2, 4, 4)

	local text = {
		DarkRP.getPhrase("nxw_chart_distance", distance / unitsPerMeter),
		DarkRP.getPhrase("nxw_damage", shotDamage),
		DarkRP.getPhrase("nxw_shots_to_kill", stk or "-"),
		DarkRP.getPhrase("nxw_time_to_kill", stk and math.Round((stk - 1) * self.Primary.Delay, 3) or "-"),
	}
	local textWidth, lineHeight = 0, 0
	for _, line in ipairs(text) do
		local width, height = surface.GetTextSize(line)
		textWidth = math.max(textWidth, width)
		lineHeight = math.max(lineHeight, height)
	end

	local boxWidth, boxHeight = textWidth + 12, lineHeight * #text + 8
	local boxX, boxY = w + 12, 0
	local screenX = chart:LocalToScreen(boxX, boxY)

	if screenX + boxWidth > ScrW() - 8 then
		boxX = math.Clamp(cursorX, 0, math.max(0, w - boxWidth))
		boxY = h + lineHeight + 8
		local _, screenY = chart:LocalToScreen(boxX, boxY)
		if screenY + boxHeight > ScrH() - 8 then boxY = -boxHeight - 8 end
	end

	surface.SetDrawColor(18, 26, 33, 245)
	surface.DrawRect(boxX, boxY, boxWidth, boxHeight)
	surface.SetTextColor(color_white)
	for lineId, line in ipairs(text) do
		surface.SetTextPos(boxX + 6, boxY + 4 + (lineId - 1) * lineHeight)
		surface.DrawText(line)
	end
end

function SWEP:OpenCustomizationMenu()
	if IsValid(self.CustomizationMenu) then
		self.CustomizationMenu:Remove()
		self.CustomizationMenu = nil
		return
	end

	self.CustomizationMenu = vgui.CreateFromTable(CustomizationMenu)
	self.CustomizationMenu:Update(self)
end

concommand.Add("nxw_customization", function()
	local pl = LocalPlayer()
	if not IsValid(pl) then return end

	local wep = pl:GetActiveWeapon()
	if not IsValid(wep) or not weapons.IsBasedOn(wep:GetClass(), "nxw_base") then return end

	wep:OpenCustomizationMenu()
end)

