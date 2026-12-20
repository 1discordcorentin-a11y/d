-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/prochee/portable_radio.lua
ITEM.Name = 'Портативное Радио (На спину)'
ITEM.Price = 100000
ITEM.Model = 'models/props_lab/citizenradio.mdl'
ITEM.Bone = 'ValveBiped.Bip01_Spine2'

function ITEM:OnEquip(ply, modifications)
    ply:PS_AddClientsideModel(self.ID)
    if SERVER and IsValid(ply) then
        ply:SetNWBool('IC_PRadio_Equipped', true)
        ply:ChatPrint('[Портативное Радио] Радио надето на спину! Введи !радио или !radio для выбора музыки и управления.')
    end
end

function ITEM:OnHolster(ply)
    ply:PS_RemoveClientsideModel(self.ID)
    if SERVER and IsValid(ply) then
        ply:SetNWBool('IC_PRadio_Equipped', false)
        if isfunction(_G.IroncladPRadio_Stop) then
            _G.IroncladPRadio_Stop(ply, true)
        end
    end
end

function ITEM:OnSell(ply)
    ply:PS_RemoveClientsideModel(self.ID)
    if SERVER and IsValid(ply) then
        ply:SetNWBool('IC_PRadio_Equipped', false)
        if isfunction(_G.IroncladPRadio_Stop) then
            _G.IroncladPRadio_Stop(ply, true)
        end
    end
end

function ITEM:ModifyClientsideModel(ply, model, pos, ang)
    model:SetModelScale(0.72, 0)
    pos = pos + (ang:Forward() * -7.5) + (ang:Up() * 1.5) + (ang:Right() * 0.5)
    ang:RotateAroundAxis(ang:Up(), 180)
    ang:RotateAroundAxis(ang:Right(), -8)
    return model, pos, ang
end

