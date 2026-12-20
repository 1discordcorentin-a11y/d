-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/events/events/sh_event_base.lua
local EVENT = {}

EVENT.__index = EVENT

local function ReturnFalse(s, ply) return false end
local function ReturnTrue(s, ply) return true end

local function RemovePlayer(s, ply)
	s:RemovePlayer(ply)
end

local function KeyPress(s, ply, key)
	if s.SpawnProtected[ply] and key != IN_JUMP then
		s:RemoveSpawnProtection(ply)
	end
end

local function ShouldTakeDamage(s, ply, attacker)
	if s.SpawnProtected[ply] then
		return false
	end
end

local function DeathThink(s, ply)
	if ply.NextRespawn and ply.NextRespawn > CurTime() then
		return false 
	end
end

local function PlayerSpawn(s, ply)
	s:SpawnProtect(ply)
	timer.Simple(s.SpawnProtectionTime or 1.25, function()
		if s.SpawnProtected[ply] then
			s:RemoveSpawnProtection(ply)
		end
	end)
end

function EVENT:AddHooks()
	if SERVER then
		self:AddHook("DarkRP.ShouldDisplayKill", ReturnFalse)
		self:AddHook("playerCanChangeTeam", ReturnFalse)
		self:AddHook("PlayerDisconnected", RemovePlayer)
		self:AddHook("Arena.BlockJoin", ReturnTrue)
		if self.DisallowProps then
			self:AddHook("PlayerSpawnProp", ReturnFalse)
		end
		if self.SpawnProtection then
			self.SpawnProtected = {}
			self:AddHook("KeyPress", KeyPress) 
			self:AddHook("PlayerShouldTakeDamage", ShouldTakeDamage)
			self:AddHook("PlayerSpawn", PlayerSpawn)
		end
		if self.DisallowTokenStoreEquip then
			self:AddHook("Tokens.BlockWeaponEquip", ReturnTrue)
			self:AddHook("Gangs.BlockItemEquip", ReturnTrue)
		end
		if self.DisallowInventory then
			self:AddHook("Inventory.ShouldBlock", ReturnTrue)
		end
		self:AddHook("Tokens.BlockBuyItem", ReturnTrue)
		self:AddHook("CanPlayerSuicide", ReturnFalse) 
		self:AddHook("canDropWeapon", ReturnFalse)
		self:AddHook("canBuyCustomEntity", ReturnFalse) 
		self:AddHook("canBuyShipment", ReturnFalse) 
		self:AddHook("canBuyPistol", ReturnFalse)
		self:AddHook("PlayerDeathThink", DeathThink)
		for k, v in pairs(self.HooksToAddOnStart) do
			hook.Add(k, self:GetHookID(), v)
		end
		table.Empty(self.HooksToAddOnStart)
	end
end

function EVENT:SpawnProtect(ply)
	self.SpawnProtected[ply] = true
	ply:SetMaterial("models/shadertest/shader3")
end

function EVENT:RemoveSpawnProtection(ply)
	self.SpawnProtected[ply] = nil
	ply:SetMaterial("")
	if self.AssignPlayerColor then
		self:AssignPlayerColor(ply)
	else
		ply:SetColor(Color(255, 255, 255, 255))
	end
end

function EVENT:ItemStoreHack()
	self:DoToAllPlayers(function(ply)
		ply:StripWeapons()
	end)	
end

function EVENT:Start()
	if !Cloud.QAMode and !Cloud.DevMode then
		self:ItemStoreHack()
	end
	self.IsWon = false
	self.Props = {}
	self:AddHooks()
	self.Started = true
	self.StartTime = CurTime()
	if self.OnStart then
		self:OnStart()
	end
end

function EVENT:CreateProp(model, pos, ang)
    local ent = ents.Create("prop_physics")
    ent:SetModel(model)
    ent:SetPos(pos)
    ent:SetAngles(ang)
    ent:Spawn()
    ent:Activate()
    ent:SetMoveType(MOVETYPE_NONE)
    table.insert(self.Props, ent)
end

function EVENT:RemoveProps()
	if self.Props and istable(self.Props) then
		for k, v in pairs(self.Props) do
			v:Remove()
		end
	end
end

function EVENT:End(winner)
	self.Ended = true
	local count = 0
	self:RemoveProps()
    self:DoToAllPlayers(function(ply) 
		timer.Simple(count, function()
			self:RemovePlayer(ply) 
		end)
		count = count + 0.5
	end)
	self:RemoveHooks()
	self:RemoveTimers()
	self:OnEnd(winner, self.Prize, self.Name)
end

function EVENT:GetPlayers()
	return self.Players
end

function EVENT:PlayerExists(ply)
	return self.Players[ply]
end

function EVENT:IsFull()
	return table.Count(self.Players) >= (self.MaxPlayers or 50)
end

function EVENT:GetMinimumPlayers()
	return self.MinimumPlayers
end

function EVENT:GetName()
	return self.Name
end

function EVENT:EndWithFreeze(winner)
	self:DoToAllPlayers(function(ply)
		if istable(winner) and !table.HasValue(winner, ply) or ply != winner then 
			ply:Freeze(true)	
		end
	end)
	timer.Simple(5, function()
		self:End(self.IsWon and winner)
	end)
end

function EVENT:Won(winner, freezeOthers, t)
	if self.IsWon then return end
	self.IsWon = true
	if freezeOthers then
		self:EndWithFreeze(winner)
	else
		self:End(self.IsWon and winner)
	end

	local reward = self.Prize
	if self.RewardAmount && self.RewardCurrency then
		reward = self.RewardAmount
	end

	if istable(winner) then
		local prize_per_ply = math.floor(reward / #winner)

		if prize_per_ply < 1 then
			prize_per_ply = 0
		end

		for k, v in pairs(winner) do
			if v:Alive() then
				self:WinEffect(v)
			end
			Cloud.Giveaways.Give(v, prize_per_ply, self.RewardCurrency or "rpcash")
			
			v:addMoney(prize_per_ply)
		end
		Cloud.Events.Notify(winner, "You won " .. Cloud.Giveaways.Format(prize_per_ply, self.RewardCurrency or "rpcash") .. "!")
	else
		self:WinEffect(winner)

		Cloud.Giveaways.Give(winner, reward, self.RewardCurrency or "rpcash")

		Cloud.Events.Notify(winner, "You won " .. Cloud.Giveaways.Format(reward, self.RewardCurrency or "rpcash") .. "!")
	end

	if istable(winner) then
		if t then
			Cloud.Events.NotifyAll("The " .. t .. " team has won the event!")
		end
	else
		Cloud.Events.NotifyAll(winner:Nick() .. " has won the event!")
	end
end

function EVENT:DoToAllPlayers(func)
    for k, v in pairs(self.Players) do
        if !IsValid(k) then continue end
        func(k)
    end
end

function EVENT:AddTimer(name, delay, reps, func) 
	if !self.Timers then
		self.Timers = {}
	end

	if self.Timers[name] then
		timer.Remove(name)
	end

	self.Timers[name] = true

	local id = self:GetHookID() .. "." .. name
	timer.Create(id, delay, reps, function(...)
		if !self || self.Ended || !self.Timers[name] || self.IsWon then
			timer.Remove(id)
			return
		end

		func()
	end)
end

function EVENT:RemoveTimers()
	if self.Timers then
		for name, _ in pairs(self.Timers) do
			timer.Remove(name)
			self.Timers[name] = nil
		end
	end
end

function EVENT:NotifyPlayers(msg)
	Cloud.Events.Notify(table.GetKeys(self.Players), msg)
end

function EVENT:WinEffect(ply)
	local effect = EffectData() 
	effect:SetOrigin( ply:GetPos() + Vector( 0, 0, 30 ) )
	//util.Effect( "cool_effect", effect, true, true )
	ply:EmitSound("vo/coast/odessa/female01/nlo_cheer03.wav")
end

local playerSize = 35
function EVENT:TeleportPlayers(xMin, yMin, xMax, yMax, z)
	local firstPos = Vector(xMin, yMin, z)
    local lastPos = firstPos
    self:DoToAllPlayers(function(k)
        local nextPos = Vector(lastPos.x + playerSize, lastPos.y, z)
        if nextPos.x >= xMax then
            nextPos.x = xMin
            nextPos.y = lastPos.y + playerSize
        end
        if nextPos.y >= yMax then
            nextPos = firstPos
			nextPos.z = 0
        end
        lastPos = nextPos
		if k:isArrested() then
			k:unArrest()
			timer.Simple(0.1, function()
        		k:SetPos(nextPos)
			end)
		else
        	k:SetPos(nextPos)
		end

		if !k:Alive() then
			k:Spawn()
		end
    end)
end

function EVENT:GetRandomPosition()
	local xMin, yMin, xMax, yMax, z = unpack(self.Spawn)
	return Vector(math.random(xMin, xMax), math.random(yMin, yMax), z)
end

function EVENT:GetHookID()
	return "Events." .. self:GetName()
end

function EVENT:AddHook(eventName, func)
	self.Hooks[eventName] = self:GetHookID()
	local function HookFunc(...)
		local args = {...}
		local should_run = true
		for k, v in pairs(args) do
			if (isentity(v) and v:IsPlayer() and !self:PlayerExists(v)) then
				should_run = false
				break
			end
		end
		if should_run then
			return func(self, ...)
		end
	end	
	if !self.Started then
		self.HooksToAddOnStart[eventName] = HookFunc
	else
		hook.Add(eventName, self:GetHookID(), HookFunc) 
	end
end

function EVENT:RemoveHooks()
	for event, id in pairs(self.Hooks) do
		print("Events | Removing hook " .. event .. ": " .. id)
		hook.Remove(event, id)
	end
end

function EVENT:Join(ply)
	self.Players[ply] = true

	if ply:InVehicle() then
		ply:ExitVehicle()
	end

	ply:SetNetVar("inEvent", true)

	self:OnJoin(ply)
	if ply.Camo then
		Camo.Disable(ply)
	end

	if ply:GetNetVar("cloaked") then
		ply:SetNoDraw(false)
		ply:SetNotSolid(false)
		ply:SetNetVar("cloaked", nil)

		for k, v in pairs(ply:GetWeapons()) do
			if IsValid(v) then
				v:SetNoDraw(false)
			end
		end
	end

	Cloud.Disguise.Remove(ply)
end

function EVENT:CanJoin(ply)
	return !self:PlayerExists(ply) and !self:IsFull()
end

function EVENT:OnJoin(ply)
	print("On join not overwrriten")
	--overwrite
end

function EVENT:RemovePlayer(ply)
	ply:SetNetVar("inEvent", nil)
	self.Players[ply] = nil
	if self.OnPlayerRemoved then
		self:OnPlayerRemoved(ply)
	end
	if IsValid(ply) then
		if ply.VoiceMuted then
			ply.VoiceMuted = nil
		end
		if self.Started then
			ply:KillSilent()
			timer.Simple(0.25, function()
				if IsValid(ply) then
					ply:Spawn()
				end
			end)
		end
		if self.SpawnProtection || ply.InEventTeam then
			ply:SetMaterial("")
        	ply:SetColor(Color(255, 255, 255, 255))
		end
	end
end

function EVENT:HasEnoughPlayers()
	return table.Count(self:GetPlayers()) >= self:GetMinimumPlayers()
end

function Cloud.Events.Wrap(tbl)
    tbl.Hooks = {}
    tbl.HooksToAddOnStart = {}
    tbl.Players = {}
	return setmetatable(tbl, EVENT)
end
