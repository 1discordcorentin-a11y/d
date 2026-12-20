-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/modules/sh_00_module_api_example.lua
-- ============================================================================
-- IRONCLAD POINTSHOP V7.0 - ПРИМЕР ПОДКЛЮЧЕНИЯ ВНЕШНЕГО МОДУЛЯ
-- Просто закинь любой свой файл (sh_*.lua / sv_*.lua / cl_*.lua) в эту папку:
--   lua/pointshop/modules/
-- Он автоматически загрузится БЕЗ изменения ядра PointShop!
-- Также можно регистрировать предметы из любого другого аддона через хук:
--   hook.Add("PSIron_RegisterModules", "MyAddon_PS", function() ... end)
-- ============================================================================

--[[
-- Пример 1: Добавить новую категорию
PS.IronCore.RegisterCategory("my_cyber_pack", {
    Name = "Кибер-аксессуары",
    Icon = "star",
    Order = 15,
    AllowedEquipped = 2,
})

-- Пример 2: Добавить аксессуар (автоматически получает 3D-превью, подгонку X/Y/Z/Цвет, Рынок и Админ-цены!)
PS.IronCore.RegisterItem("cyber_visor_01", {
    Name = "Кибер-визор",
    Category = "Кибер-аксессуары",
    Price = 50000,
    Model = "models/your_pack/cyber_visor.mdl",
    Attachment = "eyes",
    Bone = "ValveBiped.Bip01_Head1",
    Description = "Неоновый визор будущего. Настраивается по осям X/Y/Z и красится в любой цвет!",
})

-- Пример 3: Добавить усиление (с хуками GMod!)
PS.IronCore.RegisterItem("speed_boost_15", {
    Name = "Ускорение +15%",
    Category = "Усиления",
    Price = 75000,
    Material = "icon16/lightning.png",
    Description = "Увеличивает скорость бега персонажа на 15% при каждом спавне.",
    PlayerSpawn = function(self, ply, mods)
        timer.Simple(0.2, function()
            if IsValid(ply) then ply:SetRunSpeed(ply:GetRunSpeed() * 1.15) end
        end)
    end,
})
]]--

