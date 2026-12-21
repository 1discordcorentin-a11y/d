-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/adv_duplicator.lua
TOOL.Category = "Construction"
TOOL.Name = "#tool.adv_duplicator.name"
TOOL.IsAdvDuplicator = true

if SERVER then
	include("nxdupe/nxdupe_sv.lua")
	AddCSLuaFile("nxdupe/nxdupe_cl.lua")
	AddCSLuaFile("nxdupe/ghost_sh.lua")
end

if CLIENT then
	include("nxdupe/nxdupe_cl.lua")
end

if CLIENT then
	language.Add("tool.adv_duplicator.name", "Advanced Duplicator")
	language.Add("tool.adv_duplicator.desc", "Duplicate an entity, or group of entities")
	language.Add("tool.adv_duplicator.0", "Left: Paste, Right: Copy, Reload: Place/Update Paster")
end


TOOL.ClientConVar = {
	save_filename    = "",
	load_filename    = "",
	load_filename2   = "",
	load_filename_cl = "",
	file_desc        = "",
	delay            = 0,
	undo_delay       = 0,
	range            = 1500,
	show_beam        = 1,
	debugsave        = 0,
	LimitedGhost     = 0,
	pasterkey        = -1,
	pasterundo_key   = -1,
	height           = 0,
	angle            = 0,
	worldOrigin      = 0,
	worldAngles      = 0,
}

cleanup.Register("duplicates")

TOOL.Info = {}
TOOL.Pasting = false

-- Put the stuff in the 'clipboard'
function TOOL:RightClick(trace)
	if self:GetPasting() then return end
	--self:SetPercentText("Copying")

	local addToSelection = self:GetOwner():KeyDown(IN_SPEED) and not self.FileLoaded and self.Copied
	local valid = trace.Entity:IsValid()
	if addToSelection and not valid then return false end

	if not valid or trace.Entity:IsPlayer() then
		self:ClearClipBoard()
		return true
	end

	-- Filter duplicator blocked entities out.
	if trace.Entity.DoNotDuplicate then return false end

	if CLIENT then return true end

	return self:SV_RightClick(trace, addToSelection)
end

-- Make a paster ent
function TOOL:Reload(trace)
	if self:GetPasting() then return end

	if not trace.HitPos then return false end
	if trace.Entity:IsPlayer() then return false end
	if CLIENT then return true end

	return self:SV_Reload(trace)
end

function TOOL:Think()
	if SERVER and not self:GetPasting() and self.UnfinishedGhost and CurTime() >= (self.NextAddGhostTime or 0) then
		self:AddToGhost()
		self.NextAddGhostTime = CurTime() + AdvDupe.GhostAddDelay(self:GetOwner())
	end

	self:UpdateGhostEntities()
end

include("nxdupe/ghost_sh.lua")

function TOOL:Holster()
	if CLIENT then return end
	self:HideGhost(true)
end

function TOOL:ClearClipBoard()
	if not self.Entities then return end -- Already cleared

	self:ReleaseGhostEntity()
	self.GhostEntities = {}
	self.GhostEntitiesCount = 0
	self.UnfinishedGhost = false
	self.HeadEntityIdx	= nil
	self.HoldAngle 		= nil
	self.HoldPos 		= nil
	self.StartPos		= nil
	self.Entities		= nil
	self.Constraints	= nil
	self.FileLoaded		= false
	self.Copied			= false

	self:GetOwner():ConCommand("adv_duplicator_height 0")
	self:GetOwner():ConCommand("adv_duplicator_angle 0")
	self:GetOwner():ConCommand("adv_duplicator_worldOrigin 0")

	if SERVER then
		self:SetPercent(-1)
		self:UpdateLoadedFileInfo()
	end
end

function TOOL:GetPasting()
	if (SERVER) and (AdvDupe[self:GetOwner()]) then return AdvDupe[self:GetOwner()].Pasting
	elseif (CLIENT) then return AdvDupeClient.Pasting end
end

