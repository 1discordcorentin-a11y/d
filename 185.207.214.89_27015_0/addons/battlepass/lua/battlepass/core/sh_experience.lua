-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/core/sh_experience.lua
do
	BATTLEPASS.ExperienceGrade = {
		50 -- basic experience required
	}

	for i = 2, #BATTLEPASS.Rewards.Stored do
		local prev = BATTLEPASS.ExperienceGrade[i - 1]
		BATTLEPASS.ExperienceGrade[i] = prev + 100
	end
end

function BATTLEPASS.GetRequiredExperience(pl)
	if (not IsValid(pl)) and CLIENT then
		pl = LocalPlayer()
	end

	local required = BATTLEPASS.ExperienceGrade[(pl:GetBPLevel() or 0) + 1]
	if not required then
		return nil
	end

	return required
end

function BATTLEPASS.GetLastExperience(level, currentExperience, addedExperience)
	local required = BATTLEPASS.ExperienceGrade[level + 1]
	if not required then
		return level, currentExperience + addedExperience
	end

	local modified = currentExperience + addedExperience
	if modified >= required then
		return BATTLEPASS.GetLastExperience(level + 1, required, modified - required)
	end

	return level, modified
end
