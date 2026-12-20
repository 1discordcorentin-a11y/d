-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/sv_zpiz_hooks.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

if not SERVER then return end

// Here are some Hooks you can use for Custom Code

// Called when the player sells a Pizza
hook.Add("zpiz_OnPizzaSold", "zpiz_OnPizzaSold_Test", function(ply, earning, pizzaID, isburned)
    /*
    if IsValid(ply) then
        print("-----------")
        print(ply)
        print(earning)
        print(pizzaID)
        print(isburned)
        print("-----------")
    end
    */
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

// Called when a pizza got finished baking in the oven
hook.Add("zpiz_OnPizzaReady", "zpiz_OnPizzaReady_Test", function(pizza, pizzaowner, pizzaID, oven)
    /*
    print("-----------")
    print(pizza)
    print(pizzaowner)
    print(pizzaID)
    print(oven)
    print("-----------")
    */
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 323606cd4120506fe077e6a4611d666775e3ea121860fcf81ee6e1bd0602d285

// Called when a pizza gets burned
hook.Add("zpiz_OnPizzaBurned", "zpiz_OnPizzaBurned_Test", function(pizza, pizzaowner, pizzaID)
    /*
    print("-----------")
    print(pizza)
    print(pizzaowner)
    print(pizzaID)
    print("-----------")
    */
end)


                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

// Called when a player eats a Oizza
hook.Add("zpiz_OnPizzaEaten", "zpiz_OnPizzaEaten_Test", function(ply, pizzaID)
    /*
    print("-----------")
    print(ply)
    print(pizzaID)
    print("-----------")
    */
end)

