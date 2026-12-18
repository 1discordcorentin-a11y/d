-- oink.industries
-- lua source: addons/hct_christmas_tree/lua/autorun/hct_load.lua
﻿include("hct_config.lua")
AddCSLuaFile("hct_config.lua")

HXmasconfig.XmasTreeSaverID = "hct_tree_saver"

local ENT = {}
ENT.Base 				= "base_gmodentity"
ENT.Type 				= "anim"
ENT.PrintName			= "Christmas Tree Saver"
ENT.Category 			= "HLIFE Christmas Tree"
ENT.Author				= "HLIFE"
ENT.Spawnable			= false
ENT.AdminSpawnable		= false

function ENT:Initialize()
	self:SetModel(table.Random( HXmasconfig.TreeModels)) 
	self:PhysicsInit(SOLID_VPHYSICS) 
	self:SetMoveType(MOVETYPE_NONE) 
	self:SetSolid(SOLID_VPHYSICS)
end

scripted_ents.Register( ENT, HXmasconfig.XmasTreeSaverID  )
