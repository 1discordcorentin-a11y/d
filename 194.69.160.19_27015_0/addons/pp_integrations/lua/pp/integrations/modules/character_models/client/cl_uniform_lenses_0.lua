-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/character_models/client/cl_uniform_lenses.lua
-- Positions et longueurs des surfaces de verre des modèles montés.
-- Les triangles viennent des fichiers du pack. Aucun modèle additionnel n'est envoyé.
local rigs={
	["models/pp/fim/k9/fim_k9_germanshepherd.mdl"] = {crc = 1924376676, dog = true,
		[2] = {
			vtx = 2785, first = 0, vvd = 390000, verts = 186, indices = 711,
			bone = "Bip01 Head", pose = 6808,
			span = 216, split = 84, gap = 30939,
		},
		[3] = {
			vtx = 3060, first = 0, vvd = 573600, verts = 28, indices = 60,
			bone = "Bip01 Head", pose = 6808,
		},
	},
	["models/pp/fim/k9/fim_k9_greatdane.mdl"] = {crc = -572896195, dog = true,
		[2] = {
			vtx = 2785, first = 0, vvd = 197520, verts = 81, indices = 345,
			bone = "Bip01 Head", pose = 6808,
			span = 97, split = 41, gap = 29486,
		},
		[3] = {
			vtx = 3060, first = 0, vvd = 297408, verts = 31, indices = 60,
			bone = "Bip01 Head", pose = 6808,
			span = 31, split = 26, gap = 30632,
		},
	},
    ["models/pp/fim/female/fim_operator_female.mdl"]={crc=1761530633,



        [10]={vtx=8422,first=0,vvd=2303296,verts=76,indices=192,bone="ValveBiped.Bip01_Head1",pose=3352},
        [12]={vtx=8722,first=0,vvd=2738752,verts=285,indices=1068,bone="ValveBiped.Bip01_Head1",pose=3352},
        [11]={vtx=8597,first=0,vvd=2580880,verts=76,indices=192,bone="ValveBiped.Bip01_Head1",pose=3352},
        [1]={vtx=8922,first=0,vvd=11780080,verts=34,indices=96,bone="FIM.Mask.PilotVisibility",pose=12640},
        [2]={vtx=8947,first=0,vvd=11781712,verts=833,indices=3795,bone="FIM.Mask.PilotVisibility",pose=12640},
        [3]={vtx=9022,first=0,vvd=2945536,verts=40,indices=78,bone="FIM.Mask.PilotVisibility",pose=12640},
        [4]={vtx=9122,first=42,vvd=12067168,verts=103,indices=462,bone="FIM.NRBC.Visibility",pose=12856},
        [6]={vtx=9247,first=0,vvd=3116848,verts=116,indices=351,bone="FIM.BallisticMask.Visibility",pose=13504},
        [7]={vtx=9372,first=229,vvd=12252976,verts=694,indices=2490,bone="FIM.Mask.PilotVisibility",pose=12640},
    },
    ["models/pp/fim/male/fim_operator.mdl"]={crc=1649750426,



        [10]={vtx=7756,first=0,vvd=1555456,verts=76,indices=192,bone="ValveBiped.Bip01_Head1",pose=3352},
        [12]={vtx=7981,first=0,vvd=1996480,verts=285,indices=1068,bone="ValveBiped.Bip01_Head1",pose=3352},
        [11]={vtx=7881,first=76,vvd=7306384,verts=76,indices=192,bone="ValveBiped.Bip01_Head1",pose=3352},
        [1]={vtx=8181,first=0,vvd=7722256,verts=34,indices=96,bone="FIM.Mask.PilotVisibility",pose=12640},
        [2]={vtx=8206,first=0,vvd=7723888,verts=1081,indices=5271,bone="FIM.Mask.PilotVisibility",pose=12640},
        [3]={vtx=8281,first=0,vvd=2188240,verts=40,indices=78,bone="FIM.Mask.PilotVisibility",pose=12640},
        [4]={vtx=8381,first=42,vvd=7973872,verts=103,indices=462,bone="FIM.NRBC.Visibility",pose=12856},
        [6]={vtx=8506,first=0,vvd=2359936,verts=116,indices=351,bone="FIM.BallisticMask.Visibility",pose=13504},
        [7]={vtx=8631,first=229,vvd=8159680,verts=694,indices=2490,bone="FIM.Mask.PilotVisibility",pose=12640},
    },
}
-- Lecture bornée des seuls sommets de verre, une fois par variante. Les deux
-- contrôles de version empêchent d'interpréter un fichier d'une autre compilation.
local function readGeometry(base,meta,mdl,vvd,vtx)
    mdl:Seek(8) vvd:Seek(8) vtx:Seek(16)
    if mdl:ReadLong()~=base.crc or vvd:ReadLong()~=base.crc or vtx:ReadLong()~=base.crc then return end
    vtx:Seek(meta.vtx)
    local count,indices
    count,indices=vtx:ReadLong(),meta.vtx+vtx:ReadLong()
    local size,faces=vtx:ReadLong(),meta.vtx+vtx:ReadLong()
    if count~=meta.verts or size~=meta.indices or vtx:ReadLong()~=1 or faces<0 or indices<0
        or faces+size*2>vtx:Size() or indices+count*9>vtx:Size() or meta.vvd+count*48>vvd:Size() then return end
    local matrix=Matrix()
    mdl:Seek(meta.pose)
    for i=1,3 do for j=1,4 do matrix:SetField(i,j,mdl:ReadFloat()) end end
    local verts,triangles={},{}
    for n=0,count-1 do
        vtx:Seek(indices+n*9+4)
        local original=vtx:ReadUShort()-meta.first
		if original < 0 or original >= (meta.span or count) then return end
		-- Sur les deux K9, les LOD partagent certains sommets. La table de correction
		-- du VVD sépare le verre en deux blocs dans ces seules variantes.
		if meta.split and original >= meta.split then original = original + meta.gap end
		local offset = meta.vvd + original * 48
		if offset + 48 > vvd:Size() then return end
		vvd:Seek(offset + 16)
        local x,y,z=vvd:ReadFloat(),vvd:ReadFloat(),vvd:ReadFloat()
        local normal=Vector(vvd:ReadFloat(),vvd:ReadFloat(),vvd:ReadFloat())
        verts[n]={pos=Vector(x,y,z),normal=normal}
    end
    vtx:Seek(faces)
    for n=1,size do
        local v=verts[vtx:ReadUShort()]
        if not v then return end
        triangles[n]=v
    end
    return triangles,matrix
end

local function loadGeometry(model,slot)
    local base=rigs[model]
    local meta=base[slot]
    local path=model:sub(1,-5)
    local mdl=file.Open(model,"rb","GAME")
    local vvd=file.Open(path..".vvd","rb","GAME")
    local vtx=file.Open(path..".dx90.vtx","rb","GAME")
    local ok,vertices,pose=false
    if mdl and vvd and vtx then ok,vertices,pose=pcall(readGeometry,base,meta,mdl,vvd,vtx) end
    if mdl then mdl:Close() end
    if vvd then vvd:Close() end
    if vtx then vtx:Close() end
    if ok and vertices then return vertices,pose end
    -- Autre révision montée ou chemins binaires indisponibles côté client.
    if not util.GetModelMeshes then return end
    local groups=base.dog and slot*4 or slot>=10 and slot or slot*39
    local chunks,bind=util.GetModelMeshes(model,0,groups)
    local material=base.dog and (slot==2 and "k9_goggle_glass" or "k9_gasmask_glass")
        or slot==7 and "fim_spectre_displays" or slot==3 and "fim_m50_lenses"
        or slot==4 and "fim_nrbc_glass" or slot==12 and "fim_pilot_display" or "t_helmet_glass_glass_basecolor"
    for _,part in ipairs(chunks or {}) do
        if string.GetFileFromFilename(part.material or "")==material and #part.triangles>0 then
            local weights=part.triangles[1].weights
            local bone=weights and weights[1] and weights[1].bone
            if bind and bind[bone] then return part.triangles,bind[bone].matrix end
        end
    end
end
local function compile(model,slot)
    local rig = rigs[model]
	local verts,pose=loadGeometry(model,slot)
    if not verts then return end
    local loX,loZ,hiX,hiZ=math.huge,math.huge,-math.huge,-math.huge
    for _,v in ipairs(verts) do
        loX=math.min(loX,v.pos.x) loZ=math.min(loZ,v.pos.z)
        hiX=math.max(hiX,v.pos.x) hiZ=math.max(hiZ,v.pos.z)
    end
    if hiX<=loX or hiZ<=loZ then return end
    local baked={}
    for i=1,#verts,3 do
        local a,b,c=verts[i],verts[i+1],verts[i+2]
        -- Une seule paroi. La couche interne des lunettes ne doit pas doubler le texte.
        local forward = a.normal.y + b.normal.y + c.normal.y < -0.1
		if slot == 10 then
			forward = a.pos.z + b.pos.z + c.pos.z > 3 * 72
		elseif slot == 11 then
			forward = a.pos.y + b.pos.y + c.pos.y < -3 * 7
		elseif rig[slot].singleWall then
			forward = true
		end
		if forward then
            for n=i,i+2 do
                local v=verts[n]
				local u = (v.pos.x - loX) / (hiX - loX)
				local y = 1 - (v.pos.z - loZ) / (hiZ - loZ)
				if rig.dog and slot == 2 then
					u = 0.5 + v.pos.x / 6.8
					local height = model:find("shepherd", 1, true) and 35.05 or 34.95
					y = 0.5 + (height - v.pos.z) * 0.29
				elseif slot == 12 then
					u = 0.5 + (u - 0.5) * 1.24
					y = 0.52 + (y - 0.5) * 1.5
				end
				baked[#baked+1] = {
					pos = v.pos + v.normal * 0.023, normal = v.normal,
					u = math.Clamp(u, 0, 1), v = math.Clamp(y, 0, 1),
				}
            end
        end
    end
    if #baked==0 then return end
    local meshObject=Mesh()
    meshObject:BuildFromTriangles(baked)
    return meshObject,pose
end

local L={}
local function release()
    for _,rig in pairs(rigs) do
        for slot,row in pairs(rig) do
            if isnumber(slot) and row.mesh then row.mesh:Destroy() row.mesh=nil row.pose=nil end
        end
    end
end
local function prime()
    local jobs={}
    for model,rig in pairs(rigs) do
		for _, id in ipairs({7, 12, 1, 3, 2, 10, 11, 4, 6}) do
			if rig[id] then jobs[#jobs + 1] = {model, id, rig[id]} end
		end
    end
    timer.Create("PP.FIM.OpticsPrepare",.12,#jobs,function()
        local job=table.remove(jobs,1)
        if not job then return end
        local meta=job[3]
        if not meta.mesh then
            local ok,obj,matrix=pcall(compile,job[1],job[2])
            if ok and obj then meta.mesh,meta.pose=obj,matrix end
        end
    end)
end
function L.Lens(ent,id,material)
    local rig=rigs[ent:GetModel()]
    local row=rig and rig[id]
    if not row or not row.mesh or not material then return end
    local bone=ent:LookupBone(row.bone)
    local matrix=bone and ent:GetBoneMatrix(bone)
    if not matrix then return end
    render.SetMaterial(material)
    cam.PushModelMatrix(matrix*row.pose)
	local ok, err = pcall(row.mesh.Draw, row.mesh)
    cam.PopModelMatrix()
	if not ok then error(err, 0) end
end
L.Release=release
L.Prime=prime
hook.Add("ShutDown","PP.FIM.OpticsRelease",release)
hook.Add("GameContentChanged","PP.FIM.OpticsRebuild",function() release() prime() end)
return L

