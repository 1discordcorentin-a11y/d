-- oink.industries
-- lua source: addons/[ps]petfolowersps/lua/entities/scannie/cl_init.lua
include('shared.lua')

if (fo.EnableDynamicLights) then 
    function ENT:Think()
        self.BaseClass.Think(self)

        -- Проверка, существует ли уже источник света
        if (not IsValid(self.dlight)) then
            self.dlight = DynamicLight(self:EntIndex())
        end

        -- Настройка параметров источника света
        local dlight = self.dlight
        dlight.Pos = self:GetPos()  -- Позиция света будет в точке расположения энтити
        dlight.r = 255
        dlight.g = 255
        dlight.b = 255
        dlight.Brightness = 0.05
        dlight.MinLight = 0.01
        dlight.Size = 999  -- Радиус света, можно уменьшить для меньшего освещения
        dlight.Decay = 0  -- Отсутствие падения интенсивности с расстоянием
        dlight.DieTime = CurTime() + 1  -- Время жизни света
        dlight.Style = 1  -- Стиль света

        -- Просто обновляем свет в радиусе вокруг энтити
    end
end

