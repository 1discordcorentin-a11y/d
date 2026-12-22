-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/client/cl_pp_airdrop_motion.lua
local function load()
PPAirSupport=PPAirSupport or {}
local A=PPAirSupport
local drops=setmetatable({},{__mode="k"})
local rendered=setmetatable({},{__mode="k"})
function A.DropPosition(ent,now)
    return ent:GetNW2Vector("PP_AirdropOrigin")-Vector(0,0,
        math.max(0,now-ent:GetNW2Float("PP_AirdropStartedAt",now))*ent:GetNW2Float("PP_AirdropSpeed",250))
end
local function restore(ent)
    local row=rendered[ent]
    if row and IsValid(ent) and ent:GetRenderOrigin()==row.applied then ent:SetRenderOrigin(row.previous) end
    rendered[ent]=nil
end
local function apply(ent,offset)
    if not IsValid(ent) or ent:IsPlayer() then return end
    local row=rendered[ent] or {previous=ent:GetRenderOrigin()}
    row.applied=ent:GetPos()+offset rendered[ent]=row
    ent:SetRenderOrigin(row.applied)
    for _,child in ipairs(ent:GetChildren()) do apply(child,offset) end
end
hook.Add("Think","PP.Airdrop.Discover",function()
    if (A.NextDropDiscovery or 0)>CurTime() then return end
    A.NextDropDiscovery=CurTime()+.5
	local _, entities = ents.Iterator()
    for _,ent in ipairs(entities) do
        if ent:GetNW2Bool("PP_AirdropActive",false) and not drops[ent] then drops[ent]={} end
    end
	if not next(drops) then return end
	for _, row in pairs(drops) do
		if row.attachments then table.Empty(row.attachments) else row.attachments = {} end
	end
    for _,ent in ipairs(entities) do
        if ent.LVS and isfunction(ent.GetBase) then
            local ok,base=pcall(ent.GetBase,ent)
            if ok and isentity(base) and drops[base] and base~=ent then
                drops[base].attachments[#drops[base].attachments+1]=ent
            end
        end
    end
end)
hook.Add("PreRender","PP.Airdrop.Smooth",function()

    for ent in pairs(rendered) do restore(ent) end
    for ent,row in pairs(drops) do
        if not IsValid(ent) or ent:IsDormant() then drops[ent]=nil
        elseif ent:GetNW2Bool("PP_AirdropActive",false) then
            row.pos=A.DropPosition(ent,CurTime()) row.ended=nil
            local offset=row.pos-ent:GetPos() apply(ent,offset)
            for _,child in ipairs(row.attachments or {}) do apply(child,offset) end
        elseif row.pos then
            row.ended=row.ended or RealTime()
            row.pos=LerpVector(1-math.exp(-25*RealFrameTime()),row.pos,ent:GetPos())
            if RealTime()-row.ended<.25 then
                local offset=row.pos-ent:GetPos() apply(ent,offset)
                for _,child in ipairs(row.attachments or {}) do apply(child,offset) end
            else drops[ent]=nil end
        else drops[ent]=nil end
    end
end)
local function cleanup()
    for ent in pairs(rendered) do restore(ent) end
    table.Empty(drops)
end
hook.Add("PreCleanupMap","PP.Airdrop.Smooth",cleanup)
hook.Add("ShutDown","PP.Airdrop.Smooth",cleanup)

end
load()
return true

