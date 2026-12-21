-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_base/cl_hud.lua
local stupidCross = false

local csgodot = Material("scope/csgo_dot")
local compm4_reticle = Material("models/weapons/view/accessories/aimpoint_reticle")
local eotech_reticle = Material("sprites/fas2/eotech_reddot")

function SWEP:DoDrawCrosshair( x, y )
	if not self:IsFirstPersonView() then return true end

	if stupidCross and LocalPlayer():IsSuperAdmin() then
		surface.SetDrawColor(0, 250, 255, 255)
		surface.DrawLine(x - 32, y - 32, x + 32, y + 32)
		surface.DrawLine(x + 32, y - 32, x - 32, y + 32)
	end

	if self:HasSniperScope() and (self:GetClass() ~= "nxw_m24" or self:GetIronsights()) then
		return true
	end

	local view = render.GetViewSetup()
	-- FireBullets adds Cone along the aim's right/up axes; view.fov is aspect-adjusted.
	local coneRadius = self.Cone * view.width / (2 * math.tan(math.rad(view.fov) * 0.5))

	surface.SetDrawColor(0, 250, 255, 100)
	--surface.DrawRect(ScrW()/2 - ss/2, ScrH()/2 - ss/2, ss, ss)

	local tall = math.abs(self.Recoil * 11)
	tall = 15

	local disappear = math.max(0, 1 - ((self:GetSights() > 0 and self.LerpSights*0.75 or 0) + self.LerpRun + self.LerpPassive))

	surface.SetAlphaMultiplier(math.max(0.5, disappear))

	if true then --not self:GetIronsights() then
		if self:GetClass() == "nxw_m3s90" then
			surface.DrawCircle(ScrW()/2, ScrH()/2, coneRadius + 1, 0, 0, 0, 200)
			surface.DrawCircle(ScrW()/2, ScrH()/2, coneRadius - 1, 0, 0, 0, 200)
			surface.DrawCircle(ScrW()/2, ScrH()/2, coneRadius, 255, 255, 255, 200)
		else
			surface.SetDrawColor(color_black)
			surface.DrawRect(ScrW()/2 - 3/2, ScrH()/2 - coneRadius - tall, 3, tall)
			surface.DrawRect(ScrW()/2 - 3/2, ScrH()/2 + coneRadius, 3, tall)
			surface.DrawRect(ScrW()/2 - coneRadius - tall, ScrH()/2 - 3/2, tall, 3)
			surface.DrawRect(ScrW()/2 + coneRadius, ScrH()/2 - 3/2, tall, 3)

			surface.SetDrawColor(color_white)
			surface.DrawRect(ScrW()/2 - 1/2, ScrH()/2 - coneRadius - tall + 1, 1, tall - 2)
			surface.DrawRect(ScrW()/2 - 1/2, ScrH()/2 + coneRadius + 1, 1, tall - 2)
			surface.DrawRect(ScrW()/2 - coneRadius - tall + 1, ScrH()/2 - 1/2, tall - 2, 1)
			surface.DrawRect(ScrW()/2 + coneRadius + 1, ScrH()/2 - 1/2, tall - 2, 1)
		end
	end

	if self.SightsReticule then
		surface.SetAlphaMultiplier(self.LerpSights)

		surface.SetMaterial(csgodot)
		surface.SetDrawColor(0, 255, 0, 100)
		surface.DrawTexturedRect((ScrW() - 64)/2, (ScrH() - 64)/2, 64, 64)
	elseif self:GetSights() == 1 then
		surface.SetAlphaMultiplier(self.LerpSights)

		surface.SetMaterial(compm4_reticle)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect((ScrW() - 32)/2, (ScrH() - 32)/2, 32, 32)
	elseif self:GetSights() == 3 then
		surface.SetAlphaMultiplier(self.LerpSights)

		surface.SetMaterial(eotech_reticle)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect((ScrW() - 72)/2, (ScrH() - 72)/2, 72, 72)
	elseif --[[not self:GetIronsights()]] true then
		surface.SetAlphaMultiplier(self.LerpSights*0.25)

		surface.SetDrawColor(color_black)
		surface.DrawRect(ScrW()/2 - 2, ScrH()/2 - 2, 4, 4)

		surface.SetDrawColor(color_white)
		surface.DrawRect(ScrW()/2 - 1, ScrH()/2 - 1, 2, 2)
	end

	surface.SetAlphaMultiplier(1)

	return true
end


local matScope = Material( "gmod/scope" )
local matScopeRefract = Material( "gmod/scope-refract" )


local matScopeLeo = Material("sprites/scope_leo")
local sight = Material("sprites/scope_pso_illum")
local sight2 = Material("sprites/scope_pso")
local sightelcan = CreateMaterial("elcanishe2", "UnlitGeneric", {
	["$basetexture"] = "models/weapons/view/accessories/elcan_reticle",
	["$ignorez"] = 1,
	["$translucent"] = 1,
})

local color_red = Color(255, 0, 0)
local color_orange = Color(255, 128, 0)

function SWEP:DrawHUDBackground()
	if not self:IsFirstPersonView() then return end

	if self:HasSniperScope() and self.LerpSights >= 1 then
		surface.SetAlphaMultiplier(1)

		local h = ScrH()
		local w = math.ceil(h * 1.25)

		local x, y = math.floor((ScrW() - w) / 2), ScrH() / 2 - h / 2
		local x2, y2 = ScrW() / 2 - h / 2, ScrH() / 2 - h / 2

		--render.UpdateRefractTexture()

		surface.SetDrawColor( color_black )
		surface.DrawRect( 0, 0, x + 1, ScrH() )
		surface.DrawRect( x + w - 1, 0, ScrW() - ( x + w ) + 1, ScrH() )

		--[[
		surface.SetMaterial( matScopeRefract )
		surface.DrawTexturedRect( x, y, w, h )
		]]

		surface.SetDrawColor( color_white )

		local sights = self:GetSights()

		if sights == 0 or sights == 5 then
			surface.SetMaterial( matScopeLeo )
			surface.DrawTexturedRect( x2, y2, h, h )
		elseif sights == 4 then
			surface.SetMaterial( sightelcan )
			surface.DrawTexturedRect( x2, y2, h, h )
		elseif sights == 6 then
			surface.SetMaterial( sight2 )
			surface.DrawTexturedRect( x2, y2, h, h )
			surface.SetMaterial( sight )
			surface.DrawTexturedRect( x2, y2, h, h )
		end

		surface.SetDrawColor( color_black )
		surface.SetMaterial( matScope )
		surface.DrawTexturedRect( x, y, w, h )

		-- aim assist
		surface.SetDrawColor( color_black )
		surface.DrawLine( 0, ScrH() / 2, ScrW(), ScrH() / 2 )
		surface.DrawLine( ScrW() / 2, 0, ScrW() / 2, ScrH() )

		local sz = ScrH() / 4

		surface.SetDrawColor(self.ConeStayAim/self.Cone > 0.99 and color_red or color_orange )
		surface.DrawLine( (ScrW() - sz)/2, ScrH() / 2, (ScrW() + sz)/2, ScrH() / 2 )
		surface.DrawLine( ScrW() / 2, (ScrH() - sz)/2, ScrW() / 2, (ScrH() + sz)/2 )

		if self.ScopeCharging then
			local p = self:GetCharge()

			local x, y = ScrW()/2 + LargeMargin, ScrH()/2 + LargeMargin
			local w = yscale(60)
			local h = yscale(30)

			draw.BeautyText(math.Round(p * 100) .. "%", "DermaNotLarge", nil, x + MediumMargin + w, y, color_white, 0, 0)

			render.SetColorMaterial()
			surface.SetDrawColor(255, 255, 255, 100)

			surface.DrawPoly({
				{x = x, y = y + h},
				{x = x + w, y = y},
				{x = x + w, y = y + h},
			})

			surface.SetDrawColor(color_white)

			surface.DrawPoly({
				{x = x, y = y + h},
				{x = x + w * p, y = y + h*(1-p)},
				{x = x + w * p, y = y + h},
			})
		end
	end
end

