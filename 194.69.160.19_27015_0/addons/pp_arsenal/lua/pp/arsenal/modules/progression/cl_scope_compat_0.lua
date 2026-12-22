-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/cl_scope_compat.lua
local P=PP_ARC9
P.ScopeAdapters=P.ScopeAdapters or {}
local A=P.ScopeAdapters

function P.RunScopePass(fn,self,...)
    if A.active then return fn(self,...) end
    A.active=true
    local over,scope,fov=ARC9.OverDraw,ARC9.RTScopeRender,ARC9.RTScopeRenderFOV
    local tone=render.GetToneMappingScaleLinear()
    local blend=render.GetBlend()
    local r,g,b=render.GetColorModulation()
    local push,pop=render.PushRenderTarget,render.PopRenderTarget
    local start3,end3,start2,end2=cam.Start3D,cam.End3D,cam.Start2D,cam.End2D
    local targets,cameras=0,{}
    render.PushRenderTarget=function(...) push(...) targets=targets+1 end
    render.PopRenderTarget=function(...) pop(...) targets=targets-1 end
    cam.Start3D=function(...) start3(...) cameras[#cameras+1]=3 end
    cam.Start2D=function(...) start2(...) cameras[#cameras+1]=2 end
    cam.End3D=function(...) end3(...) cameras[#cameras]=nil end
    cam.End2D=function(...) end2(...) cameras[#cameras]=nil end
    local result={pcall(fn,self,...)}
    render.PushRenderTarget,render.PopRenderTarget=push,pop
    cam.Start3D,cam.End3D,cam.Start2D,cam.End2D=start3,end3,start2,end2
    for i=#cameras,1,-1 do pcall(cameras[i]==3 and end3 or end2) end
    for _=1,math.max(0,targets) do pcall(pop) end
    render.SetToneMappingScaleLinear(tone)
    render.SetBlend(blend) render.SetColorModulation(r,g,b)
    ARC9.OverDraw,ARC9.RTScopeRender=over,scope
    if not result[1] then
        ARC9.RTScopeRenderFOV=fov
        render.SetStencilEnable(false) render.SuppressEngineLighting(false)
        render.MaterialOverride() render.BrushMaterialOverride() cam.IgnoreZ(false)
        if (A.errorDue or 0)<=RealTime() then
            A.errorDue=RealTime()+10
            ErrorNoHalt("[PP ARC9] Passe optique interrompue : "..tostring(result[2]).."\n")
        end
    end
    A.active=false
    if result[1] then return unpack(result,2) end
end

function P.PropagateARC9Method(base,key,old,replacement)
    local function update(definition)
        if istable(definition) and definition[key]==old then definition[key]=replacement end
    end
    for _,row in ipairs(weapons.GetList() or {}) do
        update(row)
        if row.ClassName then update(weapons.GetStored(row.ClassName)) update(baseclass.Get(row.ClassName)) end
    end
    for _,ent in ipairs(ents.GetAll()) do
        if IsValid(ent) and ent.ARC9 and ent.IsWeapon and ent:IsWeapon() then update(ent:GetTable()) end
    end
    update(base)
end

local function wrap(base,key,builder)
    local old=base[key]
    if not isfunction(old) then return end
    A.originals=A.originals or {}
    if old~=A[key] then A.originals[key]=old A[key]=builder(old) end
    P.PropagateARC9Method(base,key,A.originals[key],A[key])
end

function P.InstallScopeAdapters()
    local base=weapons.GetStored("arc9_base")
    if not base or not base.RenderRT or not base.IsCheapScope then return false end
    wrap(base,"IsCheapScope",function(original)
        return function(self,...)
            local sight=self:IsScoping()
            if sight and sight.RTScopeFLIR and not (self:GetSight() or {}).Disassociate then return false end
            return original(self,...)
        end
    end)
    wrap(base,"RenderRT",function(original)
        return function(self,cheap,magnification)
            local sight=self:IsScoping()
            if sight and sight.RTScopeFLIR then cheap=false end
            return P.RunScopePass(original,self,cheap,magnification or self:GetRTScopeMagnification())
        end
    end)
    wrap(base,"DrawRTReticle",function(original)
        return function(self,...) return P.RunScopePass(original,self,...) end
    end)
    return true
end

local function install()
    if P.InstallScopeAdapters() then return end
    timer.Create("PP_ARC9.ScopeAdaptersInit",.5,30,function()
        if P.InstallScopeAdapters() then timer.Remove("PP_ARC9.ScopeAdaptersInit") end
    end)
end
hook.Add("InitPostEntity","PP_ARC9.ScopeCompatibility",install)
hook.Add("OnReloaded","PP_ARC9.ScopeCompatibilityReload",install)

