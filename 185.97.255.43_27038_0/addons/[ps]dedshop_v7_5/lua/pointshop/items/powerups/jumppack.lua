-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/powerups/jumppack.lua
ITEM.Name = 'Ранец'
ITEM.Price = 50000
ITEM.Model = 'models/xqm/jetengine.mdl'
ITEM.Bone = 'ValveBiped.Bip01_Spine2'

function ITEM:OnEquip(ply, modifications)
	if not IsValid(ply) then return end
	ply:PS_AddClientsideModel(self.ID)
	
	-- Инициализируем переменные кулдауна и проверки кнопки
	ply.JP_NextBoost = 0
	ply.JP_JumpPressed = false
end

function ITEM:OnHolster(ply)
	if not IsValid(ply) then return end
	ply:PS_RemoveClientsideModel(self.ID)
	
	-- Очищаем кэш переменных при снятии
	ply.JP_NextBoost = nil
	ply.JP_JumpPressed = nil
end

function ITEM:ModifyClientsideModel(ply, model, pos, ang)
	-- Защита: меняем размер только если моделька реально существует
	if not IsValid(model) then return model, pos, ang end
	
	model:SetModelScale(0.5, 0)
	
	-- ФИКС: Жестко привязываем модель к сущности игрока. 
	-- Это предотвращает невидимость от 3-го лица и отставание модели при быстром беге.
	if not model.IsParentedToPlayer and IsValid(ply) then
		model:SetParent(ply)
		model.IsParentedToPlayer = true
	end
	
	-- Проверяем углы и смещаем ранец за спину
	if ang then
		pos = pos + (ang:Right() * 7) + (ang:Forward() * 6)
	end
	
	return model, pos, ang
end

-- Используем Move вместо Think для идеальной синхронизации физики и исключения "резиновых" прыжков
function ITEM:Move(pl, modifications, ply, data)
	if pl ~= ply then return end
	if not IsValid(ply) or not ply:Alive() then return end

	local buttons = data:GetButtons()
	local isJumpDown = bit.band(buttons, IN_JUMP) > 0

	-- Если игрок на земле, он не может использовать толчок (работает только в воздухе)
	if ply:IsOnGround() then
		ply.JP_JumpPressed = isJumpDown
		return
	end

	-- Логика рывка: срабатывает только при новом клике пробела (а не при удержании)
	if isJumpDown and not ply.JP_JumpPressed then
		
		-- Инициализируем таймер, если его вдруг нет
		ply.JP_NextBoost = ply.JP_NextBoost or 0
		
		-- Проверяем кулдаун (должно пройти 3 секунды с момента прошлого рывка)
		if CurTime() >= ply.JP_NextBoost then
			local currentVel = data:GetVelocity()
			
			-- Вычисляем горизонтальный путь следования (2D вектор)
			local movDir = Vector(currentVel.x, currentVel.y, 0)
			
			if movDir:LengthSqr() > 1 then
				movDir:Normalize()
			else
				-- Если игрок падал ровно вниз без движения, толкаем по направлению его взгляда
				movDir = ply:GetAimVector()
				movDir.z = 0
				movDir:Normalize()
			end

			-- Формируем импульс: добавляем немного скорости вперед по пути следования и 500 юнитов вверх
			local newVel = Vector(currentVel.x, currentVel.y, 0)
			newVel = newVel + (movDir * 200)
			newVel.z = 500

			-- Применяем физику
			data:SetVelocity(newVel)
			
			-- Звук толчка
			if SERVER then
				ply:EmitSound("weapons/physcannon/energy_bounce1.wav", 75, 100, 0.4)
			end

			-- Обновляем кулдаун (текущее время + 3 секунды)
			ply.JP_NextBoost = CurTime() + 3
		end
	end
	
	-- Сохраняем состояние кнопки для следующего кадра (защита от спама)
	ply.JP_JumpPressed = isJumpDown
end
