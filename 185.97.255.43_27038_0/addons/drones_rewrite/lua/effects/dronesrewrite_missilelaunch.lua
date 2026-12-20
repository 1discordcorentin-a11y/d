-- oink.industries
-- lua source: addons/drones_rewrite/lua/effects/dronesrewrite_missilelaunch.lua
-- Указываем серверу, что данный файл нужно передать клиенту (все визуальные эффекты работают на стороне клиента)
AddCSLuaFile()

-- Функция инициализации эффекта. Автоматически вызывается движком в момент спавна эффекта.
function EFFECT:Init(data)
	-- Считываем позицию (X, Y, Z), переданную из кода оружия или энтити
	local startPos = data:GetOrigin()
	
	-- Считываем нормаль (вектор направления взрыва или выстрела)
	local normal = data:GetNormal()

	-- Создаем контейнер данных EffectData() для передачи параметров в стандартный эффект движка
	local ed = EffectData()
	ed:SetOrigin(startPos) -- Передаем координаты спавна
	ed:SetNormal(normal)   -- Передаем вектор направления
	
	-- Вызываем встроенный оптимизированный C++ эффект взрыва Half-Life 2
	util.Effect("Explosion", ed)
end

-- Функция логики/жизненного цикла эффекта (вызывается каждый кадр)
function EFFECT:Think()
	-- Возвращаем false, чтобы Lua-объект эффекта мгновенно удалился из памяти после вызова C++ взрыва
	return false
end

-- Функция отрисовки (рендеринга) кастомной 3D-графики или спрайтов
function EFFECT:Render()
	-- Оставляем пустой: за визуализацию полностью отвечает движок Source
end
