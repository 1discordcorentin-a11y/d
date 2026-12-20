-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/element.lua
DankUI.Element = DankUI.Element or {}

function DankUI.Element.Create(base_color, min, max, fade_time, draw_func, color_func)
	return {base_color = base_color, new_color = base_color, draw_func = draw_func, color_func = color_func, hovered = nil, min = min, max = max, fade_time = fade_time or 5}
end

local function ButtonColorFunc(self)
	return function(col, t)
		return Color(col.r + t, col.g + t, col.b + t, col.a + (t * 2))
	end
end

function DankUI.Element.MovingGradient(self, w, h, col, min, max, top, bottom, left, right, speed)
	local x, y = self:LocalToScreen(0, 0)
	local time = SysTime()
	if !self.TimeDrawn then 
		self.TimeDrawn = time
		self.Reverse = false
	end

	if self.Transitioning && (CurTime() - self.TransitionTime) < 1 then
		local time_passed = (CurTime() - self.TransitionTime)
		speed = (speed or 2) + time_passed
	end

	local fraction = math.TimeFraction(self.TimeDrawn, self.TimeDrawn + (speed or 2), time)
	local fraction_clamped = math.Clamp(fraction, 0, 1)
	local offset = Lerp(fraction_clamped, self.Reverse and max or min, self.Reverse and min or max)

	if fraction_clamped == 1 then
		self.TimeDrawn = time
		self.Reverse = !self.Reverse
		self.TransitionTime = CurTime()
		self.Transitioning = true
	end

	if left then
		draw.LinearGradient(x, y, w, h, {
			{offset = 0, color = col},
			{offset = offset, color = Color(0, 0, 0, 0)},
			{offset = 1, color = Color(0, 0, 0, 0)}
		}, true)
	end
	if right then
		draw.LinearGradient(x, y, w, h, {
			{offset = 0, color = Color(0, 0, 0, 0)},
			{offset = offset, color = Color(0, 0, 0, 0)},
			{offset = 1, color = col}
		}, true)
	end
	if bottom then
		draw.LinearGradient(x, y, w, h, {
			{offset = 0, color = Color(0, 0, 0, 0)},
			{offset = offset, color = Color(0, 0, 0, 0)},
			{offset = 1, color = col}
		}, false)
	end
	if top then
		draw.LinearGradient(x, y, w, h, {
			{offset = 0, color = col},
			{offset = offset, color = Color(0, 0, 0, 0)},
			{offset = 1, color = Color(0, 0, 0, 0)}
		}, false)
	end
end

function DankUI.Element.InnerGradientBorder(self, w, h, col, top, bottom, left, right)
	local x, y = self:LocalToScreen(0, 0)
	if top then
		draw.LinearGradient(x, y, w, h, {
			{offset = 0, color = Color(0, 0, 0, 0)},
			{offset = 0.8, color = Color(0, 0, 0, 0)},
			{offset = 1, color = col}
		}, false)	
	end
	if bottom then
		draw.LinearGradient(x, y, w, h, {
			{offset = 0, color = col},
			{offset = 0.2, color = Color(0, 0, 0, 0)},
			{offset = 1, color = Color(0, 0, 0, 0)}
		}, false)
	end
	if left then
		draw.LinearGradient(x, y, w, h, {
			{offset = 0, color = Color(0, 0, 0, 0)},
			{offset = 0.95, color = Color(0, 0, 0, 0)},
			{offset = 1, color = col}
		}, true)	
	end
	if right then
		draw.LinearGradient(x, y, w, h, {
			{offset = 0, color = col},
			{offset = 0.05, color = Color(0, 0, 0, 0)},
			{offset = 1, color = Color(0, 0, 0, 0)}
		}, true)
	end
end

function DankUI.Element.OuterGradientBorder(self, w, h, col, top, bottom, left, right)
	local x, y = self:LocalToScreen(0, 0)
	if top then
		draw.LinearGradient(x, y - h, w, h, {
			{offset = 0, color = Color(0, 0, 0, 0)},
			{offset = 0.85, color = Color(0, 0, 0, 0)},
			{offset = 1, color = col}
		}, false)	
	end
	if bottom then
		draw.LinearGradient(x, y + h, w, h, {
			{offset = 0, color = col},
			{offset = 0.15, color = Color(0, 0, 0, 0)},
			{offset = 1, color = Color(0, 0, 0, 0)}
		}, false)
	end
	if right then
		draw.LinearGradient(x + w, y, w, h, {
			{offset = 0, color = col},
			{offset = 0.05, color = Color(0, 0, 0, 0)},
			{offset = 1, color = Color(0, 0, 0, 0)}
		}, true)
	end
	if left then
		draw.LinearGradient(x - w, y, w, h, {
			{offset = 0, color = Color(0,0, 0,0)},
			{offset = 0.95, color = Color(0, 0, 0, 0)},
			{offset = 1, color = col}
		}, true)
	end
end
