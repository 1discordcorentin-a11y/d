-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/halloween_printer_ghost/shared.lua
ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Printer Ghost"
ENT.Category = "Cloud"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.STATE_WARNING = 1
ENT.STATE_HAUNTING = 2
ENT.STATE_BANISHED = 3
ENT.STATE_FLEEING = 4

ENT.GhostModel = "models/zerochain/props_pumpkinnight/zpn_ghost.mdl"
ENT.GhostScale = 0.5
ENT.GhostHullMins = Vector(-40, -40, 0)
ENT.GhostHullMaxs = Vector(40, 40, 115)
ENT.WarningTime = 15
ENT.HauntTime = 180
ENT.BanishHold = 5
ENT.DrainInterval = 5
ENT.DrainCap = 0.25
ENT.BlowoutMin = 12
ENT.BlowoutMax = 18
ENT.ShoveForce = 400
ENT.HoverHeight = 30
ENT.WarpedPitch = 60
ENT.FleeTime = 30
ENT.FleeHealth = 100
ENT.FleeRiseTime = 2
ENT.FleeRiseSpeed = 150
ENT.FleeSpeed = 180
ENT.PhaseDepth = 256
ENT.CircleRadii = {70, 100, 130, 50}
ENT.CircleSpacing = 40
ENT.CandleSpacing = 80
ENT.CircleStep = 32
ENT.CandleRadii = {220, 180, 150}
ENT.CandleSearch = 350
ENT.CandleMinDistance = 100
ENT.CandleTries = 10
ENT.RingColor = Color(120, 255, 140, 200)
ENT.SackColor = Color(120, 255, 140)

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Printer")
	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "Filled")
	self:NetworkVar("Int", 2, "LitCount")
	self:NetworkVar("Float", 0, "StateEnd")
	self:NetworkVar("Vector", 0, "Circle1")
	self:NetworkVar("Vector", 1, "Circle2")
	self:NetworkVar("Vector", 2, "Circle3")
	self:NetworkVar("Vector", 3, "Circle4")
end

function ENT:GetCircle(index)
	return self["GetCircle" .. index](self)
end

