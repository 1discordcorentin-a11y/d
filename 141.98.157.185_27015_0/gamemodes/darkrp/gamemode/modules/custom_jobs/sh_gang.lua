-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/custom_jobs/sh_gang.lua
/*
gang has access to custom job -
slots refresh every restart -
if someones kicked from the gang they cannot access the job (or leaves) -
auto demote on kick/leave - 
7 slots on the job - 
applies to a normal CJ -
permisison based
*/

local gang_cjs = {
	[133] = 16 -- Job ID 133; Gang ID 16
}

if Cloud.DevMode then
	gang_cjs[1] = 3 
end

function Jobs.JobIDToGangID(job_id)
	return gang_cjs[job_id]
end

function Jobs.IsGangCJ(job_id)
	if !job_id then return false end

	return gang_cjs[job_id] != nil
end

function Jobs.GetGangCJ(gang_id)
	for job_id, gid in pairs(gang_cjs) do
		if gid == gang_id then return job_id end
	end
	return nil 
end

