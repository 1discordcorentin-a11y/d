-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/police/baton/entries/pp_electric_baton.lua
return function(...)
if SERVER then AddCSLuaFile("pp/equipment/modules/police/baton/entries/pp_electric_baton.lua") end
PPBaton=PPBaton or {}
local B=PPBaton
local electricUntil="PPBaton.ElectricUntil"
B.Config={Damage=10,HitsToSleep=3,SleepDuration=30,Reach=78,AttackDelay=.75,Push=95}
function B.Protected(ply)
    return not IsValid(ply) or not ply:IsPlayer() or not ply:Alive()
        or ply:GetMoveType()==MOVETYPE_NOCLIP or ply:GetNWBool("PP_CoreStaffNoClipActive",false)
        or ply:GetNWBool("sam_cloaked",false) or ply.WakeTime or ply.TranqTime
		or (PPStaffSafety and PPStaffSafety.HasStatusImmunity(ply))
        or (PPSpawnGuard and PPSpawnGuard.Active and PPSpawnGuard.Active(ply))
        or (PPReprint and PPReprint.IsPrinting and PPReprint.IsPrinting(ply))
        or (SERVER and ply:HasGodMode())
end
if SERVER then
    local hits=setmetatable({},{__mode="k"})
    local pending=setmetatable({},{__mode="k"})
    local bodies=setmetatable({},{__mode="k"})
    local convulsionTimer="PP.Baton.Convulsions"
    local function watch(ply,body)
        if not next(bodies) then timer.UnPause(convulsionTimer) end
        bodies[ply]=body
    end
    function B.RecordHit(ply, source)
        if B.Protected(ply) then return false end
        hits[ply]=(hits[ply] or 0)+1
        if hits[ply]<B.Config.HitsToSleep then return false end
        if not PPTranq or not PPTranq.Sleep or not PPTranq.Sleep(ply, B.Config.SleepDuration, nil, nil, false, nil, source) then
            hits[ply]=B.Config.HitsToSleep-1 return false
        end
        hits[ply]=nil pending[ply]=CurTime()+1
        return true
    end
    hook.Add("PPTranq_Slept","PP.Baton.Electrocution",function(ply,body)
        local expiry=pending[ply] pending[ply]=nil
        if not expiry or expiry<CurTime() or not IsValid(body) then return end
        body:SetNWFloat(electricUntil,ply.WakeTime or CurTime()+B.Config.SleepDuration)
        watch(ply,body)
    end)
    local function clear(ply)
        hits[ply]=nil pending[ply]=nil
        if IsValid(bodies[ply]) then bodies[ply]:SetNWFloat(electricUntil,0) end
        if bodies[ply] then
            bodies[ply]=nil
            if not next(bodies) then timer.Pause(convulsionTimer) end
        end
    end
    for _,event in ipairs({"PPTranq_Woke","PlayerDeath","PlayerDisconnected","Aden_DC_BeforeCharacterSelected",
		"PP.Staff.StatusImmunityEnabled"}) do
        hook.Add(event,"PP.Baton.Clear",clear)
    end
    hook.Add("PlayerSpawn","PP.Baton.Clear",function(ply)

        if not ply.WZM_IsWakingUp then clear(ply) end
    end)
    timer.Create(convulsionTimer,.3,0,function()
        local now=CurTime()
        for ply,body in pairs(bodies) do
            if not IsValid(ply) or not IsValid(body) or body:GetNWFloat(electricUntil,0)<=now then
                clear(ply)
            else

                local count=body:GetPhysicsObjectCount()
                if count>0 then
                    local phys=body:GetPhysicsObjectNum(math.random(0,count-1))
                    if IsValid(phys) and phys:IsMotionEnabled() then phys:AddAngleVelocity(VectorRand()*35) end
                end
                if (body.PPBatonNextSound or 0)<now then
                    body.PPBatonNextSound=now+math.Rand(.7,1.3)
                    body:EmitSound("ambient/energy/spark"..math.random(1,6)..".wav",65,math.random(90,110),.35)
                end
            end
        end
    end)
    timer.Pause(convulsionTimer)
    for _,ply in ipairs(player.GetAll()) do
        local body=ply.TranqRagdoll
        if IsValid(body) and body:GetNWFloat(electricUntil,0)>CurTime() then watch(ply,body) end
    end
else
    local bodies={}
    local function updateBody(body,_,_,value)
        bodies[body]=isnumber(value) and value>CurTime() and value or nil
    end
    local function watchBody(body)
        if not IsValid(body) or body:GetClass()~="prop_ragdoll" then return end
        body:SetNWVarProxy(electricUntil,updateBody)
        updateBody(body,nil,nil,body:GetNWFloat(electricUntil,0))
    end
    timer.Remove("PP.Baton.FindBodies")
    hook.Add("NetworkEntityCreated","PP.Baton.WatchBody",watchBody)
    for _,body in ipairs(ents.FindByClass("prop_ragdoll")) do watchBody(body) end
    local electric=Material("cable/blue_elec")
    local glow=Material("sprites/light_glow02_add")

    function B.ViewAttachmentPosition(pos, view)
        view=view or (render.GetViewSetup and render.GetViewSetup())
        if not view or not view.origin or not view.angles then return pos end
        local vf,wf=tonumber(view.fovviewmodel_unscaled),tonumber(view.fov_unscaled)
        if not vf or not wf or vf<=0 or wf<=0 or vf>=179 or wf>=179 then return pos end
        local scale=math.tan(math.rad(vf)*.5)/math.tan(math.rad(wf)*.5)
        local offset=pos-view.origin
        local f,r,u=view.angles:Forward(),view.angles:Right(),view.angles:Up()
        return view.origin+f*offset:Dot(f)+(r*offset:Dot(r)+u*offset:Dot(u))*scale
    end
    function B.DrawElectric(ent,firstPerson)
        if not IsValid(ent) then return end

        local a=ent:LookupAttachment(firstPerson and "Spark1a" or "0")
        local b=ent:LookupAttachment(firstPerson and "Spark1b" or "1")
        local start=a>0 and ent:GetAttachment(a)
        local finish=b>0 and ent:GetAttachment(b)
        if not start or not finish then return end
        local origin,tip=start.Pos,finish.Pos
        if firstPerson then
            origin,tip=B.ViewAttachmentPosition(origin),B.ViewAttachmentPosition(tip)
        end
        local mid=(origin+tip)*.5+VectorRand()*.6
        render.SetMaterial(electric)
        render.DrawBeam(origin,mid,.65,0,.5,Color(160,220,255))
        render.DrawBeam(mid,tip,.65,.5,1,Color(160,220,255))
        render.SetMaterial(glow)
        local size=firstPerson and 3 or 5
        render.DrawSprite(origin,size,size,Color(170,220,255,220))
        render.DrawSprite(tip,size,size,Color(170,220,255,220))
        if firstPerson then

            local step=math.floor(CurTime()*12)
            for offset=0,1 do
                local index=2+((step+offset*3)%8)
                local ia,ib=ent:LookupAttachment("Spark"..index.."a"),ent:LookupAttachment("Spark"..index.."b")
                local aa,bb=ia>0 and ent:GetAttachment(ia),ib>0 and ent:GetAttachment(ib)
                if aa and bb then
                    local av,bv=B.ViewAttachmentPosition(aa.Pos),B.ViewAttachmentPosition(bb.Pos)
                    render.SetMaterial(electric) render.DrawBeam(av,bv,.5,0,1,Color(150,215,255))
                    render.SetMaterial(glow) render.DrawSprite(av,2.5,2.5,Color(120,200,255,180))
                end
            end
            local light=DynamicLight and DynamicLight(ent:EntIndex()+8192)
            if light then
                light.pos=(start.Pos+finish.Pos)*.5 light.r=90 light.g=175 light.b=255
                light.brightness=.7 light.Size=75 light.Decay=700 light.DieTime=CurTime()+.08
            end
        end
    end
    hook.Add("PostPlayerDraw","PP.Baton.HeldModel",function(ply)
        local weapon=ply:GetActiveWeapon()
        if IsValid(weapon) and weapon:GetClass()=="weapon_pp_electric_baton" and weapon.DrawHeldModel then
            weapon:DrawHeldModel(ply)
        end
    end)
    local bodyArcColor=Color(170,220,255)
    local anchorNames={"Pelvis","Spine2","Head1","L_Forearm","R_Forearm","L_Calf","R_Calf"}
    local function arcPositions(body,now)
        local count=body:GetPhysicsObjectCount()
        local physical=count>=2
        local bones
        if not physical then
            count=body:GetBoneCount()
            if count<2 then return end
            bones=body.PPBatonArcBones
            if not bones then
                bones={}
                for _,name in ipairs(anchorNames) do
                    local index=body:LookupBone("ValveBiped.Bip01_"..name)
                    if index and index>=0 and index<count then bones[#bones+1]=index end
                end
                body.PPBatonArcBones=bones
            end
            if #bones>=2 then count=#bones else bones=nil end
        end
        if body.PPBatonArcCount~=count or body.PPBatonArcPhysical~=physical or (body.PPBatonNextArc or 0)<=now then
            local first,second=math.random(0,count-1),math.random(0,count-2)
            if second>=first then second=second+1 end
            body.PPBatonArcA,body.PPBatonArcB=first,second
            body.PPBatonArcCount,body.PPBatonArcPhysical=count,physical
            body.PPBatonNextArc=now+.09
        end
        local first,second=body.PPBatonArcA,body.PPBatonArcB
        if physical then
            local a,b=body:GetPhysicsObjectNum(first),body:GetPhysicsObjectNum(second)
            if IsValid(a) and IsValid(b) then return a:GetPos(),b:GetPos() end
            return
        end
        if bones then first,second=bones[first+1],bones[second+1] end
        local a,b=body:GetBoneMatrix(first),body:GetBoneMatrix(second)
        if not a or not b then return end
        local start,finish=a:GetTranslation(),b:GetTranslation()
        local span=start:DistToSqr(finish)
        if span>1 and span<math.huge then return start,finish end
    end
    hook.Add("PostDrawTranslucentRenderables","PP.Baton.BodyArcs",function(depth,sky)
        if depth or sky or not next(bodies) then return end
        local now,eye=CurTime(),EyePos()
        for body,expiry in pairs(bodies) do
            if not IsValid(body) or expiry<=now then bodies[body]=nil continue end
            if body:GetPos():DistToSqr(eye)>1800*1800 or body:IsDormant() then continue end
            local start,finish=arcPositions(body,now)
            if start then
                render.SetMaterial(electric)
                local mid=(start+finish)*.5+VectorRand()*5
                render.DrawBeam(start,mid,1.5,0,.5,bodyArcColor)
                render.DrawBeam(mid,finish,1.5,.5,1,bodyArcColor)
            end
        end
    end)
end

end

