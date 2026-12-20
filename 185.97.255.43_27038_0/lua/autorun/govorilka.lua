-- oink.industries
-- lua source: lua/autorun/govorilka.lua
print("loading govorilka by sekta")

if SERVER then util.AddNetworkString("govorilka-tts") end

-- sv convars
govorilkaenable = CreateConVar("sv_govorilka_enabled","1",FCVAR_ARCHIVE)
govorilkalang = CreateConVar("sv_govorilka_lang","ru",FCVAR_ARCHIVE)
govorilkaglobal = CreateConVar("sv_govorilka_global","0",FCVAR_ARCHIVE)
govorilkaenablechattts = CreateConVar("sv_govorilka_chattts_enabled","1",FCVAR_ARCHIVE)
-- cl convars
clgovorilkaenable = CreateClientConVar("cl_govorilka_enabled","1",FCVAR_ARCHIVE)
clgovorilkaenablechattts = CreateClientConVar("cl_govorilka_chattts_enabled","1",FCVAR_ARCHIVE)

local char_to_hex = function(c) return string.format("%%%02X", string.byte(c)) end
local function urlencode(url)
    return url:gsub("\n", "\r\n")
        :gsub("([^%w ])", char_to_hex)
        :gsub(" ", "+")
end

sektattsbase_g = {}

-- =========================
-- SERVER
-- =========================
if SERVER then
    function sektattsbase_g.TTS(text)
        net.Start("govorilka-tts")
        net.WriteUInt(1,2)
        net.WriteString(text)
        net.Broadcast()
    end

    local meta = FindMetaTable("Player")
    function meta:TTS(text)
        net.Start("govorilka-tts")
        net.WriteUInt(1,2)
        net.WriteString(text)
        net.Send(self)
    end

    function sektattsbase_g.LocalTTS(text,pos)
        net.Start("govorilka-tts")
        net.WriteUInt(2,2)
        net.WriteString(text)
        net.WriteVector(pos)
        net.SendPAS(pos)
    end

    function sektattsbase_g.EntTTS(text,ent)
        net.Start("govorilka-tts")
        net.WriteUInt(3,2)
        net.WriteString(text)
        net.WriteEntity(ent)
        net.Broadcast()
    end

    hook.Add("PlayerSay","govorilka.chat",function(ply,text,team)
    if not govorilkaenablechattts:GetBool() then return end
    if team then return end -- не озвучиваем командный чат
    if govorilkaglobal:GetBool() then
        sektattsbase_g.TTS(text)
    else
        sektattsbase_g.EntTTS(text,ply)
    end
end)


    -- toggle команда сервера
    concommand.Add("govorilka_toggle", function(ply)
        govorilkaenable:SetBool(not govorilkaenable:GetBool())
        local state = govorilkaenable:GetBool() and "Включено" or "Отключено"
        if IsValid(ply) then
            ply:ChatPrint("[Govorilka] " .. state)
        else
            print("[Govorilka] " .. state)
        end
    end)
end

-- =========================
-- CLIENT
-- =========================
if CLIENT then
    local function PlayTTS(text, mode, pos, ent)
        local opt = (mode=="mono") and "mono" or "3d"
        sound.PlayURL("https://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob&q=" .. urlencode(text) .. "&tl=" .. govorilkalang:GetString(), opt, function(station,err,errcode)
            if IsValid(station) then
                if pos then station:SetPos(pos) end
                if ent and IsValid(ent) then
                    local id = "tts_ent_" .. ent:EntIndex()
                    hook.Add("Think", id, function()
                        if IsValid(ent) and IsValid(station) then
                            station:SetPos(ent:GetPos())
                        else
                            hook.Remove("Think", id)
                        end
                    end)
                end
                station:Play()
            end
        end)
    end

    function sektattsbase_g.TTS(text) PlayTTS(text,"mono") end
    function sektattsbase_g.LocalTTS(text,pos) PlayTTS(text,"3d",pos) end
    function sektattsbase_g.EntTTS(text,ent) PlayTTS(text,"3d",nil,ent) end

    net.Receive("govorilka-tts",function()
        if not clgovorilkaenable:GetBool() or not govorilkaenable:GetBool() then return end
        local mode = net.ReadUInt(2)
        local text = net.ReadString()
        if mode==1 then
            sektattsbase_g.TTS(text)
        elseif mode==2 then
            local pos = net.ReadVector()
            sektattsbase_g.LocalTTS(text,pos)
        elseif mode==3 then
            local ent = net.ReadEntity()
            sektattsbase_g.EntTTS(text,ent)
        end
    end)

    -- новая удобная команда-тоггл клиента
    concommand.Add("govorilka_client_toggle", function()
        local newState = not clgovorilkaenable:GetBool()
        RunConsoleCommand("cl_govorilka_enabled", newState and "1" or "0")
        if newState then
            chat.AddText(Color(100,255,100), "[Govorilka] Включено")
        else
            chat.AddText(Color(255,100,100), "[Govorilka] Отключено")
        end
    end)
end

-- coded by sekta

