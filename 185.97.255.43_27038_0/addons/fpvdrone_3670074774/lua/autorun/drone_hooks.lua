-- oink.industries
-- lua source: addons/fpvdrone_3670074774/lua/autorun/drone_hooks.lua
AddCSLuaFile()

hook.Add("Move", "drone_move", function(ply, move)
	local drone = ply:GetNWEntity("drone_")
	if not IsValid(drone) then return end
	if ply.drones_stopMoving then ply.drones_stopMoving = false return end
	move:SetOrigin(drone:GetPos() - Vector(0, 0, 65))
	return true
end)

hook.Add("KeyPress", "drone_exit", function(ply, key)
	if CLIENT then return end
	local drone = ply:GetNWEntity("drone_")

	if IsValid(drone) then
		if key == IN_USE then
			drone:SetDriver(NULL) 
		end
		
		if key == IN_SCORE and CurTime() > drone.wait then
			drone:SetNWBool("thirdperson", not drone:GetNWBool("thirdperson"))
			drone.wait = CurTime() + 0.3
		end

		if key == IN_ZOOM and CurTime() > drone.wait then
			drone:SetNWBool("nightvision", not drone:GetNWBool("nightvision"))
			drone.wait = CurTime() + 0.3
		end
	end
end)

if CLIENT then
	usermessage.Hook("upd_health_drone", function(data)
		local self = data:ReadEntity()
		local hp = data:ReadString()
		if not IsValid(self) then return end
		self.armor = hp
	end)

	hook.Add("HUDPaint", "drone_drawhud_main", function()
		local ply = LocalPlayer()
		local drone = ply:GetNWEntity("drone_")
		if not IsValid(drone) or drone:GetNWBool("thirdperson") then return end

		local sw, sh = ScrW(), ScrH()
		local cx, cy = sw / 2, sh / 2

		surface.SetDrawColor(0, 255, 0, 200)
		surface.DrawLine(cx - 15, cy, cx - 5, cy)
		surface.DrawLine(cx + 5, cy, cx + 15, cy)
		surface.DrawLine(cx, cy - 15, cx, cy - 5)
		surface.DrawLine(cx, cy + 5, cx, cy + 15)
		surface.DrawCircle(cx, cy, 2, 0, 255, 0, 200)

		local target = drone:GetNWEntity("Target")
		if IsValid(target) then
			local pos = target:WorldSpaceCenter():ToScreen()
			if pos.visible then
				surface.SetDrawColor(255, 0, 0, 255)
				local s = 20
				surface.DrawLine(pos.x - s, pos.y - s, pos.x - s + 10, pos.y - s)
				surface.DrawLine(pos.x - s, pos.y - s, pos.x - s, pos.y - s + 10)

				surface.DrawLine(pos.x + s, pos.y - s, pos.x + s - 10, pos.y - s)
				surface.DrawLine(pos.x + s, pos.y - s, pos.x + s, pos.y - s + 10)

				surface.DrawLine(pos.x - s, pos.y + s, pos.x - s + 10, pos.y + s)
				surface.DrawLine(pos.x - s, pos.y + s, pos.x - s, pos.y + s - 10)

				surface.DrawLine(pos.x + s, pos.y + s, pos.x + s - 10, pos.y + s)
				surface.DrawLine(pos.x + s, pos.y + s, pos.x + s, pos.y + s - 10)
			end
		end
	end)

	local hud = { CHudHealth = true, CHudBattery = true, CHudCrosshair = true }
	hook.Add("HUDShouldDraw", "drone_hud", function(name)
		local ply = LocalPlayer()
		if IsValid(ply) and IsValid(ply:GetNWEntity("drone_")) then
			if ply:GetNWEntity("drone_"):GetNWBool("thirdperson") and name == "CHudCrosshair" then return true end
			if hud[name] then return false end
		end
	end)

	local corfov = 0
	hook.Add("CalcView", "drone_view", function(ply, pos, ang, fov)
		local drone = ply:GetNWEntity("drone_")
		ply.ShouldDisableLegs = false

		if IsValid(drone) then
			ply.ShouldDisableLegs = true 
			local view = {}

			local forward = 200
			local up = 90
			local cam_up = 13

			view.origin = not drone:GetNWBool("thirdperson") and drone:GetPos() - drone:GetUp() * cam_up or util.QuickTrace(drone:GetPos() + drone:GetUp() * 20, -drone:GetAngles():Forward() * forward + drone:GetUp() * up, drone).HitPos
			view.angles = drone:GetAngles() + ang

			corfov = ply:KeyDown(IN_RELOAD) and math.Approach(corfov, 40, 1) or math.Approach(corfov, fov, 1)
			view.fov = corfov

			return view
		end
	end)

	hook.Add("PlayerBindPress", "drone_keys", function(ply, bind, p)
		local drone = ply:GetNWEntity("drone_")
		if IsValid(drone) then		
			local tools = { "phys_swap", "slot", "invnext", "invprev", "lastinv", "gmod_tool", "gmod_toolmode" }
			for k, v in pairs(tools) do if bind:find(v) then return true end end
		end
	end)
end
