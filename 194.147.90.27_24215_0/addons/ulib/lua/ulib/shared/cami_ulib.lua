-- oink.industries
-- lua source: addons/ulib/lua/ulib/shared/cami_ulib.lua













CAMI.ULX_TOKEN="ULX"

local function playerHasAccess(actorPly,priv,callback,targetPly,extra)
local priv=priv:lower()
local result=ULib.ucl.query(actorPly,priv,true)




callback(!!result)
return true
end
hook.Add("CAMI.PlayerHasAccess","ULXCamiPlayerHasAccess",playerHasAccess)

local function steamIDHasAccess(steamid,priv,callback,targetPly,extra)
local priv=priv:lower()
steamid=steamid:upper()

if!ULib.isValidSteamID(steamid)then return end

 local connectedPly=ULib.getPlyByID(steamid)
if connectedPly then return playerHasAccess(connectedPly,priv,callback,targetPly,extra)end


end
hook.Add("CAMI.SteamIDHasAccess","ULXCamiSteamidHasAccess",steamIDHasAccess)



do return end
