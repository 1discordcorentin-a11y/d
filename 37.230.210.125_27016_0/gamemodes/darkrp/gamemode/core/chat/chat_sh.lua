-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/chat/chat_sh.lua
 local mute_list = {
	['ooc']	= true,
	['local']	= true,
	['me']	= true,
	['yell']	= true,
	['whisper']	= true,
	['whisper']	= true,
	['Ad']	= true,
	['Radio']	= true,
	['Broadcast']	= true,
	['advert']	= true,
	['org']	= true

}

function rp.AddCommand(name, cback)
	local c = cmd(name, cback)
	c:SetConCommand 'rp'
	c:SetCooldown(0.5)
	c.CanRun = function(self, pl)
	    if SERVER and pl:IsChatMuted() and mute_list[c.NiceName] then return false end
		if (self:IsChatCommand() and pl:IsChatMuted()) then return false end
		--if SERVER and (not self:IsChatCommand()) and ((not self:IsAllowedInJail()) and pl:IsArrested()) or pl:IsBanned() or pl:IsJailed() then return false end
		if SERVER and (not self:IsChatCommand()) and  pl:IsBanned() or pl:IsJailed() then return false end
		return true
	end
	return c
end

local COMMAND = FindMetaTable 'Command'

function COMMAND:SetChatCommand()
	self.ChatCommand = true
	return self
end

function COMMAND:IsChatCommand()
	return self.ChatCommand == true
end


function COMMAND:SetAllowInJail()
	self.AllowInJail = true
	return self
end

function COMMAND:IsAllowedInJail()
	return self.AllowInJail == true
end
