-- oink.industries
-- lua source: lua/autorun/geteyetrace.lua
local trace = {}
FindMetaTable("Player").GetEyeTrace = function(self)
	if self.LastPlayerTrace ~= CurTime() then
		prof("GetEyeTrace")

		self.LastPlayerTrace = CurTime()

		trace.start = self:EyePos()
		local endpos = self:GetAimVector()
		endpos:Mul(4096 * 2)
		endpos:Add(trace.start)
		trace.endpos = endpos
		trace.filter = self
		self.PlayerTrace = util.TraceLine(trace)

		prof()
	end

	return self.PlayerTrace
end

FindMetaTable("Player").GetEyeTraceNoCursor = FindMetaTable("Player").GetEyeTrace

function util.GetPlayerTrace(ply, dir)
	dir = dir or ply:GetAimVector()

	local trace = {}

	trace.start = ply:EyePos()
	trace.endpos = trace.start + (dir * (4096 * 2))
	trace.filter = ply

	return trace
end
