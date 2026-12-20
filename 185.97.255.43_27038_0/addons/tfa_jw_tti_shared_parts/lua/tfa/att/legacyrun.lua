-- oink.industries
-- lua source: addons/tfa_jw_tti_shared_parts/lua/tfa/att/legacyrun.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Legacy Sprint"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Change sprint animation." }
ATTACHMENT.Icon = "entities/legacyrun.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "run"

ATTACHMENT.WeaponTable = {
	["Bodygroups_W"] = {
		[1] = 2
	},
	["SprintAnimation"] = {
		["loop"] = function(wep,val)
			if not wep.SprintAnimation.loop then return end
			val = table.Copy(val) or {}
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if val.value then
				val["value"] = "legacy_sprint"
			end
			if val.value_empty then
				val["value_empty"] = "legacy_empty_sprint"
			end
			return val, true, false
		end
	},
}

function ATTACHMENT:Attach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

function ATTACHMENT:Detach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
