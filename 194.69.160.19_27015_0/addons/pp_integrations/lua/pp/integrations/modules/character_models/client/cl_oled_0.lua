-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/character_models/client/cl_oled.lua
-- Le même profil sert au monde, aux copies de corps et aux aperçus Derma.
if not PPChar or not PPChar.OutfitAppearance then
    include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("characters_catalogue")
end
local U,A=PPChar.Uniform,PPChar.OutfitAppearance
local base="pp/integrations/modules/character_models/client/"
local surfaceSet=include(base.."cl_uniform_surfaces.lua")
local lenses=include(base.."cl_uniform_lenses.lua")
local profiles=setmetatable({},{__mode="k"})
local refresh=setmetatable({},{__mode="k"})
local fallback=U.ColorKey(U.ResolveColors(nil,U.Female,false))
local names={
    alpha1="ALPHA-1",alpha9="ALPHA-9",beta7="BÊTA-7",delta4="DELTA-4",delta45="DELTA-45",
    etat_major="ÉTAT-MAJOR",k9="K9",nu7="NU-7",sigma66="SIGMA-66",spectre="SPECTRE",
    echo12="ECHO-12",groupe_interet="GI",liberateurs="LIB",sans_affectation="FIM"
}
local function color(value,start)
    return Vector(tonumber(value:sub(start,start+1),16)/255,
        tonumber(value:sub(start+2,start+3),16)/255,tonumber(value:sub(start+4,start+5),16)/255)
end
local function panelContent(p,spec)
    local pages={{"RÉGIMENT",p.regiment}}
    local assignment=Aden_DC.Jobs and Aden_DC.Jobs[spec]
    local duty=assignment and assignment.specialization_name
    if not duty or duty=="" then
        duty=p.branch=="alpha9" and "Anomalie" or p.branch=="etat_major" and "Commandement"
            or p.dog and "K9" or "Opérateur"
    end
    pages[#pages+1]={"SPÉCIALISATION",duty}
    if p.medic and duty~="Médecin" then pages[#pages+1]={"SERVICE","MÉDECIN"} end
    if p.functionTitle~="" then pages[#pages+1]={"QUALIFICATION",p.functionTitle} end
    if p.functionExtra~="" then pages[#pages+1]={"QUALIFICATION",p.functionExtra} end
    if p.name~=p.regiment then pages[#pages+1]={"NOM DE CODE",p.name} end
    local foot=p.rank~="" and p.rank.."  /  "..p.regiment or p.regiment
    if p.number~="" then foot=foot.."   "..p.number end
    local key=table.concat({"oled",foot,p.name,duty,p.functionTitle,p.functionExtra,p.medic and "1" or "0"},"|")
    return {key=key,pages=pages,foot=foot}
end
-- Le feuillage du pack est déjà légèrement violet. Équilibrer cet albédo
-- avant de lui rendre une part de la teinte de l'unité, indépendamment des LED.
local LEAF_INFLUENCE = 0.12
local function foliageColor(dye)
	local base = 1 - LEAF_INFLUENCE

	return Vector(
		base + dye.x * LEAF_INFLUENCE,
		(base + dye.y * LEAF_INFLUENCE) * 1.045,
		(base + dye.z * LEAF_INFLUENCE) * 0.965
	)
end

local function wearer(ent)
	if PPChar.ReadPlayerState then
		if PPChar.ReadPlayerState(ent, "PPChar_NoActiveCharacter", false) then return 0 end
		return PPChar.ReadPlayerState(ent, "PPChar_CharacterID", 0)
	end
	if ent:GetNWBool("PPChar_NoActiveCharacter", false) then return 0 end

	return ent:GetNWInt("PPChar_CharacterID", 0)
end

-- Le modèle et son texte peuvent arriver avant la fiche. Une sélection qui
-- change interdit de prolonger l'ancien profil lors d'un trou de visibilité.
hook.Add("PPChar_IdentityUpdated", "PP.FIM.Wearer", function(ent, id)
	local profile = profiles[ent]
	if not profile or not profile.character or not IsValid(ent) or not id then return end
	if profile.user ~= ent:UserID() or profile.model ~= ent:GetModel() then
		profiles[ent] = nil
	elseif profile.character == 0 and ent:GetNW2String("PP.FIM.Look", "") == profile.text then
		profile.character = wearer(ent)
	elseif profile.character ~= id.id then
		profiles[ent] = nil
	end
end)

-- Pendant le retour dans la PVS, le corps et la place LVS peuvent précéder
-- la chaîne NW2 du porteur. Ne jamais emprunter la tenue d'un autre personnage.
function U.LastPlayerLook(ent)
	local p = profiles[ent]
	if p and p.character and p.character > 0 and p.user == ent:UserID() and p.model == ent:GetModel()
		and wearer(ent) == p.character then
		return p.text
	end

	return ""
end

local function read(ent, model)
    local text=U.Value(ent)
    local old=profiles[ent]
	if ent.PPUniformNativeDraw and text:sub(1, 4) ~= "nu7|" then
		if old and old.model == model and old.fallbackRole == ent.PPRole then return old end
		text = PP_PNJ.Appearance.Nu7Look(ent) or text
	end
    if old and old.text==text and old.model==model then return old end
    local cell=string.Explode("|",text,false)
    local branch=cell[1] or ""
    local flags=tonumber(cell[4]) or 0
    local number=cell[5] or ""
    local colors=cell[7] or ""
    if not ((#colors==21 and colors:match("^%x+%-$")) or (#colors==26 and colors:match("^%x+$"))) then colors=fallback end
    local c=U.BranchColor(branch)
    local dye=Vector(c.r/255,c.g/255,c.b/255)
    local regiment=names[branch] or "FIM"
    local title=bit.band(flags,8)~=0 and "FORMATEUR" or ""
    if title=="" and bit.band(flags,16)~=0 then title="INSTRUCTEUR" end
    local name=cell[6] or ""
    local p={
        model=model,text=text,dog=model==U.Dane or model==U.Shepherd,female=model==U.Female,
        branch=branch,regiment=regiment,number=number,rank=cell[3] or "",
        name=name~="" and name or regiment,
        functionTitle=title,functionExtra="",
        medic=bit.band(flags,1)~=0,ghillie=bit.band(flags,2)~=0,police=bit.band(flags,4)~=0,
        -- Le tissu du béret reçoit toute la teinte, contrairement au camouflage de la veste.
        -- Calcul unique par profil, sans toucher à la teinte de l'unité ou des autres écrans.
        beret=branch=="sans_affectation" and Vector(1.25,1.25,1.25) or dye*.40, leaf=foliageColor(dye),
        armor=(model==U.Dane or model==U.Shepherd) and (branch~="" and dye or Vector(1,1,1)) or nil,
        dye=dye,thread=dye*.62+Vector(.38,.38,.38),accent=#colors==26 and color(colors,21) or dye,
        hair=color(colors,1),iris=color(colors,7),irisKey=colors:sub(7,12),glass=branch=="spectre" and Vector(0,0,0) or color(colors,13),
        black=branch=="spectre" or colors:sub(13,18)=="000000",opacity=branch=="spectre" and 255 or tonumber(colors:sub(19,20),16)
    }
    p.display=panelContent(p,cell[2] or "")
	if ent.PPUniformNativeDraw and U.Value(ent) ~= text then p.fallbackRole = ent.PPRole end
    if ent:IsPlayer() and text ~= "" then
        p.character = wearer(ent)
        p.user = ent:UserID()
    end
    profiles[ent]=p
    return p
end
-- Le moteur appelle directement le gestionnaire de surface pour chaque
-- maillage. Le descripteur du proxy est stable pendant sa durée de vie.
surfaceSet.ReadProfile = read
matproxy.Add({name = "PPFIMSurface", init = surfaceSet.ProxyInit, bind = surfaceSet.Bind})

-- Les doubles clients ne reçoivent pas la cible du regard d’un joueur.
-- À défaut, le moteur peut les faire regarder vers l’origine du monde.
function U.AlignProxyEyes(ent)
	local slot = ent.PPUniformEyeAttachment
	if not slot then
		local model = ent:GetModel()
		slot = (model == U.Male or model == U.Female) and ent:LookupAttachment("eyes") or 0
		ent.PPUniformEyeAttachment = slot
	end
	if slot <= 0 then return end
	local eyes = ent:GetAttachment(slot)
	if eyes then ent:SetEyeTarget(eyes.Pos + eyes.Ang:Forward() * 512) end
end

function U.Before(ent,preview,flags)
    if not IsValid(ent) then return end
    local model=ent:GetModel()
    if ent.PPFIMSlotModel and ent.PPFIMSlotModel ~= model then surfaceSet.ReleaseSlots(ent) end
    if not U.Supported(model) then profiles[ent]=nil return end
    local identity=preview and A.Previews[ent]
    if identity and (refresh[ent] or 0)<=RealTime() then
        refresh[ent]=RealTime()+.15
        A.Preview(ent,identity)
    end
    if not ent:IsPlayer() then
        local visible=PPRuntimeFixes and PPRuntimeFixes.OutfitVisibility
        if visible then visible.Update(ent) end
    end
    local p=read(ent,model)
    surfaceSet.Apply(ent, p, preview, flags)
end
local depthFlags=bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0x40000000,STUDIO_SSAODEPTHTEXTURE or 0x08000000)
local function gaze(ent, profile, slot, variant)
	lenses.Lens(ent, slot, surfaceSet.Optical(variant or "spectre", profile.accent, 0.97))
end

function U.After(ent,preview,flags)
    local p=profiles[ent]
    if not p or (flags and bit.band(flags,depthFlags)~=0) then return end
    local hat=ent:GetBodygroup(1)
	local spectre = p.branch == "spectre"
    -- Aucun verre additionnel pour ces combinaisons de tenue.
    if not spectre and (p.dog or (hat ~= 10 and hat ~= 11 and p.branch ~= "echo12")) then return end
    if not preview then
        local _,_,_,alpha=ent:GetColor4Part()
        if (ent:GetNoDraw() and not ent.PPSeatSource) or alpha<200 or render.GetBlend()<.75
			or ent:GetNWBool("CloakActive",false)
            or EyePos():DistToSqr(ent:GetRenderOrigin() or ent:GetPos())>1600*1600 then return end
    end
	local mask = ent:GetBodygroup(3)
	if p.dog then
		if not spectre then return end
		if mask == 2 then gaze(ent, p, mask) end
		if mask == 3 then gaze(ent, p, mask, "spectre_round") end
		return
	end

	if hat == 12 then
		if spectre then gaze(ent, p, 12, "spectre_m50") end
		return
	end

	if p.branch == "echo12" and mask >= 1 and mask <= 3 then
		lenses.Lens(ent, mask, surfaceSet.Optical("echo12", p.accent, 0.94))
	elseif spectre then
		-- Le verre de casque et les lunettes utilisent le même VMT. Rétablir
		-- l'opacité des lunettes sur leur seule géométrie avant le regard.
		if hat >= 7 and hat <= 9 and (mask == 1 or mask == 2 or mask == 6) then
			lenses.Lens(ent, mask, surfaceSet.Optical("flat", p.glass, 1))
		end
		if mask == 7 then
			lenses.Lens(ent, mask, surfaceSet.Optical("flat", p.glass, 0.52))
			gaze(ent, p, mask)
		elseif mask == 3 then
			gaze(ent, p, mask, "spectre_m50")
		elseif mask == 4 then
			gaze(ent, p, mask, "spectre_round")
		elseif mask == 1 or mask == 2 or (mask == 6 and hat >= 6 and hat <= 11) then
			gaze(ent, p, mask)
		end
	end

	if hat == 10 or hat == 11 then
		-- Une vitre VIP claire ne doit pas blanchir les lentilles par addition de lumière.
		if not p.black then lenses.Lens(ent, hat, surfaceSet.Optical("flat", vector_origin, 0.55)) end
		lenses.Lens(ent, hat, surfaceSet.Optical("nvg", p.accent, 0.40))
	end
end
-- Les vues PP personnalisent souvent PostDrawModel après le constructeur.
-- Dessiner les lentilles dans leur cadrage, avant l'objet éventuellement tenu.
function U.BindPanel(panel)
    if panel.PPUniformBound or not panel.DrawModel then return end
    panel.PPUniformBound=true
    local drawPanel=panel.DrawModel
    local post
    local function overlay(view,ent,...)
        U.After(ent,true)
        if post then return post(view,ent,...) end
    end
    function panel:DrawModel(...)
        local ent=self.Entity
        if not IsValid(ent) or not U.Supported(ent:GetModel()) then return drawPanel(self,...) end
        U.Before(ent,true)
        if self.PostDrawModel~=overlay then post=self.PostDrawModel end
        self.PostDrawModel=overlay
        local result=drawPanel(self,...)
        self.PostDrawModel=post
        return result
    end
end
-- Les ragdolls et les copies locales n'empruntent pas les hooks du joueur.
-- Conserver le dessin déjà installé (implants, PNJ) et ses indicateurs de passe.
function U.Attach(ent)
	if not IsValid(ent) or ent.PPUniformNativeDraw or ent.PPUniformOwnDraw or ent:IsPlayer() then return end
	if ent.PPUniformBound and ent.RenderOverride then return end
	if ent:EntIndex() <= 0 and not ent.PPUniformCorpse then return end
	if not U.Supported(ent:GetModel()) or ent:GetClass() == "pp_infected_host" then return end
	if not ent.PPUniformCorpse and not ent:IsNPC() and ent:GetClass() ~= "prop_ragdoll"
		and U.Value(ent) == "" then return end

	local original = ent.RenderOverride
	if not original and ent:IsScripted() then original = ent.Draw end
	ent.PPUniformBound = true
	function ent:RenderOverride(flags)
		U.Before(self, false, flags)
		if original then original(self, flags) else self:DrawModel(flags) end
		U.After(self, false, flags)
	end
end

hook.Add("CreateClientsideRagdoll", "PP.FIM.ClientCorpse", function(source, body)
	if not IsValid(source) or not IsValid(body) or not U.Supported(source:GetModel()) then return end
	body.PPUniformCorpse = true
	local snapshot = U.Snapshot(source)
	if snapshot.look ~= "" then U.ApplySnapshot(body, snapshot) end
	if not body.PPUniformBound then timer.Simple(0, function() U.Attach(body) end) end
end)

-- Certaines places LVS utilisent un ClientsideModel, réutilisé par nom de
-- siège. L'original ne copie que la peau du premier occupant. Ne jamais
-- modifier le joueur ni les positions et animations spécifiques au véhicule.
local function prepareSeat(model, source)
	local now, look = RealTime(), U.Value(source)
	if look == "" and source:IsPlayer() and model.PPSeatSource == source and model.PPSeatCharacter
		and model.PPSeatUser == source:UserID() and model.PPSeatCharacter > 0 and wearer(source) == model.PPSeatCharacter then
		look = model.PPUniformLook or ""
	end
	if model.PPUniformLook ~= look or model.PPSeatSource ~= source or (model.PPNextSeatLook or 0) <= now then
		model.PPSeatUser = source:IsPlayer() and source:UserID() or nil
		model.PPSeatCharacter = source:IsPlayer() and wearer(source) or nil
		model.PPUniformLook = look
		model.PPSeatSource = source
		model.PPNextSeatLook = now + .15
		if model:GetSkin() ~= source:GetSkin() then model:SetSkin(source:GetSkin()) end
		for i = 0, math.min(model:GetNumBodyGroups(), source:GetNumBodyGroups()) - 1 do
			local selection = source:GetBodygroup(i)
			if model:GetBodygroup(i) ~= selection then model:SetBodygroup(i, selection) end
		end
	end
end

function U.CreateSeatModel(vehicle, ply, slot, ...)
	local factory = vehicle.PPSeatFactory or vehicle.CreatePlayerModel
	if not IsValid(ply) or not isstring(slot) then return factory(vehicle, ply, slot, ...) end
	local source = ply
	local disguise = PPChar.Disguise
	if disguise and disguise.VisibleModel then
		local visible = disguise.VisibleModel(ply)
		if IsValid(visible) then source = visible end
	end
	local previous = vehicle:GetPlayerModel(slot)
	local path = source:GetModel()
	if IsValid(previous) and (previous.PPSeatPlayer ~= ply or previous:GetModel() ~= path) then
		vehicle:RemovePlayerModel(slot)
	end
	local model = factory(vehicle, ply, slot, ...)
	if not IsValid(model) then return model end
	model.PPSeatPlayer = ply
	if source ~= ply and model:GetModel() ~= path then model:SetModel(path) end
	if U.Supported(path) then prepareSeat(model, source) end

	return model
end

-- Les véhicules PP ont placé le double avant de calculer la distance
-- des yeux et des optiques. Les places externes gardent leur fabrique LVS.
function U.DrawSeatModel(model)
	if not model.PPSeatSource then return model:DrawModel() end
	U.Before(model, false)
	model:DrawModel()
	U.After(model, false)
end

local function createOccupant(vehicle, ply, slot, ...)
	local model = U.CreateSeatModel(vehicle, ply, slot, ...)
	if IsValid(model) and model.PPSeatSource then U.Before(model, false) end

	return model
end

local function onBodyLook(ent)
	if not IsValid(ent) or ent.PPUncoveredOutfit then return end
	U.Attach(ent)
end

local function register(ent)
	if not IsValid(ent) or ent:IsPlayer() or ent.PPUniformOwnDraw then return end
	if ent.CreatePlayerModel and ent.GetPlayerModel and ent.RemovePlayerModel and not ent.PPSeatFactory
		and (ent.LVS or ent:GetClass():StartWith("lvs_") or ent:GetClass():StartWith("sw_")) then
		ent.PPSeatFactory = ent.CreatePlayerModel
		ent.CreatePlayerModel = createOccupant
	end
	if ent.PPUniformBound and ent.RenderOverride then return end
	if ent:GetClass() == "prop_ragdoll" then
		ent:SetNW2VarProxy("PP.FIM.Look", onBodyLook)
		if not ent.PPUncoveredOutfit then U.Attach(ent) end
	elseif ent:IsNPC() or U.Supported(ent:GetModel()) then
		U.Attach(ent)
	end
end

hook.Add("NetworkEntityCreated", "PP.FIM.Equipment", function(ent)
	if not IsValid(ent) or ent:IsPlayer() then return end
	if ent:GetClass() == "prop_ragdoll" or ent:IsNPC() or ent.CreatePlayerModel or U.Supported(ent:GetModel()) then
		timer.Simple(0, function() register(ent) end)
	end
end)
hook.Remove("EntityNetworkedVarChanged", "PP.FIM.ProxyLook")

hook.Add("NotifyShouldTransmit", "PP.FIM.Equipment", function(ent, on)
	if on then
		if ent.PPFIMSlots then surfaceSet.ReleaseSlots(ent) end
		register(ent)
	end
end)
local function existing()
	for _, ent in ents.Iterator() do register(ent) end
end
hook.Add("InitPostEntity", "PP.FIM.Bodies", existing)
if IsValid(LocalPlayer()) then existing() end

hook.Add("PrePlayerDraw","PP.FIM.Markings",function(ply,flags)
    if flags == 0 and ARC9 and ARC9.PPWorldModelOwner == ply then return end
    if PPChar.Disguise and PPChar.Disguise.DrawingPlayer == ply then return end
    U.Before(ply, false, flags)
end)
hook.Add("PostPlayerDraw","PP.FIM.Optics",function(ply,flags)
	local cover = PPChar.Disguise and PPChar.Disguise.Drawing
	if IsValid(cover) and PPChar.Disguise.DrawingPlayer == ply then
		U.After(cover, true, flags)
		return
	end
    if flags == 0 and ARC9 and ARC9.PPWorldModelOwner == ply then return end
    U.After(ply, false, flags)
end)
hook.Add("PreDrawPlayerHands","PP.FIM.Sleeves",function(_,_,ply)
    if not IsValid(ply) or not U.Supported(ply:GetModel()) then return end
	local disguise = PPChar.Disguise
	local cover = disguise and disguise.VisibleModel and disguise.VisibleModel(ply) or nil
	local source = IsValid(cover) and U.Supported(cover:GetModel()) and cover or ply
	surfaceSet.Hands(read(source, source:GetModel()))
end)
hook.Add("PreRender", "PP.FIM.Prepare", function()
	surfaceSet.Update()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if ply.PPFIMSlotModel and ply.PPFIMSlotModel ~= ply:GetModel() then surfaceSet.ReleaseSlots(ply) end
end)
hook.Add("GameContentChanged","PP.FIM.Reload",surfaceSet.Changed)
hook.Add("InitPostEntity","PP.FIM.Optics",lenses.Prime)
if IsValid(LocalPlayer()) then lenses.Prime() end
return true

