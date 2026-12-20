-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_christmas_present.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Christmas Present"
ENT.Author = "Crap-Head"
ENT.Contact = "https://www.gmodstore.com/users/crap-head"
ENT.Spawnable = false

if CLIENT then return end

local MODELS = {
	"models/craphead_scripts/christmas/presents/present_01.mdl",
	"models/craphead_scripts/christmas/presents/present_02.mdl",
	"models/craphead_scripts/christmas/presents/present_03.mdl",
	"models/craphead_scripts/christmas/presents/present_04.mdl",
	"models/craphead_scripts/christmas/presents/present_05.mdl",
}

local COLORS = {
	Color(175, 18, 18),
	Color(19, 119, 3),
	Color(190, 60, 215),
	Color(255, 221, 0),
	Color(200, 200, 200),
	Color(12, 28, 112),
}

local LAST_SKIN = 8

function ENT:Initialize()
	self:SetModel(MODELS[math.random(#MODELS)])
	self:SetSkin(math.random(0, LAST_SKIN))
	self:SetColor(COLORS[math.random(#COLORS)])
	self:SetRenderMode(RENDERMODE_TRANSALPHA)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetCollisionGroup(COLLISION_GROUP_WORLD)
	self:SetUseType(SIMPLE_USE)
	self.NoPhysgun = true
end

function ENT:Use(activator)
	if !IsValid(activator) || !activator:IsPlayer() then return end
	if activator.NextCommand and activator.NextCommand > CurTime() then return end
	activator.NextCommand = CurTime() + 1

	ChristmasTrees.OpenPresent(activator, self)
end

