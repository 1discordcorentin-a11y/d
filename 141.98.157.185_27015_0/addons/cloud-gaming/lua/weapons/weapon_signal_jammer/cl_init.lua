-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_signal_jammer/cl_init.lua
include("shared.lua")

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()
	local bone = IsValid(owner) and owner:LookupBone("ValveBiped.Bip01_R_Hand")
	local matrix = bone and owner:GetBoneMatrix(bone)
	if not matrix then
		self:SetRenderOrigin(nil)
		self:SetRenderAngles(nil)
		self:DrawModel()
		return
	end

	local pos, ang = LocalToWorld(Vector(2.3, -9.3, 9.1), Angle(-1, 88, -178), matrix:GetTranslation(), matrix:GetAngles())
	self:SetRenderOrigin(pos)
	self:SetRenderAngles(ang)
	self:DrawModel()
end

function SWEP:DrawHUD()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local w, h = ScrW(), ScrH()

	local tr = util.TraceLine({
		start = owner:EyePos(),
		endpos = owner:EyePos() + owner:GetAimVector() * 150,
		filter = owner,
	})

	if tr.Hit and not tr.HitSky then
		local screen = tr.HitPos:ToScreen()
		if screen.visible then
			surface.SetDrawColor(255, 50, 50, 200)
			surface.DrawRect(screen.x - 4, screen.y - 4, 8, 8)
			draw.SimpleText("Place Jammer", "DermaDefault", screen.x, screen.y + 10, Color(255, 50, 50), TEXT_ALIGN_CENTER)
		end
	end

	draw.SimpleText("LMB: Place Signal Jammer", "DermaDefault", w / 2, h - 20, Color(150, 150, 150), TEXT_ALIGN_CENTER)
end

