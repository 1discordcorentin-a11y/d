-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/darkrp/_module.lua
ba.Module 'DarkRP'
	:Author ''
	:SetGM 'DarkRP'
	:Include {
		'commands_sh.lua',

		'sod/sod_sv.lua',
		'sod/sod_sh.lua',

		'logs/loghooks_sh.lua',

		'logs/nlr_sv.lua',
		'logs/nlr_sh.lua',
		'logs/nlr_cl.lua',

		'bans/bans_sh.lua',
		'bans/bans_sv.lua',
		'bans/altban_sv.lua',
		'bans/altban_cl.lua',

		'jail/jail_sh.lua',
		'jail/jail_sv.lua',
	}
