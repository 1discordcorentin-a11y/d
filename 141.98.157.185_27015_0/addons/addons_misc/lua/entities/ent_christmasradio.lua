-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ent_christmasradio.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Christmas Radio"
ENT.Author = "Professor абэмасик"
ENT.Spawnable = false

local SONGS = {
	{"ent_christmasradio/song1.mp3", 131},
	{"ent_christmasradio/song2.mp3", 264},
	{"ent_christmasradio/song3.mp3", 241},
	{"ent_christmasradio/song4.mp3", 119},
	{"ent_christmasradio/song5.mp3", 143},
}

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Song")
	self:NetworkVar("Float", 0, "SongStart")
	self:NetworkVar("Bool", 0, "Fixed")
	self:NetworkVar("Float", 1, "Range")
	self:NetworkVar("String", 0, "Zone")
end

if SERVER then
	local MOVE_LIMIT = 32
	local TOO_CLOSE = "This Christmas radio is too close to another one. Move it further away to play it."
	local STOPPED = "Your Christmas radio is too close to another one, so it stopped. Move it further away to play it."
	local placed = {}

	local function CameFirst(a, b)
		if a:GetFixed() != b:GetFixed() then return a:GetFixed() end
		if a.ArrivedAt != b.ArrivedAt then return a.ArrivedAt < b.ArrivedAt end
		return a:EntIndex() < b:EntIndex()
	end

	function ENT:Initialize()
		self:SetModel("models/cg/christmas_jukebox/christmas_jukebox.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		self:SetRange(1200)

		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:Wake() end

		self.Spot = self:GetPos()
		self.ArrivedAt = CurTime()
		placed[self] = true
	end

	function ENT:OnRemove()
		placed[self] = nil
	end

	function ENT:TrackSpot()
		local pos = self:GetPos()
		if self.Spot:DistToSqr(pos) <= MOVE_LIMIT * MOVE_LIMIT then return end

		self.Spot = pos
		self.ArrivedAt = CurTime()
	end

	function ENT:Crowded()
		if self:GetFixed() || self:GetZone() != "" then return false end

		local pos = self:GetPos()
		for other in pairs(placed) do
			if other != self && IsValid(other) && other:GetZone() == "" && CameFirst(other, self) && pos:Distance(other:GetPos()) < self:GetRange() + other:GetRange() then
				return true
			end
		end
		return false
	end

	function ENT:UpdateSilenced()
		local crowded = self:Crowded()
		if crowded == (self.Silenced == true) then return end

		self.Silenced = crowded
		if crowded then
			self.ResumeSong = self:GetSongStart() > 0
			self:SetSongStart(0)
			self:SetSkin(0)
			local owner = self:CPPIGetOwner()
			if IsValid(owner) then GiftR.AddChatText(owner, STOPPED) end
		elseif self.ResumeSong then
			self.ResumeSong = nil
			self:PlaySong()
		end
	end

	function ENT:UpdateTransmitState()
		return TRANSMIT_ALWAYS
	end

	function ENT:PlaySong()
		local song = self:GetSong()
		self:SetSong(song > 0 && song % #SONGS + 1 || math.random(#SONGS))
		self:SetSongStart(CurTime())
		self:SetSkin(1)
	end

	function ENT:Use(activator)
		if !IsValid(activator) || !activator:IsPlayer() then return end
		if activator.NextCommand and activator.NextCommand > CurTime() then return end
		activator.NextCommand = CurTime() + 1

		if self:GetFixed() then
			GiftR.AddChatText(activator, "Don't like the music? Turn the Christmas radio down in F4 > Settings.")
			return
		end

		if self.Silenced then
			GiftR.AddChatText(activator, TOO_CLOSE)
			return
		end

		self:EmitSound("buttons/button1.wav", 50, 100, 0.7)
		if self:GetSongStart() > 0 then
			self:SetSongStart(0)
			self:SetSkin(0)
		else
			self:PlaySong()
		end
	end

	function ENT:Think()
		self:TrackSpot()
		self:UpdateSilenced()

		local start = self:GetSongStart()
		if start > 0 && CurTime() >= start + SONGS[self:GetSong()][2] then
			self:PlaySong()
		end

		self:NextThink(CurTime() + 1)
		return true
	end

	return
end

local VOLUME = 0.75
local ZONE_VOLUME = 0.6
local FULL_SHARE = 0.4
local RECORD_SPEED = -270
local ARM_PLAYING = 14
local ZONES = {spawn = function() return Cloud.Zone.SpawnAreas end}
local radioVolume = CreateClientConVar("cg_christmas_radio", "1", true, false)
local radios = {}

function ENT:Initialize()
	radios[self] = true
end

function ENT:Draw()
	local playing = self:GetSongStart() > 0
	self.RecordBone = self.RecordBone || self:LookupBone("record") || -1
	self.ArmBone = self.ArmBone || self:LookupBone("arm") || -1
	if self.RecordBone >= 0 then self:ManipulateBoneAngles(self.RecordBone, Angle(0, playing && CurTime() * RECORD_SPEED % 360 || 0, 0)) end
	if self.ArmBone >= 0 then self:ManipulateBoneAngles(self.ArmBone, Angle(0, playing && ARM_PLAYING || 0, 0)) end
	self:DrawModel()
end

function ENT:StopMusic()
	if IsValid(self.Channel) then self.Channel:Stop() end
	self.Channel, self.ChannelSong, self.ChannelStart = nil, nil, nil
end

function ENT:StartMusic(song, start, zoned)
	self:StopMusic()
	self.ChannelSong, self.ChannelStart = song, start

	sound.PlayFile("sound/" .. SONGS[song][1], zoned && "noplay" || "3d noplay", function(channel)
		if !IsValid(channel) then return end
		if !IsValid(self) || self.ChannelSong != song || self.ChannelStart != start then
			channel:Stop()
			return
		end

		self.Channel = channel
		if !zoned then
			channel:SetPos(self:GetPos())
			channel:Set3DFadeDistance(self:GetRange() * FULL_SHARE, 1000000000)
		end
		channel:SetVolume(0)
		channel:SetTime(math.Clamp(CurTime() - start, 0, SONGS[song][2] - 1))
		channel:Play()
	end)
end

function ENT:Loudness(eye)
	local zone = ZONES[self:GetZone()]
	if zone then
		return Cloud.Zone.IsIn(eye, zone()) && ZONE_VOLUME || 0
	end

	local range = self:GetRange()
	local distance = eye:Distance(self:GetPos())
	return VOLUME * math.Clamp((range - distance) / (range * (1 - FULL_SHARE)), 0, 1)
end

function ENT:UpdateMusic(eye)
	local song, start = self:GetSong(), self:GetSongStart()
	local volume = self:Loudness(eye)

	if start <= 0 || !SONGS[song] || radioVolume:GetFloat() <= 0 || volume <= 0 then
		self:StopMusic()
	elseif self.ChannelSong != song || self.ChannelStart != start then
		self:StartMusic(song, start, ZONES[self:GetZone()] != nil)
	elseif IsValid(self.Channel) then
		if !ZONES[self:GetZone()] then self.Channel:SetPos(self:GetPos()) end
		self.Channel:SetVolume(volume * radioVolume:GetFloat())
	end
end

function ENT:OnRemove()
	radios[self] = nil
	self:StopMusic()
end

local function UpdateRadios()
	local ply = LocalPlayer()
	if !IsValid(ply) then return end

	local eye = ply:EyePos()
	for radio in pairs(radios) do
		if IsValid(radio) then radio:UpdateMusic(eye) end
	end
end

if Cloud.Season == "christmas" then
	timer.Create("Christmas.Radio", 0.5, 0, UpdateRadios)
end

