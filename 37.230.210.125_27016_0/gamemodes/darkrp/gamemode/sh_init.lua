-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/sh_init.lua

GMRPToggle = false  





if CLIENT and GMRPToggle then 
	local port = GetConVarNumber( "hostport" )

	
else
	--pScoreboard.hostname = 'FastRP Русский DarkRP #1'
end 



rp 		= rp or {}
rp.cfg 	= rp.cfg or {}
rp.inv 	= rp.inv or {Data = {}, Wl = {}}

PLAYER	= FindMetaTable 'Player'
ENTITY	= FindMetaTable 'Entity'
VECTOR	= FindMetaTable 'Vector'

if (SERVER) then
	require 'mysql'
else
	require 'texture'
	texture.SetProxy 'https://gmod-api.superiorservers.co/api/textureproxy/?url=%s&width=%i&height=%i&format=%s'
	
	require 'cvar'
end


require 'pon'
require 'term'
require 'cmd'
require 'chat'
require 'pcolor'

rp.include = function(f)
	if string.find(f, '_sv.lua') then
		return plib.IncludeSV(f)
	elseif string.find(f, '_cl.lua') then
		return plib.IncludeCL(f)
	else
		return plib.IncludeSH(f)
	end
end
rp.include_dir = function(dir, recursive)
	local fol = dir .. '/'
	local files, folders = file.Find(fol .. '*', 'LUA')
	for _, f in ipairs(files) do
		rp.include(fol .. f)
	end
	if (recursive ~= false) then
		for _, f in ipairs(folders) do
			rp.include_dir(dir .. '/' .. f)
		end
	end
end

GM.Name 	= 'DarkRP'

plib.IncludeSV 'darkrp/gamemode/db.lua'

plib.IncludeSH 'darkrp/gamemode/cfg/cfg.lua'
plib.IncludeSH 'darkrp/gamemode/cfg/colors.lua'

plib.IncludeSH 'darkrp/gamemode/cfg/other.lua'
rp.include_dir 'darkrp/gamemode/util'

rp.include_dir('darkrp/gamemode/core', false)
rp.include_dir 'darkrp/gamemode/core/sandbox'


rp.include_dir 'darkrp/gamemode/core/clothes'
rp.include_dir 'darkrp/gamemode/core/business'
rp.include_dir 'darkrp/gamemode/core/helikopta'
rp.include_dir 'darkrp/gamemode/core/phone'
rp.include_dir 'darkrp/gamemode/core/air'
rp.include_dir 'darkrp/gamemode/core/protect'
rp.include_dir 'darkrp/gamemode/core/fpsfix'
rp.include_dir 'darkrp/gamemode/core/fadingdoor'


rp.include_dir('darkrp/gamemode/core/chat', false)
rp.include_dir 'darkrp/gamemode/core/player'
rp.include_dir 'darkrp/gamemode/core/credits'
rp.include_dir 'darkrp/gamemode/core/ui'
rp.include_dir 'darkrp/gamemode/core/cosmetics'
rp.include_dir('darkrp/gamemode/core/makethings', false)
rp.include_dir('darkrp/gamemode/core/commands', false)
rp.include_dir('darkrp/gamemode/core/smallscripts', false)
rp.include_dir('darkrp/gamemode/core/hud', false)
rp.include_dir('darkrp/gamemode/core/events', false)
rp.include_dir 'darkrp/gamemode/core/inventory'

plib.IncludeSH 'darkrp/gamemode/cfg/jobs.lua'
plib.IncludeSH('darkrp/gamemode/cfg/doors/'.. game.GetMap() .. '.lua')
plib.IncludeSH 'darkrp/gamemode/cfg/entities.lua'

rp.include_dir('darkrp/gamemode/core/prop_protect', false)
rp.include_dir('darkrp/gamemode/core/doors', false)
rp.include_dir ('darkrp/gamemode/core/orgs', false)
rp.include_dir ('darkrp/gamemode/core/organizations', false)
if SERVER then rp.FastOrg.startConfigured() end



plib.IncludeSH 'darkrp/gamemode/cfg/cosmetics.lua'
plib.IncludeSH 'darkrp/gamemode/cfg/upgrades.lua'
plib.IncludeSH 'darkrp/gamemode/cfg/terms.lua'
plib.IncludeSV 'darkrp/gamemode/cfg/limits.lua'
plib.IncludeSV 'darkrp/gamemode/cfg/events.lua'

-- WebSocket с веб-админкой (консоль, действия, живые настройки) — после cfg/limits.lua
rp.include_dir 'darkrp/gamemode/core/webws'


