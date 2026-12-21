-- oink.industries
-- lua source: lua/nxshop/cl_wearables.lua
local HAT_DEFER_ENABLED = false
local lastframe, curframe, curframe_count = 0, 0

local zombie_models = {
	-- ["models/player/zombie_classic.mdl"] = true, -- too ugly
	["models/player/corpse1.mdl"] = true,
	["models/player/zombie_fast.mdl"] = true,
	["models/player/fatty/fatty.mdl"] = true,
	["models/zombie/poison.mdl"] = true
}

-- check if model of a player is acceptable for us
function nxshop.isModelAcceptable(model, pl)
	if not pl then return true end
	if TEAM_UNDEAD and pl:Team() == TEAM_UNDEAD and not zombie_models[model] then return false end
	return true
end

local function shouldHideHat(pl, realPlayer)
	if pl:GetNoDraw() or pl:Health() <= 0 then return true end
	if TEAM_SPECTATOR and pl:Team() == TEAM_SPECTATOR then return true end
	-- if pl.teamfade_blend and pl.teamfade_blend < 1 then return true end -- fade in zs
	-- if not nxshop.isModelAcceptable(pl:GetModel(), pl) then return true end
	if KARMA and pl:GetNWBool("disguised", false) then return true end

	return false
end

local function HatRenderOverride(self, flags, deferred)
	-- check parent for existance
	if self.remove then return end
	if not self.parent:IsValid() then
		self:Remove()
		self.remove = true
		return
	end

	-- reparent if not valid
	if not self:GetParent():IsValid() then -- this shit doesn't like parent
		--print("YOO1")
		nxshop.attachHat(self.parent, self, self.item)
	end

	if
		not self.neverhide
		and
		(
			self.parent == LocalPlayer() and not self.parent:ShouldDrawLocalPlayer()
			or
			LocalPlayer():GetObserverMode() == OBS_MODE_IN_EYE and LocalPlayer():GetObserverTarget() == self.parent
			or
			self.parent:IsPlayer() and not self.parent:Alive()
			or
			self.parent:GetNoDraw()
			or
			self.parent:IsDormant()
		)
	then return end


	-- if self.draw and IsValid(self.parent) then
	local fade = self.parent.nxshop_hats_fade or 1
	if fade < 0.5 then return end
	if HAT_DEFER_ENABLED and not deferred and hook.Run("ShouldDeferHat", self, flags) then return end

	if self.active then
		--print("YOO2")
		nxshop.attachHat(self.parent, self, self.item, true)
	end

	local hatdata = self.item
	if not (hatdata.ondraw and hatdata.ondraw(self)) then
		if hatdata.color then
			render.SetColorModulation(hatdata.color.r/255, hatdata.color.g/255, hatdata.color.b/255)
		end

		if fade < 1 then render.SetBlend(fade) end

		self:DrawModel(flags)

		if fade < 1 then render.SetBlend(1) end

		if hatdata.color then
			render.SetColorModulation(1, 1, 1)
		end
	end
	-- end
	-- self.draw = false
end

function nxshop.drawDeferredHat(hat, flags)
	if HAT_DEFER_ENABLED and IsValid(hat) then HatRenderOverride(hat, flags, true) end
end

local csents = {}
hook.Add("Tick", "hats_csents", function()
	for hat, pl in ValidPairs(csents) do
		if not pl:IsValid() then
			hat:Remove()
			csents[hat] = nil
		end
	end
end)

local moderOutfit = {
	back = "cloak_low_nx",
	glasses = "hat_sunglasses",
	hat = "hat_baseballhat_nx",
	neck = "scarf_nx",
}

function nxshop.drawHat(pl, realPlayer, neverhide, active)
	local should_hide = not neverhide and shouldHideHat(pl, realPlayer)
	local moder = pl.FaceID and pl:FaceID().moder or false

	if not pl.CSHats then
		pl.CSHats = {}
		pl.lastNxShopHide = should_hide
		pl.lastNxShopModer = moder
	end

	-- Check and spawn required hats
	if not pl.nextHatCheck or pl.nextHatCheck < RealTime() or pl.lastNxShopHide ~= should_hide or pl.lastNxShopModer ~= moder then -- apply hats
		pl.nextHatCheck = RealTime() + 1

		local pmchanged = pl:GetModel() ~= pl.nxshop_lastpm
		pl.nxshop_lastpm = pl:GetModel()

		for slot in pairs(nxshop.WearSlotsForRender) do
			local hatname = moder and (moderOutfit[slot] or "") or (should_hide and "" or (realPlayer or pl):GetNWString("nx_wear_" .. slot,""))
			local hat = pl.CSHats[slot]

			local something = realPlayer or pl

			if slot == "back" and something.InVehicle and something:InVehicle() then -- no cloaks n shiet in vehicle
				hatname = ""
			end

			if hatname ~= "" then                             -- we need a hat
				local need_create = false
				if IsValid(hat) and (hat.class ~= hatname or pmchanged) then -- we have a wrong hat
					SafeRemoveEntityDelayed(hat, 0)
					need_create = true
				end
				local hatdata = nxshop.Items[hatname]
				if (need_create or not IsValid(hat)) and hatdata then       -- we don't have a hat or need a new one
					hat = ClientsideModel(hatdata.model, hatdata.rendergroup or RENDERGROUP_TRANSLUCENT)
					hat.active = active
					csents[hat] = pl -- remember hat to player
					pl.CSHats[slot] = hat

					hat.class = hatname
					hat.neverhide = neverhide
					hat.parent = pl
					hat.item = hatdata
					hat.is_inworld = true
					hat.RenderOverride = HatRenderOverride

					nxshop.applyHatProperties(hat, hatdata)
					nxshop.attachHat(pl, hat, hatdata, active)
				end
			else                                              -- we don't need a hat
				if IsValid(hat) then                          -- but we've got one
					SafeRemoveEntityDelayed(hat, 0)
					pl.CSHats[slot] = nil
				end
			end
		end
	end

	pl.lastNxShopHide = should_hide
	pl.lastNxShopModer = moder

	-- things that require every frame update
	local fade = pl.teamfade_blend or 1
	pl.nxshop_hats_fade = fade

	for slot, hat in pairs(pl.CSHats) do
		if IsValid(hat) then
			hat.fade = fade

			if not hat:GetParent():IsValid() then -- lol, these do unparent when player becomes hidden behind PVS
				nxshop.attachHat(pl, hat, hat.item)
			end
		end
	end
end

function nxshop.applyHatProperties(ent, hatdata)
	ent:SetSkin(hatdata.skin or 0)
	ent:SetColor(hatdata.color or color_white)
	if hatdata.bodygroups then
		for k, data in pairs(ent:GetBodyGroups()) do
			ent:SetBodygroup(data.id, hatdata.bodygroups[data.name] or 0)
		end
	end

	if hatdata.submat then
		for index, mat in pairs(hatdata.submat) do
			ent:SetSubMaterial(index, mat)
		end
	else
		for i = 0, #ent:GetMaterials() - 1 do
			ent:SetSubMaterial(i)
		end
	end
end

hook.Add("PostPlayerDraw", "DrawHat", function(pl, flags)
	nxshop.drawHat(pl)
end)

hook.Add("EntityRemoved", "nxhats", function(ent)
	if ent.CSHats then
		for k, v in pairs(ent.CSHats) do
			if v:IsValid() then
				v:Remove()
			end
		end
	end
end)

local function OnDrawRagdoll(self)
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)

	self:DrawModel()

	if IsValid(self.player) then
		nxshop.drawHat(self, self.player, true)
	end
end

hook.Add("CreateClientsideRagdoll", "nxhats", function(ent, rag)
	if not ent:IsPlayer() then return end

	rag.player = ent
	rag.RenderOverride = OnDrawRagdoll
end)

