-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/collision_alert/client/cl_hud.lua
return function(context)
local state = context.state
local function activeView()
	if not state.active or not state.aircraft or not IsValid(state.vehicle) or PPGM.EMP.LocalActive() then return false end
	local ply = LocalPlayer()

	return ply == state.viewer and IsValid(ply) and ply:Alive() and IsValid(state.seat)
		and ply:GetVehicle() == state.seat and not (PP_SquadView and PP_SquadView.Rendering)
end

-- Le dégradé est construit une fois en coordonnées locales. Seuls son
-- emplacement, ses dimensions et l'intensité changent à l'approche du mur.
local plane = CreateMaterial("pp_lvs/impact_surface", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$translucent"] = "1", ["$nocull"] = "1",
	["$vertexalpha"] = "1", ["$vertexcolor"] = "1", ["$alpha"] = "1"
})
local halo
local function makeHalo()
	local disk = Mesh(plane)
	local count = 32
	local opacity = {240, 218, 164, 98, 43, 10, 0}
	local function add(i, ring)
		local angle = i * 2 * math.pi / count
		local fraction = (ring - 1) / (#opacity - 1)
		mesh.Position(Vector(0, math.cos(angle) * fraction, math.sin(angle) * fraction))
		mesh.Color(255, 29, 45, opacity[ring])
		mesh.TexCoord(0, 0, 0)
		mesh.AdvanceVertex()
	end

	mesh.Begin(disk, MATERIAL_TRIANGLES, count * (2 * #opacity - 3))
	for i = 1, count do
		for r = 1, #opacity - 1 do
			add(i, r)
			add(i, r + 1)
			add(i + 1, r + 1)
			if r > 1 then
				add(i, r)
				add(i + 1, r + 1)
				add(i + 1, r)
			end
		end
	end
	mesh.End()

	return disk
end

local pose, scale = Matrix(), Vector()
local opacity = 0
local lastContact
hook.Add("PostDrawTranslucentRenderables", "PPVehicleCollision.Boundary", function(depth, sky, sky3d)
	if depth or sky or sky3d or render.GetRenderTarget() then return end
	if not state.boundary or not activeView() then
		opacity, lastContact = 0, nil
		return
	end

	local normal = state.planeNormal
	local delta = state.boundary - EyePos()
	if delta:Dot(normal) >= 0 then return end
	if not halo or not halo:IsValid() then halo = makeHalo() end
	local approach = state.intensity
	local now = RealTime()
	if not lastContact or now - lastContact > .15 then opacity = approach end
	opacity = Lerp(math.min(1, (now - (lastContact or now)) * 14), opacity, approach)
	lastContact = now
	-- La taille apparente est bornée, même près d'une limite ou en vue zoomée.
	local fov = math.Clamp(state.viewer:GetFOV(), 10, 90)
	local width = math.min(state.radiusLimit, delta:Length() * .255 * math.tan(math.rad(fov * .5)))
	if width < 1 then return end
	scale:SetUnpacked(1, width, width * .55)
	pose:Identity()
	pose:SetAngles(normal:Angle())
	pose:SetTranslation(state.boundary + normal * 2)
	pose:SetScale(scale)
	plane:SetFloat("$alpha", opacity)
	render.SetMaterial(plane)
	cam.PushModelMatrix(pose)
	halo:Draw()
	cam.PopModelMatrix()
end)

hook.Add("HUDPaint", "PPVehicleCollision.HUD", function()
	if not activeView() or not (PP and PP.UI and PP.UI.HUD and PP.UI.HUD.Collision) then return end
	local meters = math.max(0, state.distance / context.SOURCE_UNITS_PER_METER)
	local impact = state.distance / math.max(1, state.velocity:Length())
	PP.UI.HUD.Collision(meters, impact, state.obstacle:ToScreen())
end)

if PPVehicleCollisionStopAudio then PPVehicleCollisionStopAudio() end
PPVehicleCollisionStopAudio = function()
	context.stopVoice()
	for _, patch in pairs(context.audioPatches) do patch:Stop() end
	if halo and halo:IsValid() then halo:Destroy() end
	halo = nil
end
hook.Add("ShutDown", "PPVehicleCollision.StopVoice", PPVehicleCollisionStopAudio)

return true
end

