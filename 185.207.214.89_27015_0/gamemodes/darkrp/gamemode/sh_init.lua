-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/sh_init.lua
rp 		= rp or {}
rp.cfg 	= rp.cfg or {}
rp.inv 	= rp.inv or {Data = {}, Wl = {}}

PLAYER	= FindMetaTable 'Player'
ENTITY	= FindMetaTable 'Entity'
VECTOR	= FindMetaTable 'Vector'

if (SERVER) then
	require 'mysql'
else

	require 'cvar'
end

require 'nw'
require 'pon'
require 'term'
require 'cmd'
require 'chat'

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
local loadmsg = {

[[supported by sanitars]],


}

GM.Name 	= 'DarkRP'
plib.IncludeSH(GM.FolderName .. '/gamemode/cfg/info.lua')
plib.IncludeSV 'darkrp/gamemode/db.lua'

plib.IncludeSH 'darkrp/gamemode/cfg/cfg.lua'
plib.IncludeSH 'darkrp/gamemode/cfg/colors.lua'
plib.IncludeCL 'darkrp/gamemode/cfg/renderoffsets.lua'

--  rp.include_dir 'darkrp/gamemode/main'
rp.include_dir 'darkrp/gamemode/util'
rp.include_dir('darkrp/gamemode/core', false)
rp.include_dir 'darkrp/gamemode/core/sandbox'
rp.include_dir('darkrp/gamemode/core/chat', false)
rp.include_dir 'darkrp/gamemode/core/player'
rp.include_dir 'darkrp/gamemode/core/ui'
rp.include_dir 'darkrp/gamemode/core/karma'
rp.include_dir 'darkrp/gamemode/core/cop_stats'
rp.include_dir 'darkrp/gamemode/core/cosmetics'
rp.include_dir('darkrp/gamemode/core/prop_protect', false)
rp.include_dir('darkrp/gamemode/core/makethings', false)
rp.include_dir('darkrp/gamemode/core/commands', false)
rp.include_dir('darkrp/gamemode/core/smallscripts', false)
rp.include_dir('darkrp/gamemode/core/hud', true)
rp.include_dir('darkrp/gamemode/core/orgs', false)
rp.include_dir 'darkrp/gamemode/core/teammode'
--rp.include_dir 'darkrp/gamemode/core/mayor'

rp.include_dir 'darkrp/gamemode/core/achievements'
--rp.include_dir 'darkrp/gamemode/core/bonuses'

plib.IncludeSH 'darkrp/gamemode/cfg/jobs.lua'
plib.IncludeSH 'darkrp/gamemode/cfg/job_rules.lua'
plib.IncludeSH('darkrp/gamemode/cfg/doors/'.. game.GetMap() .. '.lua') 
plib.IncludeSH 'darkrp/gamemode/cfg/entities.lua'

rp.include_dir('darkrp/gamemode/core/doors', false)
plib.IncludeSH 'darkrp/gamemode/cfg/skills.lua' -- это скиллы, aaaaa me топ
plib.IncludeSH 'darkrp/gamemode/cfg/cosmetics.lua'
plib.IncludeSH 'darkrp/gamemode/cfg/terms.lua' 
plib.IncludeSV 'darkrp/gamemode/cfg/limits.lua' 
plib.IncludeSH 'darkrp/gamemode/cfg/achievements.lua'
--plib.IncludeSH('darkrp/gamemode/cfg/skins.lua')
--plib.IncludeSH 'darkrp/gamemode/cfg/bonuses.lua'  

for _, v in ipairs(loadmsg) do

		MsgC(rp.col.Green, v .. '\n')
end

