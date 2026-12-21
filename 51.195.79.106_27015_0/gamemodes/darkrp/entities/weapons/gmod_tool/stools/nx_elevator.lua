-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_tool/stools/nx_elevator.lua
TOOL.Category = "RP"
TOOL.Name = "#tool.nx_elevator.name"
TOOL.Command = nil

TOOL.ClientConVar[ "material" ] = "models/grinchfox/construction/elevator_chamber"
TOOL.ClientConVar[ "model" ] = "models/grinchfox/construction/elevator.mdl"

TOOL.Information = {
	{ name = "1_left", stage = 0, icon = "gui/lmb.png" },
	{ name = "2_left", stage = 1, icon = "gui/lmb.png" },
	{ name = "2_right", stage = 1, icon = "gui/rmb.png" },
	{ name = "2_reload", stage = 1, icon = "gui/r.png" }
}

function TOOL:GetCurrentModelDT()
	return list.GetForEdit("ElevatorModels")[self:GetClientInfo("model")]
end

list.Add( "ElevatorMaterials", "models/grinchfox/construction/elevator_chamber" )
list.Add( "ElevatorMaterials", "models/grinchfox/construction/elevator_chamber2" )
list.Add( "ElevatorMaterials", "models/grinchfox/construction/elevator_chamber3" )
list.Add( "ElevatorMaterials", "models/grinchfox/construction/elevator_chamber4" )
list.Add( "ElevatorMaterials", "models/grinchfox/construction/elevator_chamber5" )
list.Add( "ElevatorMaterials", "models/grinchfox/construction/elevator_chamber6" )

local face_scale = 0.1

list.Set( "ElevatorModels", "models/grinchfox/construction/elevator.mdl",{
	model = "models/grinchfox/construction/elevator.mdl",
	chamber_model = "models/grinchfox/construction/elevator_chamber.mdl",
	chamber_floor_model = "models/grinchfox/construction/elevator_chamber_floor.mdl",
	chamber_top_model = "models/grinchfox/construction/elevator_chamber_top.mdl",
	chamber_base_model = "models/grinchfox/construction/elevator_chamber_base.mdl",
	level_min = Vector(-60,-60,0),
	level_max = Vector(60,60,120),
	level_door_min = Vector(-24,60,0),
	level_door_max = Vector(24,48,96),
	level_height = 120,
	check_box = {Vector(-48, -48, 4), Vector(48, 48, 100)},
	search_min = Vector(-48,-48,0),
	search_max = Vector(48,48,112),
	loddist_min = 256,
	loddist_max = 512,
	doors = {
		{
			model = "models/grinchfox/construction/elevator_door_l.mdl",
			dir = Vector(22.5,0,0)
		},{
			model = "models/grinchfox/construction/elevator_door_r.mdl",
			dir = Vector(-22.5,0,0)
		}
	},
	global_light = {
		pos = Vector(0,12,96),
		r = 255,
		g = 240,
		b = 220,
		size = 256,
		brightness = 3,
	},
	local_lights = {
		{
			type =  MATERIAL_LIGHT_POINT,
			pos = pos_light,
			local_pos = Vector(16,12,96),
			color = Vector(0.5,0.45,0.4)*0.5
		},{
			type =  MATERIAL_LIGHT_POINT,
			pos = pos_light,
			local_pos = Vector(-16,12,96),
			color = Vector(0.5,0.45,0.4)*0.5
		}
	},
	floor_button_pos = Vector(-31,60,46.5),
	floorgui = {
		pos_face = Vector(0,60.2,0),
		ang_face = Angle(0,180,90),
		face_scale = face_scale,
		num_y = -102.5/face_scale,
		num_x = 0,
		stripes_y = -102.5/face_scale,
		stripes_x = -6/face_scale,
		stripes_w = 4/face_scale,
		stripes_h = 3.3/face_scale,
		btn_x = 30/face_scale,
		btn_up_y = -50/face_scale,
		btn_dn_y = -45/face_scale,
		btn_s = 2/face_scale,
		col_numbers = Color(255,128,0,200),
		col_button = Color(255,192,42,255),
		col_button_off = Color(200,200,200,128),
		col_level = Color(0,0,0,200),
		mat_button = Material"sprites/circleup",
		mat_stripes = Material"sprites/upstripes",
		lvl_x = -60,
		lvl_y = -96,
	},
	elevatorgui = {
		pos_display = Vector(-39.4,13.627,77),
		ang_display = Angle(0,90,90),
	}
})
list.Set( "ElevatorModels", "models/grinchfox/construction/heavy_elevator.mdl",{
	model = "models/grinchfox/construction/heavy_elevator.mdl",
	chamber_model = "models/grinchfox/construction/heavy_elevator_chamber.mdl",
	chamber_floor_model = "models/grinchfox/construction/heavy_elevator_chamber_floor.mdl",
	chamber_top_model = "models/grinchfox/construction/heavy_elevator_chamber_top.mdl",
	chamber_base_model = "models/grinchfox/construction/heavy_elevator_chamber_base.mdl",
	level_min = Vector(-192,-192,0),
	level_max = Vector(192,192,384),
	level_door_min = Vector(-132,192,0),
	level_door_max = Vector(132,180,156),
	level_height = 384,
	check_box = {Vector(-170, -170, 4), Vector(170, 170, 192)},
	search_min = Vector(-170,-170,-8),
	search_max = Vector(170,170,192),
	loddist_min = 512,
	loddist_max = 1024,
	doors = {
		{
			model = "models/grinchfox/construction/heavy_elevator_door.mdl",
			dir = Vector(0,0,155)
		}
	},
	global_light = {
		pos = Vector(0,12,160),
		r = 255,
		g = 240,
		b = 220,
		size = 256,
		brightness = 5,
	},
	local_lights = {
		{
			type =  MATERIAL_LIGHT_POINT,
			pos = pos_light,
			local_pos = Vector(64,12,128),
			color = Vector(0.5,0.45,0.4)*0.5
		},{
			type =  MATERIAL_LIGHT_POINT,
			pos = pos_light,
			local_pos = Vector(-64,12,128),
			color = Vector(0.5,0.45,0.4)*0.5
		}
	},
	floor_button_pos = Vector(-145,192,46.5),
	floorgui = {
		pos_face = Vector(0,192.2,0),
		ang_face = Angle(0,180,90),
		face_scale = face_scale,
		num_y = -166/face_scale,
		num_x = 0,
		stripes_y = -166/face_scale,
		stripes_x = -6/face_scale,
		stripes_w = 4/face_scale,
		stripes_h = 3.3/face_scale,
		btn_x = 144/face_scale,
		btn_up_y = -50/face_scale,
		btn_dn_y = -45/face_scale,
		btn_s = 2/face_scale,
		col_numbers = Color(255,128,0,200),
		col_button = Color(255,192,42,255),
		col_button_off = Color(200,200,200,128),
		col_level = Color(0,0,0,200),
		mat_button = Material"sprites/circleup",
		mat_stripes = Material"sprites/upstripes",
		lvl_x = -180,
		lvl_y = -96,
	},
	elevatorgui = {
		pos_display = Vector(-146.33,-7.499,79.825),
		ang_display = Angle(0,90,90),
	}
})

local tools_whitelist = {
	nx_elevator = true,
	remover = true,
	adv_duplicator = true,
	adv_duplicator2 = true
}
local ents_blacklist = {
	nx_elevator = true,
	nx_elevator_chamber = true,
	nx_elevator_floor = true,
	nx_elevator_door = true
}
hook.Add("CanTool","ElevatorRestrictions",function(ply, tr, tool)
	if tr.Entity:IsValid() and ents_blacklist[ tr.Entity:GetClass() ] and not tools_whitelist[ tool ] then
		return false
	end
end)

local cv_limited
--if SERVER then
	cv_limited = CreateConVar("sbox_elevator_limited",1, FCVAR_REPLICATED )
--[[else
	cv_limited = GetConVar("sbox_elevator_limited")
end]]

local snap_angle = 90
local angle_offset = 90


function TOOL:GetSpawnAngles()
	local ply = self:GetOwner()
	local ang = ply:EyeAngles()
	ang.pith = 0
	ang.roll = 0
	ang.yaw = math.floor(ang.yaw/snap_angle+0.5)*snap_angle + angle_offset
	return ang
end

function TOOL:GetSpawnPos( tr )
	return tr.HitPos + Vector(0,0,1)
end

local trres = {}
local tr = {output = trres}
local tr2 = {output = trres}
function TOOL:CanLevelBeThere( pos, silent )
	local dt = self:GetCurrentModelDT()
	if not dt then return false end
	if not cv_limited:GetBool() then return true end
	local pl = self:GetOwner()
	local plpos = pl:GetPos()
	if not (plpos.z > pos.z - dt.level_height and plpos.z < pos.z + dt.level_height and pos:Distance( plpos ) < 400) then
		if not silent then self:GetOwner():LimitHit("elevator_near_level") end
		return false
	end

	tr.start = pl:EyePos()
	tr.endpos = pos+Vector(0,0,60)
	tr.filter = pl
	util.TraceLine( tr )

	if trres.Fraction < 1 then
		if not silent then self:GetOwner():LimitHit("elevator_cant_see") end
		return false
	end

	tr2.start = pos
	tr2.endpos = pos
	tr2.mins = dt.check_box[1]
	tr2.maxs = dt.check_box[2]
	util.TraceHull( tr2 )
	if trres.Hit then
		if not silent then self:GetOwner():LimitHit("elevator_blocked") end
		return false
	end
	--[[
	local props = ents.FindInBox( pos + elevator_check_min, pos + elevator_check_max )
	for k,v in pairs(props) do
		if v.elevator or v.GetElevator then continue end
		if v:IsSolid() then
			if not silent then self:GetOwner():LimitHit("elevator_blocked") end
			return false
		end
	end]]
	return true
end

if SERVER then
	include("nx_elevator/nx_elevator_sv.lua")
	AddCSLuaFile("nx_elevator/nx_elevator_cl.lua")
else -- CLIENT
	include("nx_elevator/nx_elevator_cl.lua")
end

