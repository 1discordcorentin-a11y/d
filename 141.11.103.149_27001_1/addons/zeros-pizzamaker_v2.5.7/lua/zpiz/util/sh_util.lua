-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/zpiz/util/sh_util.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 323606cd4120506fe077e6a4611d666775e3ea121860fcf81ee6e1bd0602d285

zpiz = zpiz or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

function zpiz.Print(msg)
	print("[Zero´s Pizzamaker] " .. msg)
end

function zpiz.UseHungermod()
	if DarkRP and DarkRP.disabledDefaults and DarkRP.disabledDefaults["modules"] and DarkRP.disabledDefaults["modules"]["hungermod"] ~= true then
		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

