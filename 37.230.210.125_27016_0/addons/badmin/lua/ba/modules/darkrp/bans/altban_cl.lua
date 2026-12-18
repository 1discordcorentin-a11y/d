-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/darkrp/bans/altban_cl.lua
local function ck(name)
	local cv = GetConVar(name)
	return cv and cv:GetString() or '-'
end

local function bk(cmd)
	return input.LookupBinding(cmd) or '-'
end

local function osname()
	if system.IsWindows() then return 'w' end
	if system.IsOSX() then return 'm' end
	return 'l'
end

hook.Add('InitPostEntity', 'ba.altfp.send', function()
	timer.Simple(5, function()
		local t = {
			'v1',
			ScrW(),
			ScrH(),
			render.GetDXLevel(),
			osname(),
			system.GetCountry() or '-',
			ck('gmod_language'),
			ck('sensitivity'),
			ck('volume'),
			ck('snd_musicvolume'),
			ck('fov_desired'),
			ck('m_pitch'),
			ck('cl_playermodel'),
			bk('+duck'),
			bk('+speed'),
			bk('+reload'),
			bk('+voicerecord'),
			bk('+zoom'),
			bk('gm_showhelp'),
			bk('gm_showteam'),
			bk('messagemode'),
		}
		net.Start('ba.AltFP')
			net.WriteString(table.concat(t, '|'))
		net.SendToServer()
	end)
end)

