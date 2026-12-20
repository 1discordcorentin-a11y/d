-- oink.industries
-- lua source: lua/includes/extensions/entity.lua
local meta = FindMetaTable( "Entity" )

-- Return if there's nothing to add on to
if ( !meta ) then return end

-- Локализация часто используемых глобальных функций для повышения производительности
local pairs = pairs
local ipairs = ipairs
local istable = istable
local isstring = isstring
local isnumber = isnumber
local isfunction = isfunction
local isentity = isentity
local isangle = isangle
local isvector = isvector
local tobool = tobool
local IsValid = IsValid
local unpack = unpack
local xpcall = xpcall
local ErrorNoHaltWithStack = ErrorNoHaltWithStack or ErrorNoHalt

function meta:SetSpawnFlags( flags )
	self:SetKeyValue( "spawnflags", tonumber( flags ) or 0 )
end

function meta:AddSpawnFlags( flags )
	self:SetKeyValue( "spawnflags", bit.bor( self:GetSpawnFlags(), tonumber( flags ) or 0 ) )
end

function meta:RemoveSpawnFlags( flags )
	self:SetKeyValue( "spawnflags", bit.band( self:GetSpawnFlags(), bit.bnot( tonumber( flags ) or 0 ) ) )
end

function meta:GetShouldPlayPickupSound()
	return self.m_bPlayPickupSound or false
end

function meta:SetShouldPlayPickupSound( bPlaySound )
	self.m_bPlayPickupSound = tobool( bPlaySound ) or false
end

--
-- Entity index accessor. This used to be done in engine, but it's done in Lua now because it's faster
--
function meta:__index( key )

	--
	-- Search the metatable. We can do this without dipping into C, so we do it first.
	--
	local val = meta[ key ]
	if ( val != nil ) then return val end

	--
	-- Search the entity table
	--
	local tab = meta.GetTable( self )
	if ( tab ) then
		local tabval = tab[ key ]
		if ( tabval != nil ) then return tabval end
	end

	--
	-- Legacy: sometimes use self.Owner to get the owner.. so lets carry on supporting that stupidness
	-- This needs to be retired, just like self.Entity was.
	--
	if ( key == "Owner" ) then return meta.GetOwner( self ) end

	return nil

end

--[[---------------------------------------------------------
	Name: Short cut to add entities to the table
-----------------------------------------------------------]]
function meta:GetVar( name, default )

	local tab = self:GetTable()
	if ( !tab ) then return default end

	local Val = tab[ name ]
	if ( Val == nil ) then return default end

	return Val

end

if ( SERVER ) then

	function meta:SetCreator( ply --[[= NULL]] )
		if ( ply == nil ) then
			ply = NULL
		elseif ( !isentity( ply ) ) then
			error( "bad argument #1 to 'SetCreator' (Entity expected, got " .. type( ply ) .. ")", 2 )
		end

		self.m_PlayerCreator = ply
	end

	function meta:GetCreator()
		return self.m_PlayerCreator or NULL
	end

end

--[[---------------------------------------------------------
	Name: Returns true if the entity has constraints attached to it
-----------------------------------------------------------]]
function meta:IsConstrained()

	if ( CLIENT ) then return self:GetNWBool( "IsConstrained" ) end

	local tab = self:GetTable()
	if ( !tab ) then return false end

	local c = tab.Constraints
	local bIsConstrained = false

	if ( c ) then

		for k, v in pairs( c ) do
			if ( IsValid( v ) ) then bIsConstrained = true break end
			c[ k ] = nil
		end

	end

	self:SetNWBool( "IsConstrained", bIsConstrained )
	return bIsConstrained

end

--[[---------------------------------------------------------
	Name: Short cut to set tables on the entity table
-----------------------------------------------------------]]
function meta:SetVar( name, value )

	if ( name == nil ) then return end

	local tab = self:GetTable()
	if ( !tab ) then return end

	tab[ name ] = value

end

--[[---------------------------------------------------------
	Name: CallOnRemove
	Desc: Call this function when this entity dies.
	Calls the function like Function( <entity>, <optional args> )
-----------------------------------------------------------]]
function meta:CallOnRemove( name, func, ... )

	if ( name == nil or !isfunction( func ) ) then return end

	local mytable = self:GetTable()
	if ( !mytable ) then return end

	mytable.OnDieFunctions = mytable.OnDieFunctions or {}
	mytable.OnDieFunctions[ name ] = { Name = name, Function = func, Args = { ... } }

end

--[[---------------------------------------------------------
	Name: RemoveCallOnRemove
	Desc: Removes the named hook
-----------------------------------------------------------]]
function meta:RemoveCallOnRemove( name )

	if ( name == nil ) then return end

	local mytable = self:GetTable()
	if ( !mytable or !mytable.OnDieFunctions ) then return end

	mytable.OnDieFunctions[ name ] = nil

end

--[[---------------------------------------------------------
	Simple mechanism for calling the die functions.
-----------------------------------------------------------]]
local function DoDieFunction( ent )

	if ( !ent or !ent.OnDieFunctions ) then return end

	for name, data in pairs( ent.OnDieFunctions ) do

		-- Functions aren't saved - so this could be nil if we loaded a game.
		if ( data && isfunction( data.Function ) ) then

			ProtectedCall( data.Function, ent, unpack( data.Args or {} ) )

		end

	end

end

hook.Add( "EntityRemoved", "DoDieFunction", DoDieFunction )

function meta:PhysWake()

	local phys = self:GetPhysicsObject()
	if ( !IsValid( phys ) ) then return end

	phys:Wake()

end

-- This makes these a bit faster
function meta:GetColor()

	return Color( self:GetColor4Part() )

end

function meta:SetColor( col )

	-- Усиленная защита от неверных типов данных. Если передано число или nil, возвращаем стандартный цвет.
	if ( !istable( col ) and !IsColor( col ) ) then
		return self:SetColor4Part( 255, 255, 255, 255 )
	end

	-- Безопасное присвоение с дефолтными значениями 255 на случай неполной таблицы
	self:SetColor4Part(
		tonumber( col.r ) or 255,
		tonumber( col.g ) or 255,
		tonumber( col.b ) or 255,
		tonumber( col.a ) or 255
	)

end

function meta:GetChildBones( bone )

	local bonecount = self:GetBoneCount()
	
	-- Превентивная защита от ошибки "attempt to compare number with nil" при отсутствии аргумента bone
	if ( !isnumber( bone ) or !bonecount or bonecount <= 0 or bonecount < bone or bone < 0 ) then
		return {}
	end

	local bones = {}

	for k = 0, bonecount - 1 do
		if ( self:GetBoneParent( k ) != bone ) then continue end
		table.insert( bones, k )
	end

	return bones

end

-- Защищенный глобальный обработчик DTVar прокси (строка 215 в оригинальном стектрейсе)
function DTVar_ReceiveProxyGL( ent, name, id, val )
	if ( !ent ) then return end

	local callProxies = ent.CallDTVarProxies
	if ( isfunction( callProxies ) ) then
		callProxies( ent, name, id, val )
	end
end

function meta:InstallDataTable()

	self.dt = {}
	local typetable = {}
	local datatable = {}
	local keytable = {}
	local dtmeta = {}
	local editing = {}
	local activeProxies = {} -- Защита от бесконечной рекурсии (Stack Overflow) при вызове прокси

	dtmeta.__index = function ( ent, key )

		local dt = datatable[ key ]
		if ( dt == nil ) then return end

		return dt.GetFunc( self, dt.index, key )

	end

	dtmeta.__newindex = function( ent, key, value )

		local dt = datatable[ key ]
		if ( dt == nil ) then return end

		dt.SetFunc( self, dt.index, value )

	end

	local function FindUnusedIndex( typename )

		local tbl = typetable[ typename ]
		if ( !tbl ) then return 0 end

		for i = 0, 31 do
			if ( !tbl[ i ] ) then return i end
		end

		return nil

	end

	self.IsDTVarSlotUsed = function( ent, typename, index )

		local tbl = typetable[ typename ]
		if ( !tbl or !tbl[ index ] ) then return false end
		return true

	end

	self.DTVar = function( ent, typename, index, name )

		if ( !isstring( typename ) ) then return end

		if ( isstring( index ) && !name ) then
			name = index
			index = FindUnusedIndex( typename )
		elseif ( !index && isstring( name ) ) then
			index = FindUnusedIndex( typename )
		end

		if ( !isnumber( index ) or index < 0 or index > 31 ) then
			MsgN( "Couldn't addvar ", tostring( name ), " - no free DTVar slots left for type ", tostring( typename ), " (or invalid index)!" )
			return nil
		end

		local SetFunc = ent[ "SetDT" .. typename ]
		local GetFunc = ent[ "GetDT" .. typename ]

		if ( !isfunction( SetFunc ) or !isfunction( GetFunc ) ) then
			MsgN( "Couldn't addvar ", tostring( name ), " - type ", tostring( typename ), " is invalid!" )
			return nil
		end

		local data = {
			index = index,
			name = name,
			SetFunc = SetFunc,
			GetFunc = GetFunc,
			typename = typename,
			Notify = {}
		}

		typetable[ typename ] = typetable[ typename ] or {}
		typetable[ typename ][ index ] = data
		datatable[ name ] = data

		return data

	end

	--
	-- Access to the editing table
	--
	self.GetEditingData = function()
		return editing
	end

	--
	-- Adds an editable variable.
	--
	self.SetupEditing = function( ent, name, keyname, data )

		if ( !istable( data ) or !isstring( keyname ) ) then return end

		if ( !data.title ) then data.title = name end

		editing[ keyname ] = data

	end

	self.SetupKeyValue = function( ent, keyname, kvtype, setfunc, getfunc, other_data )

		if ( !isstring( keyname ) ) then return end

		keyname = keyname:lower()

		keytable[ keyname ] = {
			KeyName		= keyname,
			Set			= setfunc,
			Get			= getfunc,
			Type		= kvtype
		}

		if ( istable( other_data ) ) then

			table.Merge( keytable[ keyname ], other_data )

		end

	end

	-- Изолированный вызов прокси (исправление ошибок на строках 341 и 350)
	local CallProxies = function( ent, tbl, name, oldval, newval )

		if ( !istable( tbl ) or #tbl == 0 ) then return end
		if ( activeProxies[ name ] ) then return end -- Предотвращение бесконечной рекурсии

		activeProxies[ name ] = true

		for i = 1, #tbl do
			local fn = tbl[ i ]
			if ( isfunction( fn ) ) then
				xpcall( fn, ErrorNoHaltWithStack, ent, name, oldval, newval )
			end
		end

		activeProxies[ name ] = nil

	end

	self.CallDTVarProxies = function( ent, typename, index, newVal )

		local tbl = typetable[ typename ]
		local t = tbl and tbl[ index ] or nil

		if ( t and t.Notify and #t.Notify > 0 ) then
			local ok, oldVal = xpcall( t.GetFunc, ErrorNoHaltWithStack, ent, index )
			if ( ok ) then
				CallProxies( ent, t.Notify, t.name, oldVal, newVal )
			end
		end

	end

	self.NetworkVar = function( ent, typename, index, name, other_data )

		if ( isstring( index ) && ( istable( name ) or !name ) ) then
			other_data = name
			name = index
			index = FindUnusedIndex( typename )
		elseif ( !index && isstring( name ) ) then
			index = FindUnusedIndex( typename )
		end

		if ( !isstring( name ) ) then return end

		local t = ent.DTVar( ent, typename, index, name )

		-- Защита от падения, если закончились 32 слота DTVar или указан неверный тип
		if ( !t ) then
			local fallbackVal = nil
			ent[ "Set" .. name ] = function( selfent, value ) fallbackVal = value end
			ent[ "Get" .. name ] = function( selfent ) return fallbackVal end
			return
		end

		-- Some addons call these on the entity table, and that used to work, so we keep that
		ent[ "Set" .. name ] = function( selfent, value )
			local target = IsValid( selfent ) and selfent or ent
			if ( t.Notify and #t.Notify > 0 ) then
				local ok, oldVal = xpcall( t.GetFunc, ErrorNoHaltWithStack, target, t.index )
				if ( ok ) then
					CallProxies( target, t.Notify, name, oldVal, value )
				end
			end
			t.SetFunc( target, t.index, value )
		end

		ent[ "Get" .. name ] = function( selfent )
			local target = IsValid( selfent ) and selfent or ent
			return t.GetFunc( target, t.index )
		end

		if ( !istable( other_data ) ) then return end

		-- This KeyName stuff is absolutely unnecessary, there's absolutely no reason for it to exist
		-- But we cannot remove it now because dupes will break. It should've used the "name" variable
		if ( other_data.KeyName ) then
			ent:SetupKeyValue( other_data.KeyName, typename, ent[ "Set" .. name ], ent[ "Get" .. name ], other_data )
			ent:SetupEditing( name, other_data.KeyName, other_data.Edit )
		end

	end

	--
	-- Add a function that gets called when the variable changes
	-- Note: this doesn't work on the client yet - which drastically reduces its usefulness.
	--
	self.NetworkVarNotify = function( ent, name, func )

		if ( !isstring( name ) or !isfunction( func ) ) then return end

		if ( !datatable[ name ] ) then
			ErrorNoHaltWithStack( "calling NetworkVarNotify on missing network var " .. tostring( name ) )
			return
		end

		table.insert( datatable[ name ].Notify, func )

	end

	--
	-- Create an accessor of an element. This is mainly so you can use spare
	-- network vars (vectors, angles) to network single floats.
	--
	self.NetworkVarElement = function( ent, typename, index, element, name, other_data )

		if ( isstring( index ) && isstring( element ) ) then
			other_data = name
			name = element
			element = index
			index = FindUnusedIndex( typename )
		elseif ( !index && isstring( name ) ) then
			index = FindUnusedIndex( typename )
		end

		if ( !isstring( name ) ) then return end

		local t = ent.DTVar( ent, typename, index, name )
		if ( !t ) then
			local fallbackVal = 0
			ent[ "Set" .. name ] = function( selfent, value ) fallbackVal = value end
			ent[ "Get" .. name ] = function( selfent ) return fallbackVal end
			return
		end

		t.element = element

		ent[ "Set" .. name ] = function( selfent, value )
			local target = IsValid( selfent ) and selfent or ent
			local old = t.GetFunc( target, t.index )
			if ( old != nil ) then
				old[ element ] = value
				t.SetFunc( target, t.index, old )
			end
		end

		ent[ "Get" .. name ] = function( selfent )
			local target = IsValid( selfent ) and selfent or ent
			local val = t.GetFunc( target, t.index )
			if ( val != nil ) then
				return val[ element ]
			end
			return nil
		end

		if ( !istable( other_data ) ) then return end

		-- This KeyName stuff is absolutely unnecessary, there's absolutely no reason for it to exist
		-- But we cannot remove it now because dupes will break. It should've used the "name" variable
		if ( other_data.KeyName ) then
			ent:SetupKeyValue( other_data.KeyName, "float", ent[ "Set" .. name ], ent[ "Get" .. name ], other_data )
			ent:SetupEditing( name, other_data.KeyName, other_data.Edit )
		end

	end

	self.SetNetworkKeyValue = function( ent, key, value )

		if ( !isstring( key ) ) then return end

		key = key:lower()

		local k = keytable[ key ]
		if ( !k or !isfunction( k.Set ) ) then return end

		local v = util.StringToType( tostring( value ), k.Type )
		if ( v == nil ) then return end

		k.Set( ent, v )
		return true

	end

	self.SetNetworkVarsFromMapInput = function( ent, name, data )

		if ( !isstring( name ) ) then return end

		name = name:lower()
		if ( !string.StartsWith( name, "set" ) ) then return end

		name = string.sub( name, 4 )
		if ( name == "" ) then return end

		-- Only allow setting variables that were marked as editable!
		local k = keytable[ name ]
		if ( !k || !istable( k.Edit ) || !isfunction( k.Set ) ) then return end

		local v = util.StringToType( tostring( data ), k.Type )
		if ( v == nil ) then return end

		-- Special case for colors. FGD (maps) use color255 format, while colors in this system use unit vectors.
		if ( k.Edit.type == "VectorColor" && isvector( v ) ) then
			v = v / 255
		end

		k.Set( ent, v )
		return true

	end

	self.GetNetworkKeyValue = function( ent, key )

		if ( !isstring( key ) ) then return end

		key = key:lower()

		local k = keytable[ key ]
		if ( !k or !isfunction( k.Get ) ) then return end

		return k.Get( ent )

	end

	--
	-- Called by the duplicator system to get the network vars
	--
	self.GetNetworkVars = function( ent )

		local dt = {}

		for k, v in pairs( datatable ) do

			-- Don't try to save entities (yet?)
			if ( v.typename == "Entity" ) then continue end

			if ( v.element ) then
				local val = v.GetFunc( ent, v.index )
				if ( val != nil ) then
					dt[ k ] = val[ v.element ]
				end
			else
				dt[ k ] = v.GetFunc( ent, v.index )
			end

		end

		--
		-- If there's nothing in our table - then return nil.
		--
		if ( table.IsEmpty( dt ) ) then return nil end

		return dt

	end

	--
	-- Called by the duplicator system to restore from network vars
	--
	self.RestoreNetworkVars = function( ent, tab )

		if ( !istable( tab ) ) then return end

		-- Loop this entities data table
		for k, v in pairs( datatable ) do

			-- If it contains this entry
			if ( tab[ k ] == nil ) then continue end

			-- Support old saves/dupes with incorrectly saved data
			if ( v.element && ( isangle( tab[ k ] ) or isvector( tab[ k ] ) ) ) then
				tab[ k ] = tab[ k ][ v.element ]
			end

			-- Set it.
			if ( isfunction( ent[ "Set" .. k ] ) ) then
				xpcall( ent[ "Set" .. k ], ErrorNoHaltWithStack, ent, tab[ k ] )
			elseif ( isfunction( v.SetFunc ) ) then
				xpcall( v.SetFunc, ErrorNoHaltWithStack, ent, v.index, tab[ k ] )
			end

		end

	end

	setmetatable( self.dt, dtmeta )

	--
	-- In sandbox the client can edit certain values on certain entities
	-- we implement this here incase any other gamemodes want to use it
	-- although it is of course deactivated by default.
	--

	--
	-- This function takes a keyname and a value - both strings.
	--
	--
	-- Called serverside it will set the value.
	--
	self.EditValue = function( ent, variable, value )

		if ( !isstring( variable ) ) then return end
		if ( !isstring( value ) ) then return end

		--
		-- It can be called clientside to send a message to the server
		-- to request a change of value.
		--
		if ( CLIENT ) then

			net.Start( "editvariable" )
				net.WriteEntity( ent )
				net.WriteString( variable )
				net.WriteString( value )
			net.SendToServer()

		end

		--
		-- Called serverside it simply changes the value
		--
		if ( SERVER ) then

			ent:SetNetworkKeyValue( variable, value )

		end

	end

end

if ( SERVER ) then

	util.AddNetworkString( "editvariable" )

	net.Receive( "editvariable", function( len, client )

		-- Проверка валидности клиента во избежание падений при дисконнекте
		if ( !IsValid( client ) ) then return end

		-- ЗАЩИТА ОТ ПЕРЕПОЛНЕНИЯ ПАМЯТИ ДО ЧТЕНИЯ ДАННЫХ:
		-- Отсекаем аномально большие пакеты (больше ~4.5 КБ / 36864 бит) до вызова net.ReadString()
		if ( len > 36864 ) then return end

		-- ЗАЩИТА ОТ СПАМА И DDoS (Leaky Bucket Rate Limiter с киком)
		client.m_EditVarSpamCount = client.m_EditVarSpamCount or 0

		local curTime = CurTime()
		if ( ( client.m_NextEditVariableTime or 0 ) > curTime ) then
			client.m_EditVarSpamCount = client.m_EditVarSpamCount + 1
			
			-- Если спам-счетчик переполнился (идет жесткий флуд пакетами)
			if ( client.m_EditVarSpamCount > 20 ) then
				client:Kick( "Network Spam Detected (editvariable)" )
			end
			return
		end

		-- Плавное списание очков спама (прощение редких случайных скачков)
		client.m_EditVarSpamCount = math.max( 0, client.m_EditVarSpamCount - 2 )
		-- Установка кулдауна (ограничение до 10 легитимных пакетов в секунду)
		client.m_NextEditVariableTime = curTime + 0.1

		local ent = net.ReadEntity()

		if ( !IsValid( ent ) ) then return end
		if ( !isfunction( ent.GetEditingData ) ) then return end
		if ( ent.AdminOnly && !( client:IsAdmin() or game.SinglePlayer() ) ) then return end

		local key = net.ReadString()
		
		-- Защита от переполнения памяти: ограничение длины ключа
		if ( !isstring( key ) or key == "" or #key > 128 ) then return end

		local editingData = ent:GetEditingData()
		if ( !istable( editingData ) ) then return end

		-- Is this key in our edit table?
		local editor = editingData[ key ]
		if ( !istable( editor ) ) then return end

		local val = net.ReadString()
		
		-- Защита от переполнения памяти: ограничение длины значения
		if ( !isstring( val ) or #val > 4096 ) then return end

		hook.Run( "VariableEdited", ent, client, key, val, editor )

	end )

	function meta:GetUnFreezable()
		return self.m_bUnFreezable or false
	end

	function meta:SetUnFreezable( bFreeze )
		self.m_bUnFreezable = tobool( bFreeze ) or false
	end

end

--
-- Networked var proxies
--
function meta:SetNetworked2VarProxy( name, func )

	if ( !isstring( name ) ) then return end

	if ( !self.NWVarProxies ) then
		self.NWVarProxies = {}
	end

	self.NWVarProxies[ name ] = isfunction( func ) and func or nil

end

function meta:GetNetworked2VarProxy( name )

	if ( self.NWVarProxies and isstring( name ) ) then
		local func = self.NWVarProxies[ name ]
		if ( isfunction( func ) ) then
			return func
		end
	end

	return nil

end

meta.SetNW2VarProxy = meta.SetNetworked2VarProxy
meta.GetNW2VarProxy = meta.GetNetworked2VarProxy

hook.Add( "EntityNetworkedVarChanged", "NetworkedVars", function( ent, name, oldValue, newValue )

	if ( !ent or !ent.NWVarProxies ) then return end

	local func = ent.NWVarProxies[ name ]
	if ( isfunction( func ) ) then
		xpcall( func, ErrorNoHaltWithStack, ent, name, oldValue, newValue )
	end

end )

--
-- Vehicle Extensions
--
local vehicle = FindMetaTable( "Vehicle" )

if ( vehicle ) then

	--
	-- We steal some DT slots by default for vehicles
	-- to control the third person view. You should use
	-- these functions if you want to play with them because
	-- they might eventually be moved into the engine - so manually
	-- editing the DT values will stop working.
	--
	function vehicle:SetVehicleClass( s )

		self:SetDTString( 3, tostring( s or "" ) )

	end

	function vehicle:GetVehicleClass()

		return self:GetDTString( 3 )

	end

	function vehicle:SetThirdPersonMode( b )

		self:SetDTBool( 3, tobool( b ) )

	end

	function vehicle:GetThirdPersonMode()

		return self:GetDTBool( 3 )

	end

	function vehicle:SetCameraDistance( dist )

		self:SetDTFloat( 3, tonumber( dist ) or 0 )

	end

	function vehicle:GetCameraDistance()

		return self:GetDTFloat( 3 )

	end

end
