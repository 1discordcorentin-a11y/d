-- oink.industries
-- lua source: addons/pp_equipment/lua/mvp/packages/perfecthands/animations/sh_animations.lua
local P = PPGM.Library.Hands

P.animations = P.animations or {}
P.animations.list = {}
P.animations.listSeq = {}

function P.animations.GetAll()
    return P.animations.list
end

function P.animations.Get(id)
    return P.animations.list[id]
end

function P.animations.Add(id, data)
	if not isstring(id) or id == "" or not istable(data) then return false end
	if not P.animations.list[id] then
		P.animations.listSeq[#P.animations.listSeq + 1] = id
	end
    P.animations.list[id] = data
	return true
end

