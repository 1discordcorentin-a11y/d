-- oink.industries
-- lua source: lua/entities/darkrp_moneypot.lua
--[[
    Dark-RP specific Moneypot
    Copyright (c) 2010-2014 Lex Robinson
    This code is freely available under the MIT License
--]]

AddCSLuaFile();

ENT.Type            = "anim"
ENT.PrintName       = "DarkRP Money Pot"
ENT.Information     = "Allows you to collect DarkRP money into a pot"
ENT.Author          = "Lexi"
ENT.Spawnable       = true
ENT.AdminSpawnable  = true
ENT.Category        = "DarkRP"

DEFINE_BASECLASS("base_moneypot");

if (CLIENT) then return; end

--------------------------------------
--                                  --
--  Overridables for customisation  --
--                                  --
--------------------------------------

local outlet = Vector(0, 0, 17)

-- The network integer is an overlay/Wire output, never a source of funds.
-- A duplicated pot cannot own the originals: each bag must point back to this pot.
local function contents(pot)
	local total, settled = 0, true
	for index, bag in backipairs(pot.cashNotes) do
		if not IsValid(bag) or bag:IsMarkedForDeletion() or bag.groundCashContainer ~= pot then
			table.remove(pot.cashNotes, index)
		else
			total = total + bag:Getamount()
			if not DarkRP.isGroundCashAvailable(bag, pot) then settled = false end
		end
	end
	return total, settled
end

local function update(pot, delta, pl)
	local total, settled = contents(pot)
	if not settled then return end
	if delta == nil and total == pot:GetDTInt(0) then return end
	pot:SetDTInt(0, total)
	pot:UpdateOverlay()
	pot:UpdateWireOutputs(delta or 0, pl)
end

function ENT:Initialize()
	self.cashNotes = {}
	self:SetDTInt(0, 0)
	BaseClass.Initialize(self)
end

function ENT:AddMoney()
	return false -- No external numeric deposit can establish ownership of ground cash.
end

function ENT:StartTouch(bag)
	if not DarkRP or not DarkRP.isGroundCashAvailable or not IsValid(bag) or bag:GetClass() ~= "spawned_money" then return end
	if self.cashBusy or self:IsMarkedForDeletion() or not DarkRP.isGroundCashAvailable(bag) then return end
	if (bag.MoneyPotPause or 0) > CurTime() or IsValid(bag:GetParent()) or constraint.HasConstraints(bag) then return end
	local total, settled = contents(self)
	local amount = bag:Getamount()
	if not settled or not IsValid(bag:GetPhysicsObject()) or total + amount > 2147483647 then return end

	bag.groundCashContainer = self
	table.insert(self.cashNotes, bag)
	-- Do not change physics during StartTouch. Ownership already excludes settlement.
	timer.Simple(0, function()
		if not IsValid(self) or not IsValid(bag) or bag.groundCashContainer ~= self then return end
		local phys = bag:GetPhysicsObject()
		if IsValid(phys) then phys:EnableMotion(false) end

		bag:PushNoDraw(self)
		bag:SetNotSolid(true)
		bag:SetMoveType(MOVETYPE_NONE)
		bag:SetPos(self:LocalToWorld(outlet))
		bag:SetParent(self)
	end)
	update(self, amount, bag.LastPickup and bag.LastPickup.ent)
end

local function release(pot, bag, pos)
	if not IsValid(bag) or bag:IsMarkedForDeletion() or bag.groundCashContainer ~= pot then return 0 end
	bag.MoneyPotPause = CurTime() + 5
	bag:SetParent(nil)
	bag:SetMoveType(MOVETYPE_VPHYSICS)
	bag:SetPos(pos)
	-- Parenting moves the entity, not its VPhysics body. Reset both at the outlet.
	local phys = bag:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetPos(pos)
		phys:SetAngles(bag:GetAngles())
		phys:EnableMotion(true)
		phys:SetVelocityInstantaneous(vector_origin)
		phys:SetAngleVelocityInstantaneous(vector_origin)
	end

	bag:SetNotSolid(false)
	bag:PopNoDraw(pot)
	bag.groundCashContainer = nil
	bag:PhysWake()
	return bag:Getamount()
end

function ENT:SpawnAmount(amount)
	if self.cashBusy or not gamestate or gamestate.cashReady ~= true or gamestate.lock then return end
	if type(amount) ~= "number" or amount % 1 ~= 0 or amount <= 0 then return end
	local total, settled = contents(self)
	if not settled then return end
	local remaining = math.min(amount, total)
	if remaining <= 0 then return end
	local whole, split = {}, nil
	for _, bag in ipairs(self.cashNotes) do
		local value = bag:Getamount()
		if value > remaining then split = bag break end
		table.insert(whole, bag)
		remaining = remaining - value
		if remaining == 0 then break end
	end

	self.cashBusy = true
	local pos = self:LocalToWorld(outlet)
	if amount >= total and #whole > 1 then
		local handled = DarkRP.bundleStoredGroundCash(whole, self, pos, function(ok, paid)
			if not IsValid(self) or self:IsMarkedForDeletion() then return end
			if ok then self.cashNotes = {} end
			update(self, ok and -paid or 0)
			self.cashBusy = nil
		end)
		if handled then return end
	end

	local function finish(ok)
		if not IsValid(self) or self:IsMarkedForDeletion() then return end
		local paid = 0
		if ok then
			paid = remaining
			for _, bag in ipairs(whole) do paid = paid + release(self, bag, pos) end
		end
		update(self, -paid)
		self.cashBusy = nil
	end
	if split then
		DarkRP.splitStoredGroundCash(split, self, remaining, pos, finish)
	else
		finish(true)
	end
end

function ENT:Think()
	-- Expiry, cleanup and reconciliation can change the physical holdings asynchronously.
	if (self.nextCashCheck or 0) <= CurTime() then
		self.nextCashCheck = CurTime() + .5
		update(self)
	end
	return BaseClass.Think(self)
end

function ENT:OnRemove()
	self.cashBusy = true
	local pos = self:LocalToWorld(outlet)
	for _, bag in ipairs(self.cashNotes or {}) do release(self, bag, pos) end
	BaseClass.OnRemove(self)
end
--------------------------------------
--                                  --
--        Duplicator support        --
--                                  --
--------------------------------------

function MakeMoneyPot(ply, pos, angles, model, data)
    ply = IsValid(ply) and ply or nil;
    if (ply and not ply:CheckLimit("moneypots")) then
        return false;
    end
    data = data or {
        Pos   = pos,
        Angle = angles,
    };
    data.Class = "darkrp_moneypot";
    local box  = duplicator.GenericDuplicatorFunction(ply, data);
    if (not box) then
        -- uh oh
        -- Run the various duplicator tests to see what's wrong
        local isa = duplicator.IsAllowed(data.Class)        and "yes" or "no";
        local isv = IsValid(ents.Create(data.Class))        and "yes" or "no";
        -- uh, do we exist?
        local drp = scripted_ents.Get('darkrp_moneypot')    and "yes" or "no";
        local bas = scripted_ents.Get('base_moneypot')      and "yes" or "no";
        local old = scripted_ents.Get('gmod_wire_moneypot') and "yes" or "no";
        error("Something's gone wrong! Debug: Allowed: " .. isa .. " Valid: " .. isv .. " Exist Derived: " .. drp .. " Exist Base: " .. bas .. " Exist Old: " .. old);
    end

    -- This sets it's own model by default, but if someone wants to override ..?
    --[[
    if (model) then
        box:SetModel(model);
    end
    --]]
    if (ply) then
        box:SetPlayer(ply);
        ply:AddCount("moneypots", box);
    end
	-- Advanced duplicator data can contain private Lua fields and old DT values.
	box.cashNotes, box.cashBusy, box.DoSpawn = {}, nil, false
	update(box, 0)
    return box;
end

duplicator.RegisterEntityClass("darkrp_moneypot",    MakeMoneyPot, "Pos", "Angle", "Model", "Data");
duplicator.RegisterEntityClass("gmod_wire_moneypot", MakeMoneyPot, "Pos", "Angle", "Model", "Data");

