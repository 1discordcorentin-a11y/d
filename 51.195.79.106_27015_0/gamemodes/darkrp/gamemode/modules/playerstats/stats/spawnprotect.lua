-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/spawnprotect.lua
AddCSLuaFile()

C.Name = "spawnprotect"
C.PrintName = "Spawn Protect"
C.Base = "base"

C.b_replicate = true
C.b_replicate_others = false -- todo: (change this to true) display this status in player's nameplate

if SERVER then
	function C:CaptureState(now)
		local data = playerstats.classes:FindClassTable("base").CaptureState(self, now)
		data.expire = self:SaveClock(self.expire, now)
		data.playercolor = self:CopyColor(self.playercolor)
		return data
	end

	function C:RestoreState(data, now)
		playerstats.classes:FindClassTable("base").RestoreState(self, data, now)
		self.expire = self:ReadClock(data.expire, now)
		self.playercolor = self:ReadColor(data.playercolor)
	end

	function C:ShiftTime(elapsed)
		playerstats.classes:FindClassTable("base").ShiftTime(self, elapsed)
		self:ShiftClock("expire", elapsed)
	end

	function C:OnIsolationPause()
		if self._pending_remove then return end

		self.player:SetColor(self.playercolor)
		self.player:SetRenderMode(RENDERMODE_NORMAL)
	end

	function C:Initialize()
		if self.player.statusIsolation then return end

		self.expire = CurTime() + GAMEMODE.Config.babygodtime or 0

		self.playercolor = self.player:GetColor()
		self.player:SetRenderMode(RENDERMODE_TRANSALPHA)
		self.player:SetColor(Color(self.playercolor.r, self.playercolor.g, self.playercolor.b, 235))
		-- todo: remove this ugly effect by falco when nameplate display is done
	end

	function C:Think()
		if CurTime() >= self.expire then
			self:Remove()
		end
		return CurTime() + 1
	end

	function C:OnRemove()
		self.player:SetRenderMode(RENDERMODE_NORMAL)
		self.player:SetColor(Color(self.playercolor.r, self.playercolor.g, self.playercolor.b, self.playercolor.a))
	end

	hook.Add("Untouchable", "spawnprotect", function(pl)
		if pl.statusIsolation then return end

		if pl:FindStat("spawnprotect") then
			return true
		end
	end)
end

