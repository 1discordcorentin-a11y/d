-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/game.lua

local checkluatype=SF.CheckLuaType
local registerprivilege=SF.Permissions.registerPrivilege






local fireBulletsBurst=SERVER&&SF.BurstObject("bullets","bullets",40,40," bullets fired per second","Number of bullets that can be fired in a short time")
local fireBulletsDPSBurst=SERVER&&SF.BurstObject("bullets_damage","bullet damage",100,100," bullets damage per second","Damage per second bullets can deal")

local maxBulletForce=SERVER&&CreateConVar("sf_bullets_maxforce",100,FCVAR_ARCHIVE,"Maximum amount of force a bullet can have",0)
local maxBulletHull=SERVER&&CreateConVar("sf_bullets_maxhull",10,FCVAR_ARCHIVE,"Maximum hull size a bullet can have",0)





SF.RegisterLibrary("game")

return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local game_library=instance.Libraries.game
local ent_methods,ent_meta,ewrap,eunwrap=instance.Types.Entity.Methods,instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local vec_methods,vec_meta,vwrap,vunwrap=instance.Types.Vector.Methods,instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap

local vunwrap1,vunwrap2,vunwrap3
instance:AddHook("initialize",function()
vunwrap1,vunwrap2,vunwrap3=vec_meta.QuickUnwrap1,vec_meta.QuickUnwrap2,vec_meta.QuickUnwrap3
end)





game_library.getMap=game.GetMap





game_library.getHostname=GetHostName



function game_library.isLan()
return GetConVar("sv_lan"):GetBool()
end





game_library.isSinglePlayer=game.SinglePlayer





game_library.isDedicated=game.IsDedicated





game_library.getMaxPlayers=game.MaxPlayers






game_library.isMounted=IsMounted





game_library.getTimeScale=game.GetTimeScale





game_library.getTickInterval=engine.TickInterval





game_library.getRealTickInterval=engine.AbsoluteFrameTime





game_library.getTickCount=engine.TickCount





game_library.getIPAddress=game.GetIPAddress




function game_library.modelExists(path)
checkluatype(path,TYPE_STRING)
path=SF.NormalizePath(path)
if string.find(path,"models/",1,true)~=1 then return false end
 return file.Exists(path,"GAME")
end






game_library.getAmmoID=game.GetAmmoID






game_library.getAmmoName=game.GetAmmoName






game_library.getAmmoData=game.GetAmmoData






game_library.getAmmoMax=game.GetAmmoMax



function game_library.getWorld()
return ewrap(game.GetWorld())
end



function game_library.getPlayerModels()
local ret={}
for k,v in pairs(player_manager.AllValidModels())do
 ret[k]=v
 end
 return ret
end




function game_library.getWindSpeed(pos)
if pos~=nil then pos=vunwrap1(pos)end
 return vwrap(game.GetWindSpeed(pos))
end






game_library.steamIDFrom64=util.SteamIDFrom64






game_library.steamIDTo64=util.SteamIDTo64





game_library.getActiveGamemode=engine.ActiveGamemode






























































































do






 game_library.hasFocus=system.HasFocus





 function game_library.getSunInfo()
local info=util.GetSunInfo()
if info then return vwrap(info.direction),info.obstruction end
 end





 function game_library.isSkyboxVisibleFromPoint(position)
return util.IsSkyboxVisibleFromPoint(vunwrap1(position))
end







 game_library.serverFrameTime=engine.ServerFrameTime






 game_library.realFrameTime=RealFrameTime







 game_library.isTimingOut=GetTimeoutInfo






 game_library.isRecordingDemo=engine.IsRecordingDemo






 game_library.isPauseMenuVisible=gui.IsGameUIVisible

end






game_library.physicsFrameTime=physenv.GetLastSimulationTime

end
