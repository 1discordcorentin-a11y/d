-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/entity_scanner/cl_init.lua
include('shared.lua')

function SWEP:Initialize()
	self:SetNextPrimaryFire(CurTime() + 1) 
	self:SetHoldType("pistol")
end

surface.CreateFont("DebugLarge", {
	font="Courier New",
	size=20,
	weight=500
})

local WorldModel = ClientsideModel(SWEP.WorldModel)
WorldModel:SetModelScale(0.4)
WorldModel:SetNoDraw(true)
function SWEP:DrawWorldModel()
		local _Owner = self:GetOwner()

		if (IsValid(_Owner)) then
            -- Specify a good position
			local offsetVec = Vector(5, -4.5, -1)
			local offsetAng = Angle(0, 0, 10)
			
			local boneid = _Owner:LookupBone("ValveBiped.Bip01_R_Hand") -- Right Hand
			if !boneid then return end

			local matrix = _Owner:GetBoneMatrix(boneid)
			if !matrix then return end

			local newPos, newAng = LocalToWorld(offsetVec, offsetAng, matrix:GetTranslation(), matrix:GetAngles())

			WorldModel:SetPos(newPos)
			WorldModel:SetAngles(newAng)

            WorldModel:SetupBones()
		else
			WorldModel:SetPos(self:GetPos())
			WorldModel:SetAngles(self:GetAngles())
		end

		WorldModel:DrawModel()
end


local entz = {}
local w, h = ScrW(), ScrH()
local x, y = (w/2) - w * 0.25, (h/2) - h * 0.25

net.Receive("Ent.Scanner", function()
	table.Empty(entz)
	for k, v in pairs(net.ReadTable()) do
		if IsValid(v) then
			local maxs, mins= v:LocalToWorld(v:OBBMaxs()):ToScreen(), v:LocalToWorld(v:OBBMins()):ToScreen()
			if (mins.x > x && maxs.x < w*0.75) && (mins.y > y && maxs.y < h * 0.75) then
				table.insert(entz, v)
			end
		end
	end
end)

function SWEP:Reload()
	if self.NextReload && self.NextReload > CurTime() then return end
	table.Empty(entz)
	self.Owner:EmitSound("weapons/slam/mine_mode.wav", 75, 75)
	self.NextReload = CurTime() + 2
end

local white = Color(200, 100, 100, 100)
local function DrawEnts()
	for k, e in pairs(entz) do
		if IsValid(e) then
			local maxs, mins, center = e:OBBMaxs(), e:OBBMins(), e:OBBCenter()
			render.SetColorMaterial()
			cam.IgnoreZ( true )
			render.DrawBox(e:GetPos(), e:GetAngles(), mins, maxs, white)
			cam.IgnoreZ( false )
		end
	end
	if !LocalPlayer():Alive() || (IsValid(LocalPlayer():GetActiveWeapon()) && LocalPlayer():GetActiveWeapon():GetClass() != "entity_scanner") then
		hook.Remove("PostDrawTranslucentRenderables", "Entity.Scanner")
	end
end

function SWEP:Deploy()
	if self.Owner == LocalPlayer() then
		hook.Add("PostDrawTranslucentRenderables", "Entity.Scanner", DrawEnts)
	end
end

function SWEP:Holster()
	if self.Owner == LocalPlayer() then
		hook.Remove("PostDrawTranslucentRenderables", "Entity.Scanner")
	end
end

local last_fire
local light_grey = Color(40, 40, 40, 115)
local text_col = color_black
local red = Color(200, 50, 50) 
local col_modify = Color(40, 40, 40, 115)
function SWEP:DrawHUD()
	if ScrW() != w then
		w, h = ScrW(), ScrH()
		x, y = (w/2) - w * 0.25, (h/2) - h * 0.25
	end
	surface.SetDrawColor(color_black)
	surface.DrawOutlinedRect(x, y, w * 0.5, h * 0.5)
	if last_fire then 
		local time_elapsed = (CurTime() - last_fire)
		local a = Lerp((CurTime() - last_fire) / 3, 255, 100)
		local c = Lerp((CurTime() - last_fire) / 3, 255, 40)
		local c2 = Lerp((CurTime() - last_fire) / 3, 200, 0)
		local c3 = Lerp((CurTime() - last_fire) / 3, 50, 0)
		text_col = Color(c2, c3, c3)
		col_modify = Color(c, c, c, a)
		if time_elapsed > 3 then
			last_fire = nil
			light_grey = light_grey
		end
	end
	draw.RoundedBox(0, x, y, w*0.5, h*0.5, col_modify)
	draw.SimpleText("SCAN", "DebugLarge", w*0.25, h*0.25, text_col, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	local cooldown = math.ceil(self:GetNextPrimaryFire() - CurTime())
	draw.SimpleText(cooldown > 0 && "NEXT SCAN IN " .. cooldown .. "s" || "SCAN", "DebugLarge", w*0.75, h*0.75, text_col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end

function SWEP:ShouldDrawViewModel()
	return false
end

function SWEP:PrimaryAttack()
	last_fire = CurTime()
	col_modify = color_white
	text_col = red
	self:SetNextPrimaryFire(CurTime() + 60)
end

function SWEP:SecondaryAttack()
end
