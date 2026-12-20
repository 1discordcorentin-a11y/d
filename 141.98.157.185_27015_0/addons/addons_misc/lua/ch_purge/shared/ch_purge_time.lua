-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/shared/ch_purge_time.lua
function CH_Purge.FormatPlaytime( t )
	local TimeLeft = tonumber( t ) or 0
	local Minutes = math.floor( TimeLeft )
	local Hours = math.floor( Minutes / 60 )
	local Days = math.floor( Hours / 24 )
	
	if Hours >= 1 then
		Minutes = math.Round( Minutes - Hours * 60 )
	end
	
	if Days >= 1 then
		Hours = math.Round( Hours - Days * 24 )
	end
	
	if Minutes == 1 then
		MinFormat = CH_Purge.LangString( "minute" )
	else
		MinFormat = CH_Purge.LangString( "minutes" )
	end
	
	if Hours == 1 then
		HourFormat = CH_Purge.LangString( "hour" )
	else
		HourFormat = CH_Purge.LangString( "hours" )
	end
	
	if Days == 1 then
		DayFormat = CH_Purge.LangString( "day" )
	else
		DayFormat = CH_Purge.LangString( "days" )
	end
	
	if TimeLeft == 0 then
		return "0 ".. CH_Purge.LangString( "minutes" )
	end
	
	if Days < 1 && Hours < 1 && Minutes >= 1 then
		return Minutes.." "..MinFormat
	elseif Days < 1 && Hours >= 1 then
		return Hours.." "..HourFormat..", "..Minutes.." "..MinFormat
	elseif Days >=1 && Hours < 1 then
		return Days.." "..DayFormat..", "..Minutes.." "..MinFormat
	else
		return Days.." "..DayFormat.." "..Hours.." "..HourFormat.." "..Minutes.." "..MinFormat
	end
end

function CH_Purge.FormattedTime( t )
	local formatted_time = string.FormattedTime( t )
	
	if formatted_time.h < 10 then
		formatted_time.h = "0".. formatted_time.h
	end
	
	if formatted_time.m < 10 then
		formatted_time.m = "0".. formatted_time.m
	end
	
	if formatted_time.s < 10 then
		formatted_time.s = "0".. formatted_time.s
	end

	formatted_time = formatted_time.h ..":".. formatted_time.m ..":".. formatted_time.s
	
	return formatted_time
end
