-- oink.industries
-- lua source: addons/pp_communications/lua/weapons/aradio_networksetup/cl_init.lua
include("shared.lua")
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local U=PP.UI
hook.Remove("OnScreenSizeChanged","aradio:RefreshSetupFont")

local function hitNetwork()
	local tr = LocalPlayer():GetEyeTrace()

	for k, v in pairs(aradio.NetworkAreas) do
		local hit = util.IntersectRayWithOBB(tr.HitPos, tr.Normal, v.origin, Angle(0, v.ang.y, 90), v.min, -v.min)
		if hit then return k end
	end
end

function SWEP:Deploy()
	if self:GetOwner() != LocalPlayer() then return end

	self.aradio_size = self.aradio_size or 100
	self.aradio_ang = self.aradio_ang or 0
	self.aradio_isNetwork = self.aradio_isNetwork or true
	self.aradio_walls = self.aradio_walls or true

    hook.Add("PostDrawOpaqueRenderables", "aradio:DrawSetup", function()
		if self and self.aradio_size then
			local tr = LocalPlayer():GetEyeTrace()
			local hit, vec = hitNetwork()

			for k, v in pairs(aradio.NetworkAreas) do
				local hit = util.IntersectRayWithOBB(tr.HitPos, tr.Normal, v.origin, Angle(0, v.ang.y, 90), v.min, -v.min)
				if hit then hit_something = true end

				U.World.ZoneVolume(v.origin, v.ang, v.min, -v.min, v.isNetwork, hit, self.aradio_walls)
			end

			if !hit then
				local min = Vector(-self.aradio_size, -self.aradio_size, -self.aradio_size)
				U.World.ZoneVolume(tr.HitPos, Angle(0, self.aradio_ang, 0), min, -min, self.aradio_isNetwork, false, self.aradio_walls)
			end
		else
			hook.Remove("PostDrawOpaqueRenderables", "aradio:DrawSetup")
		end
    end)
end

function SWEP:Equip()
	self:Deploy()
end

function SWEP:Holster()
	if self:GetOwner() != LocalPlayer() then return end
    hook.Remove("PostDrawOpaqueRenderables", "aradio:DrawSetup")
end

function SWEP:Initialize()
	self:Deploy()
	self.aradio_initwep = true
end

function SWEP:OnRemove()
	if self:GetOwner() != LocalPlayer() then return end
    self:Holster()
end

function SWEP:PrimaryAttack()
	if self:GetOwner() != LocalPlayer() then return end
	if !IsFirstTimePredicted() then return end

	local tr = self:GetOwner():GetEyeTrace()
	local hit, vec = hitNetwork()

	if hit then
        aradio.NetworkAreas[hit] = nil
	else
		table.insert(aradio.NetworkAreas, {
			origin = tr.HitPos,
			ang = Angle(0, self.aradio_ang, 90),
			size = self.aradio_size,
			isNetwork = self.aradio_isNetwork,
			min = Vector(-self.aradio_size, -self.aradio_size, -self.aradio_size),
		})
	end
end

local lastswitch = CurTime()
function SWEP:Reload()
	if lastswitch > CurTime() then return end

	lastswitch = CurTime() + 1
	self.aradio_walls = !self.aradio_walls
end

function SWEP:DrawHUD()
    U.HUD.Hint("radioSetup",table.concat({aradio.L("Setup_Left"),aradio.L("Setup_Right"),aradio.L("Setup_Reload"),aradio.L("Setup_Remind")},"\n"),nil,"radio",.6)
end
function SWEP:SecondaryAttack()
    if not IsFirstTimePredicted() then return end
    if IsValid(self.PPNetworkEditor) then self.PPNetworkEditor:Remove() end
    local hit=hitNetwork()
    local area=hit and aradio.NetworkAreas[hit]
    local main=U.NetworkAreaEditor({
        size=area and area.size or self.aradio_size,angle=area and area.ang.y or self.aradio_ang,
        enabled=area and area.isNetwork or (not area and self.aradio_isNetwork),
        sizeLabel=aradio.L("Setup_Size"),angleLabel=aradio.L("Setup_Angle"),enabledLabel=aradio.L("Setup_Network")
    },function(action,value)
        if action=="clear" then aradio.NetworkAreas={}
        elseif action=="reset" then aradio.NetworkAreas=table.Copy(aradio.NetworkAreasBackup)
        elseif action=="save" then
            net.Start("aradio:NetworkAreaSync")
            net.WriteUInt(table.Count(aradio.NetworkAreas),10)
            for _,v in pairs(aradio.NetworkAreas) do
                net.WriteVector(v.origin) net.WriteAngle(v.ang)
                net.WriteUInt(v.size,16) net.WriteBool(v.isNetwork)
            end
            net.SendToServer()
        elseif action=="size" then
            if area then area.size=value area.min=Vector(-value,-value,-value) else self.aradio_size=value end
        elseif action=="angle" then
            if area then area.ang.y=value else self.aradio_ang=value end
        elseif action=="enabled" then
            if area then area.isNetwork=value else self.aradio_isNetwork=value end
        end
    end)
    self.PPNetworkEditor=main
    U.Embedded.Track(self,main)
end

