-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/sh_firemode_compat.lua
local P=PP_ARC9
local fallback={{Mode=1}}

function P.NormalizeFiremodes(value)
    if not istable(value) then return fallback end
	-- Vérifier la séquence à chaque lecture. GetValue peut modifier le même tableau dans un seul tick.
	-- Une clé atypique ou un Mode fourni par métatable garde le parcours de compatibilité ci-dessous.
	if getmetatable(value) == nil then
		local size = 0
		for i, row in next, value do
			if i ~= size + 1 or i > 128 or not istable(row) then
				size = 0
				break
			end
			local mode = rawget(row, "Mode")
			if not isnumber(mode) or mode ~= mode then
				size = 0
				break
			end
			size = i
		end
		if size > 0 then return value end
	end

    local count=0
    for i=1,math.min(#value,128) do
        local row=value[i]
        if not istable(row) or not isnumber(row.Mode) or row.Mode~=row.Mode then count=-1 break end
        count=count+1
    end
    local validCount=0
    for k,row in pairs(value) do
        if isnumber(k) and k>=1 and k<=128 and k%1==0 and istable(row) and isnumber(row.Mode) and row.Mode==row.Mode then validCount=validCount+1 end
    end
    if count>0 and count==validCount and #value<=128 then return value end
    local keys={}
    for k,row in pairs(value) do
        if isnumber(k) and k>=1 and k<=128 and k%1==0 and istable(row) and isnumber(row.Mode) and row.Mode==row.Mode then keys[#keys+1]=k end
    end
    table.sort(keys)
    local result={} for _,k in ipairs(keys) do result[#result+1]=value[k] end
    return #result>0 and result or fallback
end
function P.RepairFiremodeIndex(wep,modes)
    local index=tonumber(wep:GetFiremode()) or 0
    if index~=index or index%1~=0 or index<1 or index>#modes then
        index=1 wep:SetFiremode(index)
    end
    return index
end
local normalize, repair = P.NormalizeFiremodes, P.RepairFiremodeIndex
P.FiremodeWrapped=P.FiremodeWrapped or setmetatable({},{__mode="k"})
local function patch(def)
    if not def or not isfunction(def.GetValue) or not isfunction(def.GetCurrentFiremodeTable) then return end
    if not P.FiremodeWrapped[def.GetCurrentFiremodeTable] then
        local current=function(self)
            if self.PPResolvingFiremode then return fallback[1] end
            self.PPResolvingFiremode=true
            local ok,modes=pcall(self.GetValue,self,"Firemodes")
            self.PPResolvingFiremode=nil
            if not ok then error(modes,0) end
            -- La première entrée valide reste en tête même si la suite est
            -- clairsemée. La relire après GetValue, y compris dans le même tick.
            if P.NormalizeFiremodes == normalize and P.RepairFiremodeIndex == repair
                and istable(modes) and not getmetatable(modes) and self:GetFiremode() == 1 then
                local first = rawget(modes, 1)
                local value = istable(first) and rawget(first, "Mode")
                if isnumber(value) and value == value then return first end
            end
            modes=P.NormalizeFiremodes(modes)
            return modes[P.RepairFiremodeIndex(self,modes)]
        end
        P.FiremodeWrapped[current]=true def.GetCurrentFiremodeTable=current
    end
    local switch=def.SwitchFiremode
    if isfunction(switch) and not P.FiremodeWrapped[switch] then
        local switchWrapped=function(self,...)
            local raw=self:GetValue("Firemodes")
            local modes=P.NormalizeFiremodes(raw)
            P.RepairFiremodeIndex(self,modes)
            if raw~=modes then return end
            return switch(self,...)
        end
        P.FiremodeWrapped[switchWrapped]=true def.SwitchFiremode=switchWrapped
    end
end
P.InstallFiremodeCompatibility=function()
    local base=weapons.GetStored("arc9_base")
    if not base then return false end
    patch(base)
    for _,row in ipairs(weapons.GetList()) do
        local class=row.ClassName
        if class and weapons.IsBasedOn(class,"arc9_base") then patch(weapons.GetStored(class)) end
    end
    for _,ent in ipairs(ents.GetAll()) do
        if ent:IsWeapon() and ent.ARC9 then patch(ent:GetTable()) end
    end
    return true
end
hook.Add("OnEntityCreated","PP_ARC9.FiremodeIndex",function(ent)
    if not IsValid(ent) or not ent:IsWeapon() then return end
    timer.Simple(0,function()
        if IsValid(ent) and ent.ARC9 then
            local data=ent:GetTable()

            data.GetCurrentFiremodeTable=ent.GetCurrentFiremodeTable data.SwitchFiremode=ent.SwitchFiremode
            patch(data)
        end
    end)
end)
hook.Add("InitPostEntity","PP_ARC9.FiremodeIndex",function()

    P.InstallFiremodeCompatibility()
end)
hook.Add("OnReloaded","PP_ARC9.FiremodeIndex",function() timer.Simple(0,P.InstallFiremodeCompatibility) end)
timer.Create("PP_ARC9.FiremodeReady",1,30,function()
    if P.InstallFiremodeCompatibility() then timer.Remove("PP_ARC9.FiremodeReady") end
end)

