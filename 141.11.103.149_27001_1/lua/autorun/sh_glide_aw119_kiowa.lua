-- oink.industries
-- lua source: lua/autorun/sh_glide_aw119_kiowa.lua
if CLIENT then
    list.Set( "GlideCategories", "NPCZ", {
        name = "NPCZ",
        icon = "glide/icons/npcz.png"
    } )
end

hook.Add( "InitPostEntity", "AW119Kiowa.GlideCheck", function()
    if Glide then return end

    timer.Simple( 5, function()

        local BASE_ADDON_NAME = "Glide // Styled's Vehicle Base"
        local SUB_ADDON_NAME = "Glide // AW-119 Kiowa"

        local colorHighlight = Color( 255, 0, 0 )
        local colorText = Color( 255, 200, 200 )

        local function Print( ... )
            if SERVER then MsgC( ..., "\n" ) end
            if CLIENT then chat.AddText( ... ) end
        end

        Print(
            colorHighlight, SUB_ADDON_NAME,
            colorText, " is installed, but ",
            colorHighlight, BASE_ADDON_NAME,
            colorText, " is missing! Please install the base addon."
        )

    end )
end )

