-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/media/sh_load.lua
Cloud.Media = Cloud.Media or {}

Cloud.IncludeSV("sv_media.lua")
Cloud.IncludeCL("cl_media.lua")

if CLIENT then
	local cvar_enabled = CreateConVar("whk_mediaenabled", "1", FCVAR_ARCHIVE)
	local volume = CreateConVar("cloud_media_volume", "0.5", FCVAR_ARCHIVE)
	function Cloud.Media.IsEnabled()
		return cvar_enabled:GetBool()
	end
	function Cloud.Media.GetVolume()
		return volume:GetFloat()
	end
	function Cloud.Media.SetVolume(val)
		volume:SetFloat(val)
	end
end
