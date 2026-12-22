-- oink.industries
-- lua source: addons/pp_air_support/lua/effects/pp_air_bomb_blast/init.lua
function EFFECT:Init(data)
    local F=PPAirSupport and PPAirSupport.BombFX
    if not F then return end
    local name=F.Names[math.floor(data:GetMagnitude())]
    if not name then return end
    local angles=math.floor(data:GetFlags()/2)%2==1 and Angle(-90,0,0) or Angle(0,0,0)
    F.Play(name,data:GetOrigin(),angles)
end
function EFFECT:Think() return false end
function EFFECT:Render() end

