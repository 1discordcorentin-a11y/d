-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/reprinting/cl_capsule_fx.lua
local R = PPReprint
local project = include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("library")
local printing = project.Library.TrackPlayers("reprint", {"PPReprint_State"}, R.IsPrinting)
local glowTint = Color(30, 210, 255, 125)
if R.ReleaseBodies then R.ReleaseBodies() end
local bodies = {}
local beam = Material("cable/blue_elec")
local glow = Material("sprites/light_glow02_add")
local wire = Material("models/wireframe")
local RING_SEGMENTS = 24
local RING_RADIUS = 23
local ringColor = Color(35, 220, 255, 180)
local ringPoints = {}

for vertex = 0, RING_SEGMENTS do
	local angle = (vertex / RING_SEGMENTS) * math.pi * 2
	ringPoints[vertex] = {math.cos(angle), math.sin(angle)}
end

local function drawRing(capsule, center)
	local forward, right = capsule:GetForward(), capsule:GetRight()
	local previous

	render.SetMaterial(beam)
	for vertex = 0, RING_SEGMENTS do
		local point = ringPoints[vertex]
		local position = center + forward * point[1] * RING_RADIUS + right * point[2] * RING_RADIUS
		if previous then render.DrawBeam(previous, position, 1.2, 0, 1, ringColor) end
		previous = position
	end
end

local function clippedBody(model, normal, point, hologram)
    local oldClip = render.EnableClipping(true)
    local oldBlend = render.GetBlend()
    local r,g,b = render.GetColorModulation()
    render.PushCustomClipPlane(normal,normal:Dot(point))
    if hologram then
        render.MaterialOverride(wire)
        render.SetColorModulation(0.05,0.8,1)
        render.SetBlend(0.12)
    end
    local ok,err = xpcall(function() model:DrawModel() end,debug.traceback)
    if hologram then render.MaterialOverride(nil) end
    render.SetBlend(oldBlend)
    render.SetColorModulation(r,g,b)
    render.PopCustomClipPlane()
    render.EnableClipping(oldClip)
    if not ok then ErrorNoHalt("[PP Réimpression modèle] "..tostring(err).."\n") end
end
local function release(ply)
    local data = bodies[ply]
    if not data then return end
    if IsValid(data.model) then data.model:Remove() end
    if data.emitter then data.emitter:Finish() end
    bodies[ply] = nil
end
local function cleanup()
    for ply in pairs(bodies) do release(ply) end
end
R.ReleaseBodies = cleanup
hook.Add("ShutDown", "PPReprint.Bodies", cleanup)
hook.Add("PreCleanupMap", "PPReprint.Bodies", cleanup)
hook.Add("PrePlayerDraw", "PPReprint.BodyConstruction", function(ply)
	if not R.IsPrinting(ply) then return end
	printing[ply] = true
	if IsValid(ply:GetNW2Entity("PPReprint_Capsule")) then return true end
end)
hook.Add("PostDrawTranslucentRenderables", "PPReprint.BodyConstruction", function(depth, skybox)
    if depth or skybox then return end
    for ply in pairs(bodies) do
        if not IsValid(ply) or not R.IsPrinting(ply) or not IsValid(ply:GetNW2Entity("PPReprint_Capsule")) then release(ply) end
    end
	for ply in pairs(printing) do
		if not R.IsPrinting(ply) then
			printing[ply] = nil
			continue
		end
        local capsule = ply:GetNW2Entity("PPReprint_Capsule")
        if not IsValid(capsule) or capsule:GetPos():DistToSqr(EyePos()) > 2500*2500 then continue end

        if ply == LocalPlayer() then continue end
        local data = bodies[ply]
        if not data or not IsValid(data.model) or data.model:GetModel() ~= ply:GetModel() then
            release(ply)
            local model = ClientsideModel(ply:GetModel(), RENDERGROUP_TRANSLUCENT)
            if not IsValid(model) then continue end
            model:SetNoDraw(true)

            local sequence = model:LookupSequence("idle_all_01")
			data = {
				model = model, sequence = math.max(0, sequence), nextParticle = 0,
				emitter = ParticleEmitter(capsule:GetPos()), groups = ply:GetBodyGroups(),
			}
            bodies[ply] = data
        end
        local model = data.model
        local pos = capsule:LocalToWorld(R.Config.BodyOffset)
        local up = capsule:GetUp()
        model:SetPos(pos)
        model:SetAngles(capsule:LocalToWorldAngles(R.Config.BodyAngles))
        model:SetSequence(data.sequence)
        model:SetSkin(ply:GetSkin())
        model:SetModelScale(ply:GetModelScale())
		for _, bg in ipairs(data.groups) do model:SetBodygroup(bg.id,ply:GetBodygroup(bg.id)) end
        model:SetupBones()
        local elapsed = CurTime()-R.PrintTime(ply, "started", CurTime())
        local progress = math.Clamp((elapsed / math.max(1, R.ActiveDuration(ply)) - 8/60) / (48/60),0,1)
        local height = math.max(36,model:OBBMaxs().z-model:OBBMins().z)
        local planePos = pos + up * (model:OBBMins().z + height*progress)
        clippedBody(model,-up,planePos,false)

        clippedBody(model,up,planePos,true)
        if PPGM and PPGM.EMP and PPGM.EMP.Active(capsule) then continue end
        drawRing(capsule, planePos)
        render.SetMaterial(glow)
		render.DrawSprite(planePos,25,25,glowTint)
        if data.emitter and CurTime() >= data.nextParticle then
            data.nextParticle = CurTime()+0.08
            data.emitter:SetPos(planePos)
            for _ = 1, 2 do
                local particle = data.emitter:Add("sprites/light_glow02_add",planePos+VectorRand()*14)
                if not particle then continue end
                particle:SetVelocity(up*math.Rand(8,24))
                particle:SetDieTime(0.8)
                particle:SetStartAlpha(160) particle:SetEndAlpha(0)
                particle:SetStartSize(1.5) particle:SetEndSize(0)
                particle:SetColor(30,220,255)
            end
        end
    end
end)

