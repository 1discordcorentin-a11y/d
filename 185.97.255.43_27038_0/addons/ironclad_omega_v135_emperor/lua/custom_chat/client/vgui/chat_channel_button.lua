-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/custom_chat/client/vgui/chat_channel_button.lua
-- ============================================================================
-- IRONCLAD CUSTOM CHAT - CHANNEL & DM SIDEBAR BUTTON (NEON STYLE)
-- ============================================================================

local PANEL = {}

PANEL.colorSelected  = Color( 0, 220, 255, 255 )
PANEL.colorSelectedBg = Color( 0, 220, 255, 42 )
PANEL.colorHover     = Color( 255, 255, 255, 28 )
PANEL.colorIndicator = Color( 255, 58, 88, 255 )
PANEL.colorText      = Color( 255, 255, 255, 255 )
PANEL.colorOnline    = Color( 45, 235, 145, 255 )
PANEL.colorOffline   = Color( 130, 140, 160, 255 )
PANEL.hoverFunc      = function() return false end

function PANEL:Init()
    self:SetCursor( "hand" )
    self.icon = vgui.Create( "DImage", self )

    self.isSelected = false
    self.isDM = false
    self.dmPlayer = nil
    self.notificationCount = 0
end

function PANEL:SetIcon( path )
    if IsValid( self.icon ) then
        self.icon:Remove()
    end

    if isentity( path ) and IsValid( path ) and path:IsPlayer() then
        self.dmPlayer = path
        self.icon = vgui.Create( "AvatarImage", self )
        self.icon:SetPlayer( path, 64 )
        self.icon:SetZPos( self:GetZPos() + 10 )
        self.icon.TestHover = self.hoverFunc
        return
    end

    self.dmPlayer = nil
    self.icon = vgui.Create( "DImage", self )

    if type( path ) == "string" then
        self.icon:SetImage( path )
    end
end

function PANEL:PerformLayout( w, h )
    if not IsValid( self.icon ) then return end
    local size = math.floor( math.min( w, h ) * ( self.isDM and 0.72 or 0.62 ) )
    self.icon:SetSize( size, size )
    self.icon:Center()
end

function PANEL:Paint( w, h )
    local acc = self.colorSelected or PANEL.colorSelected
    if self.isSelected then
        surface.SetDrawColor( acc.r, acc.g, acc.b, 48 )
        surface.DrawRect( 2, 2, w - 4, h - 4 )
        draw.RoundedBox( 2, 0, 4, 3, h - 8, acc )
    end

    if self:IsHovered() then
        draw.RoundedBox( 6, 1, 1, w - 2, h - 2, self.colorHover )
    end
end

function PANEL:PaintOver( w, h )
    -- Индикатор онлайн/офлайн для ЛС-каналов
    if self.isDM and self.notificationCount <= 0 then
        local online = IsValid( self.dmPlayer ) or ( self.channelId and IsValid( player.GetBySteamID( self.channelId ) ) )
        draw.RoundedBox( 4, w - 8, h - 8, 7, 7, online and self.colorOnline or self.colorOffline )
    end

    if self.notificationCount > 0 then
        local size = 15
        local x = w - size + 1
        local y = 0
        local label = self.notificationCount < 99 and tostring( self.notificationCount ) or "99+"

        DisableClipping( true )
        draw.RoundedBox( 7, x, y, size, size, self.colorIndicator )
        draw.SimpleText( label, "DebugOverlay", x + size * 0.5, y + size * 0.5, self.colorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        DisableClipping( false )
    end
end

function PANEL:OnMousePressed( keyCode )
    local parent = self:GetParent()
    if not IsValid( parent ) then return end
    local frame = parent:GetParent()
    if not IsValid( frame ) then return end

    if keyCode == MOUSE_LEFT then
        frame:SetActiveChannel( self.channelId )
    elseif keyCode == MOUSE_RIGHT and self.isDM then
        local menu = DermaMenu()
        menu:AddOption( "Закрыть диалог (ЛС)", function()
            if IsValid( frame ) then
                frame:RemoveChannel( self.channelId )
            end
        end ):SetIcon( "icon16/cross.png" )

        if type( self.channelId ) == "string" then
            menu:AddOption( "Скопировать SteamID", function()
                SetClipboardText( self.channelId )
            end ):SetIcon( "icon16/page_copy.png" )
        end
        menu:Open()
    end
end

vgui.Register( "CustomChat_ChannelButton", PANEL, "DPanel" )

