-- oink.industries
-- lua source: addons/pp_arsenal/lua/effects/cod2019_effect_semtex.lua
-- Même événement sonore et même point de modèle que le voyant d'origine.
local glow = Material("mw19/flare_sprite_01")
local red = Color(255, 15, 15, 255)

function EFFECT:Init(data)
    sound.Play("Cod2019.Semtex.Beep", data:GetOrigin())
    self.Charge = data:GetEntity()
    self.Attachment = math.max(data:GetAttachment() or 0, 1)
    self.Position = data:GetOrigin()
    self.DieTime = CurTime() + 0.045
    self:SetPos(self.Position)
    self:SetRenderBounds(Vector(-10, -10, -10), Vector(10, 10, 10))
end

function EFFECT:Think()
    if CurTime() >= self.DieTime then return false end
    if IsValid(self.Charge) then
        self:SetPos(self.Charge:GetPos())
    end
    return true
end

function EFFECT:Render()
    if CurTime() >= self.DieTime then return end
    local position = self.Position
    if IsValid(self.Charge) then
        if self.Charge.GetSemtexLEDPosition then
            position = self.Charge:GetSemtexLEDPosition()
        else
            local attachment = self.Charge:GetAttachment(self.Attachment)
            position = attachment and attachment.Pos or self.Charge:GetPos() + self.Charge:GetUp() * 2
        end
    end
    render.SetMaterial(glow)
    render.DrawSprite(position, 7, 7, red)
end

