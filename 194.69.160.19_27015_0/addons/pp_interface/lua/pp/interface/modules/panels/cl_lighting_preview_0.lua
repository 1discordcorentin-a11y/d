-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_lighting_preview.lua
local UI=PP.UI

local function frameModel(panel,ent,kind)
    local angles={ [1]=Angle(0,45,0),[2]=Angle(0,100,0),[3]=Angle(0,100,0),
        [4]=Angle(0,0,0),[5]=Angle(0,180,0),[6]=Angle(0,45,0) }
    local fovs={[1]=10,[2]=13,[3]=13,[4]=16,[5]=15,[6]=10}
    ent:SetAngles(angles[kind] or angle_zero)
    local low,high=ent:GetRenderBounds()
    local size=math.max(1,(-low+high):Length())*((kind==1 or kind==6) and 1 or 2)
    panel:SetFOV(fovs[kind] or 20) panel:SetCamPos(Vector(size,size,size))
    panel:SetLookAt((low+high)/2+(kind==5 and Vector(0,0,-2) or vector_origin))
end

local function tint(material,color)
    if material and color then material:SetVector("$color2",Vector(color.r/255,color.g/255,color.b/255)) end
end

function UI.LightingDevicePreview(parent,spec)
    local model=UI.Create("DModelPanel",parent)
    model:SetModel(spec.model) model:SetMouseInputEnabled(false)
    model.Color,model.LastColor=color_white,color_white
    model.RotY,model.RotZ=-1,-1
    for _,key in ipairs({"ScrollPattern","ScrollSpeed_U","ScrollSpeed_V","ScrollAngle","RotationOffset"}) do
        model[key]=-1 model["Last"..key]=-1
    end
    for _,key in ipairs({"ScaleGoal","ScaleTime"}) do model[key]=0 model["Last"..key]=0 end
    local kind=spec.kind
    local function read(id) if spec.read then return spec.read(id) end end
    local function applyMaterial(p)
        local ent=p:GetEntity()
        if IsValid(ent) and spec.materialName then ent:SetSubMaterial((kind==2 or kind==3) and 0 or 1,spec.materialName) end
    end
    applyMaterial(model)
    model.LayoutEntity=function(p,ent)
        ent=ent or p:GetEntity() if not IsValid(ent) then return end
        if kind==1 or kind==6 then
            p.RotY,p.RotZ=read(2) or p.RotY,read(3) or p.RotZ
            local y,z=ent:LookupBone("rot_y_jnt"),ent:LookupBone("rot_z_jnt")
            if y then ent:ManipulateBoneAngles(y,Angle(p.RotY,0,0)) end
            if z then ent:ManipulateBoneAngles(z,Angle(0,p.RotZ,0)) end
            p.Color=read(1) or p.Color
        end
        if p.Color~=p.LastColor then p.LastColor=p.Color tint(spec.material,p.Color) end
        if (kind==2 or kind==3) and spec.material then
            if p.ScrollPattern>0 and p.ScrollPattern~=p.LastScrollPattern then
                p.LastScrollPattern=p.ScrollPattern
                local pattern=spec.patterns and spec.patterns[p.ScrollPattern]
                if pattern then spec.material:SetTexture("$basetexture",pattern.mat) end
            end
            for _,field in ipairs({
                {"ScrollSpeed_U","$move_U",.1},{"ScrollSpeed_V","$move_V",.1},{"ScrollAngle","$rot_rate",1},
                {"ScaleGoal","$scale_goal",.1},{"ScaleTime","$scale_time",.1},{"RotationOffset","$rot_offset",1},
            }) do
                if p[field[1]]~=p["Last"..field[1]] then
                    p["Last"..field[1]]=p[field[1]]
                    spec.material:SetFloat(field[2],p[field[1]]*field[3])
                end
            end
        end
        frameModel(p,ent,kind)
    end
    local beam,laser
    if kind==1 and spec.beams and spec.beams[1] then
        beam=UI.Create("DModelPanel",parent) beam:SetModel(spec.beams[1].model) beam:SetMouseInputEnabled(false)
        beam.Color,beam.LastColor=color_white,color_white
        beam.BeamType,beam.LastBeamType,beam.BeamAnim,beam.BeamScale=1,1,0,0
        beam.LayoutEntity=function(p,ent)
            ent=ent or p:GetEntity() if not IsValid(ent) then return end
            p.Color=read(1) or p.Color
            p.BeamAnim,p.BeamScale,p.BeamType=read(5) or p.BeamAnim,read(6) or p.BeamScale,read(4) or p.BeamType
            if p.LastBeamType~=p.BeamType and spec.beams[p.BeamType] then
                p.LastBeamType=p.BeamType p:SetModel(spec.beams[p.BeamType].model) ent=p:GetEntity()
                if not IsValid(ent) then return end
            end
            ent:SetPoseParameter("zld_beamanim",p.BeamAnim*.1)
            ent:SetModelScale(p.BeamScale*.1)
            if p.Color~=p.LastColor then p.LastColor=p.Color p:SetColor(p.Color) end
            ent:SetAngles(Angle(0,90,0))
            p:SetFOV(50) p:SetCamPos(Vector(0,100,25)) p:SetLookAt(Vector(0,0,-50))
        end
    elseif kind==6 then
        laser=UI.Canvas(parent) laser:SetMouseInputEnabled(false)
        laser.Laser_Texture,laser.Laser_Type,laser.Laser_Anim,laser.Laser_Count,laser.Laser_Rot,laser.Laser_Width=1,1,0,6,1,1
        laser.Paint=function(p,w,h)
            p.Laser_Anim=read(18) or p.Laser_Anim
            local count=math.max(1,math.floor(p.Laser_Count or 6))
            local spread=180*(p.Laser_Anim/10) local scale=math.min(w,h)/230
            draw.NoTexture() surface.SetDrawColor(model.Color)
            for i=0,count do
                local angle=-spread/2+i*spread/count local radians=math.rad(angle)
                surface.DrawTexturedRectRotated(w/2-50*scale*math.sin(radians),
                    h-10*scale-50*scale*math.cos(radians),2*p.Laser_Width*scale,100*scale,angle)
            end
        end
    end
    parent.PerformLayout=function(_,w,h)
        model:SetPos(0,0) model:SetSize(w,h)
        if IsValid(beam) then beam:SetPos(0,0) beam:SetSize(w,h) end
        if IsValid(laser) then laser:SetPos(0,0) laser:SetSize(w,h) end
    end
    parent:InvalidateLayout(true)
    return model,beam,laser
end

function UI.LightingCreatePreviewMaterial(name,blockid,white)
	local params = {}

	if blockid == 1 then
		params = {
			["$basetexture"] = "zerochain/props_lumina/stagelight01/zld_stagelight01_lamp",
			["$color2"] = Vector(white.r/255,white.g/255,white.b/255),
			["$surfaceprop"] = "metal",
			["$model"] = 1,
		}
	elseif blockid == 2 or blockid == 3 then

		params = {
			["$basetexture"] = "zerochain/zluminad/patterns/zld_pattern_default",
			["$color2"] = Vector(white.r/255,white.g/255,white.b/255),
			["$surfaceprop"] = "metal",
			["$model"] = 1,

			["$move_U"] = 0,
			["$move_V"] = 0,
			["$rot_rate"] = 0,
			["$scale_goal"] = 0,
			["$scale_time"] = 1,
			["$rot_offset"] = 0,

			["$translate"] = "[0 0]",
			["$def_scale"] = "[1 1]",
			["$angle"] = 0,
			["$center"] = "[.5 .5]",

			Proxies = {
				MultiLinearRamp = {
					u_speed = "$move_U",
					v_speed = "$move_V",
					rot_speed = "$rot_rate",
					scale_goal = "$scale_goal",
					scale_time = "$scale_time",

					result_tran = "$translate",
					result_rot = "$angle",
					result_scale = "$def_scale"
				},

				Add = {
					srcVar1 = "$angle",
					srcVar2 = "$rot_offset",
					resultVar = "$angle"
				},

				TextureTransform = {
					centervar = "$center",
					scalevar = "$def_scale",
					rotatevar = "$angle",
					translatevar = "$translate",
					resultvar = "$basetexturetransform"
				}
			}
		}
	end

	return CreateMaterial(name,"MonitorScreen",params)
end

function UI.LightingResetPreviewMaterial(material,blockid,pattern,white)
	if material == nil then return end

	if blockid == 1 then
		material:SetVector("$color2", Vector(white.r/255,white.g/255,white.b/255))
	elseif blockid == 2 or blockid == 3 then
		material:SetVector("$color2", Vector(white.r/255,white.g/255,white.b/255))
		material:SetTexture("$basetexture", pattern)
		material:SetFloat("$move_U", 0)
		material:SetFloat("$move_V", 0)
		material:SetFloat("$rot_rate", 0)
		material:SetFloat("$scale_goal", 1)
		material:SetFloat("$scale_time", 1)
		material:SetFloat("$rot_offset", 0)
	end
end

