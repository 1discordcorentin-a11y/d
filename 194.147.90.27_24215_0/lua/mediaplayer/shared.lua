-- oink.industries
-- lua source: lua/mediaplayer/shared.lua
















MediaPlayer=MediaPlayer||{}
MP=MediaPlayer

include "utils.lua"
include "sh_cvars.lua"
include "i18n/sh_i18n.lua"







MediaPlayer.config={}






function MediaPlayer.SetConfig(config)
table.Merge(MediaPlayer.config,config)
end







function MediaPlayer.GetConfigValue(key)
local value=MediaPlayerUtils.TableLookup(MediaPlayer.config,key)

if value==nil then
 ErrorNoHalt("WARNING: MediaPlayer config value not found for key `".. tostring(key).. "`\n")
end

 return value
end



do
 include "config/client.lua"
end






include "sh_events.lua"
include "sh_mediaplayer.lua"
include "sh_services.lua"
include "sh_history.lua"
include "sh_metadata.lua"
include "sh_cami.lua"

hook.Add("Initialize","InitMediaPlayer",function()
hook.Run("InitMediaPlayer",MediaPlayer)
end)
