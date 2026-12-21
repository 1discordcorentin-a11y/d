-- oink.industries
-- lua source: lua/starfall/libs_sh/squad_menu.lua




SF.RegisterLibrary("squad")

return function(instance)

local CheckType=instance.CheckType
local player_methods=instance.Types.Player.Methods
local ply_meta,punwrap=instance.Types.Player,instance.Types.Player.Unwrap

local function GetPlayer(this)
local ent=punwrap(this)

if ent:IsValid()then
 return ent
 end

 SF.Throw("Player is not valid.",3)
end




function player_methods:isSquadMember()
CheckType(self,ply_meta)

local ply=GetPlayer(self)
return ply:GetSquadID()~=-1
end




function player_methods:getSquadID()
CheckType(self,ply_meta)

local ply=GetPlayer(self)
return ply:GetSquadID()
end














































































































end
