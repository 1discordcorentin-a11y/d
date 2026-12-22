-- oink.industries
-- lua source: addons/gmodrp_cards/lua/cards/imp/sh_igs.lua
function Cards.GetFunds( client )
  local igs = client.IGSFunds
  if igs ~= nil then
    return igs( client )
  end

  return 10000
end

if SERVER then
  function Cards.AddFunds( client, amount, note, callback )
    local igs = client.AddIGSFunds
    if igs == nil then
      if callback ~= nil then
        callback()
      end

      return
    end

    igs( client, amount, note )

    if callback ~= nil then
      callback()
    end
  end

  function Cards.TakeFunds( client, amount, note, callback )
    local igs = client.AddIGSFunds
    if igs == nil then
      if callback ~= nil then
        callback()
      end

      return
    end

    igs( client, -amount, note, function()
      if callback ~= nil then
        callback()
      end
    end )

    
  end

  function Cards.ShowNotify( client, text, title )
    if IGS then
      client:SendLua( string.format( [[ IGS.ShowNotify( %q, %q ) ]] , text, title ) )
    else
      MsgN( client, text, title )
    end
  end
end
