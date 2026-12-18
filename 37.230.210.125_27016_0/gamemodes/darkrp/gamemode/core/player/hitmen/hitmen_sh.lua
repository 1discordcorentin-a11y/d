-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/player/hitmen/hitmen_sh.lua
function PLAYER:HasHit()
	return (self:GetNetVar('HitPrice') ~= nil)
end

function PLAYER:GetHitPrice()
	return self:GetNetVar('HitPrice')
end

nw.Register 'HitPrice'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)

-- Админ-профессии (категория «Администрация»: Администратор, Модератор) — их нельзя заказать.
function PLAYER:IsHitAdminTeam()
	local t = rp.teams[self:Team()]
	return (t ~= nil) and (t.catagory == 'Администрация')
end

-- Кого можно выбрать целью в меню заказа (клиент не знает про АФК и ботов — это режет сервер).
function rp.HitTargetsList()
	local list = {}
	for _, v in ipairs(player.GetAll()) do
		if (v ~= LocalPlayer()) and (not v:IsHitman()) and (not v:IsHitAdminTeam()) then
			list[#list + 1] = v
		end
	end
	return list
end

