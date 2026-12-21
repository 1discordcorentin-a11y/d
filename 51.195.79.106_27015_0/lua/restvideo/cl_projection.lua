-- oink.industries
-- lua source: lua/restvideo/cl_projection.lua
-- Fit a wall-aligned 16:9 rectangle inside the physical lens frustum.
local projection = {}

function projection.Fit(origin, angles, center, normal, horizontalFOV, aspect, farZ)
	local forward, lensRight, lensUp = angles:Forward(), angles:Right(), angles:Up()
	local distance = (center - origin):Dot(forward)
	if distance <= 2 or distance >= farZ or normal:Dot(forward) > -.15 then return end

	local up = Vector(0, 0, 1) - normal * normal.z

	if up:LengthSqr() < .01 then up = lensUp - normal * lensUp:Dot(normal) end
	if up:LengthSqr() < .01 then return end

	up:Normalize()
	local right = up:Cross(normal)
	right:Normalize()
	local tanHorizontal = math.tan(math.rad(horizontalFOV * .5))
	local tanVertical = tanHorizontal / aspect
	local halfHeight = math.huge

	for _, x in ipairs({-1, 1}) do
		for _, y in ipairs({-1, 1}) do
			local offset = right * (aspect * x) + up * y
			local depth = offset:Dot(forward)
			local horizontal = math.abs(offset:Dot(lensRight)) - tanHorizontal * depth
			local vertical = math.abs(offset:Dot(lensUp)) - tanVertical * depth

			if horizontal > 0 then halfHeight = math.min(halfHeight, distance * tanHorizontal / horizontal) end
			if vertical > 0 then halfHeight = math.min(halfHeight, distance * tanVertical / vertical) end
			if depth < 0 then halfHeight = math.min(halfHeight, (distance - 1) / -depth) end
			if depth > 0 then halfHeight = math.min(halfHeight, (farZ - distance) / depth) end
		end
	end

	-- Leave a black margin for filtering and numerical error at the frustum edges.
	halfHeight = halfHeight * .96

	if halfHeight < 1 then return end

	local halfWidth = halfHeight * aspect

	return {
		center = center, normal = normal, right = right, up = up,
		width = halfWidth * 2, height = halfHeight * 2,
		corners = {
			center - right * halfWidth + up * halfHeight,
			center + right * halfWidth + up * halfHeight,
			center + right * halfWidth - up * halfHeight,
			center - right * halfWidth - up * halfHeight,
		},
	}
end

return projection

