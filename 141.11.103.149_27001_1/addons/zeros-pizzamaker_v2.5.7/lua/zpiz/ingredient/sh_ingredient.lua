-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/zpiz/ingredient/sh_ingredient.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c

zpiz = zpiz or {}
zpiz.Ingredient = zpiz.Ingredient or {}

function zpiz.Ingredient.GetData(id)
	return zpiz.config.Ingredients[id]
end

function zpiz.Ingredient.GetName(id)
	local dat = zpiz.Ingredient.GetData(id)
	if dat then
		return dat.name
	else
		return "Unkown"
	end
end

function zpiz.Ingredient.GetModel(id)
	local dat = zpiz.Ingredient.GetData(id)
	if dat then
		return dat.model
	else
		return "Unkown"
	end
end

function zpiz.Ingredient.GetIcon(id)
	local dat = zpiz.Ingredient.GetData(id)
	if dat then
		return dat.icon
	else
		return zpiz.materials["zpiz_circle"]
	end
end

function zpiz.Ingredient.GetColor(id)
	local dat = zpiz.Ingredient.GetData(id)
	if dat then
		return dat.color
	else
		return color_white
	end
end

function zpiz.Ingredient.GetPrice(id)
	local dat = zpiz.Ingredient.GetData(id)
	if dat then
		return dat.price
	else
		return 0
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

function zpiz.Ingredient.GetLimit(id)
	local dat = zpiz.Ingredient.GetData(id)
	if dat && isnumber(dat.limit) then
		return dat.limit
	else
		return 5
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

