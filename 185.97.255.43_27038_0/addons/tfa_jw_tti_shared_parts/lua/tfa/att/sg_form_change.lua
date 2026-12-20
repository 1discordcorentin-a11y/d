-- oink.industries
-- lua source: addons/tfa_jw_tti_shared_parts/lua/tfa/att/sg_form_change.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "FORM-CHANGE"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Changed some animations.", }
ATTACHMENT.Icon = "entities/sg_form_change.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "SGFORMC"

ATTACHMENT.WeaponTable = {
	["ShellTime"] = 0.5,
	["Animations"] = {
		["reload_shotgun_start"] = function(wep, _val)
			local val = table.Copy(_val)
			if val.type == TFA.Enum.ANIMATION_SEQ then
				val.value = "reload_shotgun_start_fast"
			else
				val.type = TFA.Enum.ANIMATION_SEQ --Sequence or act
				val.value = "reload_shotgun_start_fast"
			end
			return (wep:CheckVMSequence(val.value) and val or _val), true, true
		end,
		["reload"] = function(wep, _val)
			local val = table.Copy(_val)
			if val.type == TFA.Enum.ANIMATION_SEQ then
				val.value = "reload_fast"
			else
				val.type = TFA.Enum.ANIMATION_SEQ --Sequence or act
				val.value = "reload_fast"
			end
			return (wep:CheckVMSequence(val.value) and val or _val), true, true
		end,
		["reload_empty"] = function(wep, _val)
			local val = table.Copy(_val)
			if val.type == TFA.Enum.ANIMATION_SEQ then
				val.value = "reload_empty_fast"
			else
				val.type = TFA.Enum.ANIMATION_SEQ --Sequence or act
				val.value = "reload_empty_fast"
			end
			return (wep:CheckVMSequence(val.value) and val or _val), true, true
		end,
		["reload_shotgun_finish"] = function(wep, _val)
			local val = table.Copy(_val)
			if val.type == TFA.Enum.ANIMATION_SEQ then
				val.value = "reload_shotgun_finish_fast"
			else
				val.type = TFA.Enum.ANIMATION_SEQ --Sequence or act
				val.value = "reload_shotgun_finish_fast"
			end
			return (wep:CheckVMSequence(val.value) and val or _val), true, true
		end,
		["inspect"] = function(wep, _val)
			local val = table.Copy(_val)
			if val.type == TFA.Enum.ANIMATION_SEQ then
				val.value = "inspect_fast"
			else
				val.type = TFA.Enum.ANIMATION_SEQ --Sequence or act
				val.value = "inspect_fast"
			end
			return (wep:CheckVMSequence(val.value) and val or _val), true, true
		end,
		["inspect_empty"] = function(wep, _val)
			local val = table.Copy(_val)
			if val.type == TFA.Enum.ANIMATION_SEQ then
				val.value = "inspect_empty_fast"
			else
				val.type = TFA.Enum.ANIMATION_SEQ --Sequence or act
				val.value = "inspect_empty_fast"
			end
			return (wep:CheckVMSequence(val.value) and val or _val), true, true
		end,
	},
}

function ATTACHMENT:Attach(wep)
	if not wep.IsFirstDeploy then
		wep:Unload()
	end
end


if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

