-- oink.industries
-- lua source: addons/pp_equipment/lua/mvp/packages/perfecthands/sh_themes.lua
local P = PPGM.Library.Hands

P.themes = P.themes or {}
P.themes.list = P.themes.list or {}

function P.themes.GetAll()
    return P.themes.list
end

function P.themes.Get(name)
    return P.themes.list[name]
end

function P.themes.Register(id, data)
    P.themes.list[id] = data
end

