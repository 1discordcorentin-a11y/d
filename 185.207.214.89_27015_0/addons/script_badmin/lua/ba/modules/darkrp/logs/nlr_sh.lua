-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/darkrp/logs/nlr_sh.lua
nw.Register 'NLR'
	:Write(function(v)
		net.WriteUInt(v.Time, 32)
		net.WriteVector(v.Pos)
	end)
	:Read(function()
		return { 
			Time = net.ReadUInt(32),
			Pos = net.ReadVector()
		}
	end)
	:SetLocalPlayer()

rp.NLRHalfSize = 500

function PLAYER:InNLRZone()
	local zone = self:GetNetVar('NLR')
	if self:Alive() and zone and zone.Time > CurTime() then
		local offset = self:GetPos() - zone.Pos
		return math.abs(offset.x) <= rp.NLRHalfSize and math.abs(offset.y) <= rp.NLRHalfSize and math.abs(offset.z) <= rp.NLRHalfSize
	end
	return false
end

hook.Add('StartCommand', 'nlr.Disarm', function(pl, cmd)
	if not pl:InNLRZone() then return end

	cmd:RemoveKey(IN_ATTACK)
	cmd:RemoveKey(IN_ATTACK2)
	cmd:RemoveKey(IN_RELOAD)

	local weapon = pl:GetWeapon('weapon_handcuffed')
	if not IsValid(weapon) then
		weapon = pl:GetWeapon('keys')
	end
	if IsValid(weapon) then
		cmd:SelectWeapon(weapon)
	end
end)

hook.Add('PlayerSwitchWeapon', 'nlr.Disarm', function(pl, old, new)
	if not pl:InNLRZone() then return end

	local class = IsValid(new) and new:GetClass()
	if class == 'weapon_handcuffed' then return end
	if class == 'keys' and not IsValid(pl:GetWeapon('weapon_handcuffed')) then return end
	return true
end)

function PLAYER:GetNLRTime()
	if self:Alive() and self:GetNetVar('NLR') then
		return math.Round(self:GetNetVar('NLR').Time - CurTime(), 0)
	end
end

