-- oink.industries
-- lua source: addons/pp_events/lua/entities/mw_infil/shared.lua
ENT.Base = "base_gmodentity"
ENT.Type = "anim"
ENT.Spawnable = false
ENT.PrintName = "Transport du mini-événement de reconnaissance"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.Model = "models/marv/infil/heli/heli.mdl"
ENT.AutomaticFrameAdvance = false

ENT.SoundTable = {
    {t=0,s="mw_infil/sas1_veh1_int_quad_front_stat.wav",duration=17.945,gain=0.46},
    {t=0,s="mw_infil/sas1_veh1_ceilingrattles_spot_stat.wav",duration=13.213,gain=0.48},
    {t=0,s="mw_infil/sas1_veh1_int_quad_rear_stat.wav",duration=17.946,gain=0.36},
    {t=22/30,s="mw_infil/sas1_veh1_foley_doorman_npc.wav",duration=6.067,gain=0.68},
    {t=22/30,s="mw_infil/sas1_veh1_door_ster_pan.wav",duration=2.236,gain=0.68},
    {t=42/30,s="mw_infil/sas1_veh1_rope_spot_stat.wav",duration=4.140,gain=0.68},
    {t=184/30,s="mw_infil/sas1_veh1_foley_seat1_npc.wav",duration=3.187,gain=0.68},
    {t=190/30,s="mw_infil/sas1_veh1_foley_seat2_npc.wav",duration=7.770,gain=0.68},
    {t=280/30,s="mw_infil/sas1_veh1_foley_seat3_npc.wav",duration=5.532,gain=0.68},
    {t=328/30,s="mw_infil/sas1_veh1_ext_ster_pan.wav",duration=22.735,gain=0.83},
}

-- Un seul départ côté serveur pour la cellule, les occupants et les sons.
-- Les animations Studio contiennent déjà leur propre trajectoire.
local takeoff = Vector(838.20, 0, 932)
local landing = Vector(-107.472321, 70.542793, 10)
local entrance = takeoff + landing

function ENT.PPCabinStart(ground, yaw)
    local pos = LocalToWorld(entrance, angle_zero, ground, Angle(0, yaw, 0))
    return pos
end
local staging = {
    "models/marv/infil/heli/heli.mdl",
    "models/marv/infil/heli/guy01.mdl",
    "models/marv/infil/heli/guy02.mdl",
    "models/marv/infil/heli/guy03.mdl",
    "models/marv/infil/heli/chiefl.mdl",
    "models/pp/fim/male/fim_operator.mdl",
    "models/pp/fim/female/fim_operator_female.mdl",
    "models/eft/bosses/black_division.mdl"
}
local cues = ENT.SoundTable
if SERVER then
    for _, cue in ipairs(cues) do
        if file.Exists("sound/" .. cue.s, "GAME") then resource.AddSingleFile("sound/" .. cue.s) end
    end
end
hook.Add("InitPostEntity", "PP.Infil.Warmup", function()
    local index = 0
    timer.Create("PP.Infil.Warmup", .35, #staging, function()
        index = index + 1
        local model = staging[index]
        if not file.Exists(model, "GAME") then return end
        if SERVER then util.PrecacheModel(model) return end
        -- util.PrecacheModel ne charge rien côté client.
        local body = ClientsideModel(model, RENDERGROUP_OTHER)
        if not IsValid(body) then return end
        body:SetNoDraw(true)
        body:SetPos(EyePos())
        local sequence = body:LookupSequence("spawn")
        if sequence >= 0 then body:ResetSequence(sequence) end
        body:SetupBones()
        body:Remove()
    end)
end)

function ENT:UpdateTransmitState()
    -- L'origine réseau est au sol alors que les os volent à plus de 12 000 unités.
    return TRANSMIT_ALWAYS
end

-- L'heure du vol suit l'entité dès son apparition, y compris si un
-- spectateur rejoint la zone en cours de descente. Le serveur fixe le début
-- du clip et conserve le point de dépose pendant toute l'approche.
function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "PPFlightStart")
    self:NetworkVar("Float", 1, "PPFlyInDuration")
    self:NetworkVar("Vector", 0, "PPFlyInOffset")
    self:NetworkVar("Float", 2, "PPFlyInLift")
end

function ENT:PPFlightTime()
    local epoch = SERVER and self.InfilSpawnTime or self:GetPPFlightStart()
    if not epoch or epoch <= 0 then
        local born = self:GetCreationTime()
        if not born or born <= 0 then return end
        epoch = born + self:GetPPFlyInDuration()
    end
    return CurTime() - epoch
end

function ENT:PrepareFlightAnimation()
    local sequence, duration = self:LookupSequence("spawn")
    if sequence < 0 then return false end
    self.PPFlightDuration = duration and duration > 0 and duration or 36.63333
    self:ResetSequence(sequence)
    if CLIENT then self:UseClientSideAnimation() end
    self:SetCycle(0)
    self:SetPlaybackRate(0)
    self.PPFlightSequence = sequence

    return true
end

function ENT:Initialize()
    if SERVER then self:SetModel(self.Model) end
    self:PrepareFlightAnimation()
    if CLIENT then
        self:SetRenderBounds(Vector(-4400,-13600,-300), Vector(1900,1600,6500))
        return
    end
    -- Les ressources de rendu peuvent n'être montées que sur les clients.
    self.PPFlightDuration = self.PPFlightDuration or 36.63333

    local target = self:GetPos()
    local origin = self.PPApproachOrigin
    local yaw = origin and (origin - target):Angle().y or self:GetAngles().y
    self:SetAngles(Angle(0, yaw, 0))
    self:SetPos(self:LocalToWorld(landing))
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    self.SeatPlayers, self.SeatNPCs, self.SeatEntities = {}, {}, {}

    local duration = 0
    if origin then
        -- La première image du modèle se trouve déjà en altitude. Le
        -- décalage part de la cabine, pas du pivot placé sous les cordes.
        local offset = origin - self:LocalToWorld(takeoff)
        duration = math.Clamp((offset:Length() + (self.PPApproachLift or 0)) / 930, .2, 16)
        self:SetPPFlyInOffset(offset)
        self:SetPPFlyInLift(self.PPApproachLift or 0)
    end
    self:SetPPFlyInDuration(duration)
    self.InfilSpawnTime = CurTime() + duration
    self:SetPPFlightStart(self.InfilSpawnTime)
    self:NextThink(self.InfilSpawnTime + self.PPFlightDuration)
end

function ENT:Think()
    if CLIENT then
        self:UpdateFlight()
        self:SetNextClientThink(CurTime())
        return true
    end
    local finish = self.InfilSpawnTime + self.PPFlightDuration
    if CurTime() >= finish then self:Remove() return end
    self:NextThink(finish)
    return true
end

