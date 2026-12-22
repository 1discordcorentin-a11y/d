-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/crash/sh_config.lua
if SERVER then
    AddCSLuaFile("pp/lvs/modules/crash/sh_config.lua")
    AddCSLuaFile("effects/pp_lvs_crash_trail.lua")
end
PPLVSCrash=PPLVSCrash or {}
LVS_CrashCutscene=LVS_CrashCutscene or {}
sound.Add({name="LVSSpinOutSound",channel=CHAN_STATIC,volume=1,level=120,pitch={80,120},sound="lvs_crash_cutscene/heli_spindown.wav"})
local flags=SERVER and bit.bor(FCVAR_ARCHIVE,FCVAR_REPLICATED) or FCVAR_REPLICATED
CreateConVar("lvs_crash_cutscene","1",flags,"",0,1)
CreateConVar("lvs_crash_cutscene_y_velocity","1000",flags,"",0)
CreateConVar("lvs_crash_cutscene_z_velocity","10",flags,"",0)
CreateConVar("lvs_crash_cutscene_chance","100",flags,"",1,100)
if SERVER then
    local bounds={
        lvs_crash_cutscene={0,1},
        lvs_crash_cutscene_chance={1,100},
        lvs_crash_cutscene_y_velocity={100,3000},
        lvs_crash_cutscene_z_velocity={0,100}
    }
    concommand.Add("pp_lvs_crash_set",function(ply,_,args)
        if not IsValid(ply) or not isfunction(ply.IsPlayer) or not ply:IsPlayer() then return end
        local P=PPGM and PPGM.Permissions
        if not P or not isfunction(P.IsReady) or not isfunction(P.IsAdmin) then return end
        if P.IsReady(ply)~=true or P.IsAdmin(ply)~=true then return end
        if #args~=2 or not isstring(args[1]) or not isstring(args[2]) then return end
        local range=bounds[args[1]]
        if not range or #args[2]>4 or not string.match(args[2],"^%d+$") then return end
        local value=tonumber(args[2])
        if not value or value~=value or value==math.huge or value==-math.huge then return end
        if value<range[1] or value>range[2] then return end
        local cv=GetConVar(args[1])
        if not cv or not PPGM or PPGM.Permissions~=P or P.IsReady(ply)~=true then return end
        cv:SetInt(value)
    end)
    util.AddNetworkString("LVS.CalcViewM")
else
    CreateClientConVar("lvs_crash_cutscene_voicelines","0",true,false,"",0,1)
end
local C=PPLVSCrash
C.Installed=false
local function number(name,fallback)
    local cv=GetConVar(name) return cv and cv:GetFloat() or fallback
end
return number

