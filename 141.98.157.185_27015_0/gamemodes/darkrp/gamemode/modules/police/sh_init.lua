-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/police/sh_init.lua
local plyMeta = FindMetaTable("Player")

/*---------------------------------------------------------------------------
Interface functions
---------------------------------------------------------------------------*/
function plyMeta:isArrested()
    return self:GetNetVar("arrested")
end

nw.Register "arrested"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetLocalPlayer()

function plyMeta:isWanted()
    return self:getDarkRPVar("wanted")
end

function plyMeta:getWantedReason()
    return ""
end

function plyMeta:isCP()
    if not IsValid(self) then return false end
    local Team = self:Team()
    return GAMEMODE.CivilProtection and GAMEMODE.CivilProtection[Team] or false
end

function plyMeta:isPharmacist()
    if not IsValid(self) then return false end
    return TEAM_PHARMACIST and self:Team() == TEAM_PHARMACIST
end

plyMeta.isMayor = fn.Compose{fn.Curry(fn.GetValue, 2)("mayor"), plyMeta.getJobTable}
plyMeta.isChief = fn.Compose{fn.Curry(fn.GetValue, 2)("chief"), plyMeta.getJobTable}


/*---------------------------------------------------------------------------
Hooks
---------------------------------------------------------------------------*/

function DarkRP.canRequestWarrant(target, actor, reason)
    if not reason or string.len(reason) == 0 then return false, DarkRP.getPhrase("vote_specify_reason") end
    if not IsValid(target) then return false, DarkRP.getPhrase("suspect_doesnt_exist") end
    if not IsValid(actor) then return false, DarkRP.getPhrase("actor_doesnt_exist") end
    if not actor:Alive() then return false, DarkRP.getPhrase("must_be_alive_to_do_x", DarkRP.getPhrase("get_a_warrant")) end
	if target.warranted || target:IsDoor() && DarkRP.GroupWarrants[target:DoorGetGroup()] then return false, DarkRP.getPhrase("already_a_warrant") end
    if not actor:isCP() then return false, DarkRP.getPhrase("incorrect_job", DarkRP.getPhrase("get_a_warrant")) end

    local canRequest, message = hook.Run("canRequestWarrant", target, actor, reason)
	if canRequest == false then
		return false, message
	end

    return true
end

function DarkRP.canWanted(target, actor, reason)
    if not reason or string.len(reason) == 0 then return false, DarkRP.getPhrase("vote_specify_reason") end
    if not IsValid(target) then return false, DarkRP.getPhrase("suspect_doesnt_exist") end
    if not IsValid(actor) then return false, DarkRP.getPhrase("actor_doesnt_exist") end
    if not actor:Alive() then return false, DarkRP.getPhrase("must_be_alive_to_do_x", DarkRP.getPhrase("make_someone_wanted")) end
    if not actor:isCP() then return false, DarkRP.getPhrase("incorrect_job", DarkRP.getPhrase("make_someone_wanted")) end
    if target:isWanted() then return false, DarkRP.getPhrase("already_wanted") end
    if target:isCP() then return false, "You can not make other CPs wanted!" end
    if target:isPharmacist() then return false, "You can not make a government pharmacist wanted." end
    if not target:Alive() then return false, DarkRP.getPhrase("suspect_must_be_alive_to_do_x", DarkRP.getPhrase("make_someone_wanted")) end
    if target:isArrested() then return false, DarkRP.getPhrase("suspect_already_arrested") end

    local canWanted, message = hook.Run("canWanted", target, actor, reason)
	if canWanted == false then
		return false, message
	end

    return true
end


function DarkRP.canUnwant(target, actor)
    if not IsValid(target) then return false, DarkRP.getPhrase("suspect_doesnt_exist") end
    if not IsValid(actor) then return false, DarkRP.getPhrase("actor_doesnt_exist") end
    if not actor:Alive() then return false, DarkRP.getPhrase("must_be_alive_to_do_x", DarkRP.getPhrase("remove_wanted_status")) end
    if not actor:isCP() and not actor:IsAdminPlus() then return false, DarkRP.getPhrase("incorrect_job", DarkRP.getPhrase("remove_wanted_status")) end
    if not target:isWanted() then return false, DarkRP.getPhrase("not_wanted") end
    if not target:Alive() then return false, DarkRP.getPhrase("suspect_must_be_alive_to_do_x", DarkRP.getPhrase("remove_wanted_status")) end

    local canUnwant, message = hook.Run("canUnwant", target, actor)
	if canUnwant == false then
		return false, message
	end

    return true
end

function DarkRP.canUnWarrant(target, actor)
    if not IsValid(target) then return false, DarkRP.getPhrase("suspect_doesnt_exist") end
    if not IsValid(actor) then return false, DarkRP.getPhrase("actor_doesnt_exist") end
    if not actor:Alive() then return false, DarkRP.getPhrase("must_be_alive_to_do_x", DarkRP.getPhrase("remove_wanted_status")) end
    if not actor:isCP() then return false, "You must be CP." end
    if not target.warranted then return false, "User does not have an active warrant." end
    if not target:Alive() then return false, DarkRP.getPhrase("suspect_must_be_alive_to_do_x", DarkRP.getPhrase("remove_wanted_status")) end

    local canUnwant, message = hook.Run("canUnwarrant", target, actor)
	if canUnwant == false then
		return false, message
	end

    return true
end
