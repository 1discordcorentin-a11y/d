-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/questions/sh_questions.lua
Cloud.Questions = Cloud.Questions or {}
local questions = {}

function Cloud.Questions.Register(id, title, question, arg_count, canVoteNo, expireTime)
	questions[id] = {title = title, text = question, arg_count = arg_count, can_vote_no = canVoteNo, expire_time = expireTime}
end

function Cloud.Questions.Get(id)
	return questions[id]
end
