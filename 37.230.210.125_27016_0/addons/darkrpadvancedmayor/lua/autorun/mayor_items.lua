-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/autorun/mayor_items.lua
----------------------------------------
------------ MAYOR PACKAGES ------------
------- LUA KNOWLEDGE REQUIRED ---------
----------------------------------------

MAYOR_Items = {}

MAYOR_Purshased_Items = MAYOR_Purshased_Items or {}

MAYOR_Items[ "item_armor" ] = {
Name = "Дополнительная броня",
Model = "models/Items/battery.mdl",
Description = "Добавляет сотрудникам правоохранительных органов 150 брони.",
Price = 1000,
BuyFunction = function( ply )
		if nw.GetGlobal( "MAYOR_Purshased")["item_armor"] then 
			rp.Notify(ply, NOTIFY_ERROR, "Вы уже купили это улучшение!")
			return
		end
		for k, v in pairs( player.GetAll() ) do
			if v:IsCP() then
				rp.Notify(v, NOTIFY_SUCCESS, "Мэр купил дополнительную броню всем сотрудникам правоохранительных органов!")
			end
		end
	end,
}

MAYOR_Items[ "item_health" ] = {
Name = "Дополнительная здоровье",
Model = "models/Items/HealthKit.mdl",
Description = "Добавляет сотрудникам правоохранительных органов 200 здоровья.",
Price = 300,
BuyFunction = function( ply )
		if nw.GetGlobal( "MAYOR_Purshased")["item_health"] then 
			rp.Notify(ply, NOTIFY_ERROR, "Вы уже купили это улучшение!")
			return
		end

		for k, v in pairs( player.GetAll() ) do
			if v:IsCP() then
				rp.Notify(v, NOTIFY_SUCCESS, "Мэр купил улучшение здоровье всем сотрудникам правоохранительных органов!")
			end
		end
	end,
}

MAYOR_Items[ "item_weapon1" ] = {
Name = "Ассортимент оружия",
Model = "models/Items/item_item_crate_dynamic.mdl",
Description = "Расширенный ассортимент оружия у Роберта.",
Price = 2500,
BuyFunction = function( ply )
		if nw.GetGlobal( "MAYOR_Purshased")["item_weapon1"] then 
			rp.Notify(ply, NOTIFY_ERROR, "Вы уже купили это улучшение!")
			return
		end
	
		for k, v in pairs( player.GetAll() ) do
			if v:IsCP() then
				rp.Notify(v, NOTIFY_SUCCESS, "Мэр купил улучшеный ассортимент оружия у Роберта")
			end
		end
	end,
}

MAYOR_Items[ "item_weapon2" ] = {
Name = "Cпец-средства",
Model = "models/Items/ammocrate_smg1.mdl",
Description = "Расширенный ассортимент спец-средств у Роберта",
Price = 3500,
BuyFunction = function( ply )
		if nw.GetGlobal( "MAYOR_Purshased")["item_weapon2"] then 
			rp.Notify(ply, NOTIFY_ERROR, "Вы уже купили это улучшение!")
			return
		end
		
		for k, v in pairs( player.GetAll() ) do
			if v:IsCP() then
				rp.Notify(ply, NOTIFY_SUCCESS, "Мэр купил улучшеные ассортимент спец-средства у Роберта")
			end
		end
	end,
}

MAYOR_Items[ "item_doublepaycheck" ] = {
Name = "Двойная зарплата для госслужащих",
Model = "models/props/cs_assault/Money.mdl",
Description = "Gives everybody on the server double their default paycheck (before taxes).",
Price = 10000,
BuyFunction = function( ply )
		if nw.GetGlobal( "MAYOR_Purshased")["item_doublepaycheck"] then 
			rp.Notify(ply, NOTIFY_ERROR, "Вы уже купили это улучшение!")
			return
		end

		
		for k, v in pairs( player.GetAll() ) do
			if v:IsCP() then
				rp.Notify(ply, NOTIFY_SUCCESS, "Мэр купил улучшение на удвоеные зарплаты для госслужащих")
			end
		end
	end,
}
--[[
MAYOR_Items[ "item_vendingmachine" ] = {
Name = "Vending Machine",
Model = "models/props_interiors/VendingMachineSoda01a.mdl",
Description = "Will sell energy drinks that gives slight armor. Money goes to the city vault.",
Price = 50,
BuyFunction = function( ply ) 
		local mayorvendingm = ents.Create( "mayor_vendingmachines" )
		mayorvendingm:SetPos( ply:EyePos() + ( ply:GetAimVector() * 50) )
		mayorvendingm:DropToFloor()
		mayorvendingm.MayorItem = true
		mayorvendingm:Spawn()
	end,
}
--]]

----------------------------------------
------------- OTHER ITEMS --------------
------------ USER FRIENDLY -------------
----------------------------------------

--[[

MAYOR_Items[ "item_trashcan" ] = { -- This is an example of a custom entity. You can put any custom entity in the ents.Crate() function. If you have another SF entity (an ATM or vending machine for example), put the entity name there.
Name = "Trash Dumpster",
Model = ADVMayor.Config.TrashcanModel,
Description = "Can be used to 'remove' any prop and approved entities when it touches the trash dumpster.",
Price = 50,
BuyFunction = function( ply ) 
		local mayoritem = ents.Create( "mayor_trashcan" )
		mayoritem:SetPos( ply:EyePos() + ( ply:GetAimVector() * 50) )
		mayoritem:DropToFloor()
		mayoritem.MayorItem = true
		mayoritem:Spawn()
	end,
}]]
