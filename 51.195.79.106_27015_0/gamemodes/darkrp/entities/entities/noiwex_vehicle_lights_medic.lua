-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/noiwex_vehicle_lights_medic.lua
AddCSLuaFile()
DEFINE_BASECLASS("noiwex_vehicle_lights_police")
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.Model = "models/lonewolfie/halogenlightbarmed.mdl"

ENT.lights = {
	{
		pos = Vector(0, 1 * -9, 7),
		color = Color(0, 0, 255),
		order = 0,
	},

	{
		pos = Vector(0, 2 * -9, 7),
		color = Color(0, 0, 255),
		order = 0,
	},

	{
		pos = Vector(0, 3 * -9, 7),
		color = Color(0, 0, 255),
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

function ENT:InitSound()
	if SERVER then
		self.Sound = CreateSound(self, "lwsirens/ambulance_siren.wav")
		self.Sound:SetSoundLevel(100)

		self.Sound_Piercer = CreateSound(self, "nxrp/emergency/police_piercer.wav")
		self.Sound_Piercer:SetSoundLevel(100)

		self.Sound_Horn = CreateSound(self, "nxrp/emergency/police_airhorn.wav")
		self.Sound_Horn:SetSoundLevel(100)
	end
end
