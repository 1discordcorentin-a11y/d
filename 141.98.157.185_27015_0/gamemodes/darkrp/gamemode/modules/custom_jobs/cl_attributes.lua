-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/custom_jobs/cl_attributes.lua
Jobs.AttributeCatalog = Jobs.AttributeCatalog or {}
Jobs.AttributeCatalog.Definitions = Jobs.AttributeCatalog.Definitions or {}

if !Jobs.AttributeCatalog.MergeDefinition then
	function Jobs.AttributeCatalog.MergeDefinition(attribute_id, attr, from_database)
		if !attribute_id || attribute_id == "" || !attr then
			return false
		end
		Jobs.Attributes = Jobs.Attributes or {}
		Jobs.Attributes[attribute_id] = attr
		if from_database then
			Jobs.AttributeCatalog.Definitions[attribute_id] = attr
		end
		return true
	end
end

net.Receive("Jobs.AttributeCatalog.Sync", function()
	local payload = net.ReadTable() or {}
	Jobs.Attributes = Jobs.Attributes or {}
	for attribute_id in pairs(Jobs.AttributeCatalog.Definitions) do
		Jobs.Attributes[attribute_id] = nil
	end
	Jobs.AttributeCatalog.Definitions = {}
	for attribute_id, attr in pairs(payload) do
		Jobs.AttributeCatalog.MergeDefinition(attribute_id, attr, true)
	end
end)

