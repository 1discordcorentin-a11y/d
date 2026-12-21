-- oink.industries
-- lua source: lua/autorun/error_cleanse.lua
if SERVER then
	resource.AddFile("models/props/smallcubetrt.mdl")
	resource.AddFile("materials/turtle/errorcleanse_opaque.vmt")
	resource.AddFile("materials/turtle/errorcleanse_opaque.vtf")
	return
end

-- local InvalidMins = Vector(-8, -38, 0)
-- local InvalidMaxs = Vector(9, 44, 67)

local function FloorVector(Vec)
	return Vector(math.floor(Vec.x), math.floor(Vec.y), math.floor(Vec.z))
end

ErrorCleanse_Cube = ErrorCleanse_Cube or ClientsideModel("models/props/smallcubetrt.mdl", RENDERGROUP_BOTH)
ErrorCleanse_Cube:SetNoDraw(true)
ErrorCleanse_Cube:DrawShadow(false)
ErrorCleanse_Cube:DestroyShadow()

local function DrawError(self)
	local cube = ErrorCleanse_Cube

	cube:SetRenderOrigin(self:LocalToWorld(self:OBBCenter()))
	cube:SetRenderAngles(self:GetAngles())

	cube:EnableMatrix("RenderMultiply", self.ErrorCleanse_Matrix)

	cube:SetupBones()

	cube:DrawModel()
end

local Blacklist = tokeys{
	"beam",
	"class cluaeffect",
	"class c_baseflex",
	"viewmodel",
}
local function ValidError(ent)
	if ent:IsPlayer() then return end
	if Blacklist[ent:GetClass():lower()] then return end

	local mdl = ent:GetModel()
	-- util.IsValidModel returns false if model contains _ss anywhere
	-- for example: w_snip_ssg08.mdl
	if not mdl or mdl == "" or mdl:sub(0, 1) == "*" or util.IsValidModel(mdl) then return end

	if ent:GetPhysicsObjectCount() > 1 then return end
	if ent:GetBoneCount() > 1 then return end

	-- if FloorVector(ent:OBBMins()) == InvalidMins and FloorVector(ent:OBBMaxs()) == InvalidMaxs then return end

	if ent:BoundingRadius() == 0 then return end

	return true
end

local NullScale = Matrix()
NullScale:Scale(vector_origin)
local function EntityCreated(ent)
	if ent:HasRenderHook("ErrorCleanse") then return end

	if not ValidError(ent) then return end

	Msg"[EC] " print("Overriding error model on " .. tostring(ent))

	local Mins = ent:OBBMins()
	local Maxs = ent:OBBMaxs()

	local mx = Matrix()
	mx:Scale((Maxs - Mins) / 2)
	ent.ErrorCleanse_Matrix = mx

	timer.Simple(1, function()
		if not ent:IsValid() then return end
		ent:DrawShadow(false)
		ent:DestroyShadow()
	end)
	-- doesn't work if done immediately
	-- the exact time we need to wait is unknown; it's not consistent across different framerates
	-- even counting frames before applying didn't work consistently
	-- and the shadow also likes to come back later anyway for an unknown reason

	ent:RenderHook("ErrorCleanse", -10, DrawError)

	ent:EnableMatrix("RenderMultiply", NullScale)
	-- what does this do? i don't see any visual difference

	ent:SetRenderBounds(Mins, Maxs)
end
hook.Add("OnEntityCreated", "errorcleanse", EntityCreated)
hook.Add("NetworkEntityCreated", "errorcleanse", EntityCreated)
