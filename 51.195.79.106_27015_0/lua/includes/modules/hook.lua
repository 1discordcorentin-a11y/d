-- oink.industries
-- lua source: lua/includes/modules/hook.lua
local gmod = gmod
local pairs = pairs
local ipairs = ipairs
local isfunction = isfunction
local isstring = isstring
local isnumber = isnumber
local isbool = isbool
local IsValid = IsValid
local type = type
local ErrorNoHaltWithStack = ErrorNoHaltWithStack
local tostring = tostring

Prof = Prof or {}
local Prof = Prof

module( "hook" )

local Hooks = {}

--[[---------------------------------------------------------
    Name: GetTable
    Desc: Returns a table of all hooks.
-----------------------------------------------------------]]
function GetTable()
	return Hooks
end

local transpose = {
	PlayerSay = {"PlayerSayCommand", "PlayerSay2"}
}


--[[---------------------------------------------------------
    Name: Add
    Args: string hookName, any identifier, function func
    Desc: Add a hook to listen to the specified event.
-----------------------------------------------------------]]
function Add( event_name, name, func )

	local new_names = transpose[event_name]
	if new_names then
		event_name = new_names[#new_names]
	end

	if ( Hooks[ event_name ] == nil ) then
		Hooks[ event_name ] = {}
	end

	Hooks[ event_name ][ name ] = func

end


--[[---------------------------------------------------------
    Name: Remove
    Args: string hookName, identifier
    Desc: Removes the hook with the given indentifier.
-----------------------------------------------------------]]
function Remove( event_name, name )

	local new_names = transpose[event_name]
	if new_names then
		event_name = new_names[#new_names]
	end

	if ( !Hooks[ event_name ] ) then return end

	Hooks[ event_name ][ name ] = nil

end


--[[---------------------------------------------------------
    Name: Run
    Args: string hookName, vararg args
    Desc: Calls hooks associated with the hook name.
-----------------------------------------------------------]]
local currentGM

function Run( name, ... )
	if ( !currentGM ) then
		currentGM = gmod.GetGamemode()
	end

	return Call( name, currentGM, ... )
end


--[[---------------------------------------------------------
    Name: Run
    Args: string hookName, table gamemodeTable, vararg args
    Desc: Calls hooks associated with the hook name.
-----------------------------------------------------------]]
local function Call_noprof( name, gm, ... )

	--
	-- Run hooks
	--
	local HookTable = Hooks[ name ]
	if ( HookTable != nil ) then

		local a, b, c, d, e, f

		for k, v in pairs( HookTable ) do

			if ( isstring( k ) ) then

				--
				-- If it's a string, it's cool
				--
				a, b, c, d, e, f = v( ... )

			else

				--
				-- If the key isn't a string - we assume it to be an entity
				-- Or panel, or something else that IsValid works on.
				--
				if ( IsValid( k ) ) then
					--
					-- If the object is valid - pass it as the first argument (self)
					--
					a, b, c, d, e, f = v( k, ... )
				else
					--
					-- If the object has become invalid - remove it
					--
					HookTable[ k ] = nil
				end
			end

			--
			-- Hook returned a value - it overrides the gamemode function
			--
			if ( a != nil ) then
				return a, b, c, d, e, f
			end

		end
	end

	--
	-- Call the gamemode function
	--
	if ( !gm ) then return end

	local GamemodeFunction = gm[ name ]
	if ( GamemodeFunction == nil ) then return end

	return GamemodeFunction( gm, ... )

end

local function Call_prof( name, gm, ... )

	--
	-- Run hooks
	--
	local HookTable = Hooks[ name ]
	if ( HookTable != nil ) then

		local a, b, c, d, e, f;

		for k, v in pairs( HookTable ) do

			if ( isstring( k ) ) then

				--
				-- If it's a string, it's cool
				--
				Prof.start()
				a, b, c, d, e, f = v( ... )
				Prof.finish( "Hook", name, k )

			else

				--
				-- If the key isn't a string - we assume it to be an entity
				-- Or panel, or something else that IsValid works on.
				--
				if ( IsValid( k ) ) then
					--
					-- If the object is valid - pass it as the first argument (self)
					--
					Prof.start()
					a, b, c, d, e, f = v( k, ... )
					Prof.finish( "Hook", name, tostring( k ) )
				else
					--
					-- If the object has become invalid - remove it
					--
					HookTable[ k ] = nil
				end
			end

			--
			-- Hook returned a value - it overrides the gamemode function
			--
			if ( a != nil ) then
				return a, b, c, d, e, f
			end

		end
	end

	--
	-- Call the gamemode function
	--
	if ( !gm ) then return end

	local GamemodeFunction = gm[ name ]
	if ( GamemodeFunction == nil ) then return end

	Prof.start()
	a, b, c, d, e, f = GamemodeFunction( gm, ... )
	Prof.finish( "Hook", name, "GAMEMODE" )

	return a, b, c, d, e, f

end

local Call_func = Call_noprof
function prof_enable()
	Call_func = Call_prof
end
function prof_disable()
	Call_func = Call_noprof
end

function Call( ... )
	return Call_func( ... )
end


for event_name, new_names in pairs(transpose) do
	if not Hooks[event_name] then
		Hooks[event_name] = {}
	end
	Hooks[event_name]["HookTranspose"] = function(...)
		for _, new_name in ipairs(new_names) do
			local a, b, c, d, e, f = Run(new_name, ...)
			if a ~= nil then
				return a, b, c, d, e, f
			end
		end
	end
end

