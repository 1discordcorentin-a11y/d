-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_utilities.lua
local UI=PP.UI
local H=UI.HUD
local S=UI.Scale

function H.Cuffed()
    H.Hint("cuffed","Vous êtes menotté",nil,"lock",.10)
end

function H.RepairTarget(name,fraction,kind,hasMaximum,actual)
    local stat=kind=="armor" and "Kevlar" or "Blindage"
    local value=hasMaximum and math.Clamp(math.Round((actual or fraction)*100),0,100).."%" or "indisponible"
    return H.WeaponTargetReadout(name,stat.." · "..value,hasMaximum and fraction or nil)
end

function H.RepairHeat(data)
    local state=data.state or "ready"
    local color
    if state=="critical" or state=="lock" then color="danger"
    elseif state=="overheated" or (data.heat or 0)>=.75 then color="amber"
    else color="text" end
    local status=state=="lock" and "Verrou thermique" or state=="critical" and "Rupture imminente"
        or state=="overheated" and "Surchauffe" or "Température"
    local detail
    if state~="ready" then
        local remaining=math.max(0,data.remaining or 0)
        detail=state=="overheated" and string.format("Relâcher · %.1f s avant rupture",remaining)
            or state=="critical" and string.format("Explosion dans %.1f s",remaining)
            or string.format("Stabilisation · %.1f s",remaining)
    end
    local heat=math.floor(math.Clamp(data.heat or 0,0,1)*100+.5).."%"
    local width=math.min(S(390),ScrW()*.44,math.max(S(218),UI.Measure(detail or "","body")+S(30)))
    local lines,lh={},0
    if detail then lines,lh=UI.Wrap(detail,"body",width-S(26)) end
    local height=S(detail and 74 or 66)+#lines*lh
    return H.QueueEquipment("50.multifonction",width,height,function(x,y,w,h)
        local right=x+w-S(4)
        H.Text(status,"body",right,y,color,TEXT_ALIGN_RIGHT,nil,true)
        H.Text(heat,"medium",right,y+S(24),color,TEXT_ALIGN_RIGHT,nil,true)
        for i,line in ipairs(lines) do H.Text(line,"body",right,y+S(51)+(i-1)*lh,"text",TEXT_ALIGN_RIGHT,nil,true) end
        H.Bar(x+S(10),y+h-S(12),w-S(14),S(2),data.fraction or 0,color)
        if state~="ready" then H.Bar(x+S(10),y+h-S(6),w-S(14),S(2),data.phase or 0,color) end
    end,true)
end

local chargerEdges={
    left=Material("vgui/gradient-l","smooth"),right=Material("vgui/gradient-r","smooth"),
    up=Material("vgui/gradient-u","smooth"),down=Material("vgui/gradient-d","smooth")
}
local function chargerRim(value,color)
    local intensity=math.Clamp(tonumber(value) or 0,0,1)
    if intensity<=0 then return end
    local w,h=ScrW(),ScrH()
    local edge=math.max(1,math.min(S(84),math.floor(math.min(w,h)*.15)))
    H.Fill(0,0,w,h,color,5*intensity)
    surface.SetDrawColor(UI.Color(color,34*intensity))
    surface.SetMaterial(chargerEdges.left) surface.DrawTexturedRect(0,0,edge,h)
    surface.SetMaterial(chargerEdges.right) surface.DrawTexturedRect(w-edge,0,edge,h)
    surface.SetMaterial(chargerEdges.up) surface.DrawTexturedRect(0,0,w,edge)
    surface.SetMaterial(chargerEdges.down) surface.DrawTexturedRect(0,h-edge,w,edge)
end

function UI.Vision.ChargerVignette(health,armor)
    chargerRim(health,"danger")
    chargerRim(armor,"secondary")
end

function UI.Vision.ChargerFilter(health,armor)
    if health>0 then
        DrawColorModify({
            ["$pp_colour_addr"]=.040*health,["$pp_colour_addg"]=.003*health,["$pp_colour_addb"]=.003*health,
            ["$pp_colour_brightness"]=-.030*health,["$pp_colour_contrast"]=1-.075*health,
            ["$pp_colour_colour"]=1-.60*health,["$pp_colour_mulr"]=.040*health,
            ["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0
        })
        DrawMotionBlur(.025*health,.55*health,.012)
    end
    if armor>0 then
        DrawColorModify({
            ["$pp_colour_addr"]=0,["$pp_colour_addg"]=.007*armor,["$pp_colour_addb"]=.030*armor,
            ["$pp_colour_brightness"]=.004*armor,["$pp_colour_contrast"]=1+.030*armor,
            ["$pp_colour_colour"]=1+.08*armor,["$pp_colour_mulr"]=0,
            ["$pp_colour_mulg"]=.006*armor,["$pp_colour_mulb"]=.050*armor
        })
    end
end

