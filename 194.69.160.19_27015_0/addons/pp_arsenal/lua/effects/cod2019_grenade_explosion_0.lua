-- oink.industries
-- lua source: addons/pp_arsenal/lua/effects/cod2019_grenade_explosion.lua
-- Les dégâts et le souffle restent gérés par le projectile. Rendu moteur.
function EFFECT:Init(data)
    local native = bit.band(util.PointContents(data:GetOrigin()), CONTENTS_WATER) != 0
        and "WaterSurfaceExplosion" or "Explosion"
    util.Effect(native, data)
end
function EFFECT:Think() return false end
function EFFECT:Render() end

