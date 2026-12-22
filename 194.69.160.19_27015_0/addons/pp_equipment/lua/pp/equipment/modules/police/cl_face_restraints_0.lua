-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/police/cl_face_restraints.lua
local police = ProjetPatatePolice
local path = "pp_equipment/tissu_intervention"
local textured = file.Exists("materials/" .. path .. ".vtf", "GAME")
local cloth = CreateMaterial(textured and "pp_intervention_cloth" or "pp_intervention_plain", "VertexLitGeneric", {
	["$basetexture"] = textured and path or "models/debug/debugwhite",
	["$color2"] = textured and "[1.25 1.25 1.25]" or "[0.025 0.029 0.034]",
	["$halflambert"] = 1,
	["$model"] = 1,
	["$nocull"] = 1,
})

-- Un seul maillage réutilisé pour tous les joueurs et les deux positions.
-- Les UV se rejoignent dans le nœud, au dos du tissu.
local function foldedBand()
	local vertices = {}
	local function quad(a, b, c, d)
		local n = #vertices
		vertices[n + 1], vertices[n + 2], vertices[n + 3] = a, b, c
		vertices[n + 4], vertices[n + 5], vertices[n + 6] = a, c, d
	end
	local previous
	for i = 0, 32 do
		local t = math.pi * (i / 16 - 1)
		local x, y = math.cos(t), math.sin(t)
		local lift = .12 * math.sin(t * 2) + .05 * math.cos(t * 3)
		local row = {}
		for j = 0, 6 do
			local f = j / 6
			local fold = .022 * math.sin(j * 2.4 + t * 1.1)
			local width = .77 + .23 * x
			local pos = Vector(x * (1 + fold), y * (1 + fold), (1 - 2 * f) * width + lift)
			row[j] = {pos = pos, normal = Vector(x, y, .21 * math.cos(j * 2.4 + t)), u = i / 32, v = f}
			if previous and j > 0 then quad(previous[j - 1], row[j - 1], row[j], previous[j]) end
		end
		previous = row
	end
	-- Les deux pans retombent de part et d'autre du nœud.
	for side = -1, 1, 2 do
		local function point(x, y, z, u, v)
			return {pos = Vector(x, side * y, z), normal = Vector(-1, side * .25, 0), u = u, v = v}
		end
		local a, b = point(-.97, -.14, .55, 0, 0), point(-1, .14, .58, 0, 1)
		local c, d = point(-1.15, .16, -.38, .32, 1), point(-1.12, -.04, -.6, .32, 0)
		quad(a, b, c, d)
		local e, f = point(-1.2, .28, -1.65, .6, 1), point(-1.15, .07, -1.85, .6, 0)
		quad(d, c, e, f)
		quad(f, e, point(-1.1, .48, -2.7 + side * .3, 1, 1), point(-1.15, .31, -3.1 + side * .3, 1, 0))
	end
	local mesh = Mesh(cloth)
	mesh:BuildFromTriangles(vertices)
	return mesh
end

local band = foldedBand()
if police.ReleaseFaceCloth then police.ReleaseFaceCloth() end
function police.ReleaseFaceCloth()
	if band then band:Destroy() band = nil end
end
hook.Add("ShutDown", "pp/police/face-cloth", police.ReleaseFaceCloth)

local rigs = setmetatable({}, {__mode = "k"})
local function rigFor(ent)
	local name = ent:GetModel()
	if not name then return end
	local rig = rigs[ent]
	if not rig or rig.model ~= name then
		local dog = string.StartWith(name, "models/pp/fim/k9/")
		rig = {
			model = name, eyes = ent:LookupAttachment("eyes"),
			head = ent:LookupBone(dog and "Bip01 Head" or "ValveBiped.Bip01_Head1"),
			dog = dog, fim = not dog and string.StartWith(name, "models/pp/fim/"),
			cmo = string.StartWith(name, "models/hassty/scp5k/goc/"),
		}
		rigs[ent] = rig
	end

	return rig
end

local matrix = Matrix()
local function wrap(pos, ang, scale, x, z, radius, width, height)
	matrix:SetTranslation(pos + ang:Forward() * (x * scale) + ang:Up() * (z * scale))
	matrix:SetAngles(ang)
	matrix:SetScale(Vector(radius, width, height) * scale)
	cam.PushModelMatrix(matrix)
	band:Draw()
	cam.PopModelMatrix()
end

function police.DrawFaceCloth(ent, eyes, gag)
	if not band or not IsValid(ent) then return end
	local rig = rigFor(ent)
	if not rig then return end
	local scale = ent:GetModelScale()
	if scale <= 0 then return end
	local attachment = rig.eyes > 0 and ent:GetAttachment(rig.eyes)
	local pos, ang
	if attachment then
		pos, ang = attachment.Pos, attachment.Ang
	elseif rig.head then
		local head = ent:GetBoneMatrix(rig.head)
		if not head then return end
		pos, ang = LocalToWorld(Vector(3.2, -3.5, 0) * scale, Angle(0, -80, -90), head:GetTranslation(), head:GetAngles())
	else
		return
	end
	if pos:DistToSqr(ent:GetRenderOrigin() or ent:GetPos()) > 14400 * scale * scale then return end
	render.SetMaterial(cloth)
	if rig.dog then
		if eyes then wrap(pos, ang, scale, -1.65, .05, 4.05, 4.18, 1.26) end
		if gag then
			local muzzle = Angle(ang)
			muzzle:RotateAroundAxis(muzzle:Right(), 90)
			wrap(pos, muzzle, scale, -3.44, -3.15, 2.85, 2.38, 1.18)
		end
		return
	end

	local mask = rig.fim and ent:GetBodygroup(3) or 0
	local patrol = rig.model == "models/player/police.mdl"
	local helmet = rig.cmo or rig.fim and ent:GetBodygroup(1) ~= 0
	if eyes then
		local visor = rig.cmo or mask > 0 or rig.fim and ent:GetBodygroup(13) > 0
		local height = rig.cmo and 1.32 or patrol and -.47 or rig.fim and -.48 or .34
		local radius = rig.cmo and 5.7 or patrol and 5.85 or visor and 6.05 or 5.05
		wrap(pos, ang, scale, -3, height, radius, helmet and 5.12 or patrol and 4.55 or 3.88, (rig.cmo or visor or patrol) and 1.5 or 1.22)
	end
	if gag then
		local respirator = rig.cmo or mask >= 3 or patrol
		local height = rig.cmo and -1.72 or patrol and -3.32 or -3.1
		local radius = rig.cmo and 5.8 or (mask == 3 or patrol) and 6.75 or respirator and 6.1 or 4.9
		wrap(pos, ang, scale, -2.85, height, radius, respirator and 4.8 or 3.65, 1.04)
	end
end

hook.Add("PostPlayerDraw", "pp/police/face-cloth", function(ply, flags)
	local eyes, gag = ply:GetNW2Bool("PP.Blindfold", false), ply:GetNW2Bool("PP.Gag", false)
	if not eyes and not gag then return end
	if not ply:Alive() or ply:IsDormant() or ply:GetNoDraw() or IsValid(ply:GetNW2Entity("PP.Police.Body")) then return end
	if flags == 0 and ARC9 and ARC9.PPWorldModelOwner == ply then return end
	if PPSensors and PPSensors.IdentityHidden(ply) then return end
	if PPLimbo and PPLimbo.IsSeparated(LocalPlayer(), ply) then return end
	local disguise = PPChar and PPChar.Disguise
	local ent = disguise and disguise.DrawingPlayer == ply and disguise.Drawing or ply
	police.DrawFaceCloth(ent, eyes, gag)
end)

-- Les corps peuvent être emportés hors de la PVS du personnage. Ils portent
-- leurs deux propres indicateurs et conservent le rendu des implants.
local bodies = setmetatable({}, {__mode = "k"})
local function changed(body, _, _, enabled)
	if enabled then bodies[body] = true end
end
local function remember(body)
	if body:GetClass() ~= "prop_ragdoll" then return end
	-- Le bandeau et le bâillon peuvent être posés sur un corps déjà au sol.
	body:SetNW2VarProxy("PP.Blindfold", changed)
	body:SetNW2VarProxy("PP.Gag", changed)
	if body:GetNW2Bool("PP.Blindfold", false) or body:GetNW2Bool("PP.Gag", false) then bodies[body] = true end
end
hook.Add("NetworkEntityCreated", "pp/police/face-body", remember)
hook.Add("NotifyShouldTransmit", "pp/police/face-body", function(ent, present)
	if present then remember(ent) else bodies[ent] = nil end
end)
for _, body in ipairs(ents.FindByClass("prop_ragdoll")) do remember(body) end
hook.Add("PostDrawOpaqueRenderables", "pp/police/face-body", function(depth, sky)
	if depth or sky or not next(bodies) then return end
	for body in pairs(bodies) do
		if not IsValid(body) or body:IsDormant() then bodies[body] = nil continue end
		local eyes, gag = body:GetNW2Bool("PP.Blindfold", false), body:GetNW2Bool("PP.Gag", false)
		if not eyes and not gag then bodies[body] = nil continue end
		if body:GetNoDraw() or (PPLimbo and PPLimbo.IsSeparated(LocalPlayer(), body)) then continue end
		if body:GetPos():DistToSqr(EyePos()) > 2500 * 2500 then continue end
		local disguise = body.PPUncoveredOutfit and PPChar and PPChar.Disguise
		local model = disguise and disguise.ClientModels and disguise.ClientModels[body]
		police.DrawFaceCloth(IsValid(model) and model or body, eyes, gag)
	end
end)

