-- oink.industries
-- lua source: addons/m9k/lua/autorun/cg_ak_gameking.lua

if CLIENT then
	killicon.Add("cg_ak_gameking", "vgui/entities/mg_ak_gameking", Color(255, 255, 255, 255))

	local function activeCgWeapon()
		local wep = IsValid(LocalPlayer()) and LocalPlayer():GetActiveWeapon()
		if !IsValid(wep) or !wep.PlayVMSeq then
			print("[CLOUD-AI] hold cg_ak_gameking first")
			return
		end
		return wep
	end

	concommand.Add("cg_ads_debug", function()
		local wep = activeCgWeapon()
		if !wep then return end
		print("[CLOUD-AI] " .. wep.Gun .. " AimPos=" .. tostring(wep.VMAimOffsets and wep.VMAimOffsets.Pos))
	end)

	concommand.Add("cg_ads_nudge", function(_, _, args)
		local wep = activeCgWeapon()
		if !wep then return end
		local x, y, z = tonumber(args[1]) or 0, tonumber(args[2]) or 0, tonumber(args[3]) or 0
		wep.VMAimOffsets = wep.VMAimOffsets or {Pos = Vector(0, 0, 0)}
		wep.VMAimOffsets.Pos = wep.VMAimOffsets.Pos + Vector(x, y, z)
		print("[CLOUD-AI] " .. wep.Gun .. " AimPos=" .. tostring(wep.VMAimOffsets.Pos))
	end)
end

sound.Add({
	name = "power_on",
	channel = CHAN_WEAPON,
	level = 30,
	volume = 1,
	pitch = {100},
	sound = {"gc/Power_on.WAV"}
})

sound.Add({
	name = "power_up",
	channel = CHAN_WEAPON,
	level = 30,
	volume = 1,
	pitch = {100},
	sound = {"gc/Powerup.WAV", "gc/item_box.WAV", "gc/Pipe.wav"}
})

sound.Add({
	name = "pause",
	channel = CHAN_WEAPON,
	level = 100,
	volume = 1,
	pitch = {100},
	sound = {"gc/pause.WAV"}
})

sound.Add({
	name = "music_1",
	channel = CHAN_WEAPON,
	level = 100,
	volume = 1,
	pitch = {100},
	sound = {"gc/8bit_music_1.WAV", "gc/pause.WAV", "gc/pause.WAV", "gc/pause.WAV", "gc/8bit_music_2.WAV", "gc/Correct_Match_Card.wav", "gc/Correct_Match_Card.wav", "gc/Correct_Match_Card.wav", "gc/lol_music_3.WAV"}
})

sound.Add({
	name = "check",
	channel = CHAN_WEAPON,
	level = 50,
	volume = 1,
	pitch = {100},
	sound = {"gc/Correct_Match_Card.wav"}
})

if CLIENT then
	hook.Add("PreDrawViewModel", "cg_mwm9k_render", function(vm, ply, wep)
		if !IsValid(wep) or !wep.CGDrawVM then return end
		wep:CGDrawVM()
		return true
	end)
end

function CG_MWM9K_Setup(SWEP)
	function SWEP:EnsureCGVM()
		if !CLIENT then return end
		if IsValid(self.CGVM) then return end
		local owner = self.Owner
		if !IsValid(owner) or owner:IsNPC() then return end
		self.CGVM = ClientsideModel(self.ViewModel, RENDERGROUP_VIEWMODEL)
		if !IsValid(self.CGVM) then
			self.CGVM = nil
			return
		end
		self.CGVM:SetNoDraw(true)
		if self.VMSkin then
			self.CGVM:SetSkin(self.VMSkin)
		end
		for name, val in pairs(self.VMBodygroups or {}) do
			local id = self.CGVM:FindBodygroupByName(name)
			if id >= 0 then
				self.CGVM:SetBodygroup(id, val)
			end
		end
		local hands = IsValid(owner:GetHands()) and owner:GetHands():GetModel()
		if hands then
			self.CGHands = ClientsideModel(hands, RENDERGROUP_VIEWMODEL)
			if IsValid(self.CGHands) then
				self.CGHands:AddEffects(EF_BONEMERGE)
				self.CGHands:AddEffects(EF_BONEMERGE_FASTCULL)
				self.CGHands:SetParent(self.CGVM)
				self.CGHands:SetNoDraw(true)
			end
		end
		local seq = self.CGVM:LookupSequence(self.SeqIdle or "idle")
		if seq >= 0 then
			self.CGVM:ResetSequence(seq)
		end
	end

	function SWEP:PlayVMSeq(name, fps)
		if !CLIENT then return end
		self:EnsureCGVM()
		if !IsValid(self.CGVM) then return end
		local seq = self.CGVM:LookupSequence(name)
		if seq < 0 then return end
		if self.CGLastSeq == seq and self.CGLastSeqTime == CurTime() then return end
		self.CGLastSeq = seq
		self.CGLastSeqTime = CurTime()
		self.CGVM:ResetSequence(seq)
		self.CGVM:SetCycle(0)
		self.CGVM:SetPlaybackRate((fps or 30) / 30)
	end

	function SWEP:CGDrawVM()
		if !IsValid(self.Owner) or self.Owner:IsNPC() then return end
		self:EnsureCGVM()
		if !IsValid(self.CGVM) then return end
		local pos = EyePos()
		local ang = EyeAngles()
		local dt = math.min(FrameTime(), 0.1)
		local aiming = self:GetIronsights() and 1 or 0
		self.CGAimDelta = self.CGAimDelta or 0
		self.CGAimDelta = self.CGAimDelta + (aiming - self.CGAimDelta) * math.min(1, 10 * dt)
		local aimDelta = self.CGAimDelta
		local idleDelta = 1 - aimDelta
		local idle = self.VMIdleOffsets
		if idle and idleDelta > 0.001 then
			ang = ang * 1
			ang:RotateAroundAxis(ang:Right(), idle.Angles.x * idleDelta)
			ang:RotateAroundAxis(ang:Up(), idle.Angles.y * idleDelta)
			ang:RotateAroundAxis(ang:Forward(), idle.Angles.z * idleDelta)
			pos = pos + idle.Pos.x * idleDelta * ang:Right() + idle.Pos.y * idleDelta * ang:Forward() + idle.Pos.z * idleDelta * ang:Up()
		end
		local aim = self.VMAimOffsets
		if aim and aimDelta > 0.001 then
			pos = pos + aim.Pos.x * aimDelta * ang:Right() + aim.Pos.y * aimDelta * ang:Forward() + aim.Pos.z * aimDelta * ang:Up()
		end
		if self.MagModel and !IsValid(self.MagEnt) then
			self:CreateMagModel()
		end
		local vm = self.CGVM
		vm:SetRenderOrigin(pos)
		vm:SetRenderAngles(ang)
		if self.CGLastFrame != FrameNumber() then
			self.CGLastFrame = FrameNumber()
			vm:FrameAdvance()
		end
		vm:SetPoseParameter("aim_offset", aimDelta)
		vm:SetPoseParameter("empty_offset", self:Clip1() <= 0 and 1 or 0)
		vm:SetPoseParameter("firemode_offset", 0)
		for _, pp in ipairs(self.GripPoseParameters or {}) do
			vm:SetPoseParameter(pp, 0)
		end
		vm:SetupBones()
		vm:DrawModel()
		if IsValid(self.CGHands) then
			self.CGHands:SetRenderOrigin(LocalToWorld(-self.CGHands:OBBCenter(), angle_zero, pos, ang))
			self.CGHands:DrawModel()
		end
		if IsValid(self.MagEnt) then
			self.MagEnt:SetRenderOrigin(pos)
			self.MagEnt:SetupBones()
			self.MagEnt:DrawModel()
		end
	end

	function SWEP:RenderOverride(flags)
		local wmo = self.WorldModelOffsets
		if wmo then
			local bone = self:LookupBone(wmo.Bone)
			if bone and bone > 0 then
				if IsValid(self:GetOwner()) then
					self:ManipulateBoneAngles(bone, wmo.Angles)
					self:ManipulateBonePosition(bone, wmo.Pos)
				else
					self:ManipulateBoneAngles(bone, angle_zero)
					self:ManipulateBonePosition(bone, vector_origin)
				end
			end
			self:SetupBones()
		end
		self:DrawModel(flags)
		if CLIENT and self.MagModel then
			if !IsValid(self.TpMagEnt) then
				self.TpMagEnt = ClientsideModel(self.MagModel, self.RenderGroup)
				if IsValid(self.TpMagEnt) then
					self.TpMagEnt:AddEffects(EF_PARENT_ANIMATES)
					self.TpMagEnt:AddEffects(EF_BONEMERGE)
					self.TpMagEnt:AddEffects(EF_BONEMERGE_FASTCULL)
					self.TpMagEnt:SetParent(self)
					self.TpMagEnt:SetNoDraw(true)
					if self.VMSkin then
						self.TpMagEnt:SetSkin(self.VMSkin)
					end
				end
			end
			if IsValid(self.TpMagEnt) then
				self.TpMagEnt:SetupBones()
				self.TpMagEnt:DrawModel(flags)
			end
		end
	end

	function SWEP:RemoveCGVM()
		for _, ent in ipairs({self.CGVM, self.CGHands, self.MagEnt, self.TpMagEnt}) do
			if IsValid(ent) then
				ent:Remove()
			end
		end
		self.CGVM = nil
		self.CGHands = nil
		self.MagEnt = nil
		self.TpMagEnt = nil
	end

	function SWEP:AimIn()
		local base = baseclass.Get("bobs_gun_base")
		base.AimIn(self)
		self:PlayVMSeq(self.SeqAdsIn or "ads_in", self.AdsFps or 30)
		self:QueueIdle(self.AdsInTime or 0.3)
	end

	function SWEP:AimOut()
		local base = baseclass.Get("bobs_gun_base")
		base.AimOut(self)
		self:PlayVMSeq(self.SeqAdsOut or "ads_out", self.AdsFps or 30)
		self:QueueIdle(self.AdsOutTime or 0.3)
	end

	function SWEP:QueueIdle(delay)
		timer.Simple(delay + 0.05, function()
			if !IsValid(self) or !IsValid(self.Owner) then return end
			if self.Owner:GetActiveWeapon() != self then return end
			if self:GetReloading() then return end
			self:PlayVMSeq(self.SeqIdle)
		end)
	end

	function SWEP:CreateMagModel()
		if !CLIENT or !self.MagModel then return end
		if IsValid(self.MagEnt) then return end
		self:EnsureCGVM()
		if !IsValid(self.CGVM) then return end
		local ent = ClientsideModel(self.MagModel, RENDERGROUP_VIEWMODEL)
		if !IsValid(ent) then return end
		ent:AddEffects(EF_PARENT_ANIMATES)
		ent:AddEffects(EF_BONEMERGE)
		ent:AddEffects(EF_BONEMERGE_FASTCULL)
		ent:SetParent(self.CGVM)
		ent:SetNoDraw(true)
		if self.VMSkin then
			ent:SetSkin(self.VMSkin)
		end
		self.MagEnt = ent
	end

	function SWEP:ApplyAppearance()
	end

	function SWEP:Deploy()
		local base = baseclass.Get("bobs_gun_base")
		local ret = base.Deploy(self)
		if SERVER and self.VMSkin then
			self:SetSkin(self.VMSkin)
		end
		self:PlayVMSeq(self.SeqDraw, self.DrawFps or 30)
		if SERVER and self.DrawSound then
			self:EmitSound(self.DrawSound)
		end
		if CLIENT then
			timer.Simple(0.1, function()
				if IsValid(self) then
					self:CreateMagModel()
					self:ApplyAppearance()
				end
			end)
		end
		self:QueueIdle(self.DrawSeqTime)
		return ret
	end

	function SWEP:ShootEffects()
		self:PlayVMSeq(self.SeqFire, self.FireFps or 60)
	end

	function SWEP:Holster(wep)
		local base = baseclass.Get("bobs_gun_base")
		local ret = base.Holster(self, wep)
		if ret then
			if CLIENT then
				self:RemoveCGVM()
			end
			if SERVER and self.HolsterSound then
				self:EmitSound(self.HolsterSound)
			end
		end
		return ret
	end

	function SWEP:OnRemove()
		local base = baseclass.Get("bobs_gun_base")
		base.OnRemove(self)
		if CLIENT then
			self:RemoveCGVM()
		end
	end

	function SWEP:StartReload()
		local wasEmpty = self:Clip1() <= 0
		local seqName = wasEmpty and self.SeqReloadEmpty or self.SeqReload
		local len = wasEmpty and self.ReloadEmptyTime or self.ReloadTime
		if CLIENT then
			self:CreateMagModel()
			self:ApplyAppearance()
		end
		self:PlayVMSeq(seqName, wasEmpty and self.ReloadEmptyFps or self.ReloadFps)
		if self:GetIronsights() then
			self:AimOut()
		end
		self:SetReloading(true)
		self:SetNextPrimaryFire(CurTime() + len + 0.1)
		self.Owner:SetAnimation(PLAYER_RELOAD)
		if CLIENT then
			LocalPlayer():DrawViewModel(true)
		end
		if SERVER then
			local events = wasEmpty and self.ReloadEmptySoundEvents or self.ReloadSoundEvents
			for _, ev in ipairs(events or {}) do
				timer.Simple(ev[1], function()
					if !IsValid(self) or !IsValid(self.Owner) then return end
					if self.Owner:GetActiveWeapon() != self then return end
					local snd = istable(ev[2]) and ev[2][math.random(#ev[2])] or ev[2]
					self.Owner:EmitSound(snd, ev[3] or 75, 100, ev[4] or 1)
				end)
			end
		end
		timer.Simple(len + 0.1, function()
			if !IsValid(self) or !IsValid(self.Owner) then return end
			if SERVER then
				local clip = self:Clip1()
				local have = self.Owner:GetAmmoCount(self.Primary.Ammo)
				local take = math.min(self.Primary.ClipSize - clip, have)
				if take > 0 then
					self.Owner:RemoveAmmo(take, self.Primary.Ammo)
					self:SetClip1(clip + take)
				end
			end
			self:FinishReload()
			self:PlayVMSeq(self.SeqIdle)
		end)
	end
end

