-- oink.industries
-- lua source: addons/pp_equipment/lua/mvp/packages/perfecthands/animations/cl_animations.lua
local P = PPGM.Library.Hands

P.animations = P.animations or {}

local modelPoses = {
    ["models/pp/fim/male/fim_operator.mdl"] = {
        surrender = {
            ["ValveBiped.Bip01_L_UpperArm"] = Angle(-70.00004, 180, 125.00013),
            ["ValveBiped.Bip01_L_Forearm"] = Angle(-28.94278, -64.5676, 13.83211),
            ["ValveBiped.Bip01_R_UpperArm"] = Angle(70.00002, 179.99998, -125.00002),
            ["ValveBiped.Bip01_R_Forearm"] = Angle(28.94221, -64.5676, -13.8299),
        },
        highfive = {
            ["ValveBiped.Bip01_L_UpperArm"] = Angle(-70.00002, -179.99992, 125.00005),
            ["ValveBiped.Bip01_L_Forearm"] = Angle(-28.94276, -64.56759, 13.83211),
        },
        armsbehindhead = {
            ["ValveBiped.Bip01_L_UpperArm"] = Angle(-50.00002, 149.99997, -120.23498),
            ["ValveBiped.Bip01_L_Forearm"] = Angle(-40.04226, 149.92734, 178.82884),
            ["ValveBiped.Bip01_R_UpperArm"] = Angle(50.00002, 150, 120.23498),
            ["ValveBiped.Bip01_R_Forearm"] = Angle(46.73337, 152.7605, -176.87622),
        },
    },
    ["models/pp/fim/female/fim_operator_female.mdl"] = {
        armsbehindhead = {
            ["ValveBiped.Bip01_L_UpperArm"] = Angle(-50.00001, 149.99998, -120.23499),
            ["ValveBiped.Bip01_L_Forearm"] = Angle(-37.31981, 170.56877, 176.14145),
            ["ValveBiped.Bip01_R_UpperArm"] = Angle(49.99998, 150.00002, 120.235),
            ["ValveBiped.Bip01_R_Forearm"] = Angle(43.74869, 175.50119, -173.97929),
        },
        surrender = {
            ["ValveBiped.Bip01_L_UpperArm"] = Angle(-70.00002, -179.99997, 125.0001),
            ["ValveBiped.Bip01_L_Forearm"] = Angle(-29.96586, -64.93106, 22.97613),
            ["ValveBiped.Bip01_R_UpperArm"] = Angle(70.00003, 179.99997, -125.00003),
            ["ValveBiped.Bip01_R_Forearm"] = Angle(29.98735, -64.90274, -23.77063),
        },
        highfive = {
            ["ValveBiped.Bip01_L_UpperArm"] = Angle(-70.00003, 180, 125.00017),
            ["ValveBiped.Bip01_L_Forearm"] = Angle(-29.96592, -64.93107, 22.97613),
        },
    },
}
local poseSources = {
    armsbehindhead = {
        ["ValveBiped.Bip01_L_Forearm"] = {25, -115, 15},
        ["ValveBiped.Bip01_R_Forearm"] = {-32, -115, -15},
        ["ValveBiped.Bip01_L_UpperArm"] = {-50, -210, 80},
        ["ValveBiped.Bip01_R_UpperArm"] = {50, -210, -80},
    },
    surrender = {
        ["ValveBiped.Bip01_L_Forearm"] = {25, -65, 25},
        ["ValveBiped.Bip01_R_Forearm"] = {-25, -65, -25},
        ["ValveBiped.Bip01_L_UpperArm"] = {-70, -180, 70},
        ["ValveBiped.Bip01_R_UpperArm"] = {70, -180, -70},
    },
    highfive = {
        ["ValveBiped.Bip01_L_Forearm"] = {25, -65, 25},
        ["ValveBiped.Bip01_L_UpperArm"] = {-70, -180, 70},
    },
}
local poseCache = {}

function P.animations.GetForModel(id, model)
    local animation = P.animations.Get(id)
    if not animation or not isstring(model) then return animation end
    local path = string.lower(model):gsub("\\", "/")
    local profiles = modelPoses[path]
    local pose = profiles and profiles[id]
    if not pose then return animation end
    for name, expected in pairs(poseSources[id]) do
        local value = animation[name]
        if not isangle(value) or value.p ~= expected[1] or value.y ~= expected[2] or value.r ~= expected[3] then return animation end
    end
    local byModel = poseCache[path]
    if not byModel then byModel = {} poseCache[path] = byModel end
    local cached = byModel[id]
    if cached and cached.source == animation then return cached.pose end
    local resolved = {}
    for name, value in pairs(animation) do resolved[name] = value end
    for name, value in pairs(pose) do resolved[name] = value end
    byModel[id] = {source = animation, pose = resolved}
    return resolved
end

function P.animations.Apply(ply, animationID, targetValue, poseOnly)
	if (not P.Get("phands.useAnimations", true) and targetValue ~= 0) then
        return
    end

    if (not IsValid(ply)) then
        return
    end
    if (not animationID) then
        return
    end

    if (not P.animations.Get(animationID)) then
        return
    end

    local animation = P.animations.GetForModel(animationID, ply:GetModel())
    if not animation then return end
    local modelPose = animation ~= P.animations.Get(animationID)
    if ply.IsProne and ply:IsProne() then
        if (ply.mvp_phands_animation_progress or 0) > 0 then
            for boneName in pairs(animation) do
                if string.StartWith(boneName, "Animation.") then continue end
                local bone = ply:LookupBone(boneName)
                if bone then ply:ManipulateBoneAngles(bone, Angle(0, 0, 0)) end
            end
            if animation["Animation.ZOffset"] then ply:ManipulateBonePosition(0, Vector(0, 0, 0)) end
            ply.mvp_phands_animation_progress = 0
            ply:InvalidateBoneCache()
        end
        return
    end
    if targetValue ~= 0 and ply.mvp_phands_deferredGesture then
		local activity = ply.mvp_phands_deferredGesture
		ply.mvp_phands_deferredGesture = nil
		if animation["Animation.Loop"] then
			local sequence = ply:SelectWeightedSequence(activity)
			if sequence < 0 then
				ply.PPHandsGestureAt = CurTime() + 4
			else
				ply:AddVCDSequenceToGestureSlot(GESTURE_SLOT_CUSTOM, sequence, 0, true)
				ply.mvp_phands_nativeGesture = true
				ply.PPHandsGestureAt = CurTime() + math.max(0.1, ply:SequenceDuration(sequence))
			end
		else
			ply:AnimRestartGesture(GESTURE_SLOT_CUSTOM, activity, true)
			ply.mvp_phands_nativeGesture = true
		end
    end

    ply.mvp_phands_animation_progress=ply.mvp_phands_animation_progress or 0
    if not poseOnly and ply.mvp_phands_animation_progress ~= targetValue then
		local speed = tonumber(P.Get("phands.animationSpeed", 5)) or 5
        if speed~=speed or speed<=0 or speed==math.huge then speed=5 end
        speed=math.Clamp(speed,0.1,30)
        ply.mvp_phands_animation_progress = Lerp(math.min(FrameTime() * speed, 1), ply.mvp_phands_animation_progress, targetValue)
        if math.abs(ply.mvp_phands_animation_progress - targetValue) < 0.001 then
            ply.mvp_phands_animation_progress = targetValue
        end
    end

    local oldAnimationID = ply.mvp_phands_animationID_old

    if (oldAnimationID ~= animationID and P.animations.Get(oldAnimationID)) then

        for boneName in pairs(P.animations.Get(oldAnimationID)) do
            if string.StartWith(boneName, "Animation.") then continue end
            local bone = ply:LookupBone(boneName)

            if (not bone) then
                continue
            end

            ply:ManipulateBoneAngles(bone, Angle(0, 0, 0))
        end

        if (P.animations.Get(oldAnimationID)["Animation.ZOffset"]) then
            ply:ManipulateBonePosition(0, Vector(0, 0, 0))
        end
    end

    ply.mvp_phands_animationID_old = animationID

    for boneName, angles in pairs(animation) do
        if string.StartWith(boneName, "Animation.") then continue end
        local bone = ply:LookupBone(boneName)

        if (not bone) then
            continue
        end

        local value = modelPose and LerpAngle(ply.mvp_phands_animation_progress, angle_zero, angles) or angles * ply.mvp_phands_animation_progress
        ply:ManipulateBoneAngles(bone, value)
    end

    if (animation["Animation.ZOffset"]) then
        ply:ManipulateBonePosition(0, Vector(0, 0, animation["Animation.ZOffset"] * ply.mvp_phands_animation_progress))
    end
    ply:InvalidateBoneCache()
end

local activePlayers = setmetatable({}, {__mode = "k"})
local nextAudit = 0

hook.Add("EntityNetworkedVarChanged", "PP.Hands.AnimationChanged", function(ply, key)
    if key == "PPHands.Animation" and IsValid(ply) and ply:IsPlayer() then activePlayers[ply] = true end
end)

hook.Add("Think", "mvp.phands.ApplyAnimations", function()
    -- Les événements couvrent les gestes en cours. Un contrôle périodique
    -- retrouve les animations déjà entamées au chargement ou au retour en PVS.
    local now = RealTime()
    if now >= nextAudit then
        nextAudit = now + 0.25
        for _, ply in player.Iterator() do activePlayers[ply] = true end
    end
    if not next(activePlayers) and not P.animations.cameraActive then return end
	local animationsEnabled = P.Get("phands.useAnimations", true)

    for ply in pairs(activePlayers) do
        if not IsValid(ply) then activePlayers[ply] = nil continue end

        local token=ply:GetNWString("PPHands.Animation","")
        if token~="" and token~=ply.PPHandsReceivedToken then
            ply.PPHandsReceivedToken=token
            local id=token:match("^%d+:(.*)$")
            if id and P.animations.Get(id) then
				if ply.mvp_phands_animationID ~= id then ply.PPHandsGestureAt = nil end
                ply.mvp_phands_animationID=id
                ply.mvp_phands_animation_playing=true
            elseif id=="" then ply.mvp_phands_animation_playing=false end
        end
        local state = ply:GetTable()
        local animationID = state.mvp_phands_animationID
        -- Un opérateur au repos ne doit pas réécrire trois champs absents
        -- à chaque image. Un geste en attente ou à effacer garde son traitement.
        if animationID == nil and state.mvp_phands_nativeGesture == nil
            and state.mvp_phands_deferredGesture == nil and state.PPHandsGestureAt == nil then
            activePlayers[ply] = nil
            continue
        end
        local animation = animationID and P.animations.Get(animationID)
        if animationsEnabled and ply.mvp_phands_animation_playing and animation
            and animation["Animation.Loop"] and CurTime() >= (ply.PPHandsGestureAt or 0) then
            ply.mvp_phands_deferredGesture = animation["Animation.Activity"]
        end
		if not animationsEnabled or not ply.mvp_phands_animation_playing then
			if ply.mvp_phands_nativeGesture then ply:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM) end
			ply.mvp_phands_nativeGesture = nil
			ply.mvp_phands_deferredGesture = nil
			ply.PPHandsGestureAt = nil
		end

        if (animationID == nil) then
            continue
        end

        if (not ply.mvp_phands_animation_progress) then
            ply.mvp_phands_animation_progress = 0
        end

		if (animationsEnabled and ply.mvp_phands_animation_playing) then
			P.animations.Apply(ply, animationID, 1)
		else
			P.animations.Apply(ply, animationID, 0)
			if ply.mvp_phands_animation_progress == 0 and not ply.mvp_phands_animation_playing then
				ply.mvp_phands_animationID = nil
				ply.mvp_phands_animationID_old = nil
			end
		end
	end

	if not animationsEnabled and P.animations.cameraActive then
		P.animations.DestroyCamera()
	end
end)

local function prepareRenderPose(ply)
    if not ply.mvp_phands_animationID then return end
    P.animations.Apply(ply,ply.mvp_phands_animationID,ply.mvp_phands_animation_playing and 1 or 0,true)
end
hook.Add("PrePlayerDraw","mvp.phands.FinalPose",prepareRenderPose)

hook.Add("PPHands.PrepareRenderPose","mvp.phands.FinalPose",prepareRenderPose)

function P.animations.CreateCamera()

    P.animations.DestroyCamera()
end

function P.animations.DestroyCamera()
    hook.Remove("CalcView", "!!!mvp.phands.AnimationView")
    hook.Remove("Think", "mvp.phands.CameraLook")
    hook.Remove("InputMouseApply", "mvp.phands.ModifyMouseInput")

    P.animations.cameraActive = false

    hook.Run("mvp.phands.CameraDestroyed")
end

net.Receive("mvp.phands.startAnimation", function(messageBits)
	if messageBits > 1152 then return end
    local anim = net.ReadString()
    local ply = net.ReadEntity()

    if not IsValid(ply) or not ply:IsPlayer() or not P.animations.Get(anim) then return end

	ply.PPHandsGestureAt = nil
    activePlayers[ply] = true
    ply.mvp_phands_animationID = anim
    ply.PPHandsReceivedToken=ply:GetNWString("PPHands.Animation","")
    ply.mvp_phands_animation_playing = true
    local activity = P.animations.Get(anim)["Animation.Activity"]
    if activity then
        ply.mvp_phands_deferredGesture = activity
    end

    if (ply == LocalPlayer()) then
        P.animations.CreateCamera()
    end
end)

net.Receive("mvp.phands.stopAnimation", function(messageBits)
	if messageBits > 128 then return end
    local ply = net.ReadEntity()

    if not IsValid(ply) or not ply:IsPlayer() then return end

    activePlayers[ply] = true
    ply.mvp_phands_animation_playing = false
	ply.PPHandsGestureAt = nil
    ply.mvp_phands_deferredGesture = nil
    ply.PPHandsReceivedToken=ply:GetNWString("PPHands.Animation","")
    if ply.mvp_phands_nativeGesture then
        ply:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM)
        ply.mvp_phands_nativeGesture = nil
    end

    if (ply == LocalPlayer()) then
        P.animations.DestroyCamera()
    end
end)

