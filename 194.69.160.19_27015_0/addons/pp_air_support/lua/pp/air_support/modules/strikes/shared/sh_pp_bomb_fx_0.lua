-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_pp_bomb_fx.lua
local function load()
if SERVER then AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_pp_bomb_fx.lua") end
PPAirSupport=PPAirSupport or {}
local F={}
PPAirSupport.BombFX=F
F.Names={"ins_c4_explosion","gw_250lb_explosion","mk84_air","mk84_explod","ins_water_explosion","tb_explosion"}
F.IDs={}
F.Aliases={ins_c4_explosion="pp_depth_ins_C4_explosion",gw_250lb_explosion="pp_depth_gw_250lb_explosion",
    mk84_air="pp_depth_mk84_air",mk84_explod="pp_depth_mk84_explod",ins_water_explosion="pp_depth_ins_water_explosion",tb_explosion="pp_depth_tb_explosion"}
for id,name in ipairs(F.Names) do F.IDs[name]=id end

function F.Resolve(bomb,medium)
    local field=medium=="water" and "EffectWater" or medium=="air" and "EffectAir" or "Effect"
    local name=string.lower(tostring(bomb[field] or ""))
    return F.IDs[name] and name or nil
end

if SERVER then return end
local path="particles/pp_air_support_depth.pcf"
F.Ready=file.Exists(path,"GAME")
if F.Ready then
    game.AddParticles(path)
    for _,name in pairs(F.Aliases) do PrecacheParticleSystem(name) end
end

function F.Play(name,origin,angles)
    local alias=F.Aliases[name]
    if not alias then return false end
    if not F.Ready then
        if not F.Warned then
            F.Warned=true
            ErrorNoHalt("[PP Bombes] Content absent : "..path..". Mettez à jour le content Workshop du serveur.\n")
        end
        return false
    end
    ParticleEffect(alias,origin,angles or Angle(0,0,0))
    return true
end

end
load()
return true

