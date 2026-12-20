-- oink.industries
-- lua source: addons/drones_rewrite/lua/effects/dronesrewrite_explosion.lua
-- Защитная проверка: если код выполняется на сервере, отправляем файл клиентам
if SERVER then AddCSLuaFile() end

-- Функция инициализации кастомного взрыва с поддержкой масштабирования
function EFFECT:Init(data)
	-- Считываем координаты точки взрыва
	local startPos = data:GetOrigin()
	
	-- Считываем размер (scale), переданный при вызове этого эффекта
	local scale = data:GetScale()

	-- Создаем структуру данных для передачи параметров
	local ed = EffectData()
	ed:SetOrigin(startPos) -- Задаем позицию
	ed:SetScale(scale)     -- Передаем масштаб для настройки размера взрыва движком
	ed:SetMagnitude(scale) -- Передаем мощность (влияет на разлет стандартных частиц)
	
	-- Запускаем стандартный оптимизированный взрыв движка Source
	util.Effect("Explosion", ed)
end

-- Функция обновления состояния эффекта
function EFFECT:Think() 
	-- Возврат false гарантирует, что эффект не зависнет в памяти и не снизит FPS
	return false 
end

-- Функция отрисовки графики
function EFFECT:Render() 
	-- Оставляем пустой
end
