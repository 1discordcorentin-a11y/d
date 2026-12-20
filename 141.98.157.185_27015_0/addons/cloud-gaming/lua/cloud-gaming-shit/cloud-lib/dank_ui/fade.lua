-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/fade.lua
DankUI.Fade = DankUI.Fade or {}

function DankUI.Fade.New(current_time, start_value, end_value, time)
	return {start_time = current_time, end_time = current_time + time, value = start_value, goal = end_value, finished = false} 
end

function DankUI.Fade.Think(current_time, fade_data, start_value, end_value)
	local goal_still_same = fade_data.goal == end_value
	local met_goal = fade_data.goal == math.Round(fade_data.value)
	local past_end_time = current_time >= fade_data.end_time
	local finished = ((met_goal or past_end_time) and goal_still_same)

	local start_time, end_time = fade_data.start_time, fade_data.end_time
	local fraction = math.TimeFraction(start_time, end_time, current_time)
	local fraction_clamped = math.Clamp(fraction, 0, 1)
	
	return Lerp(fraction_clamped, start_value, end_value), finished or !goal_still_same
end

function DankUI.Fade.Elements(self, rainbow)
	for name, tbl in SortedPairs(self.elements, false) do
		local state_changed = (tbl.hovered != self.Hovered)
		if (tbl.fade and !tbl.fade.finished) or state_changed then
			local current_time = SysTime()
			local start = (tbl.fade and tbl.fade.value) or (self.Hovered and tbl.min) or tbl.max
			local endv = (self.Hovered and tbl.max) or tbl.min
			local fade = tbl.fade

			if !tbl.fade or state_changed then
				fade = DankUI.Fade.New(current_time, start, endv, tbl.fade_time)
				self.elements[name].fade = fade
			end

			local t, finished = DankUI.Fade.Think(current_time, fade, start, endv)
			local col = tbl.base_color
			if rainbow then
				col = HSVToColor((SysTime()*50)%360,0.65,0.9)
			end
			local new_color = tbl.color_func(col, t)

			self.elements[name].fade.value = t
			self.elements[name].fade.finished = finished
			self.elements[name].new_color = new_color
		end
		local col = self.elements[name].new_color
		if rainbow then
			local alpha = col.a
			col = HSVToColor((SysTime()*50)%360,0.65,0.9)
			col.a = alpha
		end
		tbl.draw_func(col)
		self.elements[name].hovered = self.Hovered
	end
end
