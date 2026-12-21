-- oink.industries
-- lua source: lua/entities/fishing_mod_base/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.IsFishingModEntity = true

local hooked = {}

-- TODO: Memory leak clientside
local recovertable = {}

if CLIENT then
	hook.Add("NetworkEntityCreated","FishingModRecover",function(e)
		local dat = recovertable[e]
		if dat then
			hooked[dat][e] = true
		end
	end)
end


local SERVER = SERVER
local cur_ent = false
local function process_ents(event_name, tbl, ...)
	cur_ent = false
	for entity, _ in pairs(tbl) do

		cur_ent = entity

		if not entity:IsValid() then
			tbl[entity] = nil
			if not SERVER then
				recovertable[entity] = event_name
			end
		else
			local func = entity[event_name]
			if func then
				func(entity, ...)
			end
		end
	end
end

function ENT:SetupHook(event_name)
	local tbl = hooked[event_name]

	if not tbl then
		tbl = {}
		hooked[event_name] = tbl

		hook.Add(event_name, "FishingModHooks", function(...)
			process_ents(event_name, tbl, ...)
		end)
	end

	tbl[self] = true

end
