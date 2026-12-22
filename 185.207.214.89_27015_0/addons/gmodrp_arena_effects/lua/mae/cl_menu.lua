-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/mae/cl_menu.lua
local locale = {
  effect = 'Сферы',
  zone = 'Зоны',
  head = 'Голова',
  aura = 'Ауры',
  trail = 'Трейлы'
}

net.Receive( 'MAE::OpenMenu', function()
  local fr do
    fr = vgui.Create( 'ui_frame' )
    fr:SetTitle( 'Меню эффектов' )
    fr:SetSize( 400, 600 )
    fr:Center()
    fr:MakePopup()
  end
  local categories do
    categories = fr:Add( 'DPanel' )
    categories:Dock( FILL )
    categories:DockPadding( 4, 4, 4, 4 )
  end

  local cats = {}
  local inv = LocalPlayer():GetNetVar( 'PlayerCraftsInventory' ) or {}

  for t, d in pairs( MAE.Types ) do
    local cat do
      cat = fr:Add( 'DPanel' )
      cat:Dock( FILL )
      cat:SetVisible( false )
      cat:DockPadding( 4, 4, 4, 4 )
    end

    local link do
      link = categories:Add( 'DButton' )
      link:SetText( locale[t] or t )
      link:SetTall( 32 )
      link:Dock( TOP )
      link:DockMargin( 0, 0, 0, 4 )

      link.DoClick = function()
        categories:SetVisible( false )
        cat:SetVisible( true )
      end
    end

    local back do
      back = cat:Add( 'DButton' )
      back:SetText( '< Назад' )
      back:SetTall( 32 )
      back:Dock( TOP )

      back.DoClick = function()
        cat:SetVisible( false )
        categories:SetVisible( true )
      end
    end

    local scroll do
      scroll = cat:Add( 'DScrollPanel' )
      scroll:Dock( FILL )
      scroll:DockMargin( 0, 4, 0, 4 )
    end

    for _, item in pairs( inv ) do
      local kind = item.type
      if kind ~= d.MCraftsType then
        continue
      end

      local btn do
        btn = scroll:Add( 'DButton' )
        btn:SetText( item.name )
        btn:Dock( TOP )
        btn:DockMargin( 0, 0, 0, 4 )

        btn.DoClick = function()
          RunConsoleCommand( 'mae', 'on', t, item.uid )
        end
      end
    end

    local defaults do
      defaults = cat:Add( 'DButton' )
      defaults:SetText( 'Снять все эффекты в этой категории' )
      defaults:SetTall( 32 )
      defaults:Dock( BOTTOM )

      defaults.DoClick = function()
        RunConsoleCommand( 'mae', 'off', t )
      end
    end

    cats[t] = cat
  end
end )
