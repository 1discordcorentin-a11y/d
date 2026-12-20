-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/zpiz/util/player/sh_player.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/

zpiz = zpiz or {}
zpiz.Player = zpiz.Player or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

// Does the player have the correctjob
function zpiz.Player.IsPizzaChef(ply)
	if zpiz.config.Jobs and table.Count(zpiz.config.Jobs) > 0 then
		if zpiz.config.Jobs[zclib.Player.GetJob(ply)] then
			return true
		else
			return false
		end
	else
		return true
	end
end

function zpiz.Player.CanInteract(ply,ent)
	if zpiz.Player.IsPizzaChef(ply) == false then return false end
	if zpiz.config.EquipmentSharing then return true end
	if ent.IsPublicEntity then return true end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 75407c47873d760a24d227c5d1c88cdfb27efd503ba9bc878f3eb2e441dc9e53
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

	if zclib.Player.IsOwner(ply, ent) then
		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 323606cd4120506fe077e6a4611d666775e3ea121860fcf81ee6e1bd0602d285

function zpiz.Player.GetNearPizzaChef(ent)
	local cook = false
	for k, v in pairs(zclib.Player.List) do
		if not IsValid(v) then continue end
		if not v:IsPlayer() then continue end
		if not v:Alive() then continue end
		if zclib.util.InDistance(v:GetPos(), ent:GetPos(), 300) == false then continue end
		if zpiz.Player.CanInteract(v,ent) then
			cook = v
			break
		end
	end
	return cook
end

// Returns how many valid ingredients the player has currently spawned
function zpiz.Player.ReachedIngredientLimit(ply)
	ply.zpiz_SpawnedIngredients = ply.zpiz_SpawnedIngredients or {}

	local count = 0
	for k,v in pairs(ply.zpiz_SpawnedIngredients) do
		if IsValid(v) then
			count = count + 1
		end
	end
	return count >= zpiz.config.Ingredient.Limit
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

