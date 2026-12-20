-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/admacs/lightning_aura.lua
ITEM = ITEM or {}

ITEM.Name = 'Аура Молнии'
ITEM.Price = 0
ITEM.Model = 'models/effects/combineball.mdl' -- Энергетический шар вместо лестницы
ITEM.NoPreview = false
ITEM.SingleUse = false

-- Жесткая блокировка покупки и продажи (защита от багоюза)
function ITEM:CanPlayerBuy(ply) return false end
function ITEM:CanPlayerSell(ply) return false end

-- Серверная часть: устанавливаем сетевую переменную при надевании и снятии
function ITEM:OnEquip(ply, modifications)
	if not IsValid(ply) then return end
	local isHidden = istable(modifications) and modifications.hidden == true
	ply:SetNWBool("PS_LightningAura", not isHidden)
end

function ITEM:OnHolster(ply)
	if not IsValid(ply) then return end
	ply:SetNWBool("PS_LightningAura", false)
end

-- Клиентская часть: оригинальный эффект TeslaHitBoxes (исправлены Origin и флаги рендера)
if CLIENT then
	timer.Remove("PS_LightningAura_Effect_Client")

	local VEC_CENTER = Vector(0, 0, 36)

	timer.Create("PS_LightningAura_Effect_Client", 0.35, 0, function()
		local lp = LocalPlayer()
		if not IsValid(lp) then return end
		local lpPos = lp:GetPos()

		for _, ply in ipairs(player.GetAll()) do
			if not IsValid(ply) or ply:IsDormant() then continue end

			if ply:GetNWBool("PS_LightningAura", false) then
				if not ply:Alive() or ply:Team() == TEAM_SPECTATOR or ply:GetObserverMode() ~= OBS_MODE_NONE then
					continue
				end

				-- Скрытие от 1-го лица только для самого владельца
				if ply == lp and not ply:ShouldDrawLocalPlayer() then
					continue
				end

				-- Оптимизация: не спавнить эффект дальше 1200 юнитов
				local pPos = ply:GetPos()
				if lpPos:DistToSqr(pPos) > 1440000 then continue end

				-- Оригинальная жирная синяя молния TeslaHitBoxes с явным Origin (без отсечения PVS)
				local ed = EffectData()
				ed:SetOrigin(pPos + VEC_CENTER)
				ed:SetEntity(ply)
				ed:SetMagnitude(7)
				ed:SetScale(4)
				util.Effect("TeslaHitBoxes", ed, true, true)
			end
		end
	end)
end

