-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/item_functions.lua
Tokens.ItemFunctions = Tokens.ItemFunctions or {}

local function Armor(ply, value)
    if ply:Armor() < (ply:Armor() + value) then
        ply:SetArmor(ply:Armor() + value)
    end
end

local function Health(ply, value)
    if ply:Health() < (100 + value) then
        ply:SetHealth(ply:Health() + value)
    end
end

function Tokens.ItemFunctions.Health(value)
    return function(ply) Health(ply, value) end
end

function Tokens.ItemFunctions.Armor(value)
    return function(ply) Armor(ply, value) end
end

function Tokens.ItemFunctions.Ammo(value)
    return function(ply) 
		ply:GiveAmmo(value, 'ar2')
		ply:GiveAmmo(value, 'smg1')
		ply:GiveAmmo(value, 'pistol')
		ply:GiveAmmo(value, 'SniperPenetratedRound')
		ply:GiveAmmo(value, 'buckshot')
		ply:GiveAmmo(value, '357')
	end
end

function Tokens.ItemFunctions.SetHealth(value)
    return function(ply) ply:SetHealth(value) end
end

function Tokens.ItemFunctions.SetArmor(value)
    return function(ply) ply:SetArmor(value) end
end

function Tokens.ItemFunctions.DarkRPMoney(value)
    return function(ply) ply:addMoney(value) end
end

function Tokens.ItemFunctions.JumpPower(value)
    return function(ply) ply:SetJumpPower(value) end
end

function Tokens.ItemFunctions.RunSpeed(value)
    return function(ply) ply:SetRunSpeed(value) end
end

function Tokens.ItemFunctions.GiveWeapon(class)
    return function(ply) 
		if (ply:GetNetVar("inArena") || ply:InEvent()) then return end
		ply:Give(class) 
	end
end

function Tokens.ItemFunctions.GiveRank(rank)
    return function(ply) 
		if Tokens.CFG.RankBenefits[rank] && Tokens.CFG.RankBenefits[rank].money then
			ply:addMoney(Tokens.CFG.RankBenefits[rank].money)
		end
		RunConsoleCommand("cga", "setgroup", ply:SteamID(), rank) 
	end
end

function Tokens.ItemFunctions.GiveMoney(money)
    return function(ply) ply:addMoney(money) end
end

function Tokens.ItemFunctions.GiveSkillPoints(amount)
    return function(ply) Cloud.Skills.AddPoints(ply, amount, function() Cloud.Skills.UpdateClientSP(ply) end) end
end

function Tokens.ItemFunctions.SpawnEntity(entName)
    return function(ply)
        local ent = ents.Create(entName) 
        local trace = {}
        trace.start = ply:EyePos()
        trace.endpos = trace.start + ply:GetAimVector() * 85
        trace.filter = ply
        local tr = util.TraceLine(trace) 
        ent.dt = ent.dt or {}
        ent.dt.owning_ent = ply
        if ent.Setowning_ent then ent:Setowning_ent(ply) end
        ent:SetPos(tr.HitPos)
        ent.SID = ply.SID
        ent:Spawn()
        local phys = ent:GetPhysicsObject()
        if phys:IsValid() then phys:Wake() end
    end
end
