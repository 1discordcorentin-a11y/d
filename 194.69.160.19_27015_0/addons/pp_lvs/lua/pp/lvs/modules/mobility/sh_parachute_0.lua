-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/mobility/sh_parachute.lua
local M=PPAirMobility
local parachuteFlags={"pt_parachute","pt_parachute_pending","pt_parachute_auto","pt_parachute_manual"}
function M.HasParachute(p)
    if not IsValid(p) then return false end
	-- L’indicateur suit le joueur même si le sac ou son propriétaire n’est
	-- pas encore résolu côté client. Le serveur valide toujours le vrai sac.
	if CLIENT then return p:GetNWBool("PP_ParachuteEquipped", false) end
    local pack=p:GetNW2Entity("utility_pack")

    return IsValid(pack) and pack:GetClass()=="pp_parachute_pack" and pack:GetOwner()==p
end
function M.CanParachute(p)
    return M.HasParachute(p) and M.PlayerReady(p) and not p:InVehicle()
        and not p:GetNWBool("IsRappeling",false) and not p:GetNWBool("PP_RopeTravel",false)
        and p:WaterLevel()<2 and p:GetMoveType()==MOVETYPE_WALK
end
function M.CloseParachute(p,silent)
	if not SERVER then return end
    local open=p:GetNWBool("pt_parachute",false)
    for _,key in ipairs(parachuteFlags) do
        if p:GetNWBool(key,false) then p:SetNWBool(key,false) end
    end
	if IsValid(p.PPParachuteCanopy) then p.PPParachuteCanopy:Remove() end
	p.PPParachuteCanopy = nil
	if open and not silent then p:EmitSound("profiteers/para_close.wav", 75, 100, 0.6) end
end
-- Aucun script PP n’active les trois anciens modes de Profiteers. Le moteur
-- alloue un identifiant à la première écriture NW. Ne relire que les clés
-- déjà apparues, y compris si un autre addon les ajoute en cours de partie.
local MAX_NETWORK_ID = 4095
local nextID = 1
local legacy = {}
local networkName = util.NetworkIDToString

local function discoverLegacy()
	while nextID <= MAX_NETWORK_ID do
		local name = networkName(nextID)
		if not name then return end
		for i = 2, #parachuteFlags do
			if name == parachuteFlags[i] then legacy[#legacy + 1] = name end
		end
		nextID = nextID + 1
	end
end

if SERVER and networkName then
	hook.Add("Tick", "pp/parachute/legacy-keys", function()
		discoverLegacy()
		if #legacy == #parachuteFlags - 1 or nextID > MAX_NETWORK_ID then
			hook.Remove("Tick", "pp/parachute/legacy-keys")
		end
	end)
end

local function legacyActive(p)
	local keys = networkName and legacy or parachuteFlags
	for i = networkName and 1 or 2, #keys do
		if p:GetNWBool(keys[i], false) then return true end
	end

	return false
end

function M.ParachutePostThink(p)
	if not SERVER then return end
	M.RechargeParachute(p)
	if p.PPParachuteCanopy == nil and not p:GetNWBool("pt_parachute", false)
		and (networkName and #legacy == 0 or not legacyActive(p)) then return end
	if p:IsOnGround() or not M.CanParachute(p) then M.CloseParachute(p) end
end

function M.RechargeParachute(p)
	if not SERVER then return end

    if p:GetNW2Bool("PP_ParachuteSpent",false) and p:Alive() and p:GetMoveType()==MOVETYPE_WALK
        and not p:InVehicle() and p:IsOnGround() then
        p:SetNW2Bool("PP_ParachuteSpent",false)
    end
end
-- La prédiction n’écrit pas les états répliqués. Une nouvelle exécution de
-- la même commande ne doit pas refermer une voile déjà confirmée.
local pending
local PREDICTION_TIMEOUT = 0.4

local function predictOpen(p, pressed, open, velocity, cmd)
	local now, command = CurTime(), cmd:CommandNumber()
	local spent = p:GetNW2Bool("PP_ParachuteSpent", false)
	if pending then
		local confirmed = pending.open and open or spent and not open
		if pending.owner ~= p or pending.untilTime < now or confirmed then pending = nil end
	end

	if pressed and IsFirstTimePredicted() and (not pending or command > pending.command) then
		local intended = open
		if pending then intended = pending.open end
		local canOpen = not pending and not spent and velocity.z < -M.Config.ParachuteOpenSpeed
		if intended or canOpen then
			pending = {owner = p, open = not intended, command = command, untilTime = now + PREDICTION_TIMEOUT}
		end
	end
	if pending and command >= pending.command then return pending.open end

	return open
end

function M.ParachuteMove(p, mv, cmd)
	local open = p:GetNWBool("pt_parachute", false)
	local pressed = mv:KeyPressed(IN_JUMP)
	if not open and not pressed and not pending then return end
	if SERVER then M.RechargeParachute(p) end
	if p:IsOnGround() or not M.CanParachute(p) then
		pending = nil
		if SERVER and open then M.CloseParachute(p) end
		return
	end

	local vel = mv:GetVelocity()
	if CLIENT then
		open = predictOpen(p, pressed, open, vel, cmd)
	elseif pressed then
		if open then
			M.CloseParachute(p)
			return
		end
		if p:GetNW2Bool("PP_ParachuteSpent", false) or vel.z >= -M.Config.ParachuteOpenSpeed then return end

		p:SetNW2Bool("PP_ParachuteSpent", true)
		p:SetNWBool("pt_parachute", true)
		open = true
		local canopy = ents.Create("pp_parachute_canopy")
		if IsValid(canopy) then
			canopy:SetOwner(p)
			canopy:SetPos(p:GetPos())
			canopy:Spawn()
			p.PPParachuteCanopy = canopy
			p:DeleteOnRemove(canopy)
		end
		p:EmitSound("profiteers/para_open.wav", 80, 100, 0.7)
	end
	if not open then return end
	if PPArmoryFlight and not p.PP_SupportInFlight then PPArmoryFlight.Begin(p, mv, cmd) end

    local dt=engine.TickInterval()
    vel.z=math.Approach(vel.z,-M.Config.ParachuteFallSpeed,1200*dt)
    local yaw=Angle(0,mv:GetAngles().y,0)
    local target=yaw:Forward()*math.Clamp(cmd:GetForwardMove(),-100,200)
        +yaw:Right()*math.Clamp(cmd:GetSideMove(),-120,120)
    vel.x=math.Approach(vel.x,target.x,200*dt)
    vel.y=math.Approach(vel.y,target.y,200*dt)
    mv:SetVelocity(vel)
end
function M.InstallParachuteHooks()
    hook.Add("SetupMove","ProfiteersSetupMoveParachute",M.ParachuteMove)
	if SERVER then
		hook.Add("PlayerPostThink", "ProfiteersPostPlayerThinkParachute", M.ParachutePostThink)
	else
		hook.Remove("PlayerPostThink", "ProfiteersPostPlayerThinkParachute")
		hook.Remove("HUDPaint", "ProfiteersHUDPaintParachute")
	end
end
M.InstallParachuteHooks()
hook.Add("InitPostEntity","PP.Parachute.Install",M.InstallParachuteHooks)
hook.Add("OnReloaded","PP.Parachute.Install",M.InstallParachuteHooks)
timer.Create("PP.Parachute.Install",2,0,M.InstallParachuteHooks)
if SERVER then
    hook.Add("PlayerDeath","PP.Parachute.Cleanup",function(p) M.CloseParachute(p,true) end)
    hook.Add("PlayerSpawn","PP.Parachute.Cleanup",function(p)
        M.CloseParachute(p,true)
        if p:GetNW2Bool("PP_ParachuteSpent", false) then p:SetNW2Bool("PP_ParachuteSpent", false) end
    end)
end

