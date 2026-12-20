-- oink.industries
-- lua source: addons/orion_security_system/lua/orion_security_system/client/cl_oss.lua
if SERVER then return end

include("orion_security_system/config.lua")


concommand.Add("oss_model", function()
	local tr = LocalPlayer():GetEyeTrace()
	local ent = tr.Entity

	if not IsValid(ent) then
		OSS.Notify("Aucune entité visée.", NOTIFY_ERROR, 4)
		return
	end

	local model = ent:GetModel() or "inconnu"
	OSS.Notify("Modèle : " .. model, NOTIFY_HINT, 8)
	print("[O.S.S] Modèle visé : " .. model)
end)

print("[Orion Security System] Client chargé. v" .. OSS.Config.Version)

