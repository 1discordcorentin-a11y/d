-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/cop_stats/data_sh.lua
term.Add('CannotAlterGenome', 'You\'re unable to alter your genome at this time.')
term.Add('GenomeAltered', 'Вы выбрали: #% Защиты, #% Скорости и #% Атаки.')
term.Add('GenomeOverflowed', 'Genome overflow! All stats set to default.')

local function convertlo(LO)
	if (SERVER) then
		for k, v in pairs(LO) do
			if (conversionTable[v]) then
				LO[k] = conversionTable[v]
			end
		end
	end
end

function rp.GetGenomeLoadout(D, S, A)
	local LO = {}
	
	if (S == 10) and (A == 0) and (D == 0) then
		-- LO[6] = 'Ability to Disguise'
		convertlo(LO)
		return LO
	elseif (D == 0 and S == 0 and A == 0) then
		LO[7] = ''
	elseif (S < 12) and (A < 12) and (D < 12) then
		LO[9] = ''
		LO[10] = ''
		convertlo(LO)
		return LO
	end
	
	if (S >= 12) then
		LO[6] = ''
		if (S >= 16) then
			LO[6] = ''
			if (S >= 20) then
				LO[6] = ''
			end
		end
	end
	
	if (A >= 12) then
		LO[7] = ''
		if (A >= 16) then
			LO[7] = ''
			if (A >= 20) then
				LO[7] = ''
			end
		end
	end
	
	if (D >= 12) then
		LO[8] = ''
		if (D >= 16) then
			if (D >= 20) then
				LO[8] = ''
			end
		end
	end
	
	if (D == 20 and S == 0 and A == 0) then LO[8] = '' end
	if (D == 0 and S == 20 and A == 0) then LO[5] = '' end
	if (D == 0 and S == 0 and A == 20) then LO[9] = '' end

	convertlo(LO)
	
	return LO
end


