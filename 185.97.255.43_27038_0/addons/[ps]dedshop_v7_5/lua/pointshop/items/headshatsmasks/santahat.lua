-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/headshatsmasks/santahat.lua
ITEM.Name = 'Santa Hat'
ITEM.Price = 10000
ITEM.Model = 'models/santa/santa.mdl'
ITEM.Attachment = 'eyes'
ITEM.SingleUse = false -- Явно указываем, что предмет многоразовый и должен оставаться в инвентаре

function ITEM:OnEquip(ply, modifications)
	ply:PS_AddClientsideModel(self.ID)
end

function ITEM:OnHolster(ply)
	ply:PS_RemoveClientsideModel(self.ID)
end

function ITEM:ModifyClientsideModel(ply, model, pos, ang)
	pos = pos + (ang:Forward() * -5)
	pos = pos + (ang:Up() * -2)
	
	return model, pos, ang
end

-- Функция CanPlayerBuy с сезонным ограничением была удалена для корректной выдачи предмета в инвентарь

-- Credit for santa hat model to Shane at http://www.facepunch.com/showthread.php?t=860165

if SERVER then
	resource.AddFile("materials/models/santa/santa.vmt")
	resource.AddFile("materials/models/santa/santa.vtf")
	resource.AddFile("materials/models/santa/ball.vmt")
	resource.AddFile("materials/models/santa/ball.vtf")
	resource.AddFile("models/santa/santa.dx80.vtx")
	resource.AddFile("models/santa/santa.dx90.vtx")
	resource.AddFile("models/santa/santa.mdl")
	resource.AddFile("models/santa/santa.sw.vtx")
	resource.AddFile("models/santa/santa.vvd")
end
