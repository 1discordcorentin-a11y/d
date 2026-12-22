-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/cl_wm.lua
-- local goodmin, goodmax, extramax = Vector(-16, -16, -16), Vector(16, 16, 16), Vector(16, 16, 2048)

-- DrawModel sur le modèle simple rappelle les hooks de son porteur avec flags=0.
-- Le témoin est limité à cet appel, y compris si un autre objet se dessine dedans.
local function drawSimpleModel(self, owner)
    if not IsValid(owner) or not owner:IsPlayer() then return self:DrawModel() end

    local previous = ARC9.PPWorldModelOwner
    ARC9.PPWorldModelOwner = owner
    local ok, err = pcall(self.DrawModel, self)
    ARC9.PPWorldModelOwner = previous
    if not ok then error(err, 0) end
end

function SWEP:DrawWorldModel(flags)
    local owner = self:GetOwner()

    if !GetConVar("arc9_wm_attachments"):GetBool() then
        if self.WModel then self:KillSpecificModel(true) end
        drawSimpleModel(self, owner)
        return
    end


    if !self.MirrorVMWM or (!IsValid(owner) and self.MirrorVMWMHeldOnly) then
        drawSimpleModel(self, owner)
        return
    end

    self:DrawCustomModel(true, nil, nil, flags)


    if IsValid(owner) and owner:GetActiveWeapon() == self then -- gravgun moment
        self:DoBodygroups(true)
        -- self:DrawLasers(true)
        -- self:DrawFlashlightsWM()
        if self:ShouldLOD() < 2 then self.LastWMDrawn = FrameNumber() end

        -- if self:GetValue("Laser") and self:GetTactical() then -- too hard to know if any laser is active
        --     self:SetRenderBounds(goodmin, extramax)
        -- else
        --     self:SetRenderBounds(goodmin, goodmax)
        -- end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ARC9_TranslucentDraw", function(_, _, sky3D)
    -- Les accessoires sont dans le monde ou les vues secondaires, jamais
    -- dans le décor distant du ciel 3D.
    if sky3D then return end
    for _, ply in player.Iterator() do
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and wep.ARC9 then
            wep:DrawLasers(true)
            wep:DrawFlashlightsWM()
            
            if FrameNumber() == wep.LastWMDrawn then wep:DrawTranslucentPass(true) end -- hacky
        end
    end
end)

