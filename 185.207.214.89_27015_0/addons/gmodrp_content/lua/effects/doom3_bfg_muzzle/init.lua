-- oink.industries
-- lua source: addons/gmodrp_content/lua/effects/doom3_bfg_muzzle/init.lua
EFFECT.mat = Material("sprites/doom3/bfg_mflash")
local exists = file.Exists("materials/sprites/doom3/bfg_mflash.vmt", "GAME")

function EFFECT:Init(data)
    self.Pos = data:GetOrigin()
    self.Time = 0
    self.Size = 32
end

function EFFECT:Think()
    self.Time = self.Time + FrameTime()
    self.Size = 64 * self.Time^.1
    return self.Time < .5
end

function EFFECT:Render()
    render.SetMaterial(self.mat)
    if exists then
        self.mat:SetInt("$frame", math.Clamp(math.floor(self.Time * 64), 0, 31))
    end
    render.DrawSprite(self.Pos, 64, 64)
end

