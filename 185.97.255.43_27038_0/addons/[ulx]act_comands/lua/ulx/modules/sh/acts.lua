-- oink.industries
-- lua source: addons/[ulx]act_comands/lua/ulx/modules/sh/acts.lua
-- Created By joe.aldred ( http://steamcommunity.com/id/joealdred/ ) --
local CATEGORY_NAME = "Acts"

function ulx.actagree( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act agree") ]])
	
end
local actagree = ulx.command( CATEGORY_NAME, "ulx actagree", ulx.actagree, "!agree" )
actagree:defaultAccess( ULib.ACCESS_ALL )
actagree:help( "Perform the 'Agree' act command." )

function ulx.forceactagree( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act agree") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Agree' act command.", affected_plys )
end
local forceactagree = ulx.command( CATEGORY_NAME, "ulx forceactagree", ulx.forceactagree, "!fagree" )
forceactagree:addParam{ type=ULib.cmds.PlayersArg }
forceactagree:defaultAccess( ULib.ACCESS_ADMIN )
forceactagree:help( "Force a user to perform the 'Agree' act command." )

function ulx.actbecon( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act becon") ]])
	
end
local actbecon = ulx.command( CATEGORY_NAME, "ulx actbecon", ulx.actbecon, "!becon" )
actbecon:defaultAccess( ULib.ACCESS_ALL )
actbecon:help( "Perform the 'Becon' act command." )

function ulx.forceactbecon( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act becon") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Becon' act command.", affected_plys )
	
end
local forceactbecon = ulx.command( CATEGORY_NAME, "ulx forceactbecon", ulx.forceactbecon, "!fbecon" )
forceactbecon:addParam{ type=ULib.cmds.PlayersArg }
forceactbecon:defaultAccess( ULib.ACCESS_ADMIN )
forceactbecon:help( "Force a user to perform the 'Becon' act command." )

function ulx.actbow( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act bow") ]])
	
end
local actbow = ulx.command( CATEGORY_NAME, "ulx actbow", ulx.actbow, "!bow" )
actbow:defaultAccess( ULib.ACCESS_ALL )
actbow:help( "Perform the 'Bow' act command." )

function ulx.forceactbow( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act bow") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Bow' act command.", affected_plys )
	
end
local forceactbow = ulx.command( CATEGORY_NAME, "ulx forceactbow", ulx.forceactbow, "!fbow" )
forceactbow:addParam{ type=ULib.cmds.PlayersArg }
forceactbow:defaultAccess( ULib.ACCESS_ADMIN )
forceactbow:help( "Force a user to perform the 'Bow' act command." )

function ulx.actcheer( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act cheer") ]])
	
end
local actcheer = ulx.command( CATEGORY_NAME, "ulx actcheer", ulx.actcheer, "!cheer" )
actcheer:defaultAccess( ULib.ACCESS_ALL )
actcheer:help( "Perform the 'Cheer' act command." )

function ulx.forceactcheer( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act cheer") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Cheer' act command.", affected_plys )
	
end
local forceactcheer = ulx.command( CATEGORY_NAME, "ulx forceactcheer", ulx.forceactcheer, "!fcheer" )
forceactcheer:addParam{ type=ULib.cmds.PlayersArg }
forceactcheer:defaultAccess( ULib.ACCESS_ADMIN )
forceactcheer:help( "Force a user to perform the 'Cheer' act command." )

function ulx.actdance( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act dance") ]])
	
end
local actdance = ulx.command( CATEGORY_NAME, "ulx actdance", ulx.actdance, "!dance" )
actdance:defaultAccess( ULib.ACCESS_ALL )
actdance:help( "Perform the 'Dance' act command." )

function ulx.forceactdance( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act dance") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Dance' act command.", affected_plys )
	
end
local forceactdance = ulx.command( CATEGORY_NAME, "ulx forceactdance", ulx.forceactdance, "!fdance" )
forceactdance:addParam{ type=ULib.cmds.PlayersArg }
forceactdance:defaultAccess( ULib.ACCESS_ADMIN )
forceactdance:help( "Force a user to perform the 'Dance' act command." )

function ulx.actdisagree( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act disagree") ]])
	
end
local actdisagree = ulx.command( CATEGORY_NAME, "ulx actdisagree", ulx.actdisagree, "!disagree" )
actdisagree:defaultAccess( ULib.ACCESS_ALL )
actdisagree:help( "Perform the 'Disagree' act command." )

function ulx.forceactdisagree( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act disagree") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Disagree' act command.", affected_plys )
	
end
local forceactdisagree = ulx.command( CATEGORY_NAME, "ulx forceactdisagree", ulx.forceactdisagree, "!fdisagree" )
forceactdisagree:addParam{ type=ULib.cmds.PlayersArg }
forceactdisagree:defaultAccess( ULib.ACCESS_ADMIN )
forceactdisagree:help( "Force a user to perform the 'Disagree' act command." )

function ulx.actforward( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act forward") ]])
	
end
local actforward = ulx.command( CATEGORY_NAME, "ulx actforward", ulx.actforward, "!forward" )
actforward:defaultAccess( ULib.ACCESS_ALL )
actforward:help( "Perform the 'Forward' act command." )

function ulx.forceactforward( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act forward") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Forward' act command.", affected_plys )
	
end
local forceactforward = ulx.command( CATEGORY_NAME, "ulx forceactforward", ulx.forceactforward, "!fforward" )
forceactforward:addParam{ type=ULib.cmds.PlayersArg }
forceactforward:defaultAccess( ULib.ACCESS_ADMIN )
forceactforward:help( "Force a user to perform the 'Forward' act command." )

function ulx.actgroup( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act group") ]])
	
end
local actgroup = ulx.command( CATEGORY_NAME, "ulx actgroup", ulx.actgroup, "!group" )
actgroup:defaultAccess( ULib.ACCESS_ALL )
actgroup:help( "Perform the 'Group' act command." )

function ulx.forceactgroup( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act group") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Group' act command.", affected_plys )
	
end
local forceactgroup = ulx.command( CATEGORY_NAME, "ulx forceactgroup", ulx.forceactgroup, "!fgroup" )
forceactgroup:addParam{ type=ULib.cmds.PlayersArg }
forceactgroup:defaultAccess( ULib.ACCESS_ADMIN )
forceactgroup:help( "Force a user to perform the 'Group' act command." )

function ulx.acthalt( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act halt") ]])
	
end
local acthalt = ulx.command( CATEGORY_NAME, "ulx acthalt", ulx.acthalt, "!halt" )
acthalt:defaultAccess( ULib.ACCESS_ALL )
acthalt:help( "Perform the 'Halt' act command." )

function ulx.forceacthalt( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act halt") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Halt' act command.", affected_plys )
	
end
local forceacthalt = ulx.command( CATEGORY_NAME, "ulx forceacthalt", ulx.forceacthalt, "!fhalt" )
forceacthalt:addParam{ type=ULib.cmds.PlayersArg }
forceacthalt:defaultAccess( ULib.ACCESS_ADMIN )
forceacthalt:help( "Force a user to perform the 'Halt' act command." )

function ulx.actlaugh( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act laugh") ]])
	
end
local actlaugh = ulx.command( CATEGORY_NAME, "ulx actlaugh", ulx.actlaugh, "!laugh" )
actlaugh:defaultAccess( ULib.ACCESS_ALL )
actlaugh:help( "Perform the 'Laugh' act command." )

function ulx.forceactlaugh( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act laugh") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Laugh' act command.", affected_plys )
	
end
local forceactlaugh = ulx.command( CATEGORY_NAME, "ulx forceactlaugh", ulx.forceactlaugh, "!flaugh" )
forceactlaugh:addParam{ type=ULib.cmds.PlayersArg }
forceactlaugh:defaultAccess( ULib.ACCESS_ADMIN )
forceactlaugh:help( "Force a user to perform the 'Laugh' act command." )

function ulx.actmuscle( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act muscle") ]])
	
end
local actmuscle = ulx.command( CATEGORY_NAME, "ulx actmuscle", ulx.actmuscle, "!muscle" )
actmuscle:defaultAccess( ULib.ACCESS_ALL )
actmuscle:help( "Perform the 'Muscle' act command." )

function ulx.forceactmuscle( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act muscle") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Muscle' act command.", affected_plys )
	
end
local forceactmuscle = ulx.command( CATEGORY_NAME, "ulx forceactmuscle", ulx.forceactmuscle, "!fmuscle" )
forceactmuscle:addParam{ type=ULib.cmds.PlayersArg }
forceactmuscle:defaultAccess( ULib.ACCESS_ADMIN )
forceactmuscle:help( "Force a user to perform the 'Muscle' act command." )

function ulx.actpers( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act pers") ]])
	
end
local actpers = ulx.command( CATEGORY_NAME, "ulx actpers", ulx.actpers, "!pers" )
actpers:defaultAccess( ULib.ACCESS_ALL )
actpers:help( "Perform the 'Pers' act command." )

function ulx.forceactpers( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act pers") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Pers' act command.", affected_plys )
	
end
local forceactpers = ulx.command( CATEGORY_NAME, "ulx forceactpers", ulx.forceactpers, "!fpers" )
forceactpers:addParam{ type=ULib.cmds.PlayersArg }
forceactpers:defaultAccess( ULib.ACCESS_ADMIN )
forceactpers:help( "Force a user to perform the 'Pers' act command." )

function ulx.actrobot( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act robot") ]])
	
end
local actrobot = ulx.command( CATEGORY_NAME, "ulx actrobot", ulx.actrobot, "!robot" )
actrobot:defaultAccess( ULib.ACCESS_ALL )
actrobot:help( "Perform the 'Robot' act command." )

function ulx.forceactrobot( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act robot") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Robot' act command.", affected_plys )
	
end
local forceactrobot = ulx.command( CATEGORY_NAME, "ulx forceactrobot", ulx.forceactrobot, "!frobot" )
forceactrobot:addParam{ type=ULib.cmds.PlayersArg }
forceactrobot:defaultAccess( ULib.ACCESS_ADMIN )
forceactrobot:help( "Force a user to perform the 'Robot' act command." )

function ulx.actsalute( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act salute") ]])
	
end
local actsalute = ulx.command( CATEGORY_NAME, "ulx actsalute", ulx.actsalute, "!salute" )
actsalute:defaultAccess( ULib.ACCESS_ALL )
actsalute:help( "Perform the 'Salute' act command." )

function ulx.forceactsalute( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act salute") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Salute' act command.", affected_plys )
	
end
local forceactsalute = ulx.command( CATEGORY_NAME, "ulx forceactsalute", ulx.forceactsalute, "!fsalute" )
forceactsalute:addParam{ type=ULib.cmds.PlayersArg }
forceactsalute:defaultAccess( ULib.ACCESS_ADMIN )
forceactsalute:help( "Force a user to perform the 'Salute' act command." )

function ulx.actwave( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act wave") ]])
	
end
local actwave = ulx.command( CATEGORY_NAME, "ulx actwave", ulx.actwave, "!wave" )
actwave:defaultAccess( ULib.ACCESS_ALL )
actwave:help( "Perform the 'Wave' act command." )

function ulx.forceactwave( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act wave") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Wave' act command.", affected_plys )
	
end
local forceactwave = ulx.command( CATEGORY_NAME, "ulx forceactwave", ulx.forceactwave, "!fwave" )
forceactwave:addParam{ type=ULib.cmds.PlayersArg }
forceactwave:defaultAccess( ULib.ACCESS_ADMIN )
forceactwave:help( "Force a user to perform the 'Wave' act command." )

function ulx.actzombie( calling_ply )

	calling_ply:SendLua([[ LocalPlayer():ConCommand("act zombie") ]])
	
end
local actzombie = ulx.command( CATEGORY_NAME, "ulx actzombie", ulx.actzombie, "!zombie" )
actzombie:defaultAccess( ULib.ACCESS_ALL )
actzombie:help( "Perform the 'Zombie' act command." )

function ulx.forceactzombie( calling_ply, target_plys )
	local affected_plys = {}

	for i=1, #target_plys do
		local v = target_plys[ i ]

		if ulx.getExclusive( v, calling_ply ) then
			ULib.tsayError( calling_ply, ulx.getExclusive( v, calling_ply ), true )
		else
			v:SendLua([[ LocalPlayer():ConCommand("act zombie") ]])
			table.insert( affected_plys, v )
		end
	end

	ulx.fancyLogAdmin( calling_ply, "#A forced #T to perform the 'Zombie' act command.", affected_plys )
	
end
local forceactzombie = ulx.command( CATEGORY_NAME, "ulx forceactzombie", ulx.forceactzombie, "!fzombie" )
forceactzombie:addParam{ type=ULib.cmds.PlayersArg }
forceactzombie:defaultAccess( ULib.ACCESS_ADMIN )
forceactzombie:help( "Force a user to perform the 'Zombie' act command." )
