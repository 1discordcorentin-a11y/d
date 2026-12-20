-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/props/sh_cfg.lua
function Tokens.Props.Load()
end

Tokens.CFG.PropPacks = { -- prop packs
    ["Sims 3 Furniture Props"] = "sims3props" -- workshop name and folder name on server
}

Tokens.Props.Items = {
    Tokens.Props.Create({
        id = "sims3props",
        name = "Sims Props",
        category = "Misc",
        price = 5,
        save = true,
        model = "models/sims3props/telev.mdl",
        timeActive = 0,
        canSell = true
    }),
    Tokens.Props.Create({
        id = "5props",
        name = "+5 Prop Limit",
        category = "Misc",
        price = 40,
        save = true,
        model = "models/hunter/blocks/cube025x025x025.mdl",
        propsAdded = 5,
        timeActive = 0,
        canSell = true
    }),
    Tokens.Props.Create({
        id = "10props",
        name = "+10 Prop Limit",
        category = "Misc",
        price = 80,
        save = true,
        model = "models/hunter/blocks/cube025x025x025.mdl",
        timeActive = 0,
        propsAdded = 10,
        canSell = true
    }),
    Tokens.Props.Create({
        id = "20props",
        name = "+20 Prop Limit",
        category = "Misc",
        price = 180,
        save = true,
        model = "models/hunter/blocks/cube025x025x025.mdl",
        timeActive = 0,
        propsAdded = 20,
        canSell = true
    }),
    Tokens.Props.Create({
        id = "40props",
        name = "+40 Prop Limit",
        category = "Misc",
        price = 340,
        save = true,
        model = "models/hunter/blocks/cube025x025x025.mdl",
        timeActive = 0,
        propsAdded = 40,
        canSell = true
    })
}
