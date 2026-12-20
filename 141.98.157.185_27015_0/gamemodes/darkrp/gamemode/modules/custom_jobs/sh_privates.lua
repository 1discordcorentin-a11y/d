-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/custom_jobs/sh_privates.lua
Jobs.Privates = Jobs.Privates or {}

function Jobs.IsPrivateAttribute(attribute_id)
	local attr = Jobs.Attributes[attribute_id]
	return attr and attr.private == true
end

function Jobs.Privates.GetDisplayName(attribute_id)
	local attr = Jobs.Attributes[attribute_id]
	if attr and attr.desc and attr.desc != "" then
		return attr.desc
	end
	return attribute_id
end

function Jobs.PersonalSlotPrice(attribute_id)
	local attr = Jobs.Attributes[attribute_id]
	if !attr then
		return 0
	end
	if attr.personal_price && attr.personal_price > 0 then
		return attr.personal_price
	end
	return attr.price or 0
end

Jobs.Privates.PersonalModels = Jobs.Privates.PersonalModels or {}

function Jobs.Privates.CanHavePersonalSlot(attribute_id)
	local attr = Jobs.Attributes[attribute_id]
	if !attr then
		return false
	end
	if attr.type == "weapon" then
		return true
	end
	if attr.type != "model" || Jobs.ModelAttributeRequiredAbility(attribute_id) then
		return false
	end
	return !PlayerModel.Registered[attr.model] || Jobs.Privates.PersonalModels[attr.model] == attribute_id
end

function Jobs.Privates.GetTransferCost(attribute_id)
	local attr = Jobs.Attributes[attribute_id]
	if attr && attr.type == "model" then
		return Jobs.PrivateModelTransferCost
	end
	return Jobs.PrivateTransferCost
end

function Jobs.Privates.CanManageJobAttribute(ply, attribute_id)
	if !Jobs.IsPrivateAttribute(attribute_id) then
		return true
	end
	if ply:IsOwner() || ply:IsManager() then
		return true
	end
	if SERVER then
		if !Jobs.Privates.Owners then
			return false
		end
		return Jobs.Privates.Owners[attribute_id] == ply:SteamID()
	end
	if !Jobs.Privates.ClientOwns then
		return false
	end
	return Jobs.Privates.ClientOwns(attribute_id)
end

if SERVER then
	Jobs.Privates.Owners = Jobs.Privates.Owners or {}
	Jobs.Privates.Grants = Jobs.Privates.Grants or {}
	Jobs.Privates.Personal = Jobs.Privates.Personal or {}
	Jobs.Privates.PersonalReclaim = Jobs.Privates.PersonalReclaim or {}
elseif CLIENT then
	Jobs.Privates.Owned = Jobs.Privates.Owned or {}
	Jobs.Privates.JobGrants = Jobs.Privates.JobGrants or {}
	Jobs.Privates.ClaimedWeapons = Jobs.Privates.ClaimedWeapons or {}

	function Jobs.Privates.ClientOwns(attribute_id)
		return Jobs.Privates.Owned[attribute_id] == true
	end

	function Jobs.Privates.ClientHasAccess(attribute_id, job_id)
		if Jobs.Privates.ClientOwns(attribute_id) then
			return true
		end
		if !job_id then
			return false
		end
		local job_grants = Jobs.Privates.JobGrants[tostring(job_id)]
		return job_grants and job_grants[attribute_id] == true
	end
end

