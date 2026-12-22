-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/utilities/cl_time.lua
function BATTLEPASS.LastToDate(unixTime)
	local unixNow = os.time()

	local remainingTime = unixTime - unixNow
	if remainingTime <= 0 then
		return nil
	end

	local days = math.floor(remainingTime / (24 * 60 * 60))
	local hours = math.floor((remainingTime % (24 * 60 * 60)) / (60 * 60))
	local minutes = math.floor((remainingTime % (60 * 60)) / 60)

	if days > 0 then
		return string.format("%d д. %d ч.", days, hours)
	end

	if hours > 0 then
		return string.format("%d ч.", hours)
	end

	return string.format("%d м.", minutes)
end

function BATTLEPASS.LastToTomorrow()
	local unixNow = os.date("*t")

	local targetTime = {
		hour = 4,
		min = 0,
		sec = 0
	}

	if (unixNow.hour > targetTime.hour) or ((unixNow.hour == targetTime.hour) and (unixNow.min >= targetTime.min)) then
		unixNow.day = unixNow.day + 1
	end

	unixNow.hour = targetTime.hour
	unixNow.min = targetTime.min
	unixNow.sec = targetTime.sec

	local timeDifference = os.time(unixNow) - os.time()

	local hours = math.floor(timeDifference / 3600)
	local minutes = math.floor((timeDifference % 3600) / 60)

	return (hours > 0) and string.format("%i ч. %s м.", hours, minutes) or (minutes .. " м.")
end
