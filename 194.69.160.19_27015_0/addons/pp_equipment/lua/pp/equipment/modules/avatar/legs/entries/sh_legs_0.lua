-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/avatar/legs/entries/sh_legs.lua
return function(...)
g_LegsLog =
[[
	[FIX] Add fallback rendering hook for when GShader is not running
	[CHANGE] Change hook from PostDrawTranslucentRenderables to PreDrawViewModel to support shaders (GShader) thanks to Evgeny Akabenko
]]

g_LegsVer = "3.10.2"

local PLAYER 			= FindMetaTable("Player")
local ENTITY 			= FindMetaTable("Entity")

local bHasShownNotice = false
do
	function PLAYER:GetLegModel()
		return self:GetModel()
	end
end

if (SERVER) then
    AddCSLuaFile("pp/equipment/modules/avatar/legs/entries/sh_legs.lua")
    AddCSLuaFile("pp/equipment/modules/avatar/legs/cl_lifecycle.lua")
end

if (CLIENT) then
    local Lifecycle=include("pp/equipment/modules/avatar/legs/cl_lifecycle.lua")
    Lifecycle.Clear(g_Legs)
	local LegsBool      	= CreateConVar("cl_legs", "1", {FCVAR_ARCHIVE}, "Enable/Disable the rendering of the legs")
	local VLegsBool     	= CreateConVar("cl_vehlegs", "0", {FCVAR_ARCHIVE}, "Enable/Disable the rendering of the legs in vehicles")

    local Legs = {}
    hook.Add("PreCleanupMap","PP.Legs.Cleanup",function() Lifecycle.Clear(Legs) end)
    hook.Add("ShutDown","PP.Legs.Shutdown",function() Lifecycle.Clear(Legs) end)
    hook.Add("OnReloaded","PP.Legs.Reload",function() Lifecycle.Clear(Legs) end)
    Legs.LegEnt = nil

	local APPEARANCE_INTERVAL = 0.1
	local VISIBLE_BONE_SCALE = Vector(1, 1, 1)
	local HIDDEN_BONE_SCALE = Vector(0, 0, 0)
	local HEAD_BONE = "ValveBiped.Bip01_Head1"
	local IGRIS_MODEL = "models/dsrproject/igrisboss_dialog_pfv/igrisboss_dialog_pfv_male.mdl"
	local function discoverHeadBones(ent)
		ent:SetupBones()
		local head = ent:LookupBone(HEAD_BONE)
		if head == nil then return {} end

		local bones = {}
		for bone = 0, ent:GetBoneCount() - 1 do
			local parent = bone
			while parent ~= head and parent >= 0 do parent = ent:GetBoneParent(parent) end
			if parent == head then bones[#bones + 1] = bone end
		end
		return bones
	end

	function Legs:SyncAppearance(ply)
		local now = RealTime()
		if now < self.NextAppearanceSync then return end
		self.NextAppearanceSync = now + APPEARANCE_INTERVAL
		local ent = self.LegEnt
		local skin = ply:GetSkin()
		if ent:GetSkin() ~= skin then ent:SetSkin(skin) end
		local material = ply:GetMaterial()
		if ent:GetMaterial() ~= material then ent:SetMaterial(material) end

		for id = 0, math.min(ent:GetNumBodyGroups(), ply:GetNumBodyGroups()) - 1 do
			local choice = ply:GetBodygroup(id)
			if ent:GetBodygroup(id) ~= choice then ent:SetBodygroup(id, choice) end
		end

		if not self.MaterialCount then
			local count = math.min(#ent:GetMaterials(), 32)
			if count > 0 then self.MaterialCount = count end
		end
		for slot = 0, (self.MaterialCount or 0) - 1 do
			local override = ply:GetSubMaterial(slot)
			if override == "" then override = nil end
			if self.SubMaterials[slot] ~= override then
				self.SubMaterials[slot] = override
				ent:SetSubMaterial(slot, override)
			end
		end

		local uniform=PPChar and PPChar.Uniform
		if not uniform or not uniform.Supported(self.AppearanceModel) then return end
		uniform.ApplySnapshot(ent,uniform.Snapshot(ply))
		if not self.FIMHeadBones then self.FIMHeadBones = discoverHeadBones(ent) end
		for _, bone in ipairs(self.FIMHeadBones) do
			if ent:GetManipulateBoneScale(bone) ~= HIDDEN_BONE_SCALE then
				ent:ManipulateBoneScale(bone, HIDDEN_BONE_SCALE)
			end
		end
	end

	local g_maxseqgroundspeed = 0
	local g_velocity = 0

    function Legs:CheckDrawVehicle()
        if (LocalPlayer():InVehicle()) then
			if LegsBool:GetBool() && !VLegsBool:GetBool() then
				return true
			end
			return false
        end
    end

    function ShouldDrawLegs()
        if (hook.Run("ShouldDisableLegs") == true) then
            return false
        end
        if LegsBool:GetBool() then
            return  IsValid(Legs.LegEnt)                                                                        &&
                    (LocalPlayer():Alive() || (LocalPlayer().IsGhosted && LocalPlayer():IsGhosted()))           &&
                    !Legs:CheckDrawVehicle()                                                                    &&
                    GetViewEntity() == LocalPlayer()                                                            &&
                    !LocalPlayer():ShouldDrawLocalPlayer()                                                      &&
                    !IsValid(LocalPlayer():GetObserverTarget())                                                 &&
                    !LocalPlayer().ShouldDisableLegs
        else
            return false
        end
    end

    function GetPlayerLegs(ply)
        return ply && ply != LocalPlayer() && ply || (ShouldDrawLegs() && Legs.LegEnt || LocalPlayer())
    end

    function Legs:SetUp()
		local ply = LocalPlayer()
		local path = ply:GetLegModel()
		if not path or path == "" then return end
		local model = string.lower(path):gsub("\\", "/")
		if not IsValid(self.LegEnt) or self.AppearanceModel ~= model then
			Lifecycle.Clear(self)
			local initPath = model == IGRIS_MODEL and "models/error.mdl" or path
			self.LegEnt = ClientsideModel(initPath, RENDER_GROUP_OPAQUE_ENTITY)
			if not IsValid(self.LegEnt) then return end
			if model == IGRIS_MODEL then
				self.LegEnt:SetIK(false)
				self.LegEnt:SetModel(path)
			end
			self.AppearanceModel = model
			self.MaterialCount = nil
			self.SubMaterials = {}
			self.FIMHeadBones = nil
			self.BonesToRemove = {}
			self.BonesInVehicle = nil
		end
		self.LegModelPath = path

        self.LegEnt:SetNoDraw(true)
		self.NextAppearanceSync = 0
		self:SyncAppearance(ply)
        self.LegEnt:SetColor(ply:GetColor())
        self.LegEnt.GetPlayerColor = function()
            return LocalPlayer():GetPlayerColor()
        end

		self.LegEnt.Anim = nil
	   	self.PlaybackRate = 1
		self.Sequence = nil
		self.Velocity = 0
		self.OldWeapon = nil
		self.HoldType = nil

		self.BoneMatrix = nil

        self.LegEnt.LastTick = 0

		self:Update(g_maxseqgroundspeed)
    end

    Legs.PlaybackRate = 1
    Legs.Sequence = nil
    Legs.Velocity = 0
    Legs.OldWeapon = nil
    Legs.HoldType = nil

    Legs.BonesToRemove = {}

    Legs.BoneMatrix = nil

    function Legs:WeaponChanged(weap)
        if IsValid(self.LegEnt) then
			local inVehicle = LocalPlayer():InVehicle()
			if self.BonesInVehicle == inVehicle then return end
			self.BonesInVehicle = inVehicle
			for _, name in ipairs(self.BonesToRemove) do
				local bone = self.LegEnt:LookupBone(name)
				if bone and name ~= HEAD_BONE then
					self.LegEnt:ManipulateBoneScale(bone, VISIBLE_BONE_SCALE)
					self.LegEnt:ManipulateBonePosition(bone, vector_origin)
				end
			end

			local head = self.LegEnt:LookupBone(HEAD_BONE)
			if head then self.LegEnt:ManipulateBonePosition(head, vector_origin) end

            self.BonesToRemove =
            {
                HEAD_BONE,
                "ValveBiped.Bip01_L_Hand",
                "ValveBiped.Bip01_L_Forearm",
                "ValveBiped.Bip01_L_Upperarm",
                "ValveBiped.Bip01_L_Clavicle",
                "ValveBiped.Bip01_R_Hand",
                "ValveBiped.Bip01_R_Forearm",
                "ValveBiped.Bip01_R_Upperarm",
                "ValveBiped.Bip01_R_Clavicle",
                "ValveBiped.Bip01_L_Finger4",
                "ValveBiped.Bip01_L_Finger41",
                "ValveBiped.Bip01_L_Finger42",
                "ValveBiped.Bip01_L_Finger3",
                "ValveBiped.Bip01_L_Finger31",
                "ValveBiped.Bip01_L_Finger32",
                "ValveBiped.Bip01_L_Finger2",
                "ValveBiped.Bip01_L_Finger21",
                "ValveBiped.Bip01_L_Finger22",
                "ValveBiped.Bip01_L_Finger1",
                "ValveBiped.Bip01_L_Finger11",
                "ValveBiped.Bip01_L_Finger12",
                "ValveBiped.Bip01_L_Finger0",
                "ValveBiped.Bip01_L_Finger01",
                "ValveBiped.Bip01_L_Finger02",
                "ValveBiped.Bip01_R_Finger4",
                "ValveBiped.Bip01_R_Finger41",
                "ValveBiped.Bip01_R_Finger42",
                "ValveBiped.Bip01_R_Finger3",
                "ValveBiped.Bip01_R_Finger31",
                "ValveBiped.Bip01_R_Finger32",
                "ValveBiped.Bip01_R_Finger2",
                "ValveBiped.Bip01_R_Finger21",
                "ValveBiped.Bip01_R_Finger22",
                "ValveBiped.Bip01_R_Finger1",
                "ValveBiped.Bip01_R_Finger11",
                "ValveBiped.Bip01_R_Finger12",
                "ValveBiped.Bip01_R_Finger0",
                "ValveBiped.Bip01_R_Finger01",
                "ValveBiped.Bip01_R_Finger02",
            }

			if inVehicle then
				self.BonesToRemove = {HEAD_BONE}
			elseif self.AppearanceModel ~= IGRIS_MODEL then
				local bones = self.BonesToRemove
				bones[#bones + 1] = "ValveBiped.Bip01_Spine4"
				bones[#bones + 1] = "ValveBiped.Bip01_Spine2"
			end

            for k, v in pairs(self.BonesToRemove) do
                local bone = self.LegEnt:LookupBone(v)
                if (bone) then
                    self.LegEnt:ManipulateBoneScale(bone, HIDDEN_BONE_SCALE)
                  	if not inVehicle then
						self.LegEnt:ManipulateBonePosition(bone, Vector(0,-100,0))
						self.LegEnt:ManipulateBoneAngles(bone, Angle(0,0,0))
					end
                end
            end
        end
    end

    Legs.BreathScale = 0.5
    Legs.NextBreath = 0

    function Legs:Think(maxseqgroundspeed)
        if not LocalPlayer():Alive() then
			self.LegEnt.LastTick = CurTime()
            return
        end

		self:Update(maxseqgroundspeed)
    end

	function Legs:Update(maxseqgroundspeed)
        if IsValid(self.LegEnt) then
            self:WeaponChanged(LocalPlayer():GetActiveWeapon())

            self.Velocity = LocalPlayer():GetVelocity():Length2D()

            self.PlaybackRate = 1

            if self.Velocity > 0.5 then
                if maxseqgroundspeed < 0.001 then
                    self.PlaybackRate = 0.01
                else
                    self.PlaybackRate = self.Velocity / maxseqgroundspeed
                    self.PlaybackRate = math.Clamp(self.PlaybackRate, 0.01, 10)
                end
            end

            self.LegEnt:SetPlaybackRate(self.PlaybackRate)

            self.Sequence = LocalPlayer():GetSequence()

            if (self.LegEnt.Anim != self.Sequence) then
                self.LegEnt.Anim = self.Sequence
                self.LegEnt:ResetSequence(self.Sequence)
            end

            self.LegEnt:FrameAdvance(CurTime() - self.LegEnt.LastTick)
            self.LegEnt.LastTick = CurTime()

            Legs.BreathScale = sharpeye && sharpeye.GetStamina && math.Clamp(math.floor(sharpeye.GetStamina() * 5 * 10) / 10, 0.5, 5) || 0.5

            if Legs.NextBreath <= CurTime() then
                Legs.NextBreath = CurTime() + 1.95 / Legs.BreathScale
                self.LegEnt:SetPoseParameter("breathing", Legs.BreathScale)
            end

            self.LegEnt:SetPoseParameter("move_x", (LocalPlayer():GetPoseParameter("move_x") * 2) - 1)
            self.LegEnt:SetPoseParameter("move_y", (LocalPlayer():GetPoseParameter("move_y") * 2) - 1)
            self.LegEnt:SetPoseParameter("move_yaw", (LocalPlayer():GetPoseParameter("move_yaw") * 360) - 180)
            self.LegEnt:SetPoseParameter("body_yaw", (LocalPlayer():GetPoseParameter("body_yaw") * 180) - 90)
            self.LegEnt:SetPoseParameter("spine_yaw",(LocalPlayer():GetPoseParameter("spine_yaw") * 180) - 90)

            if LocalPlayer():InVehicle() then
                self.LegEnt:SetPoseParameter("vehicle_steer", (LocalPlayer():GetVehicle():GetPoseParameter("vehicle_steer") * 2) - 1)
            end
        end
	end

    hook.Add("UpdateAnimation", "GML:UpdateAnimation", function(ply, velocity, maxseqgroundspeed)
		if ply ~= LocalPlayer() then return end
		if not IsValid(Legs.LegEnt) or Legs.LegModelPath ~= ply:GetLegModel() then
			Legs:SetUp()
			return
		end
		Legs:Think(maxseqgroundspeed)
    end)

    Legs.RenderAngle = nil
    Legs.BiaisAngle = nil
    Legs.RadAngle = nil
    Legs.RenderPos = nil
    Legs.RenderColor = {}
    Legs.ClipVector = vector_up * -1
    Legs.ForwardOffset = -24

	function Legs:DoFinalRender(origin, angles, fov, drawModel)
		local ply = LocalPlayer()
		local path = ply:GetLegModel()
		if not path or path == "" then return end
		if self.LegModelPath ~= path then self:SetUp() end
	   cam.Start3D(origin or EyePos(), angles or EyeAngles(), fov)
            if ShouldDrawLegs() then
				self:SyncAppearance(LocalPlayer())

                if (LocalPlayer():Crouching() || LocalPlayer():InVehicle()) then
                    self.RenderPos = LocalPlayer():GetPos()
                else
                    self.RenderPos = LocalPlayer():GetPos() + Vector(0,0,5)
                end

                if LocalPlayer():InVehicle() then
                    self.RenderAngle = LocalPlayer():GetVehicle():GetAngles()
                    self.RenderAngle:RotateAroundAxis(self.RenderAngle:Up(), 90)
                else
                    self.BiaisAngles = sharpeye_focus && sharpeye_focus.GetBiaisViewAngles && sharpeye_focus:GetBiaisViewAngles() || LocalPlayer():EyeAngles()
                    self.RenderAngle = Angle(0, self.BiaisAngles.y, 0)
                    self.RadAngle = math.rad(self.BiaisAngles.y)
                    self.ForwardOffset = -22
                    self.RenderPos.x = self.RenderPos.x + math.cos(self.RadAngle) * self.ForwardOffset
                    self.RenderPos.y = self.RenderPos.y + math.sin(self.RadAngle) * self.ForwardOffset

                    if LocalPlayer():GetGroundEntity() == NULL then
                        self.RenderPos.z = self.RenderPos.z + 8
                        if LocalPlayer():KeyDown(IN_DUCK) then
                            self.RenderPos.z = self.RenderPos.z - 28
                        end
                    end
                end

                self.RenderColor = LocalPlayer():GetColor()

                local bEnabled = render.EnableClipping(true)
                    render.PushCustomClipPlane(self.ClipVector, self.ClipVector:Dot(EyePos()))
                        render.SetColorModulation(self.RenderColor.r / 255, self.RenderColor.g / 255, self.RenderColor.b / 255)
                            render.SetBlend(self.RenderColor.a / 255)
                                    self.LegEnt:SetRenderOrigin(self.RenderPos)
                                    self.LegEnt:SetRenderAngles(self.RenderAngle)
                                    self.LegEnt:SetupBones()
                                    if drawModel then
                                        local ok, problem = pcall(drawModel, self.LegEnt)
                                        if not ok then ErrorNoHalt("[PP] Rendu des jambes : " .. tostring(problem) .. "\n") end
                                    else
                                        local uniform=PPChar and PPChar.Uniform
                                        if uniform and uniform.Before then uniform.Before(self.LegEnt,true) end
                                        self.LegEnt:DrawModel()
                                    end
									self.LegEnt:SetRenderOrigin()
                                    self.LegEnt:SetRenderAngles()
                            render.SetBlend(1)
                        render.SetColorModulation(1, 1, 1)
                    render.PopCustomClipPlane()
                render.EnableClipping(bEnabled)
            end
        cam.End3D()
	end

    hook.Add("PostDrawTranslucentRenderables", "GML:Render::Foot", function(_, _, sky3D)
        -- Sur un ciel 2D le deuxième paramètre peut aussi être vrai dans la scène.
        if sky3D or GSHADER then return end
        local ply = LocalPlayer()
        if IsValid(ply) and not ply:InVehicle() then Legs:DoFinalRender() end
    end)

	hook.Add("PreDrawViewModel", "GML:Render::Foot", function()
		 if (LocalPlayer() && !LocalPlayer():InVehicle() && GSHADER) then
			Legs:DoFinalRender()
			cam.IgnoreZ(true)
        end
    end)

	hook.Add("RenderScreenspaceEffects", "GML:Render::Vehicle", function()
		 if (LocalPlayer():InVehicle()) then
			Legs:DoFinalRender()
        end
    end)

    concommand.Add("cl_togglelegs", function()
        if LegsBool:GetBool() then
            RunConsoleCommand("cl_legs", "0")
        else
            RunConsoleCommand("cl_legs", "1")
        end
    end)

	concommand.Add("cl_togglevlegs", function()
        if VLegsBool:GetBool() then
            RunConsoleCommand("cl_vehlegs", "0")
        else
            RunConsoleCommand("cl_vehlegs", "1")
        end
    end)

	concommand.Add("cl_refreshlegs", function()
		Legs:SetUp()
    end)

    g_Legs = Legs

    function SetupLegs()
        g_Legs:SetUp()
    end
end
end

