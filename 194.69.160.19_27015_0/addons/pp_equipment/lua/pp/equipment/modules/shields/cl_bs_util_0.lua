-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shields/cl_bs_util.lua
if SERVER then return end
local B = bshields
if B.ReleaseView then B.ReleaseView() end

net.Receive("bs_shield_info", function()
    LocalPlayer().bs_shieldIndex = net.ReadUInt(16)
end)
surface.CreateFont("bshields.HudFont",{font="BFHud",size=math.max(12,ScrH()/1080*18)})

-- Coordonnées mesurées sur les trois maillages. Le poing saisit la première
-- poignée. L'autre encadre l'avant-bras droit et sert de deuxième point d'appui.
local profiles = {
	bs_rshield = {
		slot = 1, model = "rshield", paint = {[0] = "rshield_plastic"},
		grip = Vector(1.70, 5.55, -.22), brace = Vector(5.44, -5.62, -.22),
		reach = 18.1, offset = 6.35, down = 7.6, tilt = Angle(-3, -10, 4), turn = Angle(0, 98, 0),
	},
	bs_hshield = {
		slot = 3, model = "hshield", paint = {[0] = "hshield_paint"},
		grip = Vector(-.48, 5.62, -3.56), brace = Vector(3.35, -5.60, -3.56),
		reach = 29.25, offset = 5.57, down = 15.63, tilt = Angle(0, 0, 0), turn = Angle(0, 98, 0),
	},
	bs_dshield = {
		slot = 5, model = "dshield",
		paint = {[0] = "dshield_panels", [3] = "dshield_paint", [4] = "dshield_sides"},
		grip = Vector(-10.36, 5.99, -1.23), brace = Vector(-6.54, -5.24, -1.23),
		reach = 28.65, offset = 5.59, down = 14.73, tilt = Angle(0, 0, 0), turn = Angle(0, 98, 0),
	},
	bs_shield = {
		slot = 6, model = "dshield_open",
		paint = {[2] = "dshield_paint", [3] = "dshield_sides", [5] = "dshield_panels"},
	},
}
local carried = {
	riot_shield = profiles.bs_rshield,
	heavy_shield = profiles.bs_hshield,
	deployable_shield = profiles.bs_dshield,
}

-- Les plaques utilisent les mêmes fonds que la coque des appareils PP.
-- Le détail d'origine conserve les raccords et l'usure de chaque bouclier.
local liveries = {[0] = "scp", [1] = "gdi", [2] = "cmo"}
local function armor(code, name)
    local trim = name == "dshield_sides" or name == "dshield_panels"
    return CreateMaterial("pp_shield_" .. code .. "_" .. name, "VertexLitGeneric", {
        ["$model"] = "1", ["$halflambert"] = "1",
        ["$basetexture"] = "models/pp_lvs/crysis_vtol_cargo/" .. code .. "_0",
        ["$basetexturetransform"] = "center 0 0 scale 1 .8 rotate 0 translate 0 0",
        ["$detail"] = "bshields/" .. name, ["$detailscale"] = "1",
        ["$detailblendmode"] = "0", ["$detailblendfactor"] = trim and ".78" or ".53",
        ["$color2"] = trim and "[.80 .84 .88]" or "[1 1 1]",
    })
end

-- Le décalque suit le maillage, même sur le bouclier courbe. Recadrer
-- directement le sigle et l'insigne du Kingfisher, sans texture de rendu.
local function insignia(code)
    local texture = code and ("models/pp_lvs/kingfisher/" .. code .. "_insignes") or "bshields/hshield_custom"
    local uv = code and "center 0 0 scale .49 .49 rotate 0 translate .027 -.202"
        or "center 0 0 scale 1 .25 rotate 0 translate 0 0"
    return CreateMaterial("pp_shield_mark_" .. (code or "blank"), "VertexLitGeneric", {
        ["$basetexture"] = texture, ["$model"] = "1", ["$basetexturetransform"] = uv,
        ["$alphatest"] = "1", ["$alphatestreference"] = ".42",
        ["$halflambert"] = "1", ["$color2"] = "[1.55 1.55 1.55]",
    })
end

local function prepare()
    local blank = insignia()
    local marks = {[0] = insignia("scp"), [1] = blank, [2] = insignia("cmo")}
    for _, row in pairs(profiles) do
        row.skins = {[-1] = {[row.slot] = blank}}
        for skin, code in pairs(liveries) do
            local materials = {[row.slot] = marks[skin]}
            for index, name in pairs(row.paint) do materials[index] = armor(code, name) end
            row.skins[skin] = materials
        end
    end
end
prepare()
hook.Remove("PreRender", "PP.Shields.Decal")
hook.Add("GameContentChanged", "PP.Shields.Decal", prepare)

local function livery(world, holder)
    local skin = IsValid(world) and world:GetNWInt("PP.Shield.Livery", -1) or -1
    if liveries[skin] then return skin end
    -- Le porteur peut être connu avant le premier paquet de l'entité portée.
    return B.PlayerLivery(holder) or -1
end
local function face(ent, row, skin)
    local materials = row.skins[skin] or row.skins[-1]
    for index, mat in pairs(materials) do render.MaterialOverrideByIndex(index, mat) end
    local ok, err = pcall(ent.DrawModel, ent)
    for index in pairs(materials) do render.MaterialOverrideByIndex(index, nil) end
    if not ok then error(err, 0) end
end
local function hidden(ply)
    return ply:GetNWBool("PP_CoreStaffNoClipActive",false) or ply:GetMoveType()==MOVETYPE_NOCLIP
end
function B.DrawWorld(ent)
    local row=profiles[ent:GetClass()]
    if not row then return end
    local holder=ent:GetParent()
    if IsValid(holder) and holder:IsPlayer() then
        if hidden(holder) then return end
        if holder==LocalPlayer() and GetViewEntity()==holder and not holder:ShouldDrawLocalPlayer() then return end
    end
    face(ent, row, livery(ent, holder))
end

local rig
local DEFAULT_HANDS = "models/weapons/c_arms_citizen.mdl"
local RETRACTED = Vector(.001, .001, .001)
local ARM_ROOT = "ValveBiped.Bip01_R_"
local GRIP_KEYS = {"UpperArm", "Forearm", "Hand", "Finger1", "Finger2", "Finger4"}
local SOLO = game.SinglePlayer()

function B.ReleaseView()
	if not rig then return end
	if IsValid(rig.shield) then rig.shield:Remove() end
	if IsValid(rig.hands) then rig.hands:Remove() end
	rig = nil
end

local function copyModel(path)
	local ent = ClientsideModel(path, RENDERGROUP_BOTH)
	if not IsValid(ent) then return end
	ent:SetNoDraw(true)
	ent:DrawShadow(false)

	return ent
end

-- Carte des os de la copie uniquement. Le modèle joueur et ses véritables mains
-- restent intacts pour les autres vues, le changement de tenue et le rangement.
local function indexArm(ent)
	local indices = {}
	for _, key in ipairs(GRIP_KEYS) do
		local id = ent:LookupBone(ARM_ROOT .. key)
		if not id or ent:GetBoneName(id) == "__INVALIDBONE__" then return end
		indices[key] = id
	end
	local groups = {indices = indices, hidden = {}, upper = {}, forearm = {}, hand = {}}
	local count = ent:GetBoneCount()
	for id = 0, count - 1 do
		local name = ent:GetBoneName(id)
		if name and name ~= "__INVALIDBONE__" then
			local parent, list = id, groups.hidden
			for _ = 1, count do
				if not parent or parent < 0 then break end
				if parent == indices.Hand then list = groups.hand break end
				if parent == indices.Forearm then list = groups.forearm break end
				if parent == indices.UpperArm then list = groups.upper break end
				parent = ent:GetBoneParent(parent)
			end
			list[#list + 1] = id
		end
	end

	return groups
end

local function applyChain(ent, list, transform)
	for _, id in ipairs(list) do
		local bone = ent:GetBoneMatrix(id)
		if bone then ent:SetBoneMatrix(id, transform * bone) end
	end
end

-- Tourner autour de l'articulation, en gardant la torsion de la pose des C-Hands.
local function redirect(transform, pivot, source, target)
	local a = (source - pivot):GetNormalized()
	local b = (target - pivot):GetNormalized()
	local axis = a:Cross(b)
	local sine = axis:Length()
	if sine < .0001 then
		if a:Dot(b) >= 0 then return transform end
		axis = a:Angle():Up()
	else
		axis = axis / sine
	end
	local rotation = Angle(0, 0, 0)
	rotation:RotateAroundAxis(axis, math.deg(math.atan2(sine, a:Dot(b))))
	local turn = Matrix()
	turn:SetAngles(rotation)
	turn:SetTranslation(pivot - turn * pivot)

	return turn * transform
end

-- Le poignet reste au contact de la poignée pendant toute la pose.
-- Les deux articulations conservent les longueurs de la tenue du joueur.
local function bend(state, wrist, upperLength, lowerLength)
	local span = state.brace - wrist
	if span:LengthSqr() < .001 then return end
	local elbow = wrist + span:GetNormalized() * lowerLength
	local shoulder = elbow + state.sleeve * upperLength

	return shoulder, elbow
end

local function poseHands(ent)
	local state = rig
	if not state or state.hands ~= ent or not state.sleeve or not state.brace then return end
	local arm = state.arm
	local id = arm.indices
	local upper = ent:GetBoneMatrix(id.UpperArm)
	local lower = ent:GetBoneMatrix(id.Forearm)
	local hand = ent:GetBoneMatrix(id.Hand)
	local first = ent:GetBoneMatrix(id.Finger1)
	local middle = ent:GetBoneMatrix(id.Finger2)
	local little = ent:GetBoneMatrix(id.Finger4)
	if not upper or not lower or not hand or not first or not middle or not little then return end

	local a, b, c = upper:GetTranslation(), lower:GetTranslation(), hand:GetTranslation()
	local up = (first:GetTranslation() - little:GetTranslation()):GetNormalized()
	local dir = middle:GetTranslation() - c
	dir = dir - up * dir:Dot(up)
	if up:LengthSqr() < .9 or dir:LengthSqr() < 1 then return end
	dir:Normalize()
	local source = Matrix()
	source:SetAngles(dir:AngleEx(up))
	source:SetTranslation(middle:GetTranslation() - dir * .70 + up:Cross(dir) * .68 - up * .4)

	local toHand = state.grip * source:GetInverse()
	local wrist = toHand * c
	local shoulder, elbow = bend(state, wrist, a:Distance(b), b:Distance(c))
	if not shoulder then return end
	local toElbow = redirect(toHand, wrist, toHand * b, elbow)
	local toShoulder = redirect(toElbow, elbow, toElbow * a, shoulder)

	for _, i in ipairs(arm.hidden) do ent:SetBoneMatrix(i, state.behind) end
	applyChain(ent, arm.upper, toShoulder)
	applyChain(ent, arm.forearm, toElbow)
	applyChain(ent, arm.hand, toHand)
	state.posed = true
end

local function handsCopy(path)
	local copy = copyModel(path)
	if not IsValid(copy) then return end
	if copy:LookupSequence("fists_idle_01") >= 0 then
		copy:ResetSequence("fists_idle_01")
		copy:SetCycle(0)
		copy:SetPlaybackRate(0)
		copy:SetupBones()
		local arm = indexArm(copy)
		if arm then return copy, arm end
	end
	copy:Remove()
end

local function ensureView(wep, row, hands)
	local path = IsValid(hands) and hands:GetModel() or DEFAULT_HANDS
	if not path or path == "" or path == "models/error.mdl" then path = DEFAULT_HANDS end
	if not rig or rig.weapon ~= wep or rig.path ~= path or not IsValid(rig.hands) or not IsValid(rig.shield) then
		B.ReleaseView()
		local shield = copyModel("models/bshields/" .. row.model .. ".mdl")
		if not IsValid(shield) then return end
		local arms, arm = handsCopy(path)
		if not arms and path ~= DEFAULT_HANDS then arms, arm = handsCopy(DEFAULT_HANDS) end
		if not arms then shield:Remove() return end
		rig = {
			weapon = wep, row = row, path = path, shield = shield, hands = arms, arm = arm,
			raised = CurTime(), behind = Matrix(), grip = Matrix(),
		}
		rig.behind:Scale(RETRACTED)
		arms:AddCallback("BuildBonePositions", poseHands)
		wep:CallOnRemove("PP.Shield.View", function(w)
			if rig and rig.weapon == w then B.ReleaseView() end
		end)
	end
	local arms = rig.hands
	if IsValid(hands) and arms:GetModel() == path and (rig.nextOutfit or 0) <= CurTime() then
		rig.nextOutfit = CurTime() + .25
		if arms:GetSkin() ~= hands:GetSkin() then arms:SetSkin(hands:GetSkin()) end
		for i = 0, hands:GetNumBodyGroups() - 1 do
			local choice = hands:GetBodygroup(i)
			if arms:GetBodygroup(i) ~= choice then arms:SetBodygroup(i, choice) end
		end
	end

	return rig
end

local function ease(t)
	t = math.Clamp(t, 0, 1)

	return t * t * (3 - 2 * t)
end

-- Le geste d'origine combine la rotation de la poignée pendant 0,4 s et
-- l'animation du bras du personnage. Sa trajectoire mesurée est ramenée
-- dans le champ de la caméra pour éviter le passage à travers le visage.
local function gesture(now, state, world)
	local at = state.weapon.PPShieldSwingAt
	if state.row ~= profiles.bs_rshield then return 0, 0, 0 end
	if SOLO and IsValid(world) and world:GetParent() == LocalPlayer() then
		-- En solo la prédiction de PrimaryAttack ne s'exécute pas côté client.
		local moving = math.AngleDifference(world:GetLocalAngles().y, B.shields[1][3].angles.y) < -15
		if moving and not state.moving then state.localStart = now end
		state.moving = moving
		at = state.localStart
	end
	if not at then return 0, 0, 0 end
	local t = now - at
	if t < 0 or t > .61 then return 0, 0, 0 end
	local windup = ease(t / .155) * (1 - ease((t - .16) / .12))
	local extension = ease((t - .165) / .12) * (1 - ease((t - .29) / .21))
	local recover = ease((t - .29) / .12) * (1 - ease((t - .41) / .20))

	return windup, extension, recover
end

local function movement(state, ply, now, world)
	local row = state.row
	local speed = math.Clamp(ply:GetVelocity():Length2D() / 210, 0, 1)
	local step = ply:GetCycle() * 2 * math.pi
	local raised = 1 - ease((now - state.raised) / .32)
	local sway = speed * math.sin(step)
	local breath = math.sin(now * 1.72) * .085
	local tilt = row.tilt + Angle(raised * 9, 0, sway * .8)
	local anchor = Vector(row.reach, row.offset - sway * .26, -row.down - raised * 8 + breath)
	anchor.z = anchor.z - .18 * speed * math.cos(2 * step)
	local wind, push, back = gesture(now, state, world)
	if wind + push + back > 0 then
		anchor = anchor + Vector(-2.2 * wind + 4.1 * push, -4.5 * wind + 1.3 * push + 2.5 * back,
			1.2 * wind + 1.35 * push - 1.9 * back)
		tilt = tilt + Angle(6 * wind + 12 * push + 7 * back, -21 * wind + 2 * push - 12 * back,
			-10 * wind + 4 * push - 10 * back)
	end
	local origin = anchor - tilt:Forward() * row.grip.x + tilt:Right() * row.grip.y - tilt:Up() * row.grip.z

	return origin, tilt
end

local function draw(wep, vm, ply, flags)
	local row = carried[wep:GetClass()]
	if not row or ply ~= LocalPlayer() or GetViewEntity() ~= ply or ply:ShouldDrawLocalPlayer() then return end
	if not ply:Alive() or ply:InVehicle() or hidden(ply) or (wep.PPViewError or 0) > RealTime() then return end
	local state = ensureView(wep, row, ply:GetHands())
	if not state then return end

	local arms, shield = state.hands, state.shield
	local eye, look = EyePos(), EyeAngles()
	local world = ply.bs_shieldIndex and Entity(ply.bs_shieldIndex)
	local offset, tilt = movement(state, ply, CurTime(), world)
	local pos, angle = LocalToWorld(offset, tilt, eye, look)
	local grip, direction = LocalToWorld(row.grip, row.turn, pos, angle)
	state.grip:SetAngles(direction)
	state.grip:SetTranslation(grip)
	state.behind:SetTranslation(eye - look:Forward() * 12)
	-- La manche se termine avant l'épaule. L'orienter vers le bas de
	-- l'image, y compris au sommet du geste et aux deux limites du tangage.
	state.sleeve = (look:Right() * .40 - look:Up() - look:Forward() * .68):GetNormalized()
	state.brace = LocalToWorld(row.brace, angle_zero, pos, angle)
	state.posed = false

	shield:SetPos(pos)
	shield:SetAngles(angle)
	shield:SetupBones()
	arms:SetPos(eye)
	arms:SetAngles(look)
	arms:InvalidateBoneCache()
	arms:SetupBones()
	if state.posed then
		if not hook.Run("PreDrawPlayerHands", arms, vm, ply, wep, flags) then arms:DrawModel() end
		hook.Run("PostDrawPlayerHands", arms, vm, ply, wep, flags)
	end
	if not IsValid(world) or world:GetParent() ~= ply or profiles[world:GetClass()] ~= row then world = nil end
	face(shield, row, livery(world, ply))
end

function B.FirstPerson(wep,vm,ply,flags)
    if not IsValid(ply) then return true end
    local alpha=render.GetBlend()
    local ok,err=xpcall(draw,debug.traceback,wep,vm,ply,flags)
    render.SetBlend(alpha)
    if not ok then
        B.ReleaseView()
        if (wep.PPViewError or 0)<RealTime() then
            wep.PPViewError=RealTime()+10
            ErrorNoHalt("[PP Boucliers] "..tostring(err).."\n")
        end
    end
    return true
end
hook.Add("PostRender","PP.Shields.Release",function()
    if not rig then return end
    local ply=LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or ply:GetActiveWeapon()~=rig.weapon then B.ReleaseView() end
end)
hook.Add("ShutDown","PP.Shields.Release",B.ReleaseView)

