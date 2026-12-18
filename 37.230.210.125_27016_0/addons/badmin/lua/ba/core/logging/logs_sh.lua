-- oink.industries
-- lua source: addons/badmin/lua/ba/core/logging/logs_sh.lua
ba.logs = ba.logs or {
	Stored 			= {},
	Maping 			= {},
	Data 			= {},
	PlayerEvents 	= {},
	PlayerPunishments = {},
}
-------------------------------PlayerPunishments new

ba.log_mt			= ba.log_mt or {}
ba.log_mt.__index 	= ba.log_mt

local log_mt 		= ba.log_mt
local id_cache 		= {}

local count = 0
function ba.logs.Create(name)
	local id
	if ba.logs.Stored[name] then
		id = ba.logs.Stored[name].ID
	else
		id = count
		count = count + 1
	end

	local l = setmetatable({
		Name  = name,
		ID 	  = count
	}, ba.log_mt)

	ba.logs.Stored[l.Name] 	= l
	ba.logs.Maping[l.ID] 	= l.Name
	ba.logs.Data[l.Name]	= {}	
	return l
end

ba.logs.Terms 		= ba.logs.Terms 		or {}
ba.logs.TermsMap 	= ba.logs.TermsMap 		or {}
ba.logs.TermsStore 	= ba.logs.TermsStore 	or {}

local c = 0
hook.Add('BadminPlguinsLoaded', 'ba.logs.terms.BadminPlguinsLoaded', function()
	for k, v in SortedPairsByMemberValue(ba.logs.TermsStore, 'Имя', false) do
		ba.logs.TermsMap[v.Name] = c 
		ba.logs.Terms[c] = {Message = v.Message, Copy = v.Copy, Name = v.Name}
		c = c + 1
	end
end)

function ba.logs.AddTerm(name, message, copy)
	local k = ba.logs.TermsMap[name] or (#ba.logs.TermsStore + 1)
	ba.logs.TermsStore[k] = {
		Name = name,
		Message = message,
		Copy = copy
	}
end

function ba.logs.Term(name)
	return ba.logs.TermsMap[name]
end

function ba.logs.GetTerm(id)
	return ba.logs.Terms[id]
end

function ba.logs.GetTable()
	return ba.logs.Stored
end

function ba.logs.Get(name)
	return ba.logs.Stored[name]
end

function ba.logs.GetByID(id)
	return ba.logs.Get(ba.logs.Maping[id])
end

function ba.logs.Encode(data)
	return util.Compress(pon.encode(data))
end

function ba.logs.Decode(data)
	return pon.decode(util.Decompress(data))
end

function log_mt:SetColor(color)
	self.Color = color
	return self
end

function log_mt:Hook(name, callback)
	if (SERVER) then
		hook.Add(name, 'ba.logs.' .. name, function(...)
			callback(self, ...)
		end)
	end
	return self
end

function log_mt:GetName()
	return self.Name
end

function log_mt:GetColor()
	return self.Color
end

function log_mt:GetID()
	return self.ID
end


-- Commands
ba.cmd.Create('Logs', function(pl, args)
	ba.logs.OpenMenu(pl)
end)
:SetFlag('M')
:SetIcon('icon16/application.png')
:SetHelp('Открыть логи сервера')

ba.cmd.Create('PlayerEvents', function(pl, args)
	local steamid = ba.InfoTo32(args.target)
	if not ba.logs.PlayerEvents[steamid] then
		ba.notify_err(pl, term.Get('NoPlayerEvents'))
		return
	end
	ba.logs.OpenPlayerEvents(pl, steamid)
end)
:AddParam('player_steamid', 'target')
:SetFlag('M')
:SetIcon('icon16/application.png')
:SetHelp('Открыть логи на указанного игрока')
:AddAlias('pe')

-------------------------------1
term.Add('nopunish', 'Игрок еще не получал ни одного наказания.')
ba.cmd.Create('PlayerPunishments', function(pl, args)
	local steamid = ba.InfoTo32(args.target)
	if not ba.logs.PlayerPunishments[steamid] then
		ba.notify_err(pl, term.Get('nopunish'))
		return
	end
	ba.logs.OpenPlayerPunishments(pl, steamid)
end)
:AddParam('player_steamid', 'target')
:SetFlag('u')
:SetIcon('icon16/application_add.png')
:SetHelp('Открыть историю наказаний')
:AddAlias('ph')
-------------------------------1


-- Defualt logs
local term = ba.logs.Term

-- Kills
ba.logs.AddTerm('Killed', '#(#) убил #(#) с # #', {
	'Никнейм атакующего',
	'SteamID атакующего',
	[3] = 'Ник',
	[4] = 'SteamID',
})

ba.logs.Create 'Убийство'
	:SetColor(Color(200,0,0))
	:Hook('PlayerDeath', function(self, pl, ent, killer)
		if killer:IsPlayer() and not pl:IsBanned() then
			local w = killer:GetActiveWeapon()
			if w and w:IsValid() then
				wep = w:GetClass()
			else
				wep = "none"
			end	
			self:PlayerLog({pl, killer}, term('Killed'), killer:Name(), killer:SteamID(), pl:Name(), pl:SteamID(), wep, ((killer:InSpawn() or pl:InSpawn()) and ' in spawn' or '') .. ((killer:IsHitman() and pl:HasHit()) and ' for a hit' or ''))
		end
	end)


ba.logs.AddTerm('Connect', '#(#) подключился', {
	'Имя',
	'SteamID'
})
ba.logs.AddTerm('Disconnect', '#(#) отключился', {
	'Имя',
	'SteamID'
})

ba.logs.Create 'Подключения'
	:Hook('PlayerInitialSpawn', function(self, pl)
		self:PlayerLog(pl, term('Connect'), pl:Name(), pl:SteamID())
	end)
	:Hook('PlayerDisconnected', function(self, pl)
		self:PlayerLog(pl, term('Disconnect'), pl:Name(), pl:SteamID())
	end)


local function stingify(v)
	if isplayer(v) and IsValid(v) then
		return v:Name()
	end
	return tostring(v)
end

local function concatargs(args)
	local str
	for k, v in pairs(args) do
		str =  (str and (str .. ', ') or ', ') .. stingify(v)
	end
	return str or ''
end



-------------------------------Этот лог либо полностью вырезать, либо оставить в качестве собирателя всех команд вместе с новыми логами админ команд
--[[
ba.logs.AddTerm('RunCommand', '#(#) использовал команду # с аргументам: "#"', {
	'Имя',
	'SteamID',
	'Command'
})


ba.logs.Create 'Команды'
	:Hook('playerRunCommand', function(self, pl, cmd, args)
		if isplayer(pl) then
			self:PlayerLog(pl, term('RunCommand'), pl:Name(), pl:SteamID(), cmd, (args.raw and concatargs(args.raw, ', ') or ''))
		end
	end)
--]]
-------------------------------


--[[
Admin run commands log
]]

ba.logs.AddTerm('AdmSpecPlayer', '#(#) начал следить за #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmFreeSpec', '#(#) начал свободную слежку.', {
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmTpPlayer', '#(#) телепортировал к себе #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmGotoPlayer', '#(#) телепортировался к #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmGotoSit', '#(#) отправился в админ зону.', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmReturnPlayer', '#(#) вернул в посл. локацию #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmSpawnPlayer', '#(#) заспавнил #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmReturnSelf', '#(#) вернул себя в посл. локацию.', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmSpawnSelf', '#(#) заспавнил себя.', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmFreezePlayer', '#(#) заморозил #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnFreezePlayer', '#(#) разморозил #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmHpSet', '#(#) установил уровень здоровья #(#) на #\'%.', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmArmSet', '#(#) установил уровень брони #(#) на #\'%.', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmGod', '#(#) установил godmode #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnGod', '#(#) убрал godmode #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmAfkCheck', '#(#) проверил на afk #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmResFood', '#(#) восстановил здоровье, броню, сытость #(#) на 100\'%.', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmSetFood', '#(#) установил уровень сытости #(#) на #\'%.', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnOwnDoor', '#(#) продал дверь #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnCuff', 'Админ #(#) снял наручники с #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmCuff', 'Админ #(#) надел наручники на #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmSetJob', '#(#) сменил профессию #(#) на #.', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnWant', 'Админ #(#) снял розыск с #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnArrest', 'Админ #(#) снял арест с #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmArrest', 'Админ #(#) арестовал #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnWarrant', 'Админ #(#) отменил ордер на #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmFreezePropsPlayer1', '#(#) заморозил пропы #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmFreezeProps', '#(#) заморозил все пропы.', {
	'Ник админа',
	'Стимайди админа',
})

ba.logs.AddTerm('AdmDenyVote', '#(#) отменил голосование на увольнение #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmDenyTeamVote', '#(#) отменил голосование на профессию для #.', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmEnterAdmMod', '#(#) включил админ мод.', {
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmExitAdmMod', '#(#) выключил админ мод.', {
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.Create 'Админ команды'
	:Hook('AdmSpecPlayer', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmSpecPlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmFreeSpec', function(self, pl)
        self:PlayerLog({pl}, term('AdmFreeSpec'), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmGotoPlayer', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmGotoPlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmTpPlayer', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmTpPlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmGotoSit', function(self, admin)
        self:PlayerLog({admin}, term('AdmGotoSit'), admin:Name(), admin:SteamID())
    end)
 	:Hook('AdmReturnPlayer', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmReturnPlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmReturnSelf', function(self, pl)
        self:PlayerLog({pl}, term('AdmReturnSelf'), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmSpawnPlayer', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmSpawnPlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmSpawnSelf', function(self, pl)
        self:PlayerLog({pl}, term('AdmSpawnSelf'), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmFreezePlayer', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmFreezePlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmUnFreezePlayer', function(self, pl, admin, amount)
        self:PlayerLog({pl, admin}, term('AdmUnFreezePlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmHpSet', function(self, pl, admin, amount)
        self:PlayerLog({pl, admin}, term('AdmHpSet'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID(), amount)
    end)
 	:Hook('AdmArmSet', function(self, pl, admin, amount)
        self:PlayerLog({pl, admin}, term('AdmArmSet'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID(), amount)
    end)
 	:Hook('AdmGod', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmGod'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmUnGod', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmUnGod'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmAfkCheck', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmAfkCheck'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmResFood', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmResFood'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmSetFood', function(self, pl, admin, amount)
        self:PlayerLog({pl, admin}, term('AdmSetFood'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID(), amount)
    end)
 	:Hook('AdmUnCuff', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmUnCuff'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmCuff', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmCuff'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmSetJob', function(self, pl, admin, name)
        self:PlayerLog({pl, admin}, term('AdmSetJob'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID(), name)
    end)
 	:Hook('AdmUnWant', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmUnWant'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmUnArrest', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmUnArrest'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmArrest', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmArrest'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmUnWarrant', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmUnWarrant'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmFreezeProps', function(self, pl)
        self:PlayerLog({pl}, term('AdmFreezeProps'), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmFreezePropsPlayer1', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmFreezePropsPlayer1'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmDenyVote', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmDenyVote'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmDenyTeamVote', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmDenyTeamVote'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
	
	:Hook('AdmExitAdmMod', function(self, pl)
        self:PlayerLog({pl}, term('AdmExitAdmMod'), pl:Name(), pl:SteamID())
    end)
 	:Hook('AdmEnterAdmMod', function(self, pl)
        self:PlayerLog({pl}, term('AdmEnterAdmMod'), pl:Name(), pl:SteamID())
    end)

   
 	:Hook('AdmUnOwnDoor', function(self, pl, admin)
        self:PlayerLog({pl, admin}, term('AdmUnOwnDoor'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
	


--[[
Punishments player
]]

ba.logs.AddTerm('AdmSlayPlayer', '#(#) слэйнул #(#).', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AllChatMute', '#(#) выдал MuteAllChats #(#) на #. Причина: #', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmKickPlayer', '#(#) кикнул #(#). Причина: #', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmWarnPlayer', '#(#) выдал warn #(#). Причина: #.', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnMute', '#(#) снял MuteAllChats у #(#)', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnVoiceMute', '#(#) выдал VoiceMute #(#) на #. Причина: #', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnMuteVoiceChat', '#(#) снял VoiceMute у #(#)', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmChatMute', '#(#) выдал ChatMute #(#) на #. Причина: #', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnMuteChat', '#(#) снял ChatMute у #(#)', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})


ba.logs.AddTerm('AdmJailedPlayer', '#(#) выдал Jail #(#) на #. Причина: #', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})

ba.logs.AddTerm('AdmUnJailedPlayer', '#(#) выпустил из Jail\'a #(#)', {
	'Ник админа',
	'Стимайди админа',
	'Ник игрока',
	'Стимайди игрока'
})


ba.logs.Create 'Наказания'
	:Hook('AllChatMute', function(self, pl, admin, time, reason)
		self:PlayerPunish({pl, admin}, term('AllChatMute'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID(), time, reason)
	end)
	:Hook('AdmUnMute', function(self, pl, admin)
		self:PlayerPunish({pl, admin}, term('AdmUnMute'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
	end)
	:Hook('AdmChatMute', function(self, pl, admin, time, reason)
		self:PlayerPunish({pl, admin}, term('AdmChatMute'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID(), time, reason)
	end)
	:Hook('AdmUnMuteChat', function(self, pl, admin)
		self:PlayerPunish({pl, admin}, term('AdmUnMuteChat'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
	end)
	:Hook('AdmUnVoiceMute', function(self, pl, admin, time, reason)
		self:PlayerPunish({pl, admin}, term('AdmUnVoiceMute'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID(), time, reason)
	end)
    :Hook('AdmUnMuteVoiceChat', function(self, pl, admin)
        self:PlayerPunish({pl, admin}, term('AdmUnMuteVoiceChat'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)
	:Hook('AdmSlayPlayer', function(self, pl, admin)
		self:PlayerPunish({pl, admin}, term('AdmSlayPlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
	end)
	:Hook('AdmKickPlayer', function(self, pl, admin, reason)
        self:PlayerPunish({pl, admin}, term('AdmKickPlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID(), reason)
    end)
	
	:Hook('AdmWarnPlayer', function(self, pl, admin, reason)
        self:PlayerPunish({pl, admin}, term('AdmWarnPlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID(), reason)
    end)
    
    :Hook('AdmJailedPlayer', function(self, pl, admin, time, reason)
        self:PlayerPunish({pl, admin}, term('AdmJailedPlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID(), time, reason)
    end)
    :Hook('AdmUnJailedPlayer', function(self, pl, admin)
        self:PlayerPunish({pl, admin}, term('AdmUnJailedPlayer'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
    end)



ba.logs.AddTerm('Chat', '#(#) написал "#"', {
	'Имя',
	'SteamID'
})

ba.logs.Create 'Чат'
	:Hook('PlayerSay', function(self, pl, text)
		if (text ~= '') and (text[1] ~= '!') and (text[1] ~= '/') then
			self:PlayerLog(pl, term('Chat'), pl:Name(), pl:SteamID(), text)
		end
	end)


ba.logs.AddTerm('SitRequest', '#(#) написал жалобу с причиной: # (# адм онлайн)', {
	'Имя',
	'SteamID'
})

ba.logs.AddTerm('SitRequestTaken', '#(#) принял жалобу #(#)', {
	'Admin Name',
	'Admin SteamID',
	'Имя',
	'SteamID'
})

ba.logs.AddTerm('SitRequestClosed', '#(#) закрыл жалобу #(#)', {
	'Admin Name',
	'Admin SteamID',
	'Имя',
	'SteamID'
})


ba.logs.AddTerm('cljb', '#(#) сам закрыл свою жалобу', {
	'Имя',
	'SteamID'
})



ba.logs.Create 'Sit'
	:Hook('PlayerSitRequestOpened', function(self, pl, reason)
		local active = 0

		for k, v in ipairs(player.GetAll()) do
			if (v:IsAdmin() and !v:IsAFK()) then
				active = active + 1
			end
		end

		self:PlayerLog(pl, term('SitRequest'), pl:Name(), pl:SteamID(), reason, active)
	end)
	:Hook('PlayerSitRequestTaken', function(self, pl, admin)
		self:PlayerLog({pl, admin}, term('SitRequestTaken'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
	end)
	:Hook('PlayerSitRequestClosed', function(self, pl, admin)
		self:PlayerLog({pl, admin}, term('SitRequestClosed'), admin:Name(), admin:SteamID(), pl:Name(), pl:SteamID())
	end)
	--[[
	:Hook('cljb', function(self, pl)
		self:PlayerLog({pl}, term('cljb'), pl:Name(), pl:SteamID())
	end)
	--]]
