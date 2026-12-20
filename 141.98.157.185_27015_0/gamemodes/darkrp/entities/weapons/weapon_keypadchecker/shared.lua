-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_keypadchecker/shared.lua
AddCSLuaFile()

if SERVER then
    AddCSLuaFile("cl_init.lua")

    util.AddNetworkString("DarkRP_keypadData")
end

SWEP.Base = "weapon_base"

SWEP.PrintName = "Admin Keypad Checker"
SWEP.Author = "wilton/retard DarkRP Developers"
SWEP.Instructions = "Left click on a keypad or fading door to check it\nRight click to clear"
SWEP.Slot = 5
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.ViewModelFlip = false
SWEP.Primary.ClipSize = 0
SWEP.Primary.Ammo = ""
SWEP.Secondary.Ammo = ""

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "DarkRP (Utility)"

SWEP.HoldType = "normal"
SWEP.ViewModel = Model("models/weapons/c_pistol.mdl")
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.IconLetter = ""

SWEP.ViewModel = "models/weapons/c_pistol.mdl"
SWEP.UseHands = true

local function GetFadingDoors(ply, key)
    local doors = {}
    for k, v in ipairs(ents.FindByClass("prop_physics")) do
        if v.isFadingDoor && v:CPPIGetOwner() == ply then
            table.insert(doors, v)
        end
    end
    return doors
end

/*
    Gets which entities are controlled by which keyboard keys
*/
local function getTargets(keypad, keyPass, keyDenied, delayPass, delayDenied)
    local targets = {}

    for k,v in pairs(GetFadingDoors(keypad:CPPIGetOwner())) do
        if v.fadeKey == keyPass then
            table.insert(targets, {type = DarkRP.getPhrase("keypad_checker_after_right_pass"), name = v.name, delay = math.Round(delayPass, 2), ent = v, original = keypad})
        end
        if v.fadeKey == keyDenied then
            table.insert(targets, {type = DarkRP.getPhrase("keypad_checker_after_wrong_pass"), name = v.name, delay = math.Round(delayDenied, 2), ent = v, original = keypad})
        end
    end

    return targets
end

/*---------------------------------------------------------------------------
Overload for a different keypad addon
---------------------------------------------------------------------------*/
local function get_keypad_Info(keypad)
    local keyPass = tonumber(keypad.KeypadData.KeyGranted) or 0
    local keyDenied = tonumber(keypad.KeypadData.KeyDenied) or 0
    local delayPass = tonumber(keypad.KeypadData.LengthGranted) or 0
    local delayDenied = tonumber(keypad.KeypadData.LengthDenied) or 0

    return getTargets(keypad, keyPass, keyDenied, delayPass, delayDenied)
end


/*---------------------------------------------------------------------------
Get the keypads that trigger this entity
---------------------------------------------------------------------------*/
local function getEntityKeypad(ent)
    local targets = {}
    local entOwner = ent:CPPIGetOwner()
    local doorKeys = {}

    local fadeKey = tonumber(ent.fadeKey) or 0

    for k,v in ipairs(GetFadingDoors(entOwner)) do
		if v.fadeKey == fadeKey then
			doorKeys[v.fadeKey] = true
		end
    end

    for k,v in ipairs(ents.FindByClass("keypad")) do
        local vOwner = v:CPPIGetOwner()

        if vOwner == entOwner and doorKeys[tonumber(v.KeypadData.KeyGranted) or 0] then
            table.insert(targets, {type = DarkRP.getPhrase("keypad_checker_right_pass_entered"), ent = v, original = ent})
        end
        if vOwner == entOwner and doorKeys[tonumber(v.KeypadData.KeyDenied) or 0] then
            table.insert(targets, {type = DarkRP.getPhrase("keypad_checker_wrong_pass_entered"), ent = v, original = ent})
        end
    end


    return targets
end

/*---------------------------------------------------------------------------
Send the info to the client
---------------------------------------------------------------------------*/
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.3)
    if not SERVER then return end

    local trace = self:GetOwner():GetEyeTrace()
    if not IsValid(trace.Entity) then return end
    local ent, class = trace.Entity, string.lower(trace.Entity:GetClass() or "")
    local data

    if class == "keypad" then
        data = get_keypad_Info(ent)
        DarkRP.notify(self:GetOwner(), 1, 4, DarkRP.getPhrase("keypad_checker_controls_x_entities", #data))
    else
        data = getEntityKeypad(ent)
        DarkRP.notify(self:GetOwner(), 1, 4, DarkRP.getPhrase("keypad_checker_controlled_by_x_keypads", #data))
    end

    net.Start("DarkRP_keypadData")
        net.WriteTable(data)
    net.Send(self:GetOwner())
end

function SWEP:SecondaryAttack()
end

if not SERVER then return end
