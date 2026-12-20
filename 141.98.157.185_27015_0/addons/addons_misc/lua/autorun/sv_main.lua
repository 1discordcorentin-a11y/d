-- oink.industries
-- lua source: addons/addons_misc/lua/autorun/sv_main.lua
if CLIENT then return end
resource.AddSingleFile( "materials/icons/cf_tobacco.png" ) 
resource.AddSingleFile( "materials/icons/cf_paper.png" ) 
resource.AddSingleFile( "materials/icons/cf_engine_upgrade.png" ) 
resource.AddSingleFile( "materials/icons/cf_storage_upgrade.png" )
resource.AddSingleFile( "sound/cigarette_factory/cf_machine_loop.wav" )  
resource.AddSingleFile( "sound/cigarette_factory/cf_machine_eject.wav" )  
resource.AddSingleFile( "sound/cigarette_factory/cf_sell.wav" )  

util.AddNetworkString( "cf_notification" )

resource.AddWorkshop("1514815567")

local function SendNotification(ply, notifytype, duration, text)
	net.Start( "cf_notification" )
		net.WriteInt( notifytype, 16 )
		net.WriteInt( duration, 16 )
		net.WriteString( text ) 
	net.Send( ply )
end

local function InitSpawnVars( ply )
	ply.cfCanPickUp = true
end
hook.Add( "PlayerSpawn", "cf_init_vars", InitSpawnVars )

local function CreateCigBox(amt, ply)
	if(amt<=0) then return end
	local maxCigs = hook.Run("Cloud.CigaretteBoxSize", ply) or cf.maxCigsBox
	while amt>0 do
		local CigBox=ents.Create("cf_delievery_box")
		CigBox:SetPos(ply:GetPos())
		CigBox:SetAngles(ply:GetAngles())
		CigBox:Spawn()
		local stored = math.min(amt, maxCigs)
		CigBox:SetMaxCigs(maxCigs)
		CigBox:SetCigsStored( stored )
		amt = amt - stored
	end
end

local function SpawnDeathBoxes( ply )
	if(!IsValid(ply) or ply.InventoryMove) then return end
	local items, count = Inventory.GetItemsOfType(ply, "cf_delievery_box")
	if(count<=0) then return end
	Inventory.RemoveItemsCache(ply, items)
	CreateCigBox(count, ply)
end
hook.Add( "PlayerDeath", "cf_spawn_death_boxes", SpawnDeathBoxes )

local function load_vans()
	for _, spawn in ipairs( cf.VanSpawns or {} ) do
		local Van = ents.Create("cf_export_van")
		if !IsValid(Van) then continue end

		Van:SetPos(spawn.pos)
		Van:SetAngles(spawn.ang)
		Van:Spawn()

		local phys = Van:GetPhysicsObject()
		if IsValid(phys) then
			phys:EnableMotion( false )
		end
	end
end

concommand.Add( "cf_load", function(ply, command, args)
	if !ply:IsSuperAdmin() then return end
	load_vans()
	SendNotification(ply, 0, 5, cf.CommandText2)
end)

hook.Add( "InitPostEntity", "cf_spawn_vans", function()
	load_vans()
end)

hook.Add( "PostCleanupMap", "cf_spawn_vans_cleanup", function()
	if(!cf.AutoRespawn) then return end
	load_vans()
end)
