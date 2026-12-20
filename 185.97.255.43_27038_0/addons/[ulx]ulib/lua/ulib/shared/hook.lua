-- oink.industries
-- lua source: addons/[ulx]ulib/lua/ulib/shared/hook.lua
-- ============================================================================
-- ULIB SHARED HOOK MODULE (HARDENED & OPTIMIZED EDITION)
-- Путь: addons/[ulx]ulib/lua/ulib/shared/hook.lua
-- ============================================================================

local gmod			= gmod
local pairs			= pairs
local ipairs		= ipairs
local isfunction	= isfunction
local isstring		= isstring
local isnumber		= isnumber
local istable		= istable
local math			= math
local IsValid		= IsValid
local pcall			= pcall
local ErrorNoHalt	= ErrorNoHalt
local tostring		= tostring
local string		= string
local select		= select
local unpack		= unpack or table.unpack
local SysTime		= SysTime
local debug			= debug

HOOK_MONITOR_HIGH = -2
HOOK_HIGH = -1
HOOK_NORMAL = 0
HOOK_LOW = 1
HOOK_MONITOR_LOW = 2

-- Сохраняем все существующие хуки (включая приоритетные таблицы ULib при горячей перезагрузке)
local OldHooks = hook.GetTable and hook.GetTable() or {}
local OldULibHooks = hook.GetULibTable and hook.GetULibTable() or nil

module( "hook" )

local Hooks = {}
local BackwardsHooks = {} -- Таблица совместимости со стандартом Garry's Mod

-- Таблица предохранителя от лавины ошибок (Circuit Breaker)
-- Формат: [event_name .. "\0" .. tostring(name)] = { strikes = 0, windowStart = 0, mutedUntil = 0, quarantinedUntil = 0 }
local HookErrorState = {}
local ERROR_WINDOW_SEC       = 5.0   -- Окно подсчета частоты ошибок (сек)
local MAX_ERRORS_BEFORE_MUTE = 5     -- Максимум выводов ErrorNoHalt за окно (защита от спама в консоль и лог)
local MAX_STRIKES_QUARANTINE = 60    -- Порог сбоев подряд для временного карантина сбойного хука
local QUARANTINE_COOLDOWN    = 15.0  -- Время карантина (паузы) сломанного хука при лавине сбоев (сек)

--
-- Доступ к таблицам хуков
--
function GetTable() return BackwardsHooks end
function GetULibTable() return Hooks end

-- Проверка: является ли идентификатор хука валидным объектом (Entity, Panel и т.д.)
local function IsValidHookObject( obj )
	if obj == nil or isstring( obj ) or isnumber( obj ) or isfunction( obj ) then
		return false
	end
	return IsValid( obj )
end

--
-- Добавление хука
--
function Add( event_name, name, func, priority )

	priority = priority or 0
	if ( !isfunction( func ) ) then return end
	if ( !isstring( event_name ) ) then return end
	if ( !isnumber( priority ) ) then return end
	if ( name == nil ) then return end

	local nameIsString = isstring( name )
	if ( !nameIsString and !IsValidHookObject( name ) ) then return end

	priority = math.floor( priority )
	if ( priority < -2 ) then priority = -2 end -- math.Clamp может быть еще не определен на раннем этапе
	if ( priority > 2 ) then priority = 2 end

	Remove( event_name, name ) -- Гарантирует уникальность имени хука среди всех приоритетов

	if ( Hooks[ event_name ] == nil ) then
		Hooks[ event_name ] = { [-2]={}, [-1]={}, [0]={}, [1]={}, [2]={} }
		BackwardsHooks[ event_name ] = {}
	end

	Hooks[ event_name ][ priority ][ name ] = { fn = func, isstring = nameIsString }
	BackwardsHooks[ event_name ][ name ] = func -- Поддержка классической таблицы Garry's Mod

	-- Сбрасываем счетчик ошибок при перерегистрации хука
	HookErrorState[ event_name .. "\0" .. tostring( name ) ] = nil

end

--
-- Удаление хука
--
function Remove( event_name, name )

	if ( !isstring( event_name ) ) then return end
	if ( name == nil ) then return end
	if ( !Hooks[ event_name ] ) then return end

	for i = -2, 2 do
		Hooks[ event_name ][ i ][ name ] = nil
	end

	if ( BackwardsHooks[ event_name ] ) then
		BackwardsHooks[ event_name ][ name ] = nil
	end

	HookErrorState[ event_name .. "\0" .. tostring( name ) ] = nil

end

--
-- Запуск хука (заменяет прямой вызов Call без гейммода)
--
local currentGM

function Run( name, ... )
	if ( !currentGM ) then
		currentGM = gmod and gmod.GetGamemode() or nil
	end

	return Call( name, currentGM, ... )
end

-- Паттерн включает в себя \27 (ESC-символ, вызывающий краш), а также %z (null-byte) и другие непечатные управляющие символы
local BAD_CHARS_PATTERN = "[%z\1-\8\11\12\14-\31\127]"

-- Таблица для быстрой (O(1)) проверки хуков чата, что предотвращает падение производительности в hook.Call
local ChatHooks = {
	["PlayerSay"] = true,
	["OnPlayerChat"] = true,
	["ULibPlayerSay"] = true,
	["PlayerSayFilter"] = true,
	["ChatText"] = true,
	["ChatTextFilter"] = true
}

-- Вспомогательная функция для оптимизированной очистки опасных управляющих символов
local function SanitizeString( str )
	-- Используем string.find перед string.gsub для предотвращения аллокаций памяти в нормальных сообщениях
	if string.find( str, BAD_CHARS_PATTERN ) then
		local res = string.gsub( str, BAD_CHARS_PATTERN, "" )
		-- Строгая проверка изменения защищает рекурсивный вызов hook.Call от Stack Overflow
		return res, res ~= str
	end
	return str, false
end

-- Защита от лавины ошибок (Circuit Breaker): предотвращает 200+ вызовов ErrorNoHalt подряд
local function HandleHookError( event_name, hook_id, err_msg, is_dead_zombie_ref )
	local key = tostring( event_name ) .. "\0" .. tostring( hook_id )
	local now = SysTime and SysTime() or 0

	-- Если это мертвый зомби-хук, ссылающийся на удаленный глобал Ironclad_OriginalTimerCreate, удаляем его навсегда
	if is_dead_zombie_ref then
		Remove( event_name, hook_id )
		ErrorNoHalt( "[ULib Hook Shield] Удален поврежденный устаревший хук '" .. tostring( event_name ) .. "' ('" .. tostring( hook_id ) .. "'): " .. tostring( err_msg ) .. "\n" )
		return
	end

	local st = HookErrorState[ key ]
	if not st then
		st = { strikes = 0, windowStart = now, mutedUntil = 0, quarantinedUntil = 0 }
		HookErrorState[ key ] = st
	end

	if ( now - st.windowStart ) > ERROR_WINDOW_SEC then
		st.strikes = 0
		st.windowStart = now
	end

	st.strikes = st.strikes + 1

	-- При критической лавине ошибок (60+ за 5 секунд) временно изолируем сбойный хук на 15 секунд
	if st.strikes >= MAX_STRIKES_QUARANTINE then
		st.quarantinedUntil = now + QUARANTINE_COOLDOWN
		st.strikes = 0
		ErrorNoHalt( "ULib Hook '" .. tostring( event_name ) .. "' ('" .. tostring( hook_id ) .. "') failed: " .. tostring( err_msg ) .. " [КАРАНТИН НА " .. tostring( QUARANTINE_COOLDOWN ) .. " СЕК. ИЗ-ЗА ЛАВИНЫ ОШИБОК]\n" )
		return
	end

	-- Ограничиваем частоту вызовов ErrorNoHalt, чтобы не вызывать фризов сервера при спаме ошибки
	if st.strikes <= MAX_ERRORS_BEFORE_MUTE and now >= st.mutedUntil then
		if st.strikes == MAX_ERRORS_BEFORE_MUTE then
			st.mutedUntil = now + ERROR_WINDOW_SEC
		end
		ErrorNoHalt( "ULib Hook '" .. tostring( event_name ) .. "' ('" .. tostring( hook_id ) .. "') failed: " .. tostring( err_msg ) .. "\n" )
	end
end

local inSanitizedCall = false

--
-- Вызывается движком Source и Lua
--
function Call( name, gm, ... )

	-- Автоматическая фильтрация char(27) и опасных символов в чатовых хуках (без лишних аллокаций таблиц)
	if ChatHooks[ name ] and not inSanitizedCall then
		local argCount = select( "#", ... )
		local needsSanitize = false

		for i = 1, argCount do
			local arg = select( i, ... )
			if isstring( arg ) and string.find( arg, BAD_CHARS_PATTERN ) then
				needsSanitize = true
				break
			end
		end

		if needsSanitize then
			local args = { ... }
			local changed = false

			for i = 1, argCount do
				local arg = args[ i ]
				if isstring( arg ) then
					local cleanStr, wasChanged = SanitizeString( arg )
					if wasChanged then
						args[ i ] = cleanStr
						changed = true
					end
				end
			end

			if changed then
				inSanitizedCall = true
				local a, b, c, d, e, f = Call( name, gm, unpack( args, 1, argCount ) )
				inSanitizedCall = false

				-- КРИТИЧЕСКОЕ ИСПРАВЛЕНИЕ:
				-- Если хуки и gamemode вернули nil, движок Source попытается использовать ИСХОДНЫЕ аргументы.
				-- Чтобы предотвратить краш клиента, мы обязаны принудительно переопределить ответ для движка.
				if a == nil then
					if name == "PlayerSay" and isstring( args[ 2 ] ) then
						return args[ 2 ] -- Возвращаем движку очищенный текст
					elseif name == "ChatText" then
						return true -- Блокируем вывод зараженного системного текста C++ движком
					end
				end

				return a, b, c, d, e, f
			end
		end
	end

	--
	-- Выполнение хуков по приоритетам (-2 .. 2)
	--
	local HookTable = Hooks[ name ]
	if ( HookTable != nil ) then

		local now = SysTime and SysTime() or 0

		for i = -2, 2 do
			local PriorityTable = HookTable[ i ]
			if ( PriorityTable != nil ) then

				for k, v in pairs( PriorityTable ) do
					if ( v != nil ) then

						local errKey = tostring( name ) .. "\0" .. tostring( k )
						local errState = HookErrorState[ errKey ]

						-- Пропускаем хук, если он находится на временном карантине после лавины ошибок
						if not ( errState and errState.quarantinedUntil > now ) then

							if ( v.isstring ) then

								--
								-- Строковый идентификатор хука
								--
								if isfunction( v.fn ) then
									local ok, a, b, c, d, e, f = pcall( v.fn, ... )
									if not ok then
										local errStr = tostring( a )
										local isDeadZombie = ( tostring( k ) == "Cleanup_RemoveInvalidEntities" ) or ( string.find( errStr, "Ironclad_OriginalTimerCreate", 1, true ) != nil )
										HandleHookError( name, k, errStr, isDeadZombie )
									else
										if errState then
											errState.strikes = 0
										end
										if ( a != nil && i > -2 && i < 2 ) then
											return a, b, c, d, e, f
										end
									end
								end

							else

								--
								-- Объектный идентификатор хука (Entity, Panel и др.)
								--
								if ( IsValid( k ) ) then
									if isfunction( v.fn ) then
										local ok, a, b, c, d, e, f = pcall( v.fn, k, ... )
										if not ok then
											HandleHookError( name, k, tostring( a ), false )
										else
											if errState then
												errState.strikes = 0
											end
											if ( a != nil && i > -2 && i < 2 ) then
												return a, b, c, d, e, f
											end
										end
									end
								else
									--
									-- Если объект стал невалидным (удален) — очищаем хук
									--
									PriorityTable[ k ] = nil
									if ( BackwardsHooks[ name ] ) then
										BackwardsHooks[ name ][ k ] = nil
									end
									HookErrorState[ errKey ] = nil
								end

							end

						end

					end
				end

			end
		end
	end

	--
	-- Вызов функции игрового режима (Gamemode)
	--
	if ( !gm ) then return end

	local GamemodeFunction = gm[ name ]
	if ( !isfunction( GamemodeFunction ) ) then return end

	local ok, a, b, c, d, e, f = pcall( GamemodeFunction, gm, ... )
	if not ok then
		HandleHookError( name, "Gamemode:" .. tostring( name ), tostring( a ), false )
	else
		return a, b, c, d, e, f
	end

end

-- Проверка: не является ли функция устаревшим зомби-хуком
local function IsOrphanedZombieHook( event_name, name, func )
	if tostring( name ) == "Cleanup_RemoveInvalidEntities" then
		return true
	end
	if isfunction( func ) and debug and debug.getinfo then
		local info = debug.getinfo( func, "S" )
		local src = info and string.lower( tostring( info.short_src or info.source or "" ) ) or ""
		if string.find( src, "sv_a_ironclad", 1, true ) and tostring( event_name ) == "EntityRemoved" then
			return true
		end
	end
	return false
end

-- 1. Восстанавливаем все хуки с сохранением их точных приоритетов (-2..2) при перезагрузке ULib
if istable( OldULibHooks ) then
	for event_name, prioList in pairs( OldULibHooks ) do
		if istable( prioList ) then
			for prio = -2, 2 do
				if istable( prioList[ prio ] ) then
					for name, data in pairs( prioList[ prio ] ) do
						if istable( data ) and isfunction( data.fn ) and not IsOrphanedZombieHook( event_name, name, data.fn ) then
							Add( event_name, name, data.fn, prio )
						end
					end
				end
			end
		end
	end
end

-- 2. Переносим все стандартные хуки, которых еще нет в таблице
if istable( OldHooks ) then
	for event_name, t in pairs( OldHooks ) do
		if istable( t ) then
			for name, func in pairs( t ) do
				if isfunction( func ) and not IsOrphanedZombieHook( event_name, name, func ) then
					if not ( BackwardsHooks[ event_name ] and BackwardsHooks[ event_name ][ name ] ) then
						Add( event_name, name, func, 0 )
					end
				end
			end
		end
	end
end
