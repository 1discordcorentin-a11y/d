-- oink.industries
-- lua source: addons/script_cinema/lua/entities/cinema_screen/cl_init.lua
include('shared.lua')

function ENT:Initialize()
    CINEMA.Screen = self
end

function ENT:GetTitle()
    return 'Кинотеатр'
end

local scrW, scrH = ScrW(), ScrH()

hook.Add('HUDPaint', 'cinima.hint', function()
    local trace = LocalPlayer():GetEyeTrace()
    if trace and IsValid(trace.Entity) then
        if trace.Entity:GetClass() ~= 'cinema_screen' then return end
        
        draw.SimpleText('E - меню кинотеатра', 'ui.22', scrW / 2, scrH - 80, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end
end)
