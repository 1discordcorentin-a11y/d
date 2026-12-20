-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/zpiz/pizza/sh_pizza.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

zpiz = zpiz or {}
zpiz.Pizza = zpiz.Pizza or {}

function zpiz.Pizza.GetData(id)
	return zpiz.config.Pizza[id]
end

function zpiz.Pizza.GetName(id)
	local dat = zpiz.Pizza.GetData(id)
	if dat then
		return dat.name
	else
		return "Unkown"
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c

function zpiz.Pizza.GetDesc(id)
	local dat = zpiz.Pizza.GetData(id)
	if dat then
		return dat.desc
	else
		return "Unkown"
	end
end

function zpiz.Pizza.GetBakeTime(id)
	local dat = zpiz.Pizza.GetData(id)
	if dat then
		return dat.time
	else
		return 10
	end
end

function zpiz.Pizza.GetHealth(id)
	local dat = zpiz.Pizza.GetData(id)
	if dat then
		return dat.health
	else
		return 0
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 19073c703221468091b04370891c596a5217a805fdda00d675349e75b957fa7d

function zpiz.Pizza.GetHealthCap(id)
	local dat = zpiz.Pizza.GetData(id)
	if dat then
		return dat.health_cap
	else
		return 0
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

function zpiz.Pizza.GetRecipe(id)
	local dat = zpiz.Pizza.GetData(id)
	if dat then
		return dat.recipe
	else
		return {}
	end
end

// Returns a random pizza according to the provided chance var
function zpiz.Pizza.GetRandom()
	local PizzaPool = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

	for k, v in pairs(zpiz.config.Pizza) do
		for i = 1, v.chance do
			table.insert(PizzaPool, k)
		end
	end

	local pizza = PizzaPool[math.random(#PizzaPool)]

	return pizza
end

// Returns the price of the pizza + ingredient cost
function zpiz.Pizza.GetPrice(pizzaID)
	local pizzaData = zpiz.config.Pizza[pizzaID]
	if pizzaData == nil then return 0 end

	local pizzaprice = zpiz.Ingredient.GetPrice(ZPIZ_ING_DOUGH) + pizzaData.price
	for ing_id, ing_amount in pairs(zpiz.Pizza.GetRecipe(pizzaID)) do
		if (ing_amount > 0) then
			pizzaprice = pizzaprice + (zpiz.Ingredient.GetPrice(ing_id) * ing_amount)
		end
	end

	return pizzaprice
end

function zpiz.Pizza.GetIcon(id)
	local dat = zpiz.Pizza.GetData(id)
	if dat then
		return dat.icon
	else
		return zpiz.materials["zpiz_circle"]
	end
end

