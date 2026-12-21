-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/noiwex_vehicle_lights_police.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")
ENT.Model = "models/lonewolfie/halogenlightbarmed.mdl"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.lights = {
	{
		pos = Vector(0, 1 * -9, 7),
		color = Color(255, 0, 0),
		order = 0,
	},

	{
		pos = Vector(0, 2 * -9, 7),
		color = Color(255, 0, 0),
		order = 0,
	},

	{
		pos = Vector(0, 3 * -9, 7),
		color = Color(255, 0, 0),
		order = 0,
	},

	{
		pos = Vector(0, 1 * 9, 7),
		color = Color(0, 0, 255),
		order = 1,
	},

	{
		pos = Vector(0, 2 * 9, 7),
		color = Color(0, 0, 255),
		order = 1,
	},

	{
		pos = Vector(0, 3 * 9, 7),
		color = Color(0, 0, 255),
		order = 1,
	}
}

function ENT:Initialize()
	self:SetModel(self.Model)
	self:SetSkin(self.Skin or self:GetSkin())
	self:SetRenderMode(RENDERMODE_TRANSALPHA)
	if SERVER then
		self:InitSound()
	else
		self.PixVis = util.GetPixelVisibleHandle()
	end
end

function ENT:InitSound()
	if SERVER then
		self.Sound = CreateSound(self, "nxrp/emergency/police_siren.wav")
		self.Sound:SetSoundLevel(100)

		self.Sound_Piercer = CreateSound(self, "nxrp/emergency/police_piercer.wav")
		self.Sound_Piercer:SetSoundLevel(100)

		self.Sound_Horn = CreateSound(self, "nxrp/emergency/police_airhorn.wav")
		self.Sound_Horn:SetSoundLevel(100)
	end
end

function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "IsOn" )

	if SERVER then
		self:NetworkVarNotify("IsOn", function(me, _, old, new)
			if new then
				self:InitSound()
				self.Sound:Play()
			else
				self.Sound:FadeOut(0.1)
			end
		end)
	end
end

if SERVER then function ENT:OnRemove()
	self.Sound:Stop()
	self.Sound_Piercer:Stop()
	self.Sound_Horn:Stop()
end end

function ENT:Think()
	if CLIENT and self:GetIsOn() then
		local light=DynamicLight(self:EntIndex())
		for k, v in pairs(self.lights) do
			if not v.pos then continue end
			
			local col = v.color

			if not v.order or (CurTime()%(0.250*2) < 0.250 and 1 or 0) == v.order then
				light.Pos = self:LocalToWorld(v.pos)
				light.Size = 300
				light.DieTime = CurTime() + .250
				light.r = col.r
				light.g = col.g
				light.b = col.b
				light.Brightness = 6
				light.Style = 0
				light.noworld = true
				break
			end
		end
	end
end

local matLight 		= Material( "sprites/light_ignorez" )
function ENT:DrawTranslucent()
	self:DrawModel()

	if not self:GetIsOn() then return end

	local Visibile	= util.PixelVisible( self:GetPos(), 16, self.PixVis )	
	if ( not Visibile or Visibile < 0.1 ) then return end

	render.SetMaterial(matLight)
	for k, v in pairs(self.lights) do
		if not v.pos then continue end

		local col = v.color
		local pos = self:LocalToWorld(v.pos)

		if (CurTime()%(0.250*2) < 0.250 and 1 or 0) == v.order then
			render.DrawSprite(pos + self:GetUp() * 1 + VectorRand() * 1, 32, 32, col)
			render.DrawSprite(pos + self:GetUp() * 1 + VectorRand() * 1, 32, 32, ColorAlpha(color_white, 127))
			render.DrawSprite(pos, 512, 512, ColorAlpha(col, 5))
			render.DrawSprite(pos, 1024, 1024, ColorAlpha(col, 1))
		end
	end
end
