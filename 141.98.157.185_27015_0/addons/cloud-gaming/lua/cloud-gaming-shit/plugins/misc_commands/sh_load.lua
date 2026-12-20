-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc_commands/sh_load.lua
Cloud.IncludeSV("sv_requestbring.lua")
Cloud.Questions.Register("bring_request", "Bring Request", "Can %s bring you to a sit?", 1, false, 60)

Cloud.IncludeSV("sv_voteban.lua")
Cloud.Questions.Register("vote_ban", "Vote Ban", "Temporarily ban %s?\nVote by: %s", 2, true, 35)


Cloud.IncludeCL("cl_family_share.lua")
