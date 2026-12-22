-- oink.industries
-- lua source: addons/rp_bar/lua/autorun/rp_bar.lua
RPBar = RPBar or {}
local B = RPBar
B.Path = "models/gmodrp/bar/"
B.Types = {
    beer = {name = "Пиво", station = "Пивная станция", part = "beer_handle", pivot = Vector(0, -2, 53), outlet = Vector(0, -6, 49.8), y = -6, seconds = 4.5, color = Color(224, 150, 32), bottom = .65, height = 6.55, radius = 2.27},
    wine = {name = "Вино", station = "Винная бочка", part = "wine_handle", pivot = Vector(0, -8, 49), outlet = Vector(0, -10, 46.5), y = -10, seconds = 3.5, color = Color(125, 20, 42), bottom = 4.3, height = 2.8, radius = 1.75},
    whiskey = {name = "Виски", station = "Бутыль виски", part = "whiskey_bottle", pivot = Vector(0, 6, 51), outlet = Vector(0, 0, 14.3), y = -8, seconds = 3, color = Color(188, 90, 24), bottom = .75, height = 3.4, radius = 2.05, bottle = true},
    vodka = {name = "Водка", station = "Бутыль водки", part = "vodka_bottle", pivot = Vector(0, 6, 51), outlet = Vector(0, 0, 14.3), y = -8, seconds = 2.5, color = Color(195, 224, 239), bottom = .85, height = 1.85, radius = 1.1, bottle = true}
}
B.Actions = {move = 0, valve = 1, serve = 2, close = 3}
B.Alcohol = {beer = 36, wine = 54, whiskey = 72, vodka = 90}
B.SoberTime = 240
B.Supplies = {
    beer = {name = "Пивной кег", capacity = 12, refill = 4},
    wine = {name = "Бочонок вина", capacity = 10, refill = 3},
    whiskey = {name = "Запас виски", capacity = 12, refill = 4},
    vodka = {name = "Запас водки", capacity = 10, refill = 3}
}

function B.CanServe(ent)
    return ent:GetFill() >= .8 or (ent:GetStock() <= 0 and ent:GetFill() > .001)
end

function B.GetDrunkLevel(ply)
    local remaining = math.max(0, ply:GetNWFloat("RPBarDrunkUntil", 0) - CurTime())
    if eventmenu and eventmenu.EffectsDisabled(ply) then return 0, remaining end
    return math.Clamp(remaining / B.SoberTime, 0, 1), remaining
end

hook.Add("SetupMove", "RPBar.Alcohol", function(ply, move)
    if not ply:Alive() or ply:InVehicle() or ply:GetMoveType() ~= MOVETYPE_WALK then return end
    local level = B.GetDrunkLevel(ply)
    if level <= 0 then return end
    local forward, side = move:GetForwardSpeed(), move:GetSideSpeed()
    if forward == 0 and side == 0 then return end
    local strength = level^1.4
    local angle = math.sin(CurTime()*2.2 + ply:EntIndex()) * strength * .45
    local sin, cos = math.sin(angle), math.cos(angle)
    move:SetForwardSpeed(forward*cos-side*sin)
    move:SetSideSpeed(forward*sin+side*cos)
    move:SetMaxClientSpeed(move:GetMaxClientSpeed()*(1-strength*.3))
end)

properties.Add("rp_bar_remove", {
    MenuLabel = "Убрать стол",
    Order = 900,
    MenuIcon = "icon16/bin.png",
    Filter = function(_, ent, ply)
        return IsValid(ent) and ent.IsBarStation and IsValid(ply) and ent:Getowning_ent() == ply
    end,
    Action = function(self, ent)
        self:MsgStart()
        net.WriteEntity(ent)
        self:MsgEnd()
    end,
    Receive = function(self, _, ply)
        local ent = net.ReadEntity()
        if not self:Filter(ent, ply) or not properties.CanBeTargeted(ent, ply) then return end
        ent:Remove()
    end
})

hook.Add("GravGunPunt", "RPBar.Station", function(_, ent)
    if IsValid(ent) and (ent.IsBarStation or ent.IsBarSupply) then return false end
end)

function B.Finite(value)
    return isnumber(value) and value == value and value > -math.huge and value < math.huge
end

function B.CanWork(ply)
    return not TEAM_BARTENDER or ply:Team() == TEAM_BARTENDER
end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("rp_bar/client.lua")
    for _, path in ipairs({"models/gmodrp/bar/", "materials/models/gmodrp/bar/", "sound/gmodrp/bar/"}) do
        for _, name in ipairs(file.Find(path .. "*", "GAME")) do
            resource.AddSingleFile(path .. name)
        end
    end
    util.AddNetworkString("rp_bar_open")
    util.AddNetworkString("rp_bar_action")
    B.Sessions = B.Sessions or {}

    hook.Add("OnPhysgunPickup", "RPBar.Supply", function(ply, ent)
        if IsValid(ent) and ent.IsBarSupply then ent.BarCarrier = ply end
    end)

    hook.Add("PhysgunDrop", "RPBar.Supply", function(_, ent)
        if not IsValid(ent) or not ent.IsBarSupply then return end
        ent.BarCarrier = nil
        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
    end)

    net.Receive("rp_bar_action", function(_, ply)
        local ent = net.ReadEntity()
        local action = net.ReadUInt(2)
        local x, y = net.ReadFloat(), net.ReadFloat()
        if not IsValid(ent) or not ent.IsBarStation or not B.Finite(x) or not B.Finite(y) then return end
        if ent:GetOperator() ~= ply then return end
        if action ~= B.Actions.close and action ~= B.Actions.valve then
            if (ply.BarNextAction or 0) > CurTime() then return end
            ply.BarNextAction = CurTime() + .05
        end
        ent:BarAction(ply, action, x, y)
    end)

    hook.Add("StartCommand", "RPBar.Session", function(ply, cmd)
        if ply.BarUseBlocked then
            if not cmd:KeyDown(IN_USE) then ply.BarUseBlocked = nil end
            cmd:RemoveKey(IN_USE)
        end
        local ent = B.Sessions[ply]
        if not IsValid(ent) or ent:GetOperator() ~= ply then return end
        cmd:ClearMovement()
        cmd:ClearButtons()
    end)

    for _, event in ipairs({"PlayerDeath", "PlayerDisconnected", "PlayerEnteredVehicle", "OnPlayerChangedTeam"}) do
        hook.Add(event, "RPBar.Session", function(ply)
            local ent = B.Sessions[ply]
            if IsValid(ent) then ent:EndSession() end
        end)
    end

    hook.Add("PlayerDeath", "RPBar.Sober", function(ply)
        ply:SetNWFloat("RPBarDrunkUntil", 0)
    end)

    function B.Drink(ply, kind, portion)
        local _, remaining = B.GetDrunkLevel(ply)
        local dose = (B.Alcohol[kind] or B.Alcohol.beer) * math.Clamp(portion or 1, 0, 1)
        ply:SetNWFloat("RPBarDrunkUntil", CurTime() + math.min(B.SoberTime, remaining + dose))
        ply:EmitSound("npc/barnacle/barnacle_gulp1.wav", 55, 110)
    end
else
    include("rp_bar/client.lua")
end

for kind, data in pairs(B.Types) do
    scripted_ents.Register({Type = "anim", Base = "rp_bar_station", PrintName = data.station, Category = "Micvol’s alco", Spawnable = true, AdminOnly = true, DrinkKind = kind}, "rp_bar_" .. kind)
    scripted_ents.Register({Type = "anim", Base = "rp_bar_supply", PrintName = B.Supplies[kind].name, Category = "Micvol’s alco", Spawnable = true, AdminOnly = true, DrinkKind = kind}, "rp_bar_supply_" .. kind)
end

