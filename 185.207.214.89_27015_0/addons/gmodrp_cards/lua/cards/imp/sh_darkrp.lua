-- oink.industries
-- lua source: addons/gmodrp_cards/lua/cards/imp/sh_darkrp.lua
function Cards.GetMoney( client )
  local darkrp = client.GetMoney
  if darkrp ~= nil then
    return darkrp( client )
  end

  return 10000
end

if SERVER then
  function Cards.AddMoney( client, amount, callback )
    local darkrp = client.AddMoney
    if darkrp == nil then
      if callback ~= nil then
        callback()
      end

      return
    end

    darkrp( client, amount )
  end

  function Cards.TakeMoney( client, amount, callback )
    local darkrp = client.TakeMoney
    if darkrp == nil then
      if callback ~= nil then
        callback()
      end

      return
    end

    darkrp( client, amount )
  end
end
