-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/zmlab/cl/zmlab_highlight.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

if (not CLIENT) then return end
local zmlab_Halotable = {}
local trace
local traceEnt
local lastTrace

hook.Add("PreDrawHalos", "a_zmlab_AddHalos", function()
	if zmlab.config.Meth.Consumable then
		if (CurTime() > (lastTrace or 1)) then
			zmlab_Halotable = {}
			lastTrace = CurTime() + 0.3
			trace = LocalPlayer():GetEyeTrace()
			traceEnt = trace.Entity
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d0e679eb416257b201fd5716db621a352e314e9d80199ccad980b86e54397c6

			-- Adds Halo
			if (IsValid(traceEnt) and traceEnt:GetClass() == "zmlab_meth_baggy") then
				table.insert(zmlab_Halotable, traceEnt)
			end
		end

		halo.Add(zmlab_Halotable, zmlab.default_colors["white01"], 3, 3, 2, true, true)
	end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d0e679eb416257b201fd5716db621a352e314e9d80199ccad980b86e54397c6

