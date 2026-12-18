-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/cosmetics.lua
--[[
local Vector = Vector
local Angle = Angle
rp.AddHat({
	name = 'Очки - Ray Ban',
	price = 20000,
	model = 'models/modified/glasses02.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
		local MPos = Vector(-4,0,-0.20000000298023)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Очки - Dolce & Gabbana',
	price = 25000,
	model = 'models/modified/glasses01.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
		local MPos = Vector(-4.5,0,-0.20000000298023)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Шапка - Гопника',
	price = 30000,
	model = 'models/modified/hat04.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-5.1999998092651,-0.20000000298023,2)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Кепарик',
	price = 35000,
	model = 'models/modified/hat06.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,2)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Шляпа',
	price = 45000,
	model = 'models/modified/hat01_fix.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,1)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Шапка - Addidas',
	price = 50000,
	model = 'models/modified/hat03.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,-0.30000001192093,1)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})


rp.AddHat({
	name = 'Кепка',
	price = 55000,
	model = 'models/modified/hat08.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-3.9000000953674,0,1.5)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Бейсболка',
	price = 57000,
	model = 'models/modified/hat07.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,1.5)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})


rp.AddHat({
	name = 'Маска',
	price = 60000,
	model = 'models/sal/halloween/doctor.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,-2)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Хоккейная Маска',
	price = 100000,
	model = 'models/sal/acc/fix/mask_2.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,-2)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})



rp.AddHat({
	name = 'Маска безумца',
	price = 110000,
	model = 'models/modified/mask5.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,-2.5)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Шапка болельщика',
	price = 128000,
	model = 'models/sal/acc/fix/beerhat.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4.3,0,1.1)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Маска Лисы',
	price = 140000,
	model = 'models/sal/fox.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,-1)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)
		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Маска Медведя',
	price = 150000,
	model = 'models/sal/bear.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,-2)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Маска Кота',
	price = 160000,
	model = 'models/sal/cat.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,-1)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Маска Орла',
	price = 185000,
	model = 'models/sal/hawk_1.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,-4)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Маска Орла2',
	price = 195000,
	model = 'models/sal/hawk_2.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,-4)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Маска Пингвина',
	price = 99999999,
	model = 'models/sal/penguin.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,-0.20000000298023,-2)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Маска Пряни',
	price = 409999,
	model = 'models/sal/gingerbread.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4,0,-1.5)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Повязка мумии',
	price = 120000,
	model = 'models/sal/halloween/headwrap2.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4.25,0,-2.5)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Шляпа повара',
	price = 250000,
	model = 'models/sal/acc/fix/cheafhat.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-3.7,0.3,4)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Шапка Волка',
	price = 200000,
	model = 'models/sal/wolf.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4.25,0,-2.5)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Шапка Свиньи',
	price = 355000,
	model = 'models/sal/pig.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-4.25,0,-2.5)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})


rp.AddHat({
	name = 'Шарф',
	price = 200000,
	model = 'models/sal/acc/fix/scarf01.mdl',
	attachment = 'chest',
	modifyClientsideModel = function(self, ply, model, pos, ang)
	local MPos = Vector(-1,0.3,-15)
	
		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)

		return model, pos, ang
	end
})


rp.AddHat({
	name = 'Стальная маска',
	price = 450000,
	model = 'models/sal/acc/fix/mask_4.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
		local MPos = Vector(-4,0,-2.2)

		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)
	
		return model, pos, ang
	end
})


rp.AddHat({
	name = 'Маска - Череп',
	price = 500000,
	model = 'models/modified/mask6.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
		local MPos = Vector(-4.5,0,-2.2)

		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)
	
		return model, pos, ang
	end
})

rp.AddHat({
	name = 'Шапка Зомби',
	price = 500000,
	model = 'models/sal/halloween/zombie.mdl',
	attachment = 'eyes',
	modifyClientsideModel = function(self, ply, model, pos, ang)
		local MPos = Vector(-4,0,-2.2)

		pos = pos + (ang:Forward() * MPos.x) + (ang:Up() * MPos.z) + (ang:Right() * MPos.y)
	
		return model, pos, ang
	end
})

]]

