-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/util/questions/questions_sh.lua

rp.question = rp.question || {Queue={}}
function rp.question.Exists(a) 
	return rp.question.Queue[a] != nil 
end
