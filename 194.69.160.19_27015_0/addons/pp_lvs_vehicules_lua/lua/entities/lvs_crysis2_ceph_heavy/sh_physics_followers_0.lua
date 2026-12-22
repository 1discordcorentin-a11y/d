-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_crysis2_ceph_heavy/sh_physics_followers.lua
-- Общий фильтр LVS. Результат переиспользуется, а не собирается на каждый trace.
-- Клиентский поиск общий для всех машин, использующих этот модуль.
local EMPTY = {}

local function ClientFollowers( owner, now )
	LVS = LVS or {}
	local index = LVS.PhysicsFollowerClientIndex
	if not index then
		index = { NextScan = 0, Owners = {} }
		LVS.PhysicsFollowerClientIndex = index
	end

	if now >= index.NextScan then
		index.NextScan = now + 1
		local owners = {}
		for _, ent in ipairs( ents.FindByClass( "phys_bone_follower" ) ) do
			if IsValid( ent ) then
				local base = ent:GetOwner()
				if IsValid( base ) then
					local list = owners[ base ]
					if not list then list = {}; owners[ base ] = list end
					list[ #list + 1 ] = ent
				end
			end
		end
		index.Owners = owners
	end

	return index.Owners[ owner ] or EMPTY
end

function ENT:GetCrosshairFilterEnts()
	local native = baseclass.Get( "lvs_base" ).GetCrosshairFilterEnts( self )
	local now = CurTime()
	local followers = self._PhysicsFollowers or EMPTY
	if CLIENT then
		followers = self.PhysicsFollowersEnabled and ClientFollowers( self, now ) or EMPTY
	end

	local cached = self._PhysicsFollowerTraceCache
	if cached and cached.Native == native and cached.Followers == followers
		and cached.NativeCount == #( native or EMPTY ) and cached.FollowerCount == #followers
		and now < cached.Expires then return cached.Result end

	local result, seen = {}, {}
	for _, list in ipairs( { native or EMPTY, followers } ) do
		for _, ent in pairs( list ) do
			if IsValid( ent ) and not seen[ ent ] then
				seen[ ent ] = true
				result[ #result + 1 ] = ent
			end
		end
	end
	self._PhysicsFollowerTraceCache = {
		Native = native, Followers = followers, Result = result, Expires = now + 0.25,
		NativeCount = #( native or EMPTY ), FollowerCount = #followers,
	}
	return result
end

