-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/jobs/sh_jobs.lua
function DarkRP.IsStaffJob(job)
    return job == TEAM_ADMIN or job == TEAM_MOD or job == TEAM_EVENT
end
