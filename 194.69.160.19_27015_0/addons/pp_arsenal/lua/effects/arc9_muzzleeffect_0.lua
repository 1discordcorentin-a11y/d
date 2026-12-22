-- oink.industries
-- lua source: addons/pp_arsenal/lua/effects/arc9_muzzleeffect.lua
function EFFECT:Init(data)
    ARC9.EmitNativeMuzzle(data:GetEntity(), data:GetAttachment())
end

function EFFECT:Think() return false end
function EFFECT:Render() end

