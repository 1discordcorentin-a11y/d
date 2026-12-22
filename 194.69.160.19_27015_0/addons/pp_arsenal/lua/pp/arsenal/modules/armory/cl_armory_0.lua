-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/armory/cl_armory.lua
return function(ENT, context)
local CONFIG = context.CONFIG
local ppArmoryIsTable = context.ppArmoryIsTable
local ppArmoryTrim = context.ppArmoryTrim
local ppArmoryListContains = context.ppArmoryListContains
local ppArmoryHasRequiredValue = context.ppArmoryHasRequiredValue
local ppArmoryGetCharacterInfo = context.ppArmoryGetCharacterInfo
local ppArmoryAccessRuleAllowed = context.ppArmoryAccessRuleAllowed
local ppArmoryAccessAllowed = context.ppArmoryAccessAllowed
local ppArmoryIsAccessBlocked = context.ppArmoryIsAccessBlocked
local ppArmoryGetCategory = context.ppArmoryGetCategory
local ppArmoryGetItems = context.ppArmoryGetItems
local ppArmoryFindItem = context.ppArmoryFindItem
local ppArmoryGetKind = context.ppArmoryGetKind
local ppArmoryIsEntityEquipment = context.ppArmoryIsEntityEquipment
local ppArmoryGetEntitySlot = context.ppArmoryGetEntitySlot
local ppArmoryCanAccessItem = context.ppArmoryCanAccessItem
local ppArmoryFormatPrice = context.ppArmoryFormatPrice

    if not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
    local mountPresets = include("pp/arsenal/modules/armory/cl_presets.lua")
    local U=PP.UI.Modern or PP.UI
    local G=U.Graphite
    local ActiveFrame,ActiveState,ActiveEntity,SelectedCategory,SelectedItemClass
    local lastView
    local catalogue = context.Catalogue
    local P = catalogue.Preview
    local catalogueRevision, cataloguePatch, catalogueReceived = 0, {}, false

    function ENT:Draw()
        self:DrawModel()
        U.World.ServiceLabel(self, "Armurerie", "equipment")
    end

    local function getLoadout()
        ActiveState = ActiveState or {}
        ActiveState.loadout = ActiveState.loadout or { weapons = {}, equipment = {} }
        ActiveState.loadout.weapons = ActiveState.loadout.weapons or {}
        ActiveState.loadout.equipment = ActiveState.loadout.equipment or {}
        return ActiveState.loadout
    end

    local function getUnlocked()
        ActiveState = ActiveState or {}
        ActiveState.unlocked = ActiveState.unlocked or {}
        return ActiveState.unlocked
    end

    local licenseCategory = "@arc9"
	local function available(item)
		return ActiveState and not ActiveState.outdated and ActiveState.catalogue == catalogueRevision and ActiveState.available
			and ActiveState.available[item.class] == true
	end
    local function licenses()
        if PP_ARC9 and PP_ARC9.ClientUnlocksReady and PP_ARC9.ClientUnlocksReady() then
            return PP_ARC9.ClientLicenses
        end
    end

    local function owned(category, class)
        if category == licenseCategory then
            local records = licenses()
            return records and records[class] == true or false
        end
        return getUnlocked()[class] == true
    end

    local licenseSource, licenseRows, licenseLookup
    local function attachmentList()
        local records = licenses()
        if records and licenseSource == records then return licenseRows end
        licenseSource, licenseRows, licenseLookup = records, {}, {}
        for id in pairs(records or {}) do
            local data = ARC9 and ARC9.GetAttTable and ARC9.GetAttTable(id)
            local label = data and ARC9.GetPhraseForAtt and ARC9:GetPhraseForAtt(id, "PrintName")
            if not isstring(label) or label == "" then label = data and data.PrintName or id end
            local item = {class = id, name = label, license = true, retired = not data}
            licenseRows[#licenseRows + 1] = item
            licenseLookup[id] = item
        end
        table.sort(licenseRows, function(a, b)
            if a.name == b.name then return a.class < b.class end
            return a.name < b.name
        end)
        return licenseRows
    end

    local function isEquipped(catKey, item)
        if catKey == licenseCategory then return false end
        local loadout = getLoadout()
        if catKey=="kevlar" then return (loadout.kevlar or "medium")==item.class end
        local kind = ppArmoryGetKind(catKey)
        if kind == "equipment" then return loadout.equipment[tostring(item.class or "")] == true end
        return loadout.weapons[catKey] == tostring(item.class or "")
    end

    local function clientItemRequiresUnlock(item)
        return math.max(0, math.floor(tonumber(item and item.price or 0) or 0)) > 0
    end

    local function isUnlocked(item)
        if not clientItemRequiresUnlock(item) then return true end
        return getUnlocked()[tostring(item.class or "")] == true
    end

    local function getVisibleItems(catKey, admin)
        if catKey == licenseCategory and not admin then return attachmentList() end
        local out = {}
        if admin then
			for _, item in ipairs(ppArmoryGetItems(catKey)) do
				if item.enabled ~= false then out[#out + 1] = item end
			end
			return out
		end
        if catKey=="kevlar" then
            for _,key in ipairs({"light","medium","heavy"}) do
                local kind=PPKevlar and PPKevlar.Types[key]
                if kind then out[#out+1]={name="Kevlar "..kind.name,class=key,kevlar=kind} end
            end
            return out
        end
		local unlocked = getUnlocked()
		for _, item in ipairs(ppArmoryGetItems(catKey)) do
			if item.enabled ~= false and (available(item) or unlocked[item.class] == true or isEquipped(catKey, item)) then
				out[#out + 1] = item
			end
		end
        return out
    end

    local function sendAction(catKey, item, action, quoteID)
        if not IsValid(ActiveEntity) or not IsValid(ActiveFrame) or U.IsWindowClosing(ActiveFrame) then return end
        if not ActiveState or ActiveState.catalogue ~= catalogueRevision then return end
        if (action == "unlock" or action == "unlock_bonus" or action == "equip")
            and catKey ~= "kevlar" and not available(item) then return end
        local actor = PP_Core.Critical.Actor(LocalPlayer())
        if not PP_Core.Critical.SameActor(ActiveState.actor, actor) or ActiveState.outdated then return end
        if catKey == licenseCategory and (not item or not owned(catKey, item.class)) then return end
        if IsValid(ActiveFrame) then ActiveFrame:PPArmorySetStatus("") end
        net.Start("PPArmory_RequestAction")
            net.WriteEntity(ActiveEntity)
            net.WriteString(tostring(catKey or ""))
            net.WriteString(tostring(item and item.class or ""))
            net.WriteString(tostring(action or ""))
            net.WriteUInt(catalogueRevision, 32)
            PP_ARC9.WriteActorToken(actor)
            if quoteID then net.WriteUInt(quoteID, 32) end
        net.SendToServer()
    end

    net.Receive("PPArmory_SaleQuote", function()
        local ent, catKey, class = net.ReadEntity(), net.ReadString(), net.ReadString()
        local revision, quoteID, amount = net.ReadUInt(32), net.ReadUInt(32), net.ReadUInt(32)
		local fullRefund = net.ReadBool()
        local basis = net.ReadBool() and "du tarif actuel (ancien achat sans reçu)." or "du prix payé."
        if not IsValid(ActiveFrame) or U.IsWindowClosing(ActiveFrame) or not IsValid(ent) or ActiveEntity ~= ent or revision ~= catalogueRevision
            or catKey ~= SelectedCategory or class ~= SelectedItemClass then return end
        local item = catKey == licenseCategory and licenseLookup and licenseLookup[class] or ppArmoryFindItem(catKey, class)
        if not item or not fullRefund and isEquipped(catKey, item) or not owned(catKey, class) then return end
        local frame = ActiveFrame
        if frame.PPArmoryMode then return end
        U.ConfirmOverlay(frame, "Revendre à l’armurerie",
            item.name .. (item.license and " sera retiré de vos licences et des montages concernés. Vous recevrez "
                or " sera retiré de vos achats. Vous recevrez ") .. string.Comma(amount) .. " "
                .. CONFIG.CurrencyShort .. (fullRefund and ", soit 100 % " or ", soit 50 % ") .. basis,
            "Revendre",
            function()
                if IsValid(frame) and ActiveFrame == frame and not U.IsWindowClosing(frame) and not frame.PPArmoryMode and ActiveEntity == ent
                    and SelectedCategory == catKey and SelectedItemClass == class and catalogueRevision == revision
                    and (fullRefund or not isEquipped(catKey, item)) and owned(catKey, class) then
                    sendAction(catKey, item, "sell", quoteID)
                end
            end)
    end)

    local previewModelCache = {}
    local function validPreviewModel(path)
        return P.MountedModel(path)
    end

    local function resolveModel(item, safeOnly)
        if item and item.license then return end
        local class = string.Trim(tostring(item and item.class or ""))
        local override = item and item.preview_model
        if override == nil then override = CONFIG.PreviewModelOverrides[class] end
        local configuredModel = validPreviewModel(override)
        if configuredModel then return configuredModel end
        local explicitModel = validPreviewModel(item and (item.previewModel or item.preview_model or item.worldModel or item.worldmodel or item.world_model or item.model))
        if explicitModel then return explicitModel end
        if class == "" then return "models/error.mdl" end
        if previewModelCache[class] then return previewModelCache[class] end
        local mounted = P.ClassModel(class, item and item.equipment_type == "entity")
        if mounted then
            previewModelCache[class] = mounted
            return mounted
        end

        local liveWeapon = IsValid(LocalPlayer()) and LocalPlayer():GetWeapon(class) or nil
        if IsValid(liveWeapon) then
            if isfunction(liveWeapon.GetProcessedValue) then
                for _, key in ipairs({"WorldModel", "WorldModelOverride", "WorldModelMirror", "WModel"}) do
                    local ok, processed = pcall(liveWeapon.GetProcessedValue, liveWeapon, key)
                    local liveProcessedModel = ok and validPreviewModel(processed) or nil
                    if liveProcessedModel then return liveProcessedModel end
                end
            end
            local liveEntityModel = validPreviewModel(liveWeapon:GetModel())
            if liveEntityModel then return liveEntityModel end
        end

        local candidates, seen = {}, {}
        local function addCandidate(value)
            if not isstring(value) then return end
            value = string.Trim(value)
            local key = string.lower(value)
            if value == "" or seen[key] then return end
            seen[key] = true
            candidates[#candidates + 1] = value
        end

        local directKeys = {"WorldModel", "WorldModelOverride", "WorldModelMirror", "WorldModelPath", "WModel", "WM", "worldmodel", "world_model", "Model", "model"}
        local function collectModels(tbl, depth, visited)
            if not istable(tbl) or depth > 2 then return end
            visited = visited or {}
            if visited[tbl] then return end
            visited[tbl] = true
            for _, key in ipairs(directKeys) do addCandidate(tbl[key]) end
            if depth >= 2 then return end
            for key, value in pairs(tbl) do
                if istable(value) then
                    local normalized = string.lower(tostring(key or ""))
                    if string.find(normalized, "model", 1, true) or string.find(normalized, "visual", 1, true) or string.find(normalized, "world", 1, true) then
                        collectModels(value, depth + 1, visited)
                    end
                end
            end
        end

        if validPreviewModel(class) then addCandidate(class) end
        if not safeOnly then collectModels(item, 0) end

        if IsValid(liveWeapon) and not safeOnly then
            addCandidate(liveWeapon:GetModel())
            collectModels(liveWeapon, 0)
        end

        local stored = weapons.GetStored and weapons.GetStored(class) or nil
        local registered = weapons.Get(class)
        if safeOnly then

            for _, key in ipairs(directKeys) do
                addCandidate(stored and stored[key])
                addCandidate(registered and registered[key])
            end
        else
            collectModels(stored, 0)
            collectModels(registered, 0)
        end

        for _, candidate in ipairs(candidates) do
            local valid = validPreviewModel(candidate)
            if valid then
                previewModelCache[class] = valid
                return valid
            end
        end

        return "models/error.mdl"
    end

    function U.GetWeaponPreviewModel(class)
        local model = resolveModel({class = class}, true)
        if model ~= "models/error.mdl" then return model end
    end

    local function countSelectedWeapons()
        return table.Count(getLoadout().weapons or {})
    end

    local function countSelectedEquipment()
        return table.Count(getLoadout().equipment or {})
    end

    local S = U.Scale
	local gear = U.Themes.gear
	local paper, subdued = gear.text, gear.secondary
	local amber, dark, gold = gear.amber, gear.background, gear.accent
	local danger = gear.danger
	local categoryIcons = {pistol = "pistol", light = "armory_light", heavy = "armory_heavy",
		support = "armory_support", sniper = "armory_sniper", equipment = "armory_equipment", kevlar = "shield"}
	local buttonIcons = {equipment = "armory_equipment", settings = "armory_settings", save = "armory_save",
		check = "checkmark"}
	local function drawCategoryIcon(name, x, y, side, color)
		U.DrawIcon(buttonIcons[name] or name, x, y, side, color)
	end

	local pictures, pictureVersion = {}, 0
	local folders = {"pp_ui/spawnmenu/", "entities/loadout/", "entities/pp_cards/", "entities/"}
	local function picture(class)
		local cached = pictures[class]
		if cached ~= nil then
			if cached then return cached.material, cached.full end
			return
		end
		local suffix = class .. ".png"
		for index, prefix in ipairs(folders) do
			local path = prefix .. suffix
			if file.Exists("materials/" .. path, "GAME") then
				local material = Material(path, "smooth mips")
				if not material:IsError() then
					-- Les silhouettes du menu des armes utilisent toute la hauteur du PNG.
					pictures[class] = {material = material, full = index == 1}
					return material, index == 1
				end
			end
		end
		pictures[class] = false
	end

	-- Une seule arme de départ pendant l'initialisation. GetModelInfo remplit
	-- le cache du moteur sans instancier un deuxième opérateur ou un SWEP.
	local firstPreview
	local function preparePictures()
		local icons = {"armory_equipment", "pistol", "armory_light", "cash"}
		local items = ppArmoryGetItems("pistol")
		local nextIcon, nextItem = 1, 1
		local checkModel = not firstPreview
		hook.Add("PreRender", "pp/armory/prepare-icons", function()
			if checkModel and not IsValid(ActiveFrame) then
				checkModel = false
				local first = items[1]
				local path = first and validPreviewModel(CONFIG.PreviewModelOverrides[first.class])
				if path then
					firstPreview = true
					util.GetModelInfo(path)
					return
				end
			end
			if icons[nextIcon] then
				U.PreloadIcon(icons[nextIcon])
				nextIcon = nextIcon + 1
				return
			end
			while nextItem <= #items do
				local item = items[nextItem]
				nextItem = nextItem + 1
				if not item.icon and pictures[item.class] == nil then
					picture(item.class)
					return
				end
			end
			hook.Remove("PreRender", "pp/armory/prepare-icons")
		end)
	end
	local function remount()
		pictures, pictureVersion = {}, pictureVersion + 1
		preparePictures()
	end
	hook.Add("GameContentChanged", "pp/armory/pictures", remount)
	hook.Add("PP.Workshop.Mounted", "pp/armory/pictures", remount)
	preparePictures()

    local function tile(panel,w,h,emphasis,destructive)
        panel.GraphiteFocus=U.Approach(panel.GraphiteFocus or 0,emphasis,24)
        G.Row(0, 0, w, h, panel.GraphiteFocus, destructive, gear)
        return panel.GraphiteFocus>.5
    end

    local function selectionTile(panel, w, h, active)
        -- Keep the graphite surface stable when the selection moves between two large rows.
        tile(panel, w, h, panel:IsHovered() and .18 or active and .12 or 0)
        if not active then return end
        surface.SetDrawColor(amber)
        surface.DrawRect(0, 0, S(4), h)
    end

    local function caption(value, size, weight, x, y, color, ax, ay)
        draw.SimpleText(value, U.Font(size, weight), x, y, color, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
    end

    local function fitted(value, size, minimum, weight, available)
        while size > minimum do
            surface.SetFont(U.Font(size, weight))
            if surface.GetTextSize(value) <= available then break end
            size = size - 2
        end
        return size
    end

    local function railButton(parent, label, icon, callback, active, kind)
        local button = U.Button(parent, label, callback)
        local lastWidth, lastLabel, fontSize
        button.Paint = function(p, w, h)
            local enabled = p:IsEnabled()
            local selected = enabled and active and active()
            local hover = enabled and p:IsHovered()
            local emphasis = selected and 1 or enabled and kind == "primary" and (hover and 1 or .82) or hover and .28 or 0
            local destructive = kind == "danger"
            local bright
            if p.PPArmoryCategoryLabel then
                selectionTile(p, w, h, selected)
            else
                bright = tile(p, w, h, emphasis, destructive)
            end
            local ink = not enabled and subdued or destructive and danger or bright and gear.ink or paper
            local side = math.min(S(32), h*.45)
            if icon then
                local tint = not enabled and subdued or destructive and danger
                    or (selected or bright) and U.Themes.glyphs.selected or U.Themes.glyphs.category
                drawCategoryIcon(icon, S(15), (h - side) / 2, side, tint)
            end
            local x = icon and S(29) + side or S(15)
            local current = p:GetText()
            if w ~= lastWidth or current ~= lastLabel then
                lastWidth, lastLabel = w, current
                fontSize = fitted(current, 22, 14, 590, w - x - S(22))
            end
            caption(current, fontSize, 590, x, h / 2, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if selected then caption("›", 28, 550, w-S(12), h/2, ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
            return true
        end
        return button
    end

    local function armoryChoice(parent, placeholder)
        local choice = U.Choice(parent, placeholder)
        choice:SetTextInset(S(15), 0)
        choice.Paint = function(p, w, h)
            local hover = p:IsEnabled() and p:IsHovered()
            tile(p, w, h, hover and .28 or 0)
            U.DrawIcon("expand", w - S(24), (h - S(12)) / 2, S(12), U.Themes.glyphs.actionIcon)
        end
        return choice
    end

    local style = {Button = railButton, Choice = armoryChoice}
    local adminEditor = include("pp/arsenal/modules/armory/cl_armory_config.lua")(context, style)

    local sequences = {pistol=ACT_HL2MP_IDLE_PISTOL, revolver=ACT_HL2MP_IDLE_REVOLVER,
        smg=ACT_HL2MP_IDLE_SMG1, ar2=ACT_HL2MP_IDLE_AR2, shotgun=ACT_HL2MP_IDLE_SHOTGUN,
        crossbow=ACT_HL2MP_IDLE_CROSSBOW, rpg=ACT_HL2MP_IDLE_RPG, grenade=ACT_HL2MP_IDLE_GRENADE,
        slam=ACT_HL2MP_IDLE_SLAM, melee=ACT_HL2MP_IDLE_MELEE, melee2=ACT_HL2MP_IDLE_MELEE2}

    local function operatorPreview(parent)
        local panel = U.Create("DModelPanel", parent)
        panel:SetFOV(35)
        panel:SetAmbientLight(Color(133, 154, 168))
        panel:SetDirectionalLight(BOX_FRONT, Color(239, 230, 209))
        panel:SetDirectionalLight(BOX_TOP, Color(210, 224, 242))
        panel:SetDirectionalLight(BOX_RIGHT, Color(94, 157, 168))
        panel:SetKeyboardInputEnabled(false)
        panel.Yaw = -20
        local ply = LocalPlayer()
		local actor, modelPath
		local function loadActor()
			if not IsValid(ply) then return end
			modelPath = ply:GetModel()
			actor = U.SetPortraitModel(panel, modelPath)
			if not IsValid(actor) then return end
            if PPChar and PPChar.Uniform and PPChar.Uniform.Snapshot and PPChar.Uniform.ApplySnapshot then
                PPChar.Uniform.ApplySnapshot(actor, PPChar.Uniform.Snapshot(ply))
            end
            actor:SetSkin(ply:GetSkin())
            for _, group in ipairs(ply:GetBodyGroups()) do actor:SetBodygroup(group.id, ply:GetBodygroup(group.id)) end
            actor:SetMaterial(ply:GetMaterial())
            for index=0, #ply:GetMaterials()-1 do actor:SetSubMaterial(index, ply:GetSubMaterial(index)) end
            actor:SetColor(ColorAlpha(ply:GetColor(), 255))
            actor:SetModelScale(ply:GetModelScale(), 0)
            actor.GetPlayerColor = function() return IsValid(ply) and ply:GetPlayerColor() or Vector(1,1,1) end
			panel:InvalidateLayout()
		end
		loadActor()
        local held, heldPath, pose
        local rightHand = "ValveBiped.Bip01_R_Hand"
        local function clear()
            if IsValid(held) then held:Remove() end
            held, heldPath = nil, nil
        end
		function panel:RefreshOperator()
			if not IsValid(ply) or IsValid(actor) and modelPath == ply:GetModel() then return false end
			clear()
			pose = nil
			loadActor()

			return true
		end

        function panel:Represent(model, item)
            if not IsValid(actor) then
                clear()
                return false
            end
            local hold
            if model and item and actor:LookupBone(rightHand) ~= nil then
                if heldPath ~= model or not IsValid(held) then
                    local replacement = ClientsideModel(model, RENDERGROUP_OTHER)
                    if IsValid(replacement) and replacement:LookupBone(rightHand) ~= nil then
                        replacement:SetNoDraw(true)
                        replacement:SetParent(actor)
                        replacement:AddEffects(EF_BONEMERGE)
                        replacement:SetLocalPos(vector_origin)
                        replacement:SetLocalAngles(angle_zero)
                    elseif IsValid(replacement) then
                        replacement:Remove()
                        replacement = nil
                    end
                    clear()
                    if IsValid(replacement) then held, heldPath = replacement, model end
                end
                if IsValid(held) then
                    local weapon = weapons.GetStored(item.class)
                    hold = weapon and weapon.HoldType or "ar2"
                end
            else
                clear()
            end
            local activity = hold and (sequences[hold] or ACT_HL2MP_IDLE_AR2) or ACT_HL2MP_IDLE
            if pose ~= activity then
                local sequence = actor:SelectWeightedSequence(activity)
                if sequence < 0 then sequence = actor:LookupSequence("idle_all_01") end
                if sequence >= 0 then
                    actor:ResetSequence(sequence)
                    pose = activity
                end
            end
            self.HeldWeapon = held
            return IsValid(held)
        end
        panel.LayoutEntity = function(p, ent)
            ent:SetAngles(Angle(0, p.Yaw, 0))
            p:RunAnimation()
        end
        panel.PerformLayout = function(p, w, h)
            if not IsValid(actor) or h < 1 then return end
            local mins, maxs = actor:GetModelRenderBounds()
            local scale = actor:GetModelScale()
            local height = math.Clamp((maxs.z - mins.z)*scale, 40, 100)
            local center = Vector(0, 0, mins.z*scale + height*.64)
            local width = w - (p.PPPreviewExtra or 0)
            local distance = math.max(45, height * .42 * (width / h) / math.tan(math.rad(p:GetFOV() * .5)))
            p:SetLookAt(center)
            p:SetCamPos(center+Vector(distance, 0, height*.025))
        end
        panel.PostDrawModel = function(_, ent)
            if not IsValid(held) then return end
            ent:SetupBones()
            held:SetupBones()
            held:DrawModel()
        end
        panel.OnMousePressed = function(p, code)
            if code == MOUSE_LEFT then p.DragX=gui.MouseX() p:MouseCapture(true) end
        end
        panel.OnCursorMoved = function(p)
            if not p.DragX then return end
            local x=gui.MouseX()
            p.Yaw=math.NormalizeAngle(p.Yaw+(x-p.DragX)*.45)
            p.DragX=x
        end
        panel.OnMouseReleased = function(p, code)
            if code == MOUSE_LEFT then p.DragX=nil p:MouseCapture(false) end
        end
        local remove = panel.OnRemove
        panel.OnRemove = function(p) clear() if remove then remove(p) end end
        return panel
    end

    local function buildArmoryMenu()
        if IsValid(ActiveFrame) then ActiveFrame:Remove() end
        local frame=G.Frame("Armurerie", nil, nil, {fullscreen=true})
        G.WatchWorldMenu(frame)
        frame:DockPadding(0,0,0,0)
        ActiveFrame=frame
        frame.OnRemove=function()
            if ActiveFrame ~= frame then return end
            if frame.PPArmoryCaptureView then lastView=frame:PPArmoryCaptureView() or lastView end
            adminEditor.Close()
            ActiveFrame = nil
        end
        U.CloseOutside(frame)
        local portrait=operatorPreview(frame)
        local inspect,holder=P.ModelPanel(U,frame,{yaw=90,fitPadding=1.22})
        holder:SetVisible(false)
        local displayPreview, presetsPage
        local image = P.ImagePanel(U, frame, function(ready)
            if not ready or not IsValid(frame) or ActiveFrame ~= frame then return end
            displayPreview()
            if IsValid(presetsPage) then frame:InvalidateLayout(true) end
        end)
        G.MenuBack(frame.PPCloseButton)
        local closeClick=frame.PPCloseButton.DoClick
        frame.PPCloseButton.DoClick=function(p)
            if frame.PPEscapeNavigate and frame:PPEscapeNavigate() then return end
            closeClick(p)
        end
        local rail=U.Scroll(frame)
        local list=U.Scroll(frame)
        local search=U.Entry(frame,"Rechercher un équipement…")
        local actions=U.Canvas(frame)
        local adminPanel = U.Canvas(frame)
        adminPanel:SetVisible(false)
        local status = U.Label(frame, "", "caption", "secondary")
        status:Dock(NODOCK)
        status:SetVisible(false)
        frame.PPArmorySetStatus = function(_, message, success)
            status:SetText(message)
            status:SetTextColor(success == false and danger or subdued)
            status:SetVisible(message ~= "")
        end
        local adminMode = false
        local adminActor, adminEntity, adminWaiting
        local presetItem, presetModel, presetCanHold, presetInspectOnly
        local selected,selectedModel,canHold,inspectOnly
        local rows, categoryButtons, railByKey = {}, {}, {}
        local listCategory, emptyCard, actionCategory
        local rememberedClasses, categoryScroll = {}, {}
        local limitsText,surplusText,credits,character="","","",""
        local currentCategory,selectedTitle="",""
        local permissions=PPGM.Permissions
        local critical = PP_Core and PP_Core.Critical

        local switchAdmin, switchPresets
        local presets = railButton(frame, "Presets", "save", function() switchPresets(true) end)
        local back = railButton(frame, "Armurerie", "equipment", function() switchPresets(false) end)
        back:SetVisible(false)
        local edit = railButton(frame, "Admin", "settings", function() switchAdmin(not adminMode) end,
            function() return adminMode end)
        displayPreview = function()
            if adminMode then
                portrait:SetVisible(false)
                holder:SetVisible(false)
                image:SetSource(nil)
                return
            end
            local inPresets = IsValid(presetsPage)
            local model, held, inspectMode = selectedModel, canHold, inspectOnly
            if inPresets then model, held, inspectMode = presetModel, presetCanHold, presetInspectOnly end
            local item = inPresets and presetItem or selected
            local examining = inspectMode or not held
            image:SetSource(examining and not model and item and item.preview_image or nil)
            local hasImage = image.PPMaterial ~= nil
            local fit = inspect.PPPreviewModel ~= model or not IsValid(inspect:GetEntity())
            if model and fit and not IsValid(inspect:GetEntity()) then inspect.PPPreviewModel=nil end
            local solo = model and examining and not hasImage and P.SetModel(inspect, model)
            portrait:SetVisible(inPresets or not (solo or hasImage))
            holder:SetVisible(solo == true)
            if solo and fit then inspect:FrameModel(true) end
        end
        local mode=U.Button(frame,"",function()
            if IsValid(presetsPage) then presetInspectOnly = not presetInspectOnly
            else inspectOnly = not inspectOnly end
            displayPreview()
            if IsValid(presetsPage) then frame:InvalidateLayout(true) end
        end)
        mode.Paint=function(p,w,h)
            tile(p,w,h,p:IsHovered() and .28 or 0)
            local onCharacter = IsValid(presetsPage) and not presetInspectOnly
                or not IsValid(presetsPage) and not inspectOnly
            local label = onCharacter and "Examiner l’objet" or "Voir sur le personnage"
            caption(label,18,560,w/2,h/2,paper,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            return true
        end

        local function styleAction(button,secondary)
            button.PerformLayout=function() end
            local lastLabel,lastWidth,size,lines,lineH
            button.Paint=function(p,w,h)
                local value=p.PPActionState or {}
                local active=p:IsEnabled()
                local primary=not secondary and active and value.id~="unequip"
                local bright=tile(p,w,h,primary and (p:IsHovered() and 1 or .82) or p:IsHovered() and active and .28 or 0)
                local ink=bright and gear.ink or active and paper or subdued
                local label=p.PPActionLabel or ""
                local width=w-S(20)
                if label~=lastLabel or width~=lastWidth then
                    lastLabel,lastWidth=label,width
                    size=fitted(label,22,14,650,width)
                    lines,lineH=U.Wrap(label,size,width)
                end
                local y=h/2-(#lines-1)*lineH/2
                for _,line in ipairs(lines) do
                    caption(line,size,650,w/2,y,ink,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
                    y=y+lineH
                end
                if (p.PPHoldFraction or 0)>0 then
                    surface.SetDrawColor(gold)
                    surface.DrawRect(S(5),h-S(5),math.max(1,(w-S(10))*p.PPHoldFraction),S(3))
                end
                return true
            end
        end

        local function actionTargetAvailable()
            return selected and ActiveState and not ActiveState.outdated and ActiveState.catalogue == catalogueRevision
                and not adminMode and not IsValid(presetsPage) and IsValid(ActiveEntity)
                and ActiveFrame == frame and not U.IsWindowClosing(frame)
        end
        local function submitSelection(action)
            if not actionTargetAvailable() then return end
            if action ~= "unlock" then return sendAction(actionCategory, selected, action) end
            local item, category, revision = selected, actionCategory, catalogueRevision
            U.ChoosePayment(item.price, function(bonusOnly)
                if actionTargetAvailable() and selected == item and category == actionCategory
                    and catalogueRevision == revision then
                    sendAction(category, item, bonusOnly and "unlock_bonus" or action)
                end
            end)
        end
		local function restricted(category, item)
			if category == licenseCategory then return item.retired end
			return getUnlocked()[item.class] == true
				and not available(item)
		end
        local actionButton = U.StateAction(actions, function()
            if not actionTargetAvailable() then return {label = "Armurerie indisponible", enabled = false} end
            if selected.license then return {label = "Licence acquise", enabled = false} end
            if isEquipped(actionCategory, selected) then return {id = "unequip", label = "Retirer"} end
            if actionCategory ~= "kevlar" and not available(selected) then
                return {label = "Équipement non accessible", enabled = false}
            end
            if isUnlocked(selected) then return {id = "equip", label = "Équiper"} end
            return {id = "unlock", label = "Débloquer · " .. ppArmoryFormatPrice(selected.price) .. " · maintenir 2 s", hold = 2}
        end, submitSelection)
        local sellButton = U.StateAction(actions, function()
            if not actionTargetAvailable() or not owned(actionCategory, selected.class) then
                return {label = "Revente indisponible", enabled = false}
            end
            if selected.license then return {id = "sale_quote", label = "Revendre l’accessoire"} end
			if restricted(actionCategory, selected) then
				return {id = "sale_quote", label = "Revendre · 100 %"}
			end
            if isEquipped(actionCategory, selected) then return {label = "Retirez l’objet pour le revendre", enabled = false} end
            return {id = "sale_quote", label = "Revendre"}
        end, submitSelection)
        styleAction(actionButton, false)
        styleAction(sellButton, true)
        actionButton:SetVisible(false)
        sellButton:SetVisible(false)
        local showAction, showSell = false, false
        local function resetSelectionControl(button)
            if button.PPHoldStart or button.PPClickID then button:MouseCapture(false) end
            button.PPHoldStart, button.PPHoldID, button.PPClickID, button.PPSubmitted = nil, nil, nil, nil
            button.PPHoldFraction = 0
        end
        local function refreshSelectionControls(changed)
            local action = selected ~= nil and not adminMode and not IsValid(presetsPage)
            local sell = action and owned(actionCategory, selected.class)
            if action and (selected.license or sell and restricted(actionCategory, selected)) then action = false end
            local layoutChanged = action ~= showAction or sell ~= showSell
            showAction, showSell = action, sell
            if changed or layoutChanged then
                resetSelectionControl(actionButton)
                resetSelectionControl(sellButton)
            end
            actionButton:SetVisible(action)
            sellButton:SetVisible(sell)
            actionButton:Think()
            sellButton:Think()
            if layoutChanged then actions:InvalidateLayout(true) end
        end

        local function selectItem(catKey, item)
            local same = actionCategory == catKey and selected and item and selected.class == item.class
            local unchanged = same and catalogue.Equal(selected, item)
            selected, actionCategory = item, catKey
            SelectedItemClass = item and item.class or nil
            selectedTitle = item and item.name or "Aucun équipement"
            if not same then inspectOnly = false end
            if adminMode then
                selectedModel, canHold = nil, false
				adminEditor.Focus(catKey, SelectedItemClass)
            else
                local model = item and resolveModel(item, not isUnlocked(item)) or nil
                if model == "models/error.mdl" then model = nil end
                if not unchanged or model ~= selectedModel then canHold = portrait:Represent(model, item) end
                selectedModel = model
            end
            mode:SetVisible(canHold and not adminMode and not IsValid(presetsPage))
            displayPreview()
            refreshSelectionControls(not unchanged)
        end
        actions.PerformLayout = function(_, w, h)
			if not showAction then
				if showSell then
					sellButton:SetPos(0, 0)
					sellButton:SetSize(w, h)
				end
				return
			end
            local gap = S(10)
            local first = showSell and math.floor((w - gap) * .51) or w
            actionButton:SetPos(0, 0)
            actionButton:SetSize(first, h)
            if showSell then
                sellButton:SetPos(first + gap, 0)
                sellButton:SetSize(w - first - gap, h)
            end
        end

		-- La liste occupe l'espace entre la recherche et la barre d'actions.
		local function cardHeight(h)
			return math.max(S(78), math.floor((h * .485 - S(14)) / 4) - S(10))
		end

        local function addCard(catKey,item)
            local row
            row=U.Button(list,item.name,function()
                rememberedClasses[catKey]=row.PPArmoryItem.class
                if selected ~= row.PPArmoryItem then selectItem(catKey, row.PPArmoryItem) end
            end)
            row.PPArmoryItem=item
            row:Dock(TOP)
            row:DockMargin(0,0,S(5),S(10))
			row:SetTall(cardHeight(frame:GetTall()))
            local art, cachedModelArt, checkedModel, retry
			local custom, pictureGeneration = nil, pictureVersion
            if item.license then
                local data = ARC9 and ARC9.GetAttTable and ARC9.GetAttTable(item.class)
                local icon = data and data.Icon
                if type(icon) == "IMaterial" and not icon:IsError() then art, custom = icon, true end
                checkedModel = true
            end
			local token = P.ImagePath(item.icon)
			if token then
				local loader
				loader = P.ImagePanel(U, row, function(ready)
					if ready then art, custom = loader.PPMaterial, true end
				end)
				loader:SetSize(0, 0)
				loader.Paint = nil
				loader:SetSource(token)
			elseif item.icon then
				local path = catalogue.IconPath(item.icon)
				if path and file.Exists("materials/" .. path, "GAME") then
					local material = Material(path, "smooth mips")
					if not material:IsError() then art, custom = material, true end
				end
			end
            local owned,equipped,status
            row.PPArmoryRefreshCard=function(p, latest)
                p.PPArmoryItem=latest
                owned=isUnlocked(latest)
                equipped=isEquipped(catKey,latest)
                status=equipped and "Équipé" or owned and "Disponible" or ppArmoryFormatPrice(latest.price)
                if latest.license then status = "Licence acquise" end
				if not latest.license and catKey ~= "kevlar" and not available(latest) then
					status = owned and "Accès retiré" or "Non accessible"
					if ActiveState and (ActiveState.outdated or ActiveState.catalogue ~= catalogueRevision) then
						status = "Vérification…"
					end
				end
                if adminMode then status=latest.enabled==false and "Retiré" or ppArmoryFormatPrice(latest.price) end
            end
            row:PPArmoryRefreshCard(item)
            local lastWidth,lastStatus,size,name
            row.Think = function(p)
				if pictureGeneration ~= pictureVersion then
					pictureGeneration = pictureVersion
					if not item.license and not item.icon then
						art, custom, cachedModelArt, checkedModel, retry = nil, nil, nil, nil, nil
					end
				end
                if art or checkedModel or not list:IsVisible() or retry and RealTime() < retry then return end
                local top, scroll = p:GetY(), list:GetVBar():GetScroll()
                if top + p:GetTall() <= scroll or top >= scroll + list:GetTall() then return end
                retry = RealTime() + 1
				art, custom = picture(item.class)
                if art then return end
                local model = resolveModel(p.PPArmoryItem, not isUnlocked(p.PPArmoryItem))
                if not model or model == "models/error.mdl" then return end
                -- A live SpawnIcon starts the global generator and can put its progress HUD over the menu.
                checkedModel = true
                local path = "spawnicons/" .. string.StripExtension(model):lower() .. ".png"
                if not file.Exists("materials/" .. path, "GAME") then return end
                local material = Material(path, "smooth")
                if not material:IsError() then art, cachedModelArt = material, true end
            end
            row.Paint=function(p,w,h)
                local active=SelectedItemClass==item.class
                selectionTile(p,w,h,active)
                local base=h*.72
                if art then
                    local crop=not custom and not cachedModelArt and catKey~="equipment" and catKey~="kevlar"
                    local v0,v1=crop and .25 or 0,crop and .75 or 1
                    local aspect=(art:Width()/math.max(1,art:Height()))/(v1-v0)
                    local wide=math.min(w-S(30),(base-S(8))*aspect)
                    local high=wide/aspect
                    surface.SetMaterial(art)
                    surface.SetDrawColor(gear.text.r, gear.text.g, gear.text.b,255)
                    surface.DrawTexturedRectUV((w-wide)/2,(base-high)/2,wide,high,0,v0,1,v1)
                else
                    local size=base*.61
                    drawCategoryIcon(categoryIcons[catKey] or "equipment",(w-size)/2,(base-size)/2,size,active and U.Themes.glyphs.selected or U.Themes.glyphs.category)
                end
                local inset=S(13)
                if w~=lastWidth or status~=lastStatus then
                    lastWidth,lastStatus=w,status
                    surface.SetFont(U.Font(15,570))
                    local available=w-surface.GetTextSize(status)-inset*3
                    size=fitted(item.name,19,13,650,available)
                    local theme=U.HUDTheme
                    if theme and theme.FitText then
                        name=theme.FitText(item.name,U.Font(size,650),math.max(1,available))
                    else
                        local parts=U.Wrap(item.name,size,math.max(1,available-S(9)))
                        name=#parts>1 and parts[1].."…" or item.name
                    end
                end
                caption(name,size,650,inset,h-S(8),paper,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
                local statusInk=equipped and amber or owned and subdued or gold
                caption(status,15,570,w-inset,h-S(8),statusInk,TEXT_ALIGN_RIGHT,TEXT_ALIGN_BOTTOM)
                return true
            end
            return row
        end

        local function retireRow(row)
            if not IsValid(row) then return end
            row:SetVisible(false)
            row:Dock(NODOCK)
            row:Remove()
        end

        local function showCategory(catKey)
            local previous=rememberedClasses[catKey] or SelectedCategory==catKey and SelectedItemClass or nil
            SelectedCategory=catKey
            local category=catKey and ppArmoryGetCategory(catKey)
            currentCategory=catKey==licenseCategory and "Accessoires" or category and category.name or catKey=="kevlar" and "Kevlar" or ""
            local bar=list:GetVBar()
            local scroll=listCategory==catKey and bar:GetScroll() or categoryScroll[catKey] or 0
            local prior, oldRows = {}, rows
            local categoryChanged = listCategory ~= catKey
            if categoryChanged then
                if listCategory then categoryScroll[listCategory] = bar:GetScroll() end
            else
                for _, row in ipairs(oldRows) do prior[row.PPArmoryItem.class] = row end
            end
            listCategory=catKey
            rows={}
            local first,preferred,equipped
            local lower=PP_UTF8Lower or string.lower
            local query=lower(string.Trim(search:GetValue()))
            for _,item in ipairs(catKey and getVisibleItems(catKey, adminMode) or {}) do
                local text=lower(tostring(item.name).." "..tostring(item.class))
                if query~="" and not string.find(text,query,1,true) then continue end
                first=first or item
                if previous==item.class then preferred=item end
                if not equipped and isEquipped(catKey,item) then equipped=item end
                local row=prior[item.class]
                prior[item.class]=nil
                if IsValid(row) and catalogue.Equal(row.PPArmoryItem,item) then
                    row:PPArmoryRefreshCard(item)
                else
                    retireRow(row)
                    row=addCard(catKey,item)
                end
                rows[#rows+1]=row
                row:SetZPos(#rows)
            end
            for _, row in pairs(categoryChanged and oldRows or prior) do
                retireRow(row)
            end
            retireRow(emptyCard)
            if not first then
                local message = catKey and "Aucun équipement correspondant." or "Aucune catégorie accessible."
                if catKey == licenseCategory then
                    message = licenses() and "Aucune licence correspondante." or "Synchronisation des licences."
                    if not licenses() and PP_ARC9 and PP_ARC9.RequestUnlockSnapshot then PP_ARC9.RequestUnlockSnapshot() end
                end
                emptyCard = U.Empty(list, message)
            end
            selectItem(catKey,preferred or equipped or first)
            list:GetCanvas():InvalidateLayout(true)
            list:InvalidateLayout(true)
            bar:SetScroll(scroll)
        end
        search.OnChange=function() showCategory(SelectedCategory) end
        frame.PPArmoryCaptureView=function()
            if not IsValid(search) or not IsValid(rail) or not IsValid(list) then return end
            return {entity=ActiveEntity,character=ActiveState and ActiveState.character and ActiveState.character.id,
                query=search:GetValue(),rail=rail:GetVBar():GetScroll(),list=list:GetVBar():GetScroll(),
                choices=rememberedClasses,positions=categoryScroll}
        end
        local canClose=frame.PPCanClose
        frame.PPCanClose=function(p)
            if canClose and canClose(p)==false then return false end
            lastView=p:PPArmoryCaptureView() or lastView
            return true
        end

        local function setCatalogueVisible(visible)
            rail:SetVisible(visible)
            list:SetVisible(visible)
            search:SetVisible(visible)
            actions:SetVisible(visible and not adminMode)
            presets:SetVisible(visible)
            back:SetVisible(not visible)
            status:SetVisible(visible and not adminMode and status:GetText() ~= "")
            refreshSelectionControls()
            mode:SetVisible(not adminMode and (visible and canHold or not visible and presetCanHold) or false)
            displayPreview()
        end

        local function sameAdminContext()
            return IsValid(adminEntity) and ActiveEntity == adminEntity and critical
                and critical.SameActor(adminActor, critical.Actor(LocalPlayer()))
        end

        local function canSubmitAdmin()
            return adminMode and not adminWaiting and sameAdminContext()
                and permissions.Has(LocalPlayer(), catalogue.Permission) == true
        end

        local function previewPresetItem(item)
            if item == presetItem then return end
            presetItem, presetInspectOnly = item, false
            presetModel = item and resolveModel(item, true)
            if presetModel == "models/error.mdl" then presetModel = nil end
            presetCanHold = portrait:Represent(presetModel, item)
            mode:SetVisible(presetCanHold)
            displayPreview()
            frame:InvalidateLayout(true)
        end

        local think=frame.Think
        frame.Think=function(p)
            if think then think(p) end
            if U.IsWindowClosing(p) then return end
            if adminMode then
                if (p.PPNextPermissionCheck or 0) <= RealTime() then
                    p.PPNextPermissionCheck = RealTime() + 1.5
                    permissions.RequestCapabilities({catalogue.Permission}, 3)
                end

                return
            end
            if (p.PPPreviewRetry or 0)>RealTime() then return end
            p.PPPreviewRetry=RealTime()+.75
			if portrait:RefreshOperator() then
				if IsValid(presetsPage) then
					presetCanHold = portrait:Represent(presetModel, presetItem)
					mode:SetVisible(presetCanHold)
				else
					canHold = portrait:Represent(selectedModel, selected)
					mode:SetVisible(canHold)
				end
				displayPreview()
			end
            if IsValid(presetsPage) then
                if presetItem and not presetModel then
                    local model=resolveModel(presetItem,true)
                    if model~="models/error.mdl" then
                        presetModel=model
                        presetCanHold=portrait:Represent(model,presetItem)
                        mode:SetVisible(presetCanHold)
                        displayPreview()
                    end
                end
            elseif selected and not selected.license and (not selectedModel or holder:IsVisible() and not IsValid(inspect:GetEntity())) then
                selectItem(SelectedCategory,selected)
            end
        end

        switchPresets = function(enabled)
            if enabled == IsValid(presetsPage) then return end
            if enabled then
                if adminMode then switchAdmin(false) end
                local character = tonumber(ActiveState and ActiveState.character and ActiveState.character.id) or 0
                portrait:Represent(nil)
                presetsPage = mountPresets(frame, ActiveEntity, character, CONFIG.UseDistance, function()
                    switchPresets(false)
                end, ppArmoryFindItem, previewPresetItem, style, categoryIcons)
            else
                presetsPage:Remove()
                presetsPage = nil
                presetItem, presetModel, presetCanHold, presetInspectOnly = nil, nil, nil, nil
                canHold = portrait:Represent(selectedModel, selected)
            end
            frame.PPArmoryMode = enabled and "presets" or nil
            setCatalogueVisible(not enabled)
            frame:PPArmoryRefreshPermission()
            frame:InvalidateLayout(true)
        end

        switchAdmin = function(enabled)
            if enabled == adminMode then return end
            if enabled then
                if IsValid(presetsPage) then return end
                local actor = critical and critical.Actor(LocalPlayer())
                local character = tonumber(ActiveState and ActiveState.character and ActiveState.character.id)
                if not IsValid(ActiveEntity) or not actor or actor.character_id == 0 or actor.character_id ~= character
                    or permissions.Has(LocalPlayer(), catalogue.Permission) ~= true then return end
                adminActor, adminEntity = table.Copy(actor), ActiveEntity
            end
            adminMode = enabled
            adminWaiting = false
            frame.PPArmoryMode = enabled and "admin" or nil
            adminPanel:SetVisible(enabled)
            if enabled then
                adminEditor.Focus(SelectedCategory, SelectedItemClass)
                adminEditor.Open(adminPanel, ActiveEntity, catalogueRevision, cataloguePatch, canSubmitAdmin)
            else
                adminEditor.Close()
                adminActor, adminEntity = nil, nil
            end
            setCatalogueVisible(not IsValid(presetsPage))
            frame:PPArmoryRefresh()
        end

        frame.PPArmoryCheckAdminContext = function(_, removed)
            if adminMode and (removed == adminEntity or not sameAdminContext()) then switchAdmin(false) end
        end

        frame.PPArmoryRefreshPermission = function(_, reason)
            frame:PPArmoryCheckAdminContext()
            local allowed, detail = permissions.Has(LocalPlayer(), catalogue.Permission)
            adminWaiting = adminMode and not allowed
            if adminWaiting and (detail == "acl_denied" or reason == "acl_capabilities_revoked"
                or reason == "acl_identity_changed") then
                switchAdmin(false)
            end
            edit:SetVisible((allowed or adminMode) and not IsValid(presetsPage))
        end

		-- Un changement de métier ou de catalogue suspend les boutons. Conserver
		-- les cartes et le défilement tant que leur remplacement n'est pas prêt.
		function frame:PPArmoryPendingAccess()
			if adminMode then return end
			for _, row in ipairs(rows) do
				if IsValid(row) then row:PPArmoryRefreshCard(row.PPArmoryItem) end
			end
			refreshSelectionControls(true)
		end

        frame.PPArmoryRefresh=function(_, catalogueChanged, summaryOnly)
            local state=ActiveState or {}
            local limits=state.limits or {}
            local maxWeapons=math.max(CONFIG.MaxWeapons,tonumber(limits.weapons) or CONFIG.MaxWeapons)
            local maxEquipment=math.max(CONFIG.MaxEquipment,tonumber(limits.equipment) or CONFIG.MaxEquipment)
            local surplus=tonumber(limits.surplus) or 0
            local mobile=PP.PassiveSkills and PP.PassiveSkills.HasSkill(LocalPlayer(),"kevlar_mobility")
            credits=string.Comma(tonumber(state.balance) or 0," ").." "..CONFIG.CurrencyShort
            character=state.character and state.character.display_name or ""
            limitsText="Armes "..countSelectedWeapons().."/"..maxWeapons.."   ·   Équipements "..countSelectedEquipment().."/"..maxEquipment
            surplusText="Surplus "..surplus.."/3   ·   Vitesse −"..(mobile and 0 or surplus*10).."%"
            if IsValid(presetsPage) then
                if catalogueChanged then presetsPage:RefreshPreview() end
                return
            end
            if summaryOnly then return end
            local previousScroll = rail:GetVBar():GetScroll()
            local previous = railByKey
            categoryButtons, railByKey = {}, {}
            local function addCategory(key, label, icon, callback, active)
                local button = previous[key]
                if not IsValid(button) or button.PPArmoryCategoryLabel ~= label then
                    retireRow(button)
                    button = railButton(rail, label, icon, callback, active)
                    button.PPArmoryCategoryLabel = label
                    button:Dock(TOP)
                    button:DockMargin(0, 0, S(5), S(10))
                end
                previous[key] = nil
                railByKey[key] = button
                categoryButtons[#categoryButtons + 1] = button
                button:SetZPos(#categoryButtons)
                button:SetTall(math.max(S(42), math.floor(frame:GetTall() * .065)))
            end
            local first, chosen
            for _, catKey in ipairs(CONFIG.CategoryOrder) do
                local category = ppArmoryGetCategory(catKey)
                if category and (adminMode or #getVisibleItems(catKey) > 0) then
                    local key = catKey
                    first = first or key
                    if SelectedCategory == key then chosen = key end
                    local label = category.name
                    addCategory(key, label, categoryIcons[key] or "equipment", function()
                        if SelectedCategory ~= key then showCategory(key) end
                    end, function() return SelectedCategory == key end)
                end
            end
            if not adminMode and PP_ARC9 and PP_ARC9.ClientUnlocksReady then
                if SelectedCategory == licenseCategory then chosen = licenseCategory end
                addCategory(licenseCategory, "Accessoires", "armory_attachments", function()
                    if SelectedCategory ~= licenseCategory then showCategory(licenseCategory) end
                end, function() return SelectedCategory == licenseCategory end)
            end
            for _, button in pairs(previous) do retireRow(button) end
            U.RestoreScroll(rail, previousScroll)
            showCategory(chosen or first)
        end

		local function mask(block, scroll)
			scroll(list)
			block(search)
			block(actions)
			block(status)
			block(mode)
			block(presetsPage)
		end
		U.ZoomablePortrait(portrait)
		U.PreviewMask(portrait, mask)
		U.PreviewMask(inspect, mask)
		portrait:SetTooltip("Glisser pour tourner · Molette pour zoomer")

        frame.PerformLayout=function(p,w,h)
            local chromeHeader,footer,backX,backY,backW,backH=G.MenuLayout(w,h)
            local span=math.min(w,h*2)
            local left=(w-span)/2+span*.033
            local top=math.max(S(58),h*.085)
            local navW=span*.205
            local middle=left+navW+span*.025
            local midW=span*(w/h<1.53 and .327 or .264)
            local listY=h*.295
            local actionY=h*.78
            local heroX=middle+midW+span*.012
            local right=w-(w-span)/2-span*.025
            p.PPArmoryLeft,p.PPArmoryMid,p.PPArmoryMidW=left,middle,midW
            p.PPArmoryTop,p.PPArmoryRight,p.PPArmoryHero=top,right,heroX
            p.PPArmoryHeader,p.PPArmoryFooter=chromeHeader,footer
            p.PPCloseButton:SetPos(backX,backY)
            p.PPCloseButton:SetSize(backW,backH)
            local splitPreview = IsValid(presetsPage) and (holder:IsVisible() or image.PPMaterial ~= nil)
            local portraitHeight = splitPreview and (footer-top)*.55 or footer-top
            local inspectY = splitPreview and top+portraitHeight or top+S(9)
            p.PPArmoryPortraitBottom = top + portraitHeight
            -- La marge de droite reste celle du texte. Le modèle peut, lui, atteindre le bord du viewport.
            local startX = math.floor(heroX - math.min(midW * 0.64, (right - heroX) * 0.42))
            local extraRight = w - right
            local extra = heroX - startX + extraRight
            portrait.PPPreviewExtra, inspect.PPPreviewExtra = extra, extra
            portrait.PPPreviewRight, inspect.PPPreviewRight = extraRight, extraRight
            portrait:SetPos(startX, top)
            portrait:SetSize(w - startX, portraitHeight)
            holder:SetPos(startX, inspectY)
            holder:SetSize(w - startX, footer - inspectY - S(7))
            image:SetPos(heroX,inspectY) image:SetSize(right-heroX,footer-inspectY-S(7))
            rail:SetPos(left,h*.17) rail:SetSize(navW,actionY-h*.17-S(16))
            search:SetPos(middle,h*.235) search:SetSize(midW,math.min(S(43),h*.05))
            list:SetPos(middle,listY) list:SetSize(midW,actionY-listY-S(14))
            local buttonH=math.max(S(48),h*.065)
            presets:SetPos(left,actionY) presets:SetSize(navW-S(5),buttonH)
            back:SetPos(left,actionY) back:SetSize(navW-S(5),buttonH)
            edit:SetPos(left,actionY+buttonH+S(8)) edit:SetSize(navW-S(5),buttonH*.8)
            actions:SetPos(middle,actionY) actions:SetSize(midW,buttonH)
            status:SetPos(middle,footer-S(25)) status:SetWide(midW)
            adminPanel:SetPos(heroX+S(10),h*.14) adminPanel:SetSize(right-heroX-S(10),math.min(h*.8,footer-h*.14-S(7)))
            if IsValid(presetsPage) then
                presetsPage:SetPos(left,h*.17)
                presetsPage:SetSize(heroX-left-S(15),actionY-h*.17-S(16))
            end
            mode:SetSize(math.min(right-heroX,S(228)),S(39)) mode:SetPos(right-mode:GetWide(),footer-S(49))
            for _,b in ipairs(categoryButtons) do b:SetTall(math.max(S(42),math.floor(h*.065))) end
			local itemHeight = cardHeight(h)
			for _, b in ipairs(rows) do b:SetTall(itemHeight) end
        end
        frame.Paint=function(p,w,h)
            local left,middle,midW=p.PPArmoryLeft,p.PPArmoryMid,p.PPArmoryMidW
            if not left then return true end
            G.Backdrop(w,h,false, gear)
            local header = IsValid(presetsPage) and "ARMURERIE  /  PRESETS"
                or adminMode and "ARMURERIE  /  ADMIN" or "ARMURERIE  /  ÉQUIPEMENT"
            G.MenuHeader(w,p.PPArmoryHeader,header,left,credits, gear)
            G.MenuFooter(w,h,p.PPArmoryFooter, gear)
            if IsValid(presetsPage) then return true end
            caption(currentCategory,17,650,middle,h*.126,amber)
            local titleSize=fitted(selectedTitle,44,20,730,midW)
            caption(selectedTitle,titleSize,730,middle,h*.156,paper)
            caption(limitsText,fitted(limitsText,18,13,560,midW),560,middle,h*.865,subdued)
            caption(surplusText,fitted(surplusText,17,13,510,midW),510,middle,h*.897,subdued)
            if selected and not selected.license and not adminMode and not selectedModel and not image.PPMaterial and not status:IsVisible() then
                local notice = "Aperçu de l’objet indisponible"
                caption(notice, fitted(notice,17,12,520,midW),520,middle,p.PPArmoryFooter-S(13),subdued)
            end
            return true
        end
        frame.PaintOver=function(p,w,h)
            if not p.PPArmoryHero or not portrait:IsVisible() then return end
            local right=p.PPArmoryRight
            if character~="" then
                local room=right-p.PPArmoryHero-S(10)
                local bottom = p.PPArmoryPortraitBottom or h
                local y = bottom-S(30)
                if mode:IsVisible() then y = math.min(y, mode:GetY() - S(8)) end
                draw.SimpleTextOutlined(character,U.Font(fitted(character,21,13,630,room),630),right,y,
                    paper,TEXT_ALIGN_RIGHT,TEXT_ALIGN_BOTTOM,1,dark)
            end
        end
        permissions.RequestCapabilities({catalogue.Permission})
        frame.PPEscapeNavigate = function()
            if IsValid(presetsPage) then switchPresets(false) return true end
            if adminMode then switchAdmin(false) return true end
        end
        local actor=ActiveState and ActiveState.character and ActiveState.character.id
        local restore=lastView and lastView.entity==ActiveEntity and lastView.character==actor and lastView or nil
        if restore then
            rememberedClasses,categoryScroll=restore.choices,restore.positions
            search:SetValue(restore.query)
        end
        frame:PPArmoryRefreshPermission()
        frame:PPArmoryRefresh()
        frame:InvalidateLayout(true)
        if restore then
            rail:GetVBar():SetScroll(restore.rail)
            list:GetVBar():SetScroll(restore.list)
        end
        if U.StylePausePanel then U.StylePausePanel(frame) end
    end

    local function staleIdentity(state, info)
		return info and info.id == state.actor.character_id
			and (info.stable_revision or 0) > (state.identity_revision or 0)
			and catalogue.AccessKey(info) ~= catalogue.AccessKey(state.character)
	end

	local function checkSnapshot(attempt)
		local frame, ent, state = ActiveFrame, ActiveEntity, ActiveState
		if not IsValid(frame) or not IsValid(ent) or not ActiveState then return end
		if ActiveState.awaitingRefresh then return end
		state.awaitingRefresh = true
		timer.Simple(attempt and 1.2 or .35, function()
			if not IsValid(frame) or frame ~= ActiveFrame or U.IsWindowClosing(frame)
				or not IsValid(ent) or ent ~= ActiveEntity or state ~= ActiveState then return end
			state.awaitingRefresh = nil
			if not state.outdated and state.catalogue == catalogueRevision then return end
			net.Start(catalogue.Catalogue)
				net.WriteEntity(ent)
			net.SendToServer()
			if (attempt or 0) < 2 and state == ActiveState then checkSnapshot((attempt or 0) + 1) end
		end)
	end

	hook.Add("PPChar_IdentityUpdated", "pp/armory/identity", function(ply, info)
		if ply ~= LocalPlayer() or not IsValid(ActiveFrame) or not ActiveState or not ActiveState.actor then return end
		if ActiveState.outdated or not staleIdentity(ActiveState, info) then return end
		ActiveState.outdated = true
		ActiveFrame:PPArmoryPendingAccess()
		checkSnapshot()
	end)

    local function applyState(ent, state, message, success, open)
        local previous = ActiveState
        if not state or not state.actor or not PP_Core.Critical.SameActor(state.actor, PP_Core.Critical.Actor(LocalPlayer())) then
            return
        end
        if not state.access_blocked then
			if state.catalogue ~= catalogueRevision or not istable(state.available) or not istable(state.character) then return end
			if state.character.id ~= state.actor.character_id then return end
			local identity = PPChar.GetClientIdentity and PPChar.GetClientIdentity(LocalPlayer())
			if staleIdentity(state, identity) then
				checkSnapshot()

				return
			end
		end
        local character=state and state.character and tonumber(state.character.id)
        local current=tonumber(PPChar.ReadPlayerState(LocalPlayer(),"PPChar_CharacterID",0)) or 0
        if character and character>0 and current>0 and current~=character then return end
        if message and message ~= "" then
            chat.AddText(U.Color(success == false and "danger" or "secondary"), "[Armurerie] ", U.Color("text"), message)
        end
        local existing=IsValid(ActiveFrame) and not U.IsWindowClosing(ActiveFrame)
        if open and message~="" and (not existing or ent~=ActiveEntity) then return end
        if open and not IsValid(ent) then return end
        if open and IsValid(ActiveFrame) and (not existing or ent~=ActiveEntity) then ActiveFrame:Remove() end
        ActiveEntity = IsValid(ent) and ent or ActiveEntity
        ActiveState = state or ActiveState or {}

        if ActiveState.access_blocked == true then
            chat.AddText(U.Color("danger"), "[Armurerie] ", U.Color("text"), tostring(ActiveState.access_blocked_reason or "Accès armurerie interdit pour ce personnage."))
            if IsValid(ActiveFrame) then ActiveFrame:Close() end
            return
        end

        if IsValid(ActiveFrame) and not U.IsWindowClosing(ActiveFrame) and ActiveFrame.PPArmoryRefresh then
            ActiveFrame:PPArmoryCheckAdminContext()
            local summaryOnly = previous and not previous.outdated and catalogue.Equal(previous.character, ActiveState.character)
                and catalogue.Equal(previous.loadout, ActiveState.loadout)
                and catalogue.Equal(previous.unlocked, ActiveState.unlocked)
                and previous.catalogue == ActiveState.catalogue
                and catalogue.Equal(previous.available, ActiveState.available)
            ActiveFrame:PPArmoryRefresh(previous and previous.catalogue ~= ActiveState.catalogue, summaryOnly)
            if IsValid(ActiveFrame) and message and message ~= "" and not ActiveFrame.PPArmoryMode then
                ActiveFrame:PPArmorySetStatus(message, success)
            end
        elseif open then
            buildArmoryMenu()
        end
    end

    local function refreshLicenses()
        licenseSource, licenseLookup, licenseRows = nil, nil, nil
        local panel = ActiveFrame
        if SelectedCategory ~= licenseCategory or not IsValid(panel) or panel.PPArmoryMode
            or U.IsWindowClosing(panel) or not panel.PPArmoryRefresh then return end
        panel:PPArmoryRefresh()
    end
    hook.Add("PPARC9.LicensesChanged", "pp/armory/licenses", refreshLicenses)
    hook.Add("OnReloaded", "pp/armory/licenses", refreshLicenses)

    hook.Add("PPGM.PermissionsCapabilitiesChanged", "pp/armory/refresh-permission", function(_, reason)
        if IsValid(ActiveFrame) then ActiveFrame:PPArmoryRefreshPermission(reason) end
    end)

    hook.Add("PP_Critical_ActorChanged", "pp/armory/close-admin-on-selection", function(ply)
        if ply ~= LocalPlayer() then return end
        if IsValid(ActiveFrame) then ActiveFrame:Remove() end
        lastView,ActiveState,ActiveEntity,SelectedCategory,SelectedItemClass=nil,nil,nil,nil,nil
    end)

    hook.Add("EntityRemoved", "pp/armory/close-admin-on-removal", function(ent)
        if ent == ActiveEntity and IsValid(ActiveFrame) then ActiveFrame:PPArmoryCheckAdminContext(ent) end
    end)

    hook.Add("InitPostEntity", "pp/armory/request-catalogue", function()
        if util.NetworkStringToID(catalogue.Catalogue) == 0 then return end
        net.Start(catalogue.Catalogue)
        net.SendToServer()
    end)

    net.Receive(catalogue.Catalogue, function()
        local revision, raw = net.ReadUInt(32), net.ReadString()
        local patch = #raw <= catalogue.MaxBytes and util.JSONToTable(raw, false, true)
        if catalogueReceived and revision == catalogueRevision and catalogue.Equal(patch, cataloguePatch) then return end
        local compiled = catalogue.Compile(context.Defaults, patch, false)
        if not compiled then return end
        catalogue.Apply(CONFIG, compiled)
        catalogueRevision, cataloguePatch, catalogueReceived = revision, patch, true
        if IsValid(ActiveFrame) and not U.IsWindowClosing(ActiveFrame) then
			if ActiveFrame.PPArmoryMode then
				ActiveFrame:PPArmoryRefresh(true)
			else
				ActiveFrame:PPArmoryPendingAccess()
			end
			checkSnapshot()
        end
    end)

    net.Receive("PPArmory_OpenMenu", function()
        local ent = net.ReadEntity()
        local state = net.ReadTable() or {}
        local message = net.ReadString() or ""
        local success = net.ReadBool()
        applyState(ent, state, message, success, true)
    end)

    net.Receive("PPArmory_UpdateState", function()
        local ent = net.ReadEntity()
        local state = net.ReadTable() or {}
        local message = net.ReadString() or ""
        local success = net.ReadBool()
        applyState(ent, state, message, success)
    end)
end

