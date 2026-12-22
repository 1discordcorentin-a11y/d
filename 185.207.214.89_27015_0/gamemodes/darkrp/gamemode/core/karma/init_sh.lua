-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/karma/init_sh.lua
local meta = FindMetaTable 'Player'

function meta:GetKarma()
	return self:GetNWInt('$karma')
end

function meta:SetKarma(val)
	if (SERVER) then 
		self:SetNWInt('$karma', val)
		self:SyncKarma()
	end
end

function meta:AddKarma(val)
	return self:SetKarma(self:GetKarma() + val)
end

function meta:CanKarmaAfford(sum)
	return tonumber(self:GetKarma()) >= tonumber(sum) 
end
