-- oink.industries
-- lua source: lua/autorun/sh_glide_gtav_helicopters.lua
do
 list.Set("GlideCategories","GTAV_Helicopters",{
name="GTA:V Helicopters",
icon="glide/icons/helicopter.png"
})
end





hook.Add("InitPostEntity","GTAVHelicopters.GlideCheck",function()
if Glide then










 return
 end

 timer.Simple(5,function()

local BASE_ADDON_NAME="Glide // Styled's Vehicle Base"
local SUB_ADDON_NAME="Glide // GTAV: Helicopters"

local colorHighlight=Color(255,0,0)
local colorText=Color(255,200,200)

local function Print(...)

do chat.AddText(...)end
 end

 Print(
colorHighlight,SUB_ADDON_NAME,
colorText," is installed, but ",
colorHighlight,BASE_ADDON_NAME,
colorText," is missing! Please install the base addon."
)

end)
end)
