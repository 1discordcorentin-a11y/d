-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_intro.lua
local UI=PP.UI
local H=UI.HUD
local S=UI.Scale

function UI.IntroPages(lines,layout)
    local pages,page={},{}
    for _,line in ipairs(lines or {}) do
        for _,text in ipairs(UI.Wrap(line,"caption",math.max(1,layout.w-S(24)))) do
            if text=="" then continue end
            if #page>=layout.capacity then pages[#pages+1]=page page={} end
            local chars={}
            for _,code in utf8.codes(text) do chars[#chars+1]=utf8.char(code) end
            page[#page+1]={text=text,chars=chars}
        end
    end
    if #page>0 then pages[#pages+1]=page end
    return pages
end

function UI.IntroRowState(row,index,elapsed,hang,options)
    options=options or {}
    local speed=math.max(5,tonumber(options.CharactersPerSecond) or 28)
    local t=elapsed-(index-1)*math.max(0,tonumber(options.LineDelay) or .35)
    local length=#row.chars
    if t<0 then return "","waiting" end
    local writingTime=length/speed
    if t<writingTime then return table.concat(row.chars,"",1,math.floor(t*speed)),"writing" end
    t=t-writingTime-math.max(1,tonumber(hang) or 5)
    if t<0 then return row.text,"holding" end
    local left=math.max(0,length-math.floor(t*speed))
    if left>0 then return table.concat(row.chars,"",1,left),"fading" end
    return "","done"
end

function H.IntroRow(text,layout,index,phase,now)
    local x,y=layout.x+S(8),layout.y+S(8)+(index-1)*layout.lineHeight
    H.IntroLine(text,x,y,phase)
    if phase=="writing" and math.floor((now or RealTime())*2)%2==0 then
        local width=UI.Measure(text,"caption")
        H.Text("│","caption",x+width,y,"muted")
    end
end

function UI.IntroPreferences(data,onChange,onPreview)
    local base=UI.FormSection(nil,"Prise de service",
        "L'introduction commence après l'animation de sélection et le chargement de votre personnage.")
    base.PPEnabled=UI.CheckRow(base,"Afficher l'introduction",function(value) onChange("enabled",value) end)
    base.PPSounds=UI.CheckRow(base,"Sons d'écriture",function(value) onChange("sounds",value) end)
    base.PPHang=UI.Range(base,"Temps de lecture · secondes",1,15,data.hang or 5,{decimals=1})
    base.PPHang.OnValueChanged=function(_,value) onChange("hang",value) end
    base.PPPreview=UI.NavButton(base,"Rejouer l'introduction","play",onPreview)
    UI.Label(base,"Le nom, l’affectation, le lieu et l’opération ne se modifient pas depuis ce menu.","caption","muted")
    function base:Refresh(values)
        self.PPEnabled:SetChecked(values.enabled)
        self.PPSounds:SetChecked(values.sounds)
        if not self.PPHang:IsEditing() then self.PPHang:SetValue(values.hang,true) end
    end
    base:Refresh(data)
    return base
end

