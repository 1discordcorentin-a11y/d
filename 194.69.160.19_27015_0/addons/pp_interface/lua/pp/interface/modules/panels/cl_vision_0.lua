-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_vision.lua
local UI=PP.UI
UI.Vision=UI.Vision or {}
local V=UI.Vision

function V.IsPrimaryView(ply, source)
    if not IsValid(ply) or ply:GetObserverMode() ~= OBS_MODE_NONE then return false end
    local view = GetViewEntity()
    if view ~= ply then
        if not IsValid(source) or source:GetClass() ~= "lvs_oblivion_drone" or source:GetDriver() ~= ply then return false end
        if view ~= source and view ~= source:GetDriverSeat() then return false end
    end
    if (ARC9 and (ARC9.OverDraw or ARC9.RTScopeRender)) or render.GetRenderTarget()~=nil then return false end
    if PPAC130 and PPAC130.Rendering then return false end
    if PP_SquadView and (PP_SquadView.Rendering or ply:GetNW2Bool("PP_SquadView.Fullscreen",false)) then return false end
    local hud=PP.HUD
    return not hud or not hud.GetScenePresentation or not hud.GetScenePresentation(ply)
end

function V.CanApplyOperatorVision(ply, source)
    if PPGM and PPGM.EMP and PPGM.EMP.LocalActive() then return false end
    return V.IsPrimaryView(ply, source) and not (ARC9 and ARC9.GetFlatScopeFilter and ARC9.GetFlatScopeFilter(ply))
end

-- Le Pathfinder et les yeux thermiques partagent la recherche spatiale.
-- Conserver uniquement les candidats. Un joueur peut se camoufler entre
-- deux recherches, la visibilité reste donc vérifiée à chaque dessin.
local candidates = {}
local scanAt, scanOwner, scanRadius = 0
local function thermalVehicle(ent)
    return ent.LVS or ent.PPLVSVehicle
        or ent:IsVehicle() and ent:GetClass() ~= "prop_vehicle_prisoner_pod"
end

function V.OpticCandidates(ply, range)
    local now = CurTime()
    if scanOwner == ply and scanRadius == range and now < scanAt then return candidates end
    scanOwner, scanRadius, scanAt = ply, range, now + .20
    local n = 0
    for _, ent in ipairs(ents.FindInSphere(ply:GetPos(), range)) do
        if ent == ply or not IsValid(ent) then continue end
        if ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() or ent:GetClass() == "prop_ragdoll" or thermalVehicle(ent) then
            n = n + 1
            candidates[n] = ent
        end
    end
    for i = #candidates, n + 1, -1 do candidates[i] = nil end
    return candidates
end

local function concealed(ent)
    if PPSensors and PPSensors.Hidden then return PPSensors.Hidden(ent) end
    if PPPathfinder and PPPathfinder.IsInvisible then return PPPathfinder.IsInvisible(ent) end
    return ent:GetNoDraw() or ent:IsEffectActive(EF_NODRAW) or ent:GetColor().a < 50
        or ent:GetNWBool("CloakActive") or ent:GetNW2Bool("PP_Aug_Cloak") or ent:GetNWBool("sam_cloaked")
end

local function heatVisible(ent, ply)
    if ent:IsPlayer() then
        if not ent:Alive() then return false end
        if PPSensors and PPSensors.IdentityHidden then
            if PPSensors.IdentityHidden(ent, false, true) then return false end
        elseif concealed(ent) then return false end
    elseif concealed(ent) then return false end
    if PPLimbo and PPLimbo.IsSeparated and PPLimbo.IsSeparated(ply, ent) then return false end
    if PPRaven and PPRaven.CommunicationBlocked and PPRaven.CommunicationBlocked(ply, ent) then return false end
    return not ent.GetDreamID or (tonumber(ent:GetDreamID()) or 0) == 0
end

local thermalMaterial = Material("models/debug/debugwhite")
local function drawHeat(ply, list, rangeSqr, source)
    local eye, angles = EyePos(), EyeAngles()
    local forward, right, up = angles:Forward(), angles:Right(), angles:Up()
    local view = render.GetViewSetup(true)
    local horizontal, vertical
    if view and not view.ortho and not view.offcenter and view.fov and view.fov > 1 and view.fov < 179 then
        horizontal = math.tan(math.rad(view.fov) * .5)
        vertical = horizontal * ScrH() / ScrW()
    end
    for _, ent in ipairs(list) do
        if not IsValid(ent) or ent == ply or ent == source or ent:IsDormant() or not ent:GetModel() then continue end
        local delta = ent:WorldSpaceCenter() - eye
        if delta:LengthSqr() > rangeSqr then continue end
        -- Rejeter seulement les modèles entièrement hors champ. La marge
        -- conserve les membres ou les pattes visibles au bord de l'image.
        local distance, radius = delta:Dot(forward), ent:BoundingRadius()
        if distance < -radius then continue end
        if horizontal and distance > radius then
            local far = distance + radius
            if math.abs(delta:Dot(right)) > far * horizontal + radius
                or math.abs(delta:Dot(up)) > far * vertical + radius then continue end
        end
        if not heatVisible(ent, ply) then continue end
        ent:DrawModel()
        for _, part in ipairs(ent:GetChildren()) do
            if not IsValid(part) or part:IsPlayer() or part:IsNPC() or part:IsNextBot() or part:IsVehicle()
                or part:IsDormant() or not part:GetModel() or concealed(part) then continue end
            part:DrawModel()
        end
    end
end

-- Le masque est composé après les passes opaques et translucides. Écrire
-- seulement le stencil, sans effacer la profondeur des murs ni repeindre la scène.
function V.ThermalMask(ply, list, range, source)
    if #list == 0 then return end
    render.ClearStencil()
    render.SetStencilWriteMask(0xFF) render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(1) render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE) render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP) render.SetStencilEnable(true)
    cam.Start3D()
    render.OverrideDepthEnable(true, false)
    render.OverrideColorWriteEnable(true, false)
    render.OverrideAlphaWriteEnable(true, false)
    render.MaterialOverride(thermalMaterial)
    local ok, err = xpcall(drawHeat, debug.traceback, ply, list, range * range, source)
    render.MaterialOverride()
    render.OverrideAlphaWriteEnable(false)
    render.OverrideColorWriteEnable(false)
    render.OverrideDepthEnable(false, false)
    cam.End3D()
    if ok then
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)
        surface.SetDrawColor(255, 255, 255, 240)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end
    render.SetStencilEnable(false)
    if not ok then ErrorNoHalt("[PP.UI Thermal] " .. tostring(err) .. "\n") end
end

local thermalFrame
function V.ThermalView(ply, battery, range, source)
    if thermalFrame == FrameNumber() or not V.CanApplyOperatorVision(ply, source) then return end
    thermalFrame = FrameNumber()
    V.OpticFilter(true, battery, true)
    V.ThermalMask(ply, V.OpticCandidates(source or ply, range), range, source)
end


function V.OpticFilter(active,battery,thermal)
    local low=0
    if active and (tonumber(battery) or 100)<10 then
        local flicker=math.abs(math.sin(CurTime()*10))
        low=flicker*.04
        surface.SetDrawColor(UI.Color("danger",8+flicker*16)) surface.DrawRect(0,0,ScrW(),ScrH())
    end
    DrawColorModify({
        ["$pp_colour_addr"]=thermal and 0 or low,["$pp_colour_addg"]=thermal and 0 or .02,
        ["$pp_colour_addb"]=thermal and 0 or .08,["$pp_colour_brightness"]=thermal and -.36 or -.02,
        ["$pp_colour_contrast"]=thermal and 1.22 or 1.02,["$pp_colour_colour"]=thermal and 0 or .92,
        ["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0
    })
end
function V.OpticShutter(opening,progress)
    local amount=UI.Ease(math.Clamp(tonumber(progress) or 0,0,1))
    local height=ScrH()*(opening and amount or 1-amount)
    local edge=(ScrH()-height)/2
    surface.SetDrawColor(UI.Color("black",245))
    surface.DrawRect(0,0,ScrW(),edge)
    surface.DrawRect(0,ScrH()-edge,ScrW(),edge)
    return edge
end
function V.Sonar(targets)
    if #targets>0 then halo.Add(targets,UI.Color("accent",210),2,2,1,true,true) end
end
function V.Reprint(strength,dark)
    DrawColorModify({
        ["$pp_colour_addr"]=0, ["$pp_colour_addg"]=strength*0.006, ["$pp_colour_addb"]=strength*0.014,
        ["$pp_colour_brightness"]=-dark, ["$pp_colour_contrast"]=1,
        ["$pp_colour_colour"]=1-math.Clamp(strength*1.55,0,1),
        ["$pp_colour_mulr"]=0, ["$pp_colour_mulg"]=0, ["$pp_colour_mulb"]=0
    })
    DrawMotionBlur(0.1, strength*0.65, 0.015)
end
function V.Cyber(strength)
    DrawColorModify({
        ["$pp_colour_addr"]=strength*0.11,["$pp_colour_addg"]=0,["$pp_colour_addb"]=0,
        ["$pp_colour_brightness"]=-strength*0.065,["$pp_colour_contrast"]=1+strength*0.28,
        ["$pp_colour_colour"]=1-strength*0.75,
        ["$pp_colour_mulr"]=strength*0.3,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0
    })
    DrawMotionBlur(0.1,strength*0.35,0.015)
end
function V.CyberDiagnostic(strength,message)
    local w,h,now=ScrW(),ScrH(),CurTime()

    for i=1,18 do
        local edge=i/18
        surface.SetDrawColor(100,0,5,strength*(1-edge)*16)
        local inset=(i-1)*math.min(w,h)*0.012
        surface.DrawOutlinedRect(inset,inset,w-inset*2,h-inset*2,math.ceil(math.min(w,h)*0.012))
    end
    if strength<0.3 then return end
    local episode=math.floor(now/3)
    local x=w*0.5+math.sin(now*2.1)*strength*14
    local y=h*(0.33+(episode%3)*0.08)
    UI.Text(message,"medium",x,y,UI.Color("danger",180*strength),TEXT_ALIGN_CENTER)
    for i=1,3 do
        local sy=(h*(0.17*i+now*0.035))%h
        surface.SetDrawColor(150,15,12,22*strength)
        surface.DrawRect(w*0.08,sy,w*0.84,1+i*strength)
    end
end
function V.NightVision()

    DrawColorModify({
        ["$pp_colour_addr"]=0,["$pp_colour_addg"]=0,["$pp_colour_addb"]=0,
        ["$pp_colour_brightness"]=.06,["$pp_colour_contrast"]=1.15,["$pp_colour_colour"]=0,
        ["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0
    })
end

function V.NightVisionNoise() end
-- Courbe temporelle de Bleedout, du noir et blanc à la vision rouge assombrie.
local bleedout = {
	["$pp_colour_mulg"] = 1,
	["$pp_colour_mulb"] = 1,
}

local sedationBlur = Material("pp/blurscreen")
local LIMINAL_GRADE = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = -0.035, ["$pp_colour_contrast"] = 1.09, ["$pp_colour_colour"] = 0,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

function V.Liminal(ply)
	DrawColorModify(LIMINAL_GRADE)
	if UI.ReducedMotion and UI.ReducedMotion() then return end
	local speed = math.min(ply:GetVelocity():Length2D() / 300, 1)
	DrawMotionBlur(0.14, 0.09 + 0.23 * speed, 0.015)
end

function V.LastStand(elapsed)
	bleedout["$pp_colour_addr"] = 0.35 * elapsed
	bleedout["$pp_colour_addg"] = 0.01 * elapsed
	bleedout["$pp_colour_addb"] = 0.01 * elapsed
	bleedout["$pp_colour_brightness"] = -0.55 * elapsed
	bleedout["$pp_colour_contrast"] = 1 + 0.5 * elapsed
	bleedout["$pp_colour_colour"] = 0.2 * elapsed
	bleedout["$pp_colour_mulr"] = 1 - 0.5 * elapsed
	DrawColorModify(bleedout)
end

local sedation = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
function V.Sedation(amount)
	sedation["$pp_colour_addr"] = amount * 0.065
	sedation["$pp_colour_addb"] = amount * 0.045
	sedation["$pp_colour_brightness"] = -0.36 * amount * amount
	sedation["$pp_colour_contrast"] = 1 - 0.18 * amount
	sedation["$pp_colour_colour"] = 1 - 0.58 * amount
	DrawColorModify(sedation)
	if UI.ReducedMotion and UI.ReducedMotion() then return end
	-- Le flou de mouvement seul ne gêne plus la vision dès qu'on s'arrête.
	-- Une seule passe plein écran, avec un rayon quantifié par demi-pixel.
	if not sedationBlur:IsError() then
		local radius = math.floor(amount * 10 + 0.5) * 0.5
		if sedationBlur:GetFloat("$blur") ~= radius then
			sedationBlur:SetFloat("$blur", radius)
			sedationBlur:Recompute()
		end
		render.UpdateScreenEffectTexture()
		render.SetMaterial(sedationBlur)
		render.DrawScreenQuad()
	end
	DrawMotionBlur(0.35 - amount * 0.27, 0.54 * amount, 0.02)
end

function V.Berserker(active,exhausted)
    if active then
        local pulse = 0.5 + math.sin(CurTime() * 5.5) * 0.5
        DrawColorModify({
            ["$pp_colour_addr"] = 0.075 + pulse * 0.025,
            ["$pp_colour_addg"] = -0.018,
            ["$pp_colour_addb"] = -0.018,
            ["$pp_colour_brightness"] = -0.035,
            ["$pp_colour_contrast"] = 1.12,
            ["$pp_colour_colour"] = 0.72,
            ["$pp_colour_mulr"] = 0.12,
            ["$pp_colour_mulg"] = 0,
            ["$pp_colour_mulb"] = 0
        })
        DrawMotionBlur(0.08, 0.16 + pulse * 0.08, 0.01)
        return
    end
    if not exhausted then return end
    DrawColorModify({
        ["$pp_colour_addr"] = 0,
        ["$pp_colour_addg"] = 0,
        ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = -0.035,
        ["$pp_colour_contrast"] = 0.82,
        ["$pp_colour_colour"] = 0.05,
        ["$pp_colour_mulr"] = 0,
        ["$pp_colour_mulg"] = 0,
        ["$pp_colour_mulb"] = 0
    })
    local pulse = 0.5 + math.sin(CurTime() * 2.1) * 0.5
    DrawMotionBlur(0.18, 0.56 + pulse * 0.16, 0.012)
end

function V.Gas(strength)
    local s=math.Clamp(tonumber(strength) or 0,0,1)
    DrawColorModify({["$pp_colour_addr"]=s*.025,["$pp_colour_addg"]=s*.015,["$pp_colour_addb"]=0,
        ["$pp_colour_brightness"]=-s*.12,["$pp_colour_contrast"]=1+s*.3,["$pp_colour_colour"]=1-s*.8,
        ["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0})
    DrawMotionBlur(.15,.1+s*.5,.015)
end
function V.GasTerror(variant,strength)
    local a=math.Clamp(tonumber(strength) or 0,0,1)
    if a<=0 then return end
    local w,h=ScrW(),ScrH()
    surface.SetDrawColor(65,0,0,150*a) surface.DrawRect(0,0,w,h)

    if variant==1 then
        draw.NoTexture() surface.SetDrawColor(5,0,0,235*a)
        surface.DrawPoly({{x=w*.25,y=h*.1},{x=w*.75,y=h*.1},{x=w*.65,y=h*.9},{x=w*.35,y=h*.9}})
        surface.SetDrawColor(240,215,160,220*a)
        surface.DrawRect(w*.36,h*.34,w*.09,h*.035) surface.DrawRect(w*.56,h*.34,w*.09,h*.035)
    elseif variant==2 then
        surface.SetDrawColor(0,0,0,230*a)
        for i=1,8 do surface.DrawOutlinedRect(w*(.04*i),h*(.035*i),w*(1-.08*i),h*(1-.07*i),8) end
    else
        surface.SetDrawColor(220,210,195,220*a)
        for i=1,5 do
            local x=w*(.2+i*.1)
            for n=1,8 do surface.DrawLine(x+n,h*.15,x+w*.15+n,h*.85) end
        end
    end
end
function V.GasMessage(text,alpha)
    alpha=math.Clamp(tonumber(alpha) or 0,0,1)
    if alpha<=0 then return end
    local width=math.min(UI.Scale(760),ScrW()-UI.Scale(64))
    local lines,lineH=UI.Wrap(text or "","title",width)
    local x,y=ScrW()/2,ScrH()/2-#lines*lineH/2
    for index,line in ipairs(lines) do
        local py=y+(index-1)*lineH
        UI.Text(line,"title",x+UI.Scale(2),py+UI.Scale(2),UI.Color("black",255*alpha),TEXT_ALIGN_CENTER)
        UI.Text(line,"title",x,py,UI.Color("text",255*alpha),TEXT_ALIGN_CENTER)
    end
end
local implantGrade = {
    [3]={
        ["$pp_colour_addr"]=0,["$pp_colour_addg"]=0,["$pp_colour_addb"]=0,
        ["$pp_colour_brightness"]=-.15,["$pp_colour_contrast"]=.7,["$pp_colour_colour"]=0,
        ["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0
    },
}
local implantHalo = {[3]=UI.Themes.recognition.echo}

function V.ImplantVision(mode)
    if mode==1 then return V.NightVision() end
    local grade=implantGrade[mode]
    if grade then DrawColorModify(grade) end
end
function V.ImplantTargets(targets,mode)
    local color=implantHalo[mode]
    if color and #targets>0 then halo.Add(targets,color,1,1,1,true,mode==3) end
end
local berserkerGradients = {
    left = Material("vgui/gradient-l", "smooth"),
    right = Material("vgui/gradient-r", "smooth"),
    up = Material("vgui/gradient-u", "smooth"),
    down = Material("vgui/gradient-d", "smooth")
}
local berserkerBlood = {
    Material("decals/blood1", "smooth"),
    Material("decals/blood2", "smooth")
}

function V.Shellshock()
    DrawColorModify({
        ["$pp_colour_addr"]=0,["$pp_colour_addg"]=0,["$pp_colour_addb"]=0,
        ["$pp_colour_brightness"]=0,["$pp_colour_contrast"]=1,["$pp_colour_colour"]=0,
        ["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0
    })
    DrawMotionBlur(.1,.8,.01)
end

function V.BerserkerEdges()
    local now=CurTime()
        local pulse = 0.5 + math.sin(now * 5.5) * 0.5
        local edge = UI.Scale(92)
        local alpha = math.floor(48 + pulse * 38)
        surface.SetDrawColor(145, 0, 0, alpha)
        surface.SetMaterial(berserkerGradients.left)
        surface.DrawTexturedRect(0, 0, edge, ScrH())
        surface.SetMaterial(berserkerGradients.right)
        surface.DrawTexturedRect(ScrW() - edge, 0, edge, ScrH())
        surface.SetMaterial(berserkerGradients.up)
        surface.DrawTexturedRect(0, 0, ScrW(), edge)
        surface.SetMaterial(berserkerGradients.down)
        surface.DrawTexturedRect(0, ScrH() - edge, ScrW(), edge)

        local bloodSize = math.floor(math.min(ScrW(), ScrH()) * 0.48)
        surface.SetDrawColor(150, 8, 8, math.floor(72 + pulse * 40))
        surface.SetMaterial(berserkerBlood[1])
        surface.DrawTexturedRectRotated(UI.Scale(75), UI.Scale(85), bloodSize, bloodSize, -22)
        surface.SetMaterial(berserkerBlood[2])
        surface.DrawTexturedRectRotated(ScrW() - UI.Scale(80), ScrH() - UI.Scale(75), bloodSize, bloodSize, 158)
    end

