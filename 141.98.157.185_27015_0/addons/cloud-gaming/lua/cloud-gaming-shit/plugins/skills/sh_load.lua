-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/skills/sh_load.lua
Cloud.Skills = Cloud.Skills or {}

Cloud.IncludeCL("vgui/skill_icon.lua")
Cloud.IncludeCL("cl_skills.lua")
Cloud.IncludeCL("cl_challenges.lua")
Cloud.IncludeSV("sv_net.lua")
Cloud.IncludeSV("sv_data.lua")
Cloud.IncludeSV("sv_skills.lua")
Cloud.IncludeSV("sv_challenges.lua")

Cloud.Skills.MessageID = Cloud.Message.Register(Color(77, 255, 77), "Skills")
Cloud.Skills.TierColors = {
	[1] = Color(0, 150, 0),
	[2] = Color(0,191,255), //blue
	[3] = Color(148, 0, 211), // purple
	[4] = Color(255, 0, 255), // pink
	[5] = Color(255, 215, 0), // gold
}

SkillFunc = SkillsFunc or {}

function SkillFunc.Bonus(ply, reward, bonusPercent)
    local bonus = reward * bonusPercent
    ply:addMoney(bonus)
    Cloud.Message.Send(ply, "Bonus: " .. DarkRP.formatMoney(bonus), Cloud.Skills.MessageID)
end

local files, folders = file.Find("cloud-gaming-shit/plugins/skills/skill_functions/*", "LUA")
for k, v in ipairs(files) do
    if string.StartWith(v, "sv_") then
        Cloud.IncludeSV("cloud-gaming-shit/plugins/skills/skill_functions/" .. v)
    else
        Cloud.IncludeCL("cloud-gaming-shit/plugins/skills/skill_functions/" .. v)
    end
end

local function AddHook(hookName, funcs)
	hook.Add(hookName, "Cloud.Skills." .. hookName, function(...)
		for k, info in ipairs(funcs) do
			local args = {...}
			if info.customCheck then
				table.insert(args, #args + 1, info.skill_id)
				if info.shouldReturn then 
					return info.func(unpack(args)) 
				else
					info.func(unpack(args))
				end
			else
				local ply = args[info.plyArgumentIndex or 1]
				local tier = Cloud.Skills.HasSkill(info.skill_id, ply)
				if tier then
					if ply:InEvent() then return end
					if SERVER && Arena.PlayerExists(ply) then return end
					if info.tiers then
						table.insert(args, #args + 1, info.tiers[tier])
					end
					if info.shouldReturn then 
						local res = info.func(unpack(args))
						if res then return res end
					else
						info.func(unpack(args))
					end
				end
			end
		end
	end)
end

Cloud.Skills.Categories = {}
local SHARED = true
local hooks = {
	[SERVER] = {},
	[CLIENT] = {},
	[SHARED] = {} --shared 
}
local function LoadHooks()
    Cloud.IncludeSH("sh_skills.lua")
    Cloud.IncludeSH("sh_challenges.lua")

	hooks = {
		[SERVER] = {},
		[CLIENT] = {},
		[SHARED] = {} --shared
	}

    for skill_id, v in pairs(Cloud.Skills.All) do
        if v.hook then
            if !hooks[v.realm][v.hook] then
                hooks[v.realm][v.hook] = {}
            end
            table.insert(hooks[v.realm][v.hook], {func = v.hookFunc, skill_id = skill_id, customCheck = v.customCheck, shouldReturn = v.shouldReturn, plyArgumentIndex = v.plyArgumentIndex, tiers=v.tiers})
        end
		Cloud.Skills.Categories[v.category] = true
    end

    for isCorrectRealm, hookz in pairs(hooks) do
        if isCorrectRealm then
            for hookName, funcs in pairs(hookz) do
                AddHook(hookName, funcs)
            end
        end
    end
end
LoadHooks()

function Cloud.Skills.Register(skill_id, v)
	Cloud.Skills.All[skill_id] = v
	Cloud.Skills.Categories[v.category] = true
	if v.hook then
		if !hooks[v.realm][v.hook] then
			hooks[v.realm][v.hook] = {}
		end
		table.insert(hooks[v.realm][v.hook], {func = v.hookFunc, skill_id = skill_id, customCheck = v.customCheck, shouldReturn = v.shouldReturn, plyArgumentIndex = v.plyArgumentIndex, tiers=v.tiers})
	end
	if v.realm then
		AddHook(v.hook, hooks[v.realm][v.hook])
	end
end

if Cloud.DevMode then
    concommand.Add("skills_reload", LoadHooks)
end
