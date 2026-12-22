-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/intercom/config/sh_aconfig.lua
local defaults = RDV.INTERCOM.CFG
PPIntercom.Options = {
	INT_soundEnabled = true,
	INT_soundEnd = defaults.Sound.End,
	INT_soundStart = defaults.Sound.Start,
	INT_entModel = defaults.Model,
	INT_entOverhead = defaults.Overhead.Accent,
	INT_commsSupport = false,
}
PPGM.Library.RegisterOptions("intercom", PPIntercom.Options)

