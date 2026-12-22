-- oink.industries
-- lua source: addons/script_jobwhitelist/lua/whitelist/lib_panelhook.lua
local base_table = SH_WHITELIST
local prefix = "SH_WHITELIST."

if (SERVER) then
	util.AddNetworkString(prefix .. "PanelHook")

	function base_table:CallPanelHook(ply, hn, ...)
		net.Start(prefix .. "PanelHook")
			net.WriteString(hn)
			net.WriteTable({...})
		net.Send(ply)
	end
else
	base_table.PanelHooks = base_table.PanelHooks or {}

	function base_table:AddPanelHook(name, pnl, func)
		if (!self.PanelHooks[name]) then
			self.PanelHooks[name] = {}
		end

		self.PanelHooks[name][tostring(pnl)] = {pnl, func}
	end

	function base_table:CallPanelHook(name, ...)
		for pnl, d in pairs (self.PanelHooks[name] or {}) do
			if (!IsValid(d[1])) then
				self.PanelHooks[pnl] = nil
				continue
			end

			d[2](d[1], ...)
		end
	end

	net.Receive(prefix .. "PanelHook", function()
		base_table:CallPanelHook(net.ReadString(), unpack(net.ReadTable()))
	end)
end

-- vk.com/urbanichka
