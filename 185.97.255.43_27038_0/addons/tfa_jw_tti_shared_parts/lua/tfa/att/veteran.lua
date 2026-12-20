-- oink.industries
-- lua source: addons/tfa_jw_tti_shared_parts/lua/tfa/att/veteran.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Veteran"
ATTACHMENT.Description = {
	TFA.AttachmentColors["+"], "Quick to reload and deploy your weapon.",
}
ATTACHMENT.Icon = "entities/fasthand.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "SLAM"

ATTACHMENT.WeaponTable = {
	["Animations"] = {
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
	    ["draw_first"] = function(wep, _val)
			local val = table.Copy(_val)
			if val.type == TFA.Enum.ANIMATION_SEQ then
				val.value = "ready_FAST"
			else
				val.type = TFA.Enum.ANIMATION_SEQ --Sequence or act
				val.value = "ready_FAST"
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
				val.value = "inspect_fast_empty"
			else
				val.type = TFA.Enum.ANIMATION_SEQ --Sequence or act
				val.value = "inspect_fast_empty"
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

