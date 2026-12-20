-- oink.industries
-- lua source: addons/orion_security_system/lua/weapons/gmod_tool/stools/oss_editor.lua
-- O.S.S Editor Tool
-- Clic gauche : ajoute texture/prop au config.json
-- Clic droit  : retire texture/prop du config.json

TOOL.Category   = "Orion Security System"
TOOL.Name       = "OSS - Éditeur de translucidité"
TOOL.Command    = "gmod_tool oss_editor"
TOOL.ConfigName = ""

if CLIENT then
	TOOL.Information = {
		{ name = "left",   text = "Ajouter texture / prop au JSON" },
		{ name = "right",  text = "Retirer texture / prop du JSON" },
		{ name = "reload", text = "Mesurer la distance jusqu'au point visé" },
	}

	language.Add("tool.oss_editor.name",   "OSS - Éditeur de translucidité")
	language.Add("tool.oss_editor.desc",   "Ajoute ou retire une texture/prop de la liste translucide OSS.")
	language.Add("tool.oss_editor.left",   "Ajouter texture / prop au JSON")
	language.Add("tool.oss_editor.right",  "Retirer texture / prop du JSON")
	language.Add("tool.oss_editor.reload", "Mesurer la distance jusqu'au point visé")

	function TOOL:ReloadPressed()
		local ply = self:GetOwner()
		local tr  = ply:GetEyeTrace()
		if not tr.Hit then
			notification.AddLegacy("[O.S.S] Aucun point visé.", NOTIFY_ERROR, 3)
			return true
		end
		local dist = math.Round(ply:GetPos():Distance(tr.HitPos))
		notification.AddLegacy("[O.S.S] Distance : " .. dist .. " u  (CameraRange actuel : " .. (OSS and OSS.Config and OSS.Config.CameraRange or "?") .. " u)", NOTIFY_HINT, 6)
		return true
	end
end

-- ─── HELPERS (SERVER) ────────────────────────────────────────────────────────
if SERVER then
	local function saveJSON()
		file.CreateDir("oss")
		file.Write("oss/config.json", util.TableToJSON(OSS.JSONConfig, true))
	end

	local function listContains(tbl, val)
		for _, v in ipairs(tbl) do
			if v == val then return true end
		end
		return false
	end

	local function listRemove(tbl, val)
		for i = #tbl, 1, -1 do
			if tbl[i] == val then table.remove(tbl, i) end
		end
	end

	local function editJSON(ply, tr, action)
		if not OSS.HasAccess(ply) then
			OSS.Notify(ply, "[O.S.S] Accès refusé.", NOTIFY_ERROR, 4)
			return false
		end

		local ent = tr.Entity

		if IsValid(ent) then
			-- Prop visé → modèle
			local model = ent:GetModel() or ""
			if model == "" then
				OSS.Notify(ply, "[O.S.S] Prop sans modèle.", NOTIFY_ERROR, 4)
				return false
			end

			if action == "add" then
				if listContains(OSS.JSONConfig.translucid_props, model) then
					OSS.Notify(ply, "[O.S.S] Prop déjà présent : " .. model, NOTIFY_HINT, 5)
				else
					table.insert(OSS.JSONConfig.translucid_props, model)
					saveJSON()
					OSS.Notify(ply, "[O.S.S] Prop ajouté : " .. model, NOTIFY_HINT, 5)
					print("[O.S.S] Prop ajouté par " .. ply:Nick() .. " : " .. model)
				end
			else
				if listContains(OSS.JSONConfig.translucid_props, model) then
					listRemove(OSS.JSONConfig.translucid_props, model)
					saveJSON()
					OSS.Notify(ply, "[O.S.S] Prop retiré : " .. model, NOTIFY_HINT, 5)
					print("[O.S.S] Prop retiré par " .. ply:Nick() .. " : " .. model)
				else
					OSS.Notify(ply, "[O.S.S] Prop introuvable dans le JSON : " .. model, NOTIFY_ERROR, 4)
				end
			end
		else
			-- Map (brush) → texture
			local texture = tr.HitTexture or ""
			if texture == "" then
				OSS.Notify(ply, "[O.S.S] Aucune texture détectée.", NOTIFY_ERROR, 4)
				return false
			end

			if action == "add" then
				if listContains(OSS.JSONConfig.translucid_material, texture) then
					OSS.Notify(ply, "[O.S.S] Texture déjà présente : " .. texture, NOTIFY_HINT, 5)
				else
					table.insert(OSS.JSONConfig.translucid_material, texture)
					saveJSON()
					OSS.Notify(ply, "[O.S.S] Texture ajoutée : " .. texture, NOTIFY_HINT, 5)
					print("[O.S.S] Texture ajoutée par " .. ply:Nick() .. " : " .. texture)
				end
			else
				if listContains(OSS.JSONConfig.translucid_material, texture) then
					listRemove(OSS.JSONConfig.translucid_material, texture)
					saveJSON()
					OSS.Notify(ply, "[O.S.S] Texture retirée : " .. texture, NOTIFY_HINT, 5)
					print("[O.S.S] Texture retirée par " .. ply:Nick() .. " : " .. texture)
				else
					OSS.Notify(ply, "[O.S.S] Texture introuvable dans le JSON : " .. texture, NOTIFY_ERROR, 4)
				end
			end
		end

		return true
	end

	-- LeftClick / RightClick sont appelés côté SERVEUR avec la trace déjà faite
	function TOOL:LeftClick(tr)
		return editJSON(self:GetOwner(), tr, "add")
	end

	function TOOL:RightClick(tr)
		return editJSON(self:GetOwner(), tr, "remove")
	end
end

