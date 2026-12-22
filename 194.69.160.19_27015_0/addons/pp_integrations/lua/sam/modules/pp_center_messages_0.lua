-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_center_messages.lua
if SAM_LOADED then return end
if not sam or not sam.command then return end
if not PP_CenterMessages then include("autorun/sh_pp_center_messages.lua") end
local M, command = PP_CenterMessages, sam.command
command.set_category("Projet Patate")

local function reply(ply, text)
    if IsValid(ply) and ply:IsPlayer() then ply:sam_send_message(text)
    else MsgN("[PP Annonce] " .. text) end
end

command.new_argument("pp_message_color")
    :OnExecute(function(argument,input,ply,_,result,index)
        if not M.ParseColor(input) then
            reply(ply,"Choisissez une couleur valide.") return false
        end
        result[index]=input
    end)
    :Menu(function(setResult,body,buttons)
        local button=buttons:Add("SAM.Button")
        button:SetTall(38) button:SetText("Choisir la couleur de l'annonce")
        local selected=Color(240,241,243)
        local function choose(color)
            selected=Color(math.Clamp(math.Round(color.r),0,255),math.Clamp(math.Round(color.g),0,255),math.Clamp(math.Round(color.b),0,255))
            setResult(string.format("#%02X%02X%02X",selected.r,selected.g,selected.b))
        end
        local swatch=vgui.Create("DPanel",button)
        swatch:SetMouseInputEnabled(false)
        swatch.Paint=function(_,w,h) draw.RoundedBox(4,0,0,w,h,selected) end
        swatch.Think=function(panel) panel:SetSize(20,20) panel:SetPos(button:GetWide()-30,9) end
        local pickerFrame
        button:On("DoClick",function()
            if IsValid(pickerFrame) then pickerFrame:MakePopup() return end
            if not (PP and PP.UI and PP.UI.Loaded) then include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("ui") end
            local UI=PP.UI
            pickerFrame=UI.Graphite.Frame("Couleur de l'annonce",430,370)
            local content=UI.Scroll(pickerFrame) content:Dock(FILL)
            local picker=UI.ColorPicker(content,selected)
            picker.ValueChanged=function(_,color) choose(color) end
            UI.Button(content,"Valider la couleur",function() choose(picker:GetColor()) pickerFrame:Close() end,"primary"):Dock(TOP)
            pickerFrame.Think=function(panel) if not IsValid(button) then panel:Close() end end
        end)
        choose(selected)
        return button
    end)
    :End()

command.new("ppmessage")
    :Aliases("ppannonce")
    :SetPermission("pp_center_message", "admin")
    :AddArg("player", {allow_higher_target = true})
    :AddArg("dropdown", {hint = "type", options = {"Narration", "Staff"}})
    :AddArg("pp_message_color", {hint = "couleur"})
    :AddArg("number", {hint = "durée (secondes)", min = 1, max = 3600, round = true})
    :AddArg("text", {hint = "message", check = function(value) return M.CleanText(value) ~= nil end})
    :GetRestArgs()
    :Help("Affiche au centre de l'écran une Narration ou un message Staff coloré, pour un ou plusieurs joueurs.")
    :OnExecute(function(ply, targets, kind, color, duration, text)
        local ok, result = M.Send(ply, targets, kind, color, duration, text)
        if not ok then reply(ply, result) return end
        sam.player.send_message(nil, "{A} a affiché une annonce {V} à {T}.", {A = ply, V = kind, T = result})
    end)
    :End()

