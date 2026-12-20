-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_base_commodity.lua
ITEM.CanUse = false
ITEM.Entity = "base_commodity"
ITEM.CountClass = "base_commodity"
ITEM.HasVariations = true

function ITEM:Spawn(ply)
	local wep = ents.Create(self.Entity)
	if not IsValid(wep) then return end
	local trace = {}
	trace.start = ply:EyePos()
	trace.endpos = trace.start + ply:GetAimVector() * 85
	trace.filter = ply
	local tr = util.TraceLine(trace)
	wep:SetPos(tr.HitPos + Vector(0, 0, 10))
	if self.Variations && self.Variations[self.Class] then
		if self.Variations[self.Class].model then
			wep.Model = self.Variations[self.Class].model
		end
		if self.Variations[self.Class].scale then
			wep:SetModelScale(self.Variations[self.Class].scale)
		end
		if self.Variations[self.Class].color then
			wep:SetColor(self.Variations[self.Class].color)
		end
		if self.Variations[self.Class].material then
			wep:SetMaterial(self.Variations[self.Class].material)
		end
	end
	wep:Spawn()
	if self.Stackable then
		wep:SetAmount(self:GetAmount())
	end
	wep.ItemClass = self.Class
	wep.CountClass = self.CountClass
	wep.CreatedAt = self.CreatedAt
	return wep
end

function ITEM:Save(ply, slot, amount, class, model)
    self:ParseData({entity=self.Entity, model= model || self.Model, amount=amount, class=class || self.Class})
	if self.ShouldSave then
		Cloud.MySQL.Q("INSERT INTO inventory (steamid, entity, model, amount, slot, class) VALUES (?, ?, ?, '"..amount.."', '"..slot.."', ?)", ply:SteamID64(), self.Entity, model || self.Model, class || self.Class, false)
	end
	return self
end

function ITEM:SaveEnt(ply, ent, slot)
	local amount_taken = 1
	local model = ent:GetModel() || self.Model
	local class = ent.ItemClass || self.Class
	if self.Stackable then
		local maxStack = self:GetMaxStack(ply)
		if ent:GetAmount() > maxStack then
			ent:SetAmount(ent:GetAmount() - maxStack)
			amount_taken = maxStack
		else
			amount_taken = ent:GetAmount()
			ent:Remove()
		end
	else
		ent:Remove()
	end
	if self.ShouldSave then
		return self:Save(ply, slot, amount_taken, class, model)
	else
    	self:ParseData({entity=self.Entity, model=model, amount=amount_taken, class=class})
		return self
	end
end
