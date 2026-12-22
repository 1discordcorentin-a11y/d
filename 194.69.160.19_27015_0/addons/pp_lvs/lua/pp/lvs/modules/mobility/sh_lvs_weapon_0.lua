-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/mobility/sh_lvs_weapon.lua
local M=PPAirMobility
M.WeaponHelicopters=M.WeaponHelicopters or setmetatable({},{__mode="k"})

function M.RopeWeaponIndex(heli)
    if not IsValid(heli) then return end
    for index,weapon in ipairs(heli.WEAPONS and heli.WEAPONS[1] or {}) do
        if weapon.PPAirMobilityRope then return index end
    end
end

function M.EnsureRopeWeapon(heli)
	if not M.CollectiveAllowed(heli)
        or not isfunction(heli.AddWeapon) or not istable(heli.WEAPONS) then return end
    if M.RopeWeaponIndex(heli) then return end

    heli.WEAPONS=table.Copy(heli.WEAPONS)
    heli:AddWeapon({
        PPAirMobilityRope=true,
        PrintName="Corde de rappel",
        Icon=((PP and PP.UI and PP.UI.IconMaterial and PP.UI.IconMaterial("rope","pp_air_mobility/rope.png","smooth mips")) or Material("pp_air_mobility/rope.png","smooth mips")),
        Ammo=-1,Delay=.25,HeatRateUp=0,HeatRateDown=1,UseableByAI=false,
        StartAttack=function(ent)
            if not SERVER or not IsValid(ent) or not M.Deploy then return end
            local seat=ent:GetDriverSeat()
            local p=IsValid(seat) and seat:GetDriver()
            if not IsValid(p) or not p:IsPlayer() or p:GetVehicle()~=seat then return end

            if (ent.PPRopeNextToggle or 0)>CurTime() then return end
            ent.PPRopeNextToggle=CurTime()+.5
            M.Deploy(p,ent)
        end,
        Attack=function() end,
    },1)
end

local function hasWeaponMethods(ent)
    return IsValid(ent) and isfunction(ent.InitWeapons) and isfunction(ent.AddWeapon)
end

function M.PatchHelicopterWeapon(heli)
	if not hasWeaponMethods(heli) or not M.CollectiveAllowed(heli) then return end
    M.WeaponHelicopters[heli]=true

    if heli.InitWeapons~=heli.PPRopeInitWeaponsWrapper then
        local original=heli.InitWeapons
        local wrapper=function(ent,...)
            original(ent,...)
            M.EnsureRopeWeapon(ent)
        end
        heli.PPRopeInitWeaponsWrapper=wrapper
        heli.InitWeapons=wrapper
    end
    M.EnsureRopeWeapon(heli)
end

local pending
local function patchPending()
    local batch=pending
    pending=nil
    for ent in pairs(batch) do
        if hasWeaponMethods(ent) then
            local ok,err=pcall(M.PatchHelicopterWeapon,ent)
            if not ok then ErrorNoHalt("[LVS] Arme de corde : "..tostring(err).."\n") end
        end
    end
end

local function created(ent)
    if not IsValid(ent) then return end
	-- Le moteur peut annoncer une création avant que la classe soit connue.
	local class = ent:GetClass()
	if class and class ~= "" and not M.Config.Transports[class] then return end
    if pending then
        pending[ent]=true
    else
        pending={[ent]=true}
        timer.Simple(0,patchPending)
    end
end
local function discover()
	for class in pairs(M.Config.Transports) do
		for _, ent in ipairs(ents.FindByClass(class)) do M.PatchHelicopterWeapon(ent) end
	end
end
hook.Add("OnEntityCreated","PP.Rope.LVSWeapon",created)
if CLIENT then hook.Add("NetworkEntityCreated","PP.Rope.LVSWeapon",created) end
hook.Add("InitPostEntity","PP.Rope.LVSWeapon",discover)
hook.Add("OnReloaded","PP.Rope.LVSWeapon",discover)
timer.Simple(0,discover)

timer.Create("PP.Rope.LVSWeapon",1,0,function()
    for heli in pairs(M.WeaponHelicopters) do
		if not M.CollectiveAllowed(heli) then
			M.WeaponHelicopters[heli] = nil
		elseif heli.PPRopeInitWeaponsWrapper ~= heli.InitWeapons or not M.RopeWeaponIndex(heli) then
			M.PatchHelicopterWeapon(heli)
		end
    end
end)

