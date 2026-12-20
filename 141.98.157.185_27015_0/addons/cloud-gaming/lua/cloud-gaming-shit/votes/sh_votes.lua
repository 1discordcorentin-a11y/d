-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/votes/sh_votes.lua
Votes = Votes || {
	Registered = {},
	Active = {}
}

function Votes.Register(title)
	local id = table.Count(Votes.Registered) + 1
	Votes.Registered[id] = {title=title}
	return id
end
