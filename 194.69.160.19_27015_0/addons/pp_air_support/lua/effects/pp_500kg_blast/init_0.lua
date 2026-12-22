-- oink.industries
-- lua source: addons/pp_air_support/lua/effects/pp_500kg_blast/init.lua
function EFFECT:Init(data)
    local F=PPAirSupport and PPAirSupport.BombFX
    if F then F.Play("tb_explosion",data:GetOrigin(),Angle(0,0,0)) end
end
function EFFECT:Think() return false end
function EFFECT:Render() end

