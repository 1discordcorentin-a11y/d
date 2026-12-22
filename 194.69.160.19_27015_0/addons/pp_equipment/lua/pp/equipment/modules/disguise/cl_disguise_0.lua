-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/disguise/cl_disguise.lua
local disguise = PPChar.Disguise
disguise.ClientModels = disguise.ClientModels or setmetatable({}, {__mode = "k"})
local models = disguise.ClientModels
local failedModels = setmetatable({}, {__mode = "k"})
local rendering = {}
local RETRY_DELAY = 5

local function releaseModel(ply)
	local current = models[ply]
	models[ply] = nil
	if IsValid(current) then current:Remove() end
end

local function releaseAll()
	for ply in pairs(models) do releaseModel(ply) end
end

-- Une recharge peut retrouver les anciennes copies encore parentées au porteur.
releaseAll()
hook.Add("PreCleanupMap", "pp/disguise/cleanup", releaseAll)
hook.Add("ShutDown", "pp/disguise/cleanup", releaseAll)

net.Receive(disguise.Message, function()
	local id, wire = net.ReadUInt(32), net.ReadString()
	local state = wire ~= "" and util.JSONToTable(wire) or nil
	disguise.Projections[id] = state
	local ply = Player(id)
	if not IsValid(ply) then return end
	releaseModel(ply)
	failedModels[ply] = nil
	hook.Run("PPChar_PresentationUpdated", ply)
end)

-- Le même habillage s'applique aux modèles animés d'une prise.
-- Le pilote de l'animation reste maître de son squelette et de son échelle.
function disguise.ApplyAppearance(model, state)
	model:SetSkin(state.skin)
	for id, value in pairs(state.bodygroups) do
		if value ~= 0 and value < model:GetBodygroupCount(id) then model:SetBodygroup(id, value) end
	end
	for id, material in pairs(state.submaterials or {}) do model:SetSubMaterial(id, material) end
	if state.playerColor then
		local tint = Vector(unpack(state.playerColor))
		model.GetPlayerColor = function() return tint end
	end
	if state.uniform and PPChar.Uniform then
		PPChar.Uniform.ApplySnapshot(model, state.uniform)
	elseif PPChar.OutfitAppearance then
		PPChar.OutfitAppearance.Preview(model, state.identity)
	end
	model.PPDisguiseState = state
end

local function createModel(ply, state)
	local model = ClientsideModel(state.model, RENDERGROUP_OPAQUE)
	if not IsValid(model) then return end
	models[ply] = model
	model:SetNoDraw(true)
	model:DrawShadow(false)
	model:SetModelScale(state.scale or 1, 0)
	disguise.ApplyAppearance(model, state)

	return model
end

local function failed(ply, state, err)
	failedModels[ply] = {state = state, retry = RealTime() + RETRY_DELAY}
	releaseModel(ply)
	if err then ErrorNoHalt("[PP Déguisement] " .. tostring(err) .. "\n") end
end

local function coverModel(ply, state)
	local model = models[ply]
	if IsValid(model) and model.PPDisguiseState == state then return model end
	local failure = failedModels[ply]
	if failure and failure.state == state and failure.retry > RealTime() then return end
	releaseModel(ply)
	local ok, created = xpcall(createModel, debug.traceback, ply, state)
	if not ok or not IsValid(created) then
		failed(ply, state, not ok and created)
		return
	end
	failedModels[ply] = nil

	return created
end

-- Un seul modèle local par corps démasqué pendant son sommeil. Ne jamais
-- changer les os physiques qui servent à la fouille et au réveil.
local function drawUncovered(body, flags)
	local state = body.PPUncoveredOutfit
	local model = state and coverModel(body, state)
	if not IsValid(model) then return body:DrawModel(flags) end
	if model:GetParent() ~= body then
		model:SetParent(body)
		model:SetLocalPos(vector_origin)
		model:SetLocalAngles(angle_zero)
		model:AddEffects(EF_BONEMERGE)
	end
	local uniform = PPChar.Uniform
	if uniform and uniform.Before then
		-- La révélation du modèle peut précéder la nouvelle tenue du corps.
		local look = uniform.Value(body)
		if look ~= "" and look ~= state.uniform.look then
			state.uniform.look = look
			uniform.ApplySnapshot(model, state.uniform)
		end
		uniform.Before(model, false, flags)
	end
	local aug = PP_Augmentations
	local plan = aug and aug.IsLimbBody and aug.IsLimbBody(body) and aug.PrepareWorldLimbs(body)
	if plan then
		body.PPAugPreparedWorldLimbs = plan
		aug.HideLimbBones(model, plan.slots)
	end
	model:DrawModel(flags)
	if plan then aug.RestoreLimbBones(model) end
	if uniform and uniform.After then uniform.After(model, false, flags) end
end

local function uncover(body, wire)
	if not IsValid(body) or wire == "" or body.PPUncoveredOutfit then return end
	local data = util.JSONToTable(wire)
	if not data or not isstring(data[1]) or not istable(data[3]) then return end
	local groups, materials = {}, {}
	for i, value in ipairs(data[3]) do groups[i - 1] = value end
	for i = 0, 31 do
		local mat = body:GetSubMaterial(i)
		if mat and mat ~= "" then materials[i] = mat end
	end
	local color = body:GetNW2Vector("PPPlayerColor", vector_origin)
	body.PPUncoveredOutfit = {
		model = data[1], skin = data[2], scale = body:GetModelScale(), bodygroups = groups,
		submaterials = materials, playerColor = {color.x, color.y, color.z},
		uniform = {look = PPChar.Uniform.Value(body)},
	}
	body.RenderOverride = drawUncovered
end

local function onReveal(body, _, _, wire)
	if wire ~= "" then timer.Simple(0, function() uncover(body, wire) end) end
end
local function watch(body)
	if body:GetClass() ~= "prop_ragdoll" then return end
	body:SetNW2VarProxy(disguise.Uncovered, onReveal)
	uncover(body, body:GetNW2String(disguise.Uncovered, ""))
end
hook.Add("NetworkEntityCreated", "PP.Disguise.Reveal", watch)
hook.Add("NotifyShouldTransmit", "PP.Disguise.Reveal", function(body, present)
	if present then watch(body) elseif models[body] then releaseModel(body) end
end)
for _, body in ipairs(ents.FindByClass("prop_ragdoll")) do watch(body) end

local function visibleModel(ply, state)
	if not state or not ply:Alive() or ply:GetNoDraw() or ply:IsDormant() then return end
	local color = ply:GetColor()
	if color.a ~= 255 or ply:GetNWBool("CloakActive", false) or ply:GetNW2Bool("PP_Aug_Cloak", false) then return end
	if ply:GetNWBool("PP_CoreStaffNoClipActive", false) then return end
	if PPSensors and PPSensors.IdentityHidden and PPSensors.IdentityHidden(ply) then return end
	local model = coverModel(ply, state)
	if not IsValid(model) then return end
	model:SetColor(color)

	return model
end

function disguise.VisibleModel(ply)
	return visibleModel(ply, disguise.GetProjection(ply))
end

local function sharedPoses(model, ply)
	local result = {}
	for index = 0, ply:GetNumPoseParameters() - 1 do
		local name = ply:GetPoseParameterName(index)
		if name and model:LookupPoseParameter(name) >= 0 then
			local low, high = ply:GetPoseParameterRange(index)
			result[#result + 1] = {index = index, name = name, low = low, high = high}
		end
	end

	return result
end

local function syncPose(model, ply)
	model:SetPos(ply:GetRenderOrigin() or ply:GetPos())
	model:SetAngles(ply:GetRenderAngles() or ply:GetAngles())
	local source, sequence = ply:GetModel(), ply:GetSequence()
	if model.PPSourceModel ~= source then model.PPSharedPoses = sharedPoses(model, ply) end
	if model.PPSourceModel ~= source or model.PPSourceSequence ~= sequence then
		-- Deux modèles peuvent donner des identifiants différents à la même animation.
		local name = sequence >= 0 and ply:GetSequenceName(sequence)
		local target = name and model:LookupSequence(name) or -1
		if target < 0 and sequence >= 0 then
			local activity = ply:GetSequenceActivity(sequence)
			if activity and activity >= 0 then target = model:SelectWeightedSequence(activity) end
		end
		if target < 0 then target = model:LookupSequence("idle_all_01") end
		if target < 0 then target = model:SelectWeightedSequence(ACT_IDLE) end
		if target >= 0 then model:ResetSequence(target) end
		-- Un modèle créé à cette image peut ignorer le premier ResetSequence.
		model.PPSourceModel = source
		model.PPSourceSequence = target >= 0 and model:GetSequence() == target and sequence or nil
	end
	model:SetCycle(ply:GetCycle())
	model:SetPlaybackRate(ply:GetPlaybackRate())
	for _, pose in ipairs(model.PPSharedPoses) do
		model:SetPoseParameter(pose.name, Lerp(ply:GetPoseParameter(pose.index), pose.low, pose.high))
	end
end

-- Les gestes du porteur ne font pas partie de sa séquence de locomotion.
-- Pour la matraque, reprendre la rotation du haut du corps. Les longueurs
-- et l’échelle des os restent celles de l’identité portée.
local function armChain(model, ply)
	local root = model:LookupBone("ValveBiped.Bip01_Spine") or model:LookupBone("ValveBiped.Bip01_R_Clavicle")
	if not root then return end
	local chain, links = {}, {}
	for id = 0, model:GetBoneCount() - 1 do
		local parent = links[model:GetBoneParent(id)]
		if id == root or parent then
			local name = model:GetBoneName(id)
			if name and name ~= "__INVALIDBONE__" then
				local link = {id = id, parent = parent, source = ply:LookupBone(name)}
				links[id] = link
				chain[#chain + 1] = link
			end
		end
	end

	return chain
end

-- DrawModel peut reconstruire les os après SetupBones. Le rappel ne
-- recalcule rien et n’est actif que pendant le dessin du double.
local function applyGesture(model, count)
	local chain = model.PPActiveGesture
	if not chain then return end
	for _, link in ipairs(chain) do
		if link.id >= count or model:GetBoneName(link.id) == "__INVALIDBONE__" then return end
	end
	for _, link in ipairs(chain) do model:SetBoneMatrix(link.id, link.matrix) end
end

local function copyArmGesture(model, ply)
	local weapon = ply:GetActiveWeapon()
	if not IsValid(weapon) or weapon:GetClass() ~= "weapon_pp_electric_baton"
		or not weapon.GetSwingEnd or weapon:GetSwingEnd() <= CurTime() then return end
	local source = ply:GetModel()
	if model.PPArmSource ~= source then
		model.PPArmChain = armChain(model, ply)
		model.PPArmSource = source
	end
	local chain = model.PPArmChain
	if not chain then return end
	if PP_Augmentations and PP_Augmentations.RestoreLimbBones then PP_Augmentations.RestoreLimbBones(ply) end
	ply:SetupBones()
	for _, link in ipairs(chain) do
		local matrix = model:GetBoneMatrix(link.id)
		if not matrix or model:GetBoneName(link.id) == "__INVALIDBONE__" then return end
		local original = link.source and ply:GetBoneMatrix(link.source)
		local pos, ang = matrix:GetTranslation(), matrix:GetAngles()
		link.pos, link.ang = pos, ang
		local parent = link.parent
		if parent then
			local delta, rotation = WorldToLocal(pos, ang, parent.pos, parent.ang)
			pos, ang = LocalToWorld(delta, rotation, parent.target, parent.rotation)
		end
		if original then ang = original:GetAngles() end
		link.target, link.rotation = pos, ang
		local scale = matrix:GetScale()
		matrix:Identity()
		matrix:SetTranslation(pos)
		matrix:SetAngles(ang)
		matrix:Scale(scale)
		link.matrix = matrix
	end
	if not model.PPGestureCallback then
		model.PPGestureCallback = model:AddCallback("BuildBonePositions", applyGesture)
	end
	model.PPActiveGesture = chain
	applyGesture(model, model:GetBoneCount())
end

local function drawCover(ply, state, flags)
	local model = visibleModel(ply, state)
	if not IsValid(model) then return end
	disguise.Drawing = model
	syncPose(model, ply)
	local uniform = PPChar.Uniform
	if uniform and uniform.Before then uniform.Before(model, false) end
	model:InvalidateBoneCache()
	model:SetupBones()
	copyArmGesture(model, ply)
	if uniform and uniform.AlignProxyEyes then uniform.AlignProxyEyes(model) end
	model:DrawModel(flags)
	model.PPActiveGesture = nil

	return true
end

local function renderProjection(gm, ply, state, flags)
	local previous, previousPlayer = disguise.Drawing, disguise.DrawingPlayer
	local red, green, blue = render.GetColorModulation()
	local blend = render.GetBlend()
	rendering[ply] = true
	disguise.Drawing, disguise.DrawingPlayer = nil, ply
	local ok, drawn = xpcall(drawCover, debug.traceback, ply, state, flags)
	if ok and drawn then
		ProtectedCall(hook.Call, "PostPlayerDraw", gm, ply, flags)
		-- Un autre hook peut interrompre la chaîne avant le nettoyage des implants.
		if PP_Augmentations and PP_Augmentations.RestoreLimbBones then
			ProtectedCall(PP_Augmentations.RestoreLimbBones, ply)
		end
	end
	disguise.Drawing, disguise.DrawingPlayer = previous, previousPlayer
	rendering[ply] = nil
	if not ok then
		failed(ply, state, drawn)
		local uniform = PPChar.Uniform
		if uniform and uniform.Before then ProtectedCall(uniform.Before, ply, false) end
	end
	render.SetColorModulation(red, green, blue)
	render.SetBlend(blend)
	if not ok then return end

	return drawn
end

local function installRenderer()
	local gm = gmod.GetGamemode()
	if not gm then return end
	local previous = gm.PrePlayerDraw
	if disguise.Renderer and gm == disguise.Renderer.gm and previous == disguise.Renderer.wrapper then
		previous = disguise.Renderer.previous
	end
	disguise.PrePlayerDraw = function(self, ply, flags)
		if rendering[ply] then return true end
		if previous then
			local result = previous(self, ply, flags)
			if result then return result end
		end
		if not next(disguise.Projections) then return end
		local state = disguise.GetProjection(ply)
		if state then return renderProjection(self, ply, state, flags) end
	end
	disguise.Renderer = {gm = gm, previous = previous, wrapper = disguise.PrePlayerDraw}
	gm.PrePlayerDraw = disguise.PrePlayerDraw
end

hook.Add("OnGamemodeLoaded", "PP.Disguise.InstallRenderer", installRenderer)
installRenderer()

hook.Add("EntityRemoved", "PP.Disguise.ReleaseModel", function(ent)
	if models[ent] then releaseModel(ent) end
end)

