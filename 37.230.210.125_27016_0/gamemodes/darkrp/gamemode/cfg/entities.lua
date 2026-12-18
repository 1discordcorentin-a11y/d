-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/entities.lua
﻿

rp.AddEntity('Однорукий бандит', {
	catagory = 'Казино', 
	ent = 'gambling_machine_basicslots',
	model = 'models/props/cs_office/computer.mdl',
	price = 3000,
	max = 1, 
	cmd = '/buymoneyprinter222',
	allowed = {TEAM_CAZINO},
	pocket = false,
})
--[[
rp.AddEntity('Картина', {
	ent = 'ent_picture',
	model = 'models/props/de_inferno/picture1.mdl',
	price = 20000,
	max = 3, 
	cmd = '/buypicture',
	pocket = false,
})

rp.AddEntity('Радио', {
	ent = 'media_radio',
	model = 'models/props_lab/citizenradio.mdl',
	price = 10000,
	max = 1, 
	cmd = '/buyradio',
	pocket = false,
})

rp.AddEntity('TV', {
	ent = 'media_tv',
	model = 'models/props/cs_office/TV_plasma.mdl',
	price = 20000,
	max = 1, 
	cmd = '/buytv',
	pocket = false,
})
]]
rp.AddEntity('Spin Wheel', {
	catagory = 'Казино', 
	ent = 'gambling_machine_spinwheel',
	model = 'models/props/cs_office/computer.mdl',
	price = 3000,
	max = 1, 
	cmd = '/buymoneyprinter333',
	allowed = {TEAM_CAZINO},
	pocket = false,
})
-- Printers
rp.AddEntity('Денежный принтер', {
	catagory = 'Денежный принтер', 
	ent = 'derma_printer',
	model = 'models/phoenixprinters/dermaprinter.mdl',
	price = 5000,
	max = 3, 
	cmd = '/buymoneyprinter',
	allowed = {TEAM_CITIZEN, TEAM_GANGSTER, TEAM_GANGSTERVIP, TEAM_BANK, TEAM_BISNES, TEAM_MOBBOSS},
	pocket = false,
})


rp.AddEntity('Металлодетектор', {
	ent = 'metal_detector',
	model = 'models/props_wasteland/interior_fence002e.mdl',
	price = 7500,
	max = 1,
	cmd = '/buymetal',
	customCheck = function(pl) return !pl:IsHobo() end,
	pocket = false,
})

rp.AddEntity("Книга гайдов", {
	ent = "bp_guide_book",
	model = "models/blues_pharm/book.mdl",
	price = 5000,
	max = 1,
	cmd = "/bpbuyguide",
	allowed = {TEAM_DOCTOR},
	pocket = false,
}) 


rp.AddEntity("Плита", {
	ent = "hfm_stove",
	model = "models/ent/stove.mdl",
	price = 500,
	max = 1,
	cmd = "/buystove",
	category = "Оборудование",
	allowed = {TEAM_COOK},
	pocket = false
})

rp.AddEntity("Киоск", {
	ent = "ent_prilavok",
	model = "models/props_c17/display_cooler01a.mdl",
	price = 500,
	max = 1,
	cmd = "/buykiosk",
	category = "Оборудование",
	allowed = {TEAM_FERMER, TEAM_COOK, TEAM_GUN, TEAM_GUN1, TEAM_DOCTOR},
	--customCheck = function(pl) return pl:IsRoot() end,
	pocket = false
})

--Six is the max amount in a single freezer, so match this to the number of freezers allowed
rp.AddEntity("Мензурка", {
	ent = "bp_beaker",
	model = "models/blues_pharm/beaker.mdl",
	price = 1500,
	max = 3,
	cmd = "/bpbuybeaker",
	pocket = false,
	allowed = {TEAM_DOCTOR},
}) 

rp.AddEntity("Бунзеновская горелка", {
	ent = "bp_bunsen_burner",
	model = "models/blues_pharm/bunsen_burner.mdl",
	price = 5000,
	max = 2,
	cmd = "/bpbuybunsenburner",
	pocket = false,
	allowed = {TEAM_DOCTOR},
}) 

rp.AddEntity("Морозилка", {
	ent = "bp_freezer",
	model = "models/blues_pharm/freezer.mdl",
	price = 20000,
	max = 1,
	cmd = "/bpbuyfreezer",
	pocket = false,
	allowed = {TEAM_DOCTOR},
}) 

rp.AddEntity("Таблеточный пресс", {
	ent = "bp_pill_press",
	model = "models/blues_pharm/pill_presser.mdl",
	price = 8000,
	max = 1,
	cmd = "/bpbuypillpress",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})

--Chemicals below
rp.AddEntity("Кето кислота", {
	ent = "bp_chemical_keto_acid",
	model = "models/blues_pharm/jar_1.mdl",
	price = 1750,
	max = 2,
	cmd = "/bpbuyketoacid",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})
rp.AddEntity("Пропионовая кислота", {
	ent = "bp_chemical_prop_acid",
	model = "models/blues_pharm/jar_2.mdl",
	price = 1750,
	max = 2,
	cmd = "/bpbuypropacid",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})

rp.AddEntity("Салициловая кислота", {
	ent = "bp_chemical_sali_acid",
	model = "models/blues_pharm/jar_2.mdl",
	price = 1500,
	max = 2,
	cmd = "/bpbuysaliacid",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})

rp.AddEntity("Метилтестостерон", {
	ent = "bp_chemical_17alph",
	model = "models/blues_pharm/jar_3.mdl",
	price = 3000,
	max = 2,
	cmd = "/bpbuymeth",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})

rp.AddEntity("2-Нафтол", {
	ent = "bp_chemical_2nap",
	model = "models/blues_pharm/jar_3.mdl",
	price = 1250,
	max = 2,
	cmd = "/bpbuynapth",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})

rp.AddEntity("Прогестерон", {
	ent = "bp_chemical_prog",
	model = "models/blues_pharm/jar_3.mdl",
	price = 3000,
	max = 2,
	cmd = "/bpbuyprog",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})

rp.AddEntity("Ацетон", {
	ent = "bp_chemical_acet2",
	model = "models/blues_pharm/jar_3.mdl",
	price = 1750,
	max = 2,
	cmd = "/bpbuyacet",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})

rp.AddEntity("Уксусный ангидрид", {
	ent = "bp_chemical_acet",
	model = "models/blues_pharm/jar_4.mdl",
	price = 1000,
	max = 2,
	cmd = "/bpbuyacet2",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})

rp.AddEntity("Диоксид селена", {
	ent = "bp_chemical_sele",
	model = "models/blues_pharm/jar_4.mdl",
	price = 2000,
	max = 2,
	cmd = "/bpbuysele",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})

rp.AddEntity("Деионизированная вода", {
	ent = "bp_chemical_deio",
	model = "models/blues_pharm/jar_5.mdl",
	price = 1500,
	max = 2,
	cmd = "/bpbuywater",
	pocket = false,
	allowed = {TEAM_DOCTOR},
})

-- mATH
rp.AddEntity("Кастрюля для мета", {
	ent = "eml_spot",
	model = "models/props_c17/metalPot001a.mdl",
	price = 400,
	max = 4,
	cmd = "/buyspot",
	pocket = false,
	allowed = {TEAM_MATHMAKER, TEAM_MATHMAKERVIP},
})

rp.AddEntity("Кастрюля для Фосфора", {
	ent = "eml_pot",
	model = "models/props_c17/metalPot001a.mdl",
	price = 400,
	max = 4,
	cmd = "/buyp111212112t",
	pocket = false,
	allowed = {TEAM_MATHMAKER, TEAM_MATHMAKERVIP},
})

rp.AddEntity("Вода", {
	ent = "eml_water",
	model = "models/props_junk/garbage_plasticbottle003a.mdl",
	price = 300,
	max = 2,
	cmd = "/buywat",
	pocket = false,
	allowed = {TEAM_MATHMAKER, TEAM_MATHMAKERVIP},
})
rp.AddEntity("Жидкая сера", {
	ent = "eml_sulfur",
	model = "models/props_lab/jar01b.mdl",
	price = 300,
	max = 2,
	cmd = "/buysul",
	pocket = false,
	allowed = {TEAM_MATHMAKER, TEAM_MATHMAKERVIP},
})

rp.AddEntity("Жидкий Йод", {
	ent = "eml_iodine",
	model = "models/props_lab/jar01b.mdl",
	price = 300,
	max = 2,
	cmd = "/buysul1",
	pocket = false,
	allowed = {TEAM_MATHMAKER, TEAM_MATHMAKERVIP},
	
})

rp.AddEntity("Кислота", {
	ent = "eml_macid",
	model = "models/props_junk/garbage_plasticbottle001a.mdl",
	price = 400,
	max = 4,
	cmd = "/buyacid",
	pocket = false,
	allowed = {TEAM_MATHMAKER, TEAM_MATHMAKERVIP},
	
})

rp.AddEntity("Емкость для кристального йода", {
	ent = "eml_jar",
	model = "models/props_lab/jar01a.mdl",
	price = 1000,
	max = 2,
	cmd = "/buyjar",
	pocket = false,
	allowed = {TEAM_MATHMAKER, TEAM_MATHMAKERVIP},
	
})


rp.AddEntity("Плита", {
	ent = "eml_stove",
	model = "models/props_c17/furnitureStove001a.mdl",
	price = 2500,
	max = 1,
	cmd = "/buystove1",
	pocket = false,
	allowed = {TEAM_MATHMAKER}
	
})

rp.AddEntity("Газ", {
	ent = "eml_gas",
	model = "models/props_c17/canister01a.mdl",
	price = 900,
	max = 1,
	cmd = "/buygas",
	pocket = false,
	allowed = {TEAM_MATHMAKER}
	
})

rp.AddEntity("Плита", {
	ent = "eml_stove",
	model = "models/props_c17/furnitureStove001a.mdl",
	price = 2500,
	max = 2,
	cmd = "/buystove1vip",
	pocket = false,
	allowed = {TEAM_MATHMAKERVIP}
	
})

rp.AddEntity("Газ", {
	ent = "eml_gas",
	model = "models/props_c17/canister01a.mdl",
	price = 900,
	max = 2,
	cmd = "/buygasvip",
	pocket = false,
	allowed = {TEAM_MATHMAKERVIP}
})

-- Hobo

rp.AddEntity("Коробка для милостыни", {
	ent = "donation_box",
	model = "models/props/CS_militia/footlocker01_open.mdl",
	price = 1000,
	max = 2,
	cmd = "/buybox",
	allowed = {TEAM_HOBO, TEAM_HOBOKING, TEAM_DJ},
	pocket = false
})

-- [fastrp] Энтити media_radio на сервере нет — позиция DJ не работала; вместо неё «Бумбокс» в «Медиа» ниже.
-- -- DJ
-- rp.AddEntity("Радио", {
-- 	ent = "media_radio",
-- 	model = "models/props_lab/citizenradio.mdl",
-- 	price = 2000,
-- 	max = 1,
-- 	cmd = "/buyradio",
-- 	allowed = TEAM_DJ,
-- 	pocket = false
-- })

-- [fastrp] Медиа (аддон rp_media / FastMedia): бумбокс, экраны и динамики — всем профессиям.
-- Экран вешается на стену, куда смотрит покупатель, иначе встаёт на пол; динамик встаёт
-- стоя лицом к покупателю — как SpawnFunction аддона.
local function mediaAimTrace(ent, ply)
	local tr = util.TraceLine({
		start = ply:EyePos(),
		endpos = ply:EyePos() + ply:GetAimVector() * 200,
		filter = { ply, ent },
	})
	if tr.Hit and tr.HitWorld then return tr end
	-- Стены рядом нет — ставим на пол под точкой спавна
	local down = util.TraceLine({
		start = ent:GetPos(),
		endpos = ent:GetPos() - Vector(0, 0, 300),
		filter = { ply, ent },
		mask = MASK_SOLID_BRUSHONLY,
	})
	if down.Hit then return { HitPos = down.HitPos, HitNormal = Vector(0, 0, 1) } end
	return { HitPos = ent:GetPos(), HitNormal = Vector(0, 0, 1) }
end

local function placeMediaScreen(ent, ply)
	if not IsValid(ent) or not IsValid(ply) then return end
	local tr = mediaAimTrace(ent, ply)
	local normal = tr.HitNormal
	if math.abs(normal.z) < 0.7 then
		ent:SetPos(tr.HitPos + normal * 1)
		ent:SetAngles(Angle(90, normal:Angle().y, 0))
	else
		local height = ent:OBBMaxs().x - ent:OBBMins().x
		ent:SetPos(tr.HitPos + Vector(0, 0, height / 2 + 1))
		ent:SetAngles(Angle(90, (ply:GetPos() - tr.HitPos):Angle().y, 0))
	end
end

local function placeMediaSpeaker(ent, ply)
	if not IsValid(ent) or not IsValid(ply) or not MEDIA or not MEDIA.Speakers then return end
	local kind = MEDIA.Speakers[ent:GetClass()]
	if not kind then return end
	local tr = mediaAimTrace(ent, ply)
	local angles = Angle(0, (ply:GetPos() - tr.HitPos):Angle().y, 90)
	if angles:Right().z > 0 then angles.r = -90 end
	ent:SetAngles(angles)
	ent:SetPos(tr.HitPos)
	local centre = tr.HitPos + tr.HitNormal * (kind.height / 2 + 1)
	ent:SetPos(centre - (ent:WorldSpaceCenter() - ent:GetPos()))
	local phys = ent:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end
end

rp.AddEntity('Бумбокс', {
	catagory = 'Медиа',
	ent = 'ent_boombox',
	model = 'models/props_lab/citizenradio.mdl',
	price = 10000,
	max = 1,
	cmd = '/buyboombox',
	pocket = false,
})

rp.AddEntity('Экран', {
	catagory = 'Медиа',
	ent = 'ent_media_screen',
	model = 'models/hunter/plates/plate3x5.mdl',
	price = 25000,
	max = 1,
	cmd = '/buymediascreen',
	pocket = false,
	onSpawn = placeMediaScreen,
})

rp.AddEntity('Малый экран', {
	catagory = 'Медиа',
	ent = 'ent_media_screen_small',
	model = 'models/hunter/plates/plate2x3.mdl',
	price = 15000,
	max = 1,
	cmd = '/buysmallscreen',
	pocket = false,
	onSpawn = placeMediaScreen,
})

-- Динамики подключаются к бумбоксу/экрану рядом (media_speaker_range), до 4 на плеер.
rp.AddEntity('Динамик', {
	catagory = 'Медиа',
	ent = 'ent_media_speaker',
	model = 'models/hunter/blocks/cube05x1x05.mdl',
	price = 5000,
	max = 4,
	cmd = '/buyspeaker',
	pocket = false,
	onSpawn = placeMediaSpeaker,
})

rp.AddEntity('Малый динамик', {
	catagory = 'Медиа',
	ent = 'ent_media_speaker_small',
	model = 'models/hunter/blocks/cube025x05x025.mdl',
	price = 3000,
	max = 4,
	cmd = '/buysmallspeaker',
	pocket = false,
	onSpawn = placeMediaSpeaker,
})

rp.AddEntity("Cнаряды rpg [RPG]", {
	ent = "item_rpg_round",
	model = "models/Items/AR2_Grenade.mdl",
	price = 10000,
	max = 1,
	cmd = "/buyrpg",
	pocket = false,
	customCheck = function(pl) return pl:HasWeapon("weapon_rpg") end,
})


-- rp.AddEntity("Телевизор", {
-- 	ent = "media_tv",
-- 	model = "models/props/cs_office/TV_plasma.mdl",
-- 	price = 1000,
-- 	max = 1,
-- 	cmd = "/buytv",
-- 	allowed = {TEAM_CINEMAOWNER},
-- 	pocket = false,
-- })

-- Notes
rp.AddEntity('Записка', {
	ent = 'ent_note',
	model = 'models/props_c17/paper01.mdl',
	price = 500,
	max = 1,
	cmd = '/note',
	pocket = false,
	onSpawn = function(ent, pl)
		if (IsValid(pl.LastNote)) then
			pl.LastNote:Remove()
		end	
		pl.LastNote = ent
		rp.Notify(pl, NOTIFY_SUCCESS, term.Get('USENote'))
	end
})
--[[
elseif ItemClass == "sent_drug_bag" then 
	local Quality = itemstore.containers.Get( tonumber(ItemContainer) ):GetItem( tonumber(ItemSlot) ):GetData( "Quality" )
	local Level = itemstore.containers.Get( tonumber(ItemContainer) ):GetItem( tonumber(ItemSlot) ):GetData( "Level" )
	local Consumable = itemstore.containers.Get( tonumber(ItemContainer) ):GetItem( tonumber(ItemSlot) ):GetData( "Consumable" )
	if ItemData.Quality == Quality then 
		if ItemData.Level == Level then 
			if ItemData.Consumable == Consumable then 
				local BaseN
				if Level == 3 then 
					BaseN = 5
				end 
				if Level == 2 then 
					BaseN =3
				end 
				if Level == 1 then 
					BaseN = 1
				end 
			local mn = math.Round(( BaseN * Quality * (1+(Level*0.1))*2)*14)
			ply:AddMoney(mn)
			ply:AddToShop(tonumber(ItemContainer),tonumber(ItemSlot))
			ply:ChatPrint("Вы продали наркоту "..Level.." уровня за "..mn.." Качество "..Quality)
			end
		end
	end
end
]]

rp.AddDrug('sent_drug_bag', {
	Name = 'Наркота',
	Model = 'models/gonzo/weedb/bag/brick.mdl',
	Price = 400,
	Callback = function(pl,ent)
		local Consumable = ent:GetNWInt("Consumable") 
		local Quality = ent:GetNWInt("Quality") 
		local Level = ent:GetLevel() 

		local BaseN
		if Level == 3 then 
			BaseN = 10
		end 
		if Level == 2 then 
			BaseN = 3
		end 
		if Level == 1 then 
			BaseN = 1
		end 
		local mn = math.Round(( BaseN * Quality * (1+(Level*0.1))*2)*14)
		--print(mn)
		pl:AddMoney(mn)
		rp.Notify(pl, NOTIFY_SUCCESS, 'Вы отдали товар барыги за ' .. rp.FormatMoney(mn))
	end,
	customCheck = function(pl) return true end
})

rp.AddDrug('eml_meth', {
	Name = 'Кристальный мет',
	Model = 'models/props_junk/rock001a.mdl',
	Price = 1000,
	Callback = function(pl,ent)
		local Price = 1500 * ent:GetNWInt("amount")
		pl:AddMoney(Price)
		pl:ChatPrint("Вы продали (Кристальный мет) за " ..Price.."$")
		rp.Notify(pl, NOTIFY_SUCCESS, 'Вы отдали товар барыги за ' .. rp.FormatMoney(Price))
	end,
	customCheck = function(pl) return true end
})


local SellPrices = {
	[1] = 2000, -- Aspirin
	[2] = 2500, -- Ibuprofen
	[3] = 3000, -- Naproxen
	[4] = 2500, -- Steroid
	[5] = 1150, -- Vitamin
	[6] = 3500, -- Corticosteroid
	[7] = 3000, -- Dianabol
	[8] = 5000 -- Anadrol
}  
rp.AddDrug('bp_pill_bottle', {
	Name = 'Таблетки',
	Model = 'models/blues_pharm/pill_bottle.mdl',
	Price = 400,
	Callback = function(pl,ent)
		local Price = SellPrices[ent:GetRecipeID()] * ent:GetUsesLeft()
		pl:AddMoney(Price)
		pl:ChatPrint("Вы продали (" .. BLUES_PHARMA.Medicines[ent:GetRecipeID()].name .. ") за " ..Price.."$")
		rp.Notify(pl, NOTIFY_SUCCESS, 'Вы отдали товар барыги за ' .. rp.FormatMoney(Price))
	end,
	customCheck = function(pl) return true end
})

-- Mayor

rp.AddEntity("Бициллин", "ent_stdmeds", "models/jaanus/aspbtl.mdl", 100, 4, "/buystdmeds")
-- Black Market Dealer
rp.AddShipment("Гранаты", "models/weapons/w_eq_fraggrenade.mdl", "weapon_hegrenade", 65000, 5, false, 25000, false, {TEAM_BMIDEALER})
rp.AddShipment('C4','models/weapons/2_c4_planted.mdl', 'weapon_c4', 150000, 5, false, 35000, false, {TEAM_BMIDEALER})
rp.AddShipment('Отмычка','models/weapons/w_crowbar.mdl', 'lockpick', 14000, 10, false, 950, false, {TEAM_BMIDEALER})
rp.AddShipment("Маскировка", "models/props_c17/SuitCase_Passenger_Physics.mdl", "ent_disguise", 40000, 10, false, 1250, true, {TEAM_BMIDEALER})
rp.AddShipment("Щит", "models/custom/ballisticshield.mdl", "weapon_shield", 11500, 5, false, 2000, false, {TEAM_BMIDEALER})
rp.AddShipment('Броня','models/props_junk/cardboard_box004a.mdl', 'armor_piece_full', 12000, 10, false, 900, true, {TEAM_BMIDEALER})
rp.AddShipment('Демократизатор','models/weapons/w_stunbaton.mdl', 'stun_baton', 5000, 10, false, 650, false, {TEAM_BMIDEALER})
rp.AddShipment("Нож", "models/weapons/w_knife_t.mdl", "swb_knife", 10000, 10, false, 675, false, {TEAM_BMIDEALER})
rp.AddShipment('Поддельная лицензия','models/props_lab/clipboard.mdl', 'ent_licence', 12000, 10, false, 1250, true, {TEAM_BMIDEALER})
rp.AddEntity("Раздатчик Брони", "armor_lab", "models/props_combine/suit_charger001.mdl", 9000, 4, "/buyarmorlab", TEAM_BMIDEALER, false)
rp.AddShipment("Взломщики", "models/weapons/w_c4.mdl", "keypad_cracker", 15000, 5, false, 1050, false, {TEAM_BMIDEALER})


-- Bartender and Doctor

rp.AddEntity('Пиво', {
	ent = 'durgz_beer',
	model = 'models/drug_mod/alcohol_can.mdl',
	price = 100,
	max = 5,
	cmd = '/buydurgz_beer',
	allowed = {TEAM_BARTENDER},
	pocket = false
})



rp.AddShipment("Беломорканал", "models/mordeciga/mordes/pachkacig.mdl", "weapon_ciga_pachka_cheap", 1750, 5, false, 550, false, {TEAM_BARTENDER})
rp.AddShipment("Ява Золотая", "models/mordeciga/mordes/emptyboxshib.mdl", "weapon_ciga_pachka", 2500, 5, false, 550, false, {TEAM_BARTENDER})
rp.AddShipment("Captain Black", "models/mordeciga/mordes/pachkablat.mdl", "weapon_ciga_pachka_blat", 3000, 5, false, 550, false, {TEAM_BARTENDER})

rp.AddEntity("Раздатчик ХП", "med_lab", "models/props_combine/suit_charger001.mdl", 2000, 4, "/buymedlab", TEAM_DOCTOR, false)
rp.AddShipment("Аптечка", "models/Items/HealthKit.mdl", "ent_medpack", 6000, 10, false, 550, false, {TEAM_DOCTOR})




-- Gun Dealer
rp.AddWeapon("AWP", "models/weapons/w_snip_awp.mdl", "swb_awp", 45000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("AK47", "models/weapons/w_rif_ak47.mdl", "swb_ak47", 20000, {TEAM_GUN})
rp.AddWeapon("Desert Eagle", "models/weapons/w_pist_deagle.mdl", "swb_deagle", 10000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("Famas", "models/weapons/w_rif_famas.mdl", "swb_famas", 13000, {TEAM_GUN})
rp.AddWeapon("Fiveseven", "models/weapons/w_pist_fiveseven.mdl", "swb_fiveseven", 7000, {TEAM_GUN})
rp.AddWeapon("P90", "models/weapons/w_smg_p90.mdl", "swb_p90", 9500, {TEAM_GUN})
rp.AddWeapon("Glock", "models/weapons/w_pist_glock18.mdl", "swb_glock18", 7000, {TEAM_GUN})
rp.AddWeapon("G3", "models/weapons/w_snip_g3sg1.mdl", "swb_g3sg1", 13000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("MP5", "models/weapons/w_smg_mp5.mdl", "swb_mp5", 11000, {TEAM_GUN})
rp.AddWeapon("UMP45", "models/weapons/w_smg_ump45.mdl", "swb_ump", 10500, {TEAM_GUN})
rp.AddWeapon("Galil", "models/weapons/w_rif_galil.mdl", "swb_galil", 18000, {TEAM_GUN})
rp.AddWeapon("Mac10", "models/weapons/w_smg_mac10.mdl", "swb_mac10", 10000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("M249", "models/weapons/w_mach_m249para.mdl", "swb_m249", 60000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("M3 Super 90", "models/weapons/w_shot_m3super90.mdl", "swb_m3super90", 13500, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("P228", "models/weapons/w_pist_p228.mdl", "swb_p228", 6000, {TEAM_GUN})
rp.AddWeapon("SG550", "models/weapons/w_snip_sg550.mdl", "swb_sg550", 14000, {TEAM_GUN})
rp.AddWeapon("SG552", "models/weapons/w_rif_sg552.mdl", "swb_sg552", 16000, {TEAM_GUN})
rp.AddWeapon("AUG", "models/weapons/w_rif_aug.mdl", "swb_aug", 8500, {TEAM_GUN})
rp.AddWeapon("Scout", "models/weapons/w_snip_scout.mdl", "swb_scout", 17000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("TMP", "models/weapons/w_smg_tmp.mdl", "swb_tmp", 12000, {TEAM_GUN})
rp.AddWeapon("XM1014", "models/weapons/w_shot_xm1014.mdl", "swb_xm1014", 14000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("M4A1", "models/weapons/w_rif_m4a1.mdl", "swb_m4a1", 18000, {TEAM_GUN})
rp.AddWeapon("USP", "models/weapons/w_pist_usp.mdl", "swb_usp", 6500, {TEAM_GUN})
rp.AddWeapon("357", "models/weapons/w_357.mdl", "swb_357", 13500, {TEAM_GUN})

rp.AddWeapon("Remington 7615P", "models/weapons/w_remington_7615p.mdl", "m9k_remington7615p", 45000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("HK UMP45", "models/weapons/w_hk_ump45.mdl", "m9k_ump45", 12000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("Famas", "models/weapons/w_tct_famas.mdl", "m9k_famas", 18000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("M92 Beretta", "models/weapons/w_beretta_m92.mdl", "m9k_m92beretta", 13500, {TEAM_GUN,TEAM_GUN1})
--kontrabandist
rp.AddWeapon("HK USP", "models/weapons/w_pist_fokkususp.mdl", "m9k_usp", 7700, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("Colt 1911", "models/weapons/s_dmgf_co1911.mdl", "m9k_colt1911", 9800, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("Colt Python", "models/weapons/w_colt_python.mdl", "m9k_coltpython", 10800, {TEAM_GUN1})
rp.AddWeapon("TEC-9", "models/weapons/w_intratec_tec9.mdl", "m9k_tec9", 8000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("HK UMP45", "models/weapons/w_hk_ump45.mdl", "m9k_ump45", 8900, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("Bizon PP19", "models/weapons/w_pp19_bizon.mdl", "m9k_bizonp19", 9900, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("FN P90", "models/weapons/w_fn_p90.mdl", "m9k_smgp90", 10900, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("AK-47", "models/weapons/w_ak47_m9k.mdl", "m9k_ak47", 24000, {TEAM_GUN1})
rp.AddWeapon("M4A1 Iron", "models/weapons/w_m4a1_iron.mdl", "m9k_m4a1", 25000, {TEAM_GUN1})
rp.AddWeapon("G36", "models/weapons/w_hk_g36c.mdl", "m9k_g36", 22900, {TEAM_GUN1})
rp.AddWeapon("L85", "models/weapons/w_l85a2.mdl", "m9k_l85", 34900, {TEAM_GUN1}) 
rp.AddWeapon("M14", "models/weapons/w_snip_m14sp.mdl", "m9k_m14sp", 40900, {TEAM_GUN1})
rp.AddWeapon("AN-94", "models/weapons/w_rif_an_94.mdl", "m9k_an94", 30900, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("HK G3A3", "models/weapons/w_hk_g3.mdl", "m9k_g3a3", 42900, {TEAM_GUN1})
rp.AddWeapon("Ares Shrike", "models/weapons/w_ares_shrike.mdl", "m9k_ares_shrike", 102900, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("FG 42", "models/weapons/w_fg42.mdl", "m9k_fg42", 102900, {TEAM_GUN1})
rp.AddWeapon("M249 LMG", "models/weapons/w_m249_machine_gun.mdl", "m9k_m249lmg", 152900, {TEAM_GUN1})
rp.AddWeapon("Benelli M3", "models/weapons/w_benelli_m3.mdl", "m9k_m3", 75000, {TEAM_GUN1})
rp.AddWeapon("Browning Auto 5", "models/weapons/w_browning_auto.mdl", "m9k_browningauto5", 95000, {TEAM_GUN,TEAM_GUN1})
rp.AddWeapon("SPAS 12", "models/weapons/w_spas_12.mdl", "m9k_spas12", 175000, {TEAM_GUN1})
rp.AddWeapon("M24", "models/weapons/w_snip_m24_6.mdl", "m9k_m24", 175000, {TEAM_GUN1})
rp.AddWeapon("HK SL8", "models/weapons/w_hk_sl8.mdl", "m9k_sl8", 200000,  {TEAM_GUN1})
rp.AddWeapon("AI AW50", "models/weapons/w_acc_int_aw50.mdl", "m9k_aw50", 250000, {TEAM_GUN,TEAM_GUN1})

--[[
rp.AddEntity('Горшок', {
	ent = 'weed_plant',
	model = 'models/alakran/marijuana/pot_empty.mdl',
	price = 250,
	max = 6,
	cmd = '/buypot',
	allowed = {TEAM_DRUGMAKER},
	pocket = false
})

rp.AddEntity('Семя', {
	ent = 'seed_weed',
	model = 'models/Items/AR2_Grenade.mdl',
	price = 40,
	max = 2,
	cmd = '/buyseed',
	allowed = {TEAM_DRUGMAKER}
})
]]

hook.Call('rp.AddEntities', GAMEMODE)


-- Ammo
rp.AddAmmoType("Pistol", "Пистолетные патроны", "models/Items/BoxSRounds.mdl", 50, 50)
rp.AddAmmoType("357", "357 Патроны", "models/Items/BoxSRounds.mdl", 50, 50)
rp.AddAmmoType("Buckshot", "Картечь для дробовика", "models/Items/BoxBuckshot.mdl", 50, 25)
rp.AddAmmoType("smg1", "СМГ Патроны", "models/Items/BoxSRounds.mdl", 100, 100)
rp.AddAmmoType("Rifle", "Крупнокалиберные патроны", "models/Items/BoxSRounds.mdl", 100, 50)


-- Copshop
rp.AddCopItem('Коробка патронов', {
	Price = 150,
	Model = 'models/Items/BoxSRounds.mdl',
	Callback = function(pl)
		for k, v in ipairs(rp.ammoTypes) do
			pl:GiveAmmo(120, v.ammoType, true)
		end
	end,
	customCheck = function(pl) return true end
})

rp.AddCopItem('Здоровье', {
	Price = 50,
	Model = 'models/Items/HealthKit.mdl',
	Callback = function(pl)
		pl:SetHealth(100)
	end,
	customCheck = function(pl) return true end
})

rp.AddCopItem('Броня', {
	Price = 100,
	Model = 'models/props_junk/cardboard_box004a.mdl',
	Callback = function(pl)
		pl:SetArmor(100)
	end,
	customCheck = function(pl) return true end
})

rp.AddCopItem('M249 LMG', {
	Price = 30000,
	Model = 'models/weapons/w_m249_machine_gun.mdl',
	Callback = function(pl)
		pl:Give( "m9k_m249lmg" ).DisableDrop = true 
	end,
	customCheck = function(pl) return nw.GetGlobal( "MAYOR_Purshased")["item_weapon1"] end
})
 
rp.AddCopItem('AI AW50', {
	Price = 30000,
	Model = 'models/weapons/w_acc_int_aw50.mdl',
	Callback = function(pl)
		pl:Give( "m9k_aw50" ).DisableDrop = true 
	end,
	customCheck = function(pl) return nw.GetGlobal( "MAYOR_Purshased")["item_weapon1"] end
})

rp.AddCopItem('SPAS 12', {
	Price = 30000,
	Model = 'models/weapons/w_spas_12.mdl',
	Callback = function(pl)
		pl:Give( "m9k_spas12" ).DisableDrop = true 
	end,
	customCheck = function(pl) return nw.GetGlobal( "MAYOR_Purshased")["item_weapon1"] end
})

rp.AddCopItem('AN-94', {
	Price = 15000,
	Model = 'models/weapons/w_rif_an_94.mdl',
	Callback = function(pl)
		pl:Give( "m9k_an94" ).DisableDrop = true 
	end,
	customCheck = function(pl) return nw.GetGlobal( "MAYOR_Purshased")["item_weapon1"] end
})

rp.AddCopItem('Bizon PP19', {
	Price = 5000,
	Model = 'models/weapons/w_pp19_bizon.mdl',
	Callback = function(pl)
		pl:Give( "m9k_bizonp19" ).DisableDrop = true 
	end,
	customCheck = function(pl) return nw.GetGlobal( "MAYOR_Purshased")["item_weapon1"]end
})

rp.AddCopItem('AK-47', {
	Price = 12000,
	Model = 'models/weapons/w_ak47_m9k.mdl',
	Callback = function(pl)
		pl:Give( "m9k_ak47" ).DisableDrop = true 
	end,
	customCheck = function(pl) return nw.GetGlobal( "MAYOR_Purshased")["item_weapon1"] end
})

rp.AddCopItem('TEC-9', {
	Price = 5000,
	Model = 'models/weapons/w_intratec_tec9.mdl',
	Callback = function(pl)
		pl:Give( "m9k_tec9" ).DisableDrop = true 
	end,
	customCheck = function(pl) return nw.GetGlobal( "MAYOR_Purshased")["item_weapon1"] end
})

rp.AddCopItem('HK G3A3', {
	Price = 25000,
	Model = 'models/weapons/w_hk_g3.mdl',
	Callback = function(pl)
		pl:Give( "m9k_g3a3" ).DisableDrop = true 
	end,
	customCheck = function(pl) return nw.GetGlobal( "MAYOR_Purshased")["item_weapon2"] end
})

rp.AddCopItem('Паркур', {
	Price = 10000,
	Model = 'models/weapons/w_Pistol.mdl',
	Callback = function(pl)
		pl:Give( "climb_swep" ).DisableDrop = true 
	end,
	customCheck = function(pl) return nw.GetGlobal( "MAYOR_Purshased")["item_weapon2"] end
})

rp.AddCopItem('C4', {
	Price = 30000,
	Model = 'models/weapons/2_c4_planted.mdl',
	Callback = function(pl)
		pl:Give( "weapon_c4" ).DisableDrop = true 
	end,
	customCheck = function(pl) return nw.GetGlobal( "MAYOR_Purshased")["item_weapon2"] end
})


rp.AddEntity("Аптечка [ВИП+]", {
    catagory = 'VIP+',
	ent = "item_healthvial",
	model = "models/Items/HealthKit.mdl",
	price = 500,
	max = 1,
	cmd = "/buyhil",
	pocket = false,
	customCheck = function(pl) return pl:IsVIP() end,
})


rp.AddEntity("Броня [ВИП+]", {
    catagory = 'VIP+',
	ent = "item_battery",
	model = "models/Items/battery.mdl",
	price = 500,
	max = 1,
	cmd = "/buyar",
	pocket = false,
	customCheck = function(pl) return pl:IsVIP() end,
})

rp.AddEntity("Лицензия", {
	ent = "ent_licence",
	model = "models/props_lab/clipboard.mdl",
	price = 200,
	max = 4,
	cmd = "/buylic",
	pocket = false,
	allowed = {TEAM_MAYOR},
})
