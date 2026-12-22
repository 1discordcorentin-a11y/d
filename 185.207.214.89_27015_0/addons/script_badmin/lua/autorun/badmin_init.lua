-- oink.industries
-- lua source: addons/script_badmin/lua/autorun/badmin_init.lua
require 'nw'
require 'pon'
require 'term'
require 'netstream'

if (CLIENT) then 
	require 'cvar' 
	require 'texture'
else
	require 'ptmysql'
	require 'hash'
end

-- UI
ui = ui or {}
plib.IncludeSH 'ui/colors.lua'
plib.IncludeCL 'ui/util.lua'
plib.IncludeCL 'ui/theme.lua'

local files, _ = file.Find('ui/controls/*.lua', 'LUA')
for k, v in ipairs(files) do
	plib.IncludeCL('ui/controls/' .. v)
end

-- Badmin
ba = ba or {}
PLAYER = FindMetaTable 'Player'

ba.include = function(f)
	if string.find(f, '_sv.lua') then
		plib.IncludeSV(f)
	elseif string.find(f, '_cl.lua') then
		plib.IncludeCL(f)
	else
		plib.IncludeSH(f)
	end
end
ba.include_dir = function(dir)
	local fol = 'ba/' .. dir .. '/'
	local files, folders = file.Find(fol .. '*', 'LUA')
	for _, f in ipairs(files) do
		ba.include(fol .. f)
	end
	for _, f in ipairs(folders) do
		ba.include_dir(dir .. '/' .. f)
	end
end

function ba.print(...)

	return MsgC(Color(0,255,0), '[bAdmin] ', Color(255,255,255), ... .. '\n')

end



plib.IncludeSH 'ba/core/core_init.lua'

hook.Call('bAdmin_Loaded', ba)

function cloak(e)
	e:SetNoDraw(true)
end
function uncloak(e)
	e:SetNoDraw(false)
end
function wpcloak(e)
	if IsValid(e:GetActiveWeapon()) then
		cloak(e:GetActiveWeapon())
	end
	for a,b in ipairs(ents.FindByClass("physgun_beam")) do
		if b:GetParent() == e then
			b:SetNoDraw(true)
		end
	end
end
function wpuncloak(e)
	if IsValid(e:GetActiveWeapon()) then
		uncloak(e:GetActiveWeapon())
	end
	for a,b in ipairs(ents.FindByClass("physgun_beam")) do
		if b:GetParent() == e then
			b:SetNoDraw(false)
		end
	end
end
function callCloak(ply, desiredNoClipState)
	if not ply:IsValid() then return end
	if ply:GetUserGroup() == "user" or ply:GetUserGroup() == "vip" or ply:GetUserGroup() == "dmoderator" or ply:GetUserGroup() == "dadmin" or ply:GetUserGroup() == "premadmin" or ply:GetUserGroup() == "owner" or ply:GetUserGroup() == "helper" then return end
	if !ply:GetBVar('adminmode') or !ply:Team() == TEAM_ADMIN then return end
	if ( desiredNoClipState ) then
		cloak(ply)			
		wpcloak(ply)
	else
		uncloak(ply)			
		wpuncloak(ply)
	end
end
hook.Add("PlayerNoClip", "isInNoClip", callCloak)

-- NOT WORKING ANYMORE
hook.Add("PlayerSwitchWeapon", "SwitchWeapon", function(ply)
local weapon = ply:GetActiveWeapon()
	 if(ply:GetNoDraw()) then
		if IsValid(weapon) then
			weapon:SetNoDraw(true)
			if weapon:GetClass() == "weapon_physgun" then
				for a,b in ipairs(ents.FindByClass("physgun_beam")) do
					if b:GetParent() == ply then
						b:SetNoDraw(true)
					end
				end
			end
		end
	end
end)
