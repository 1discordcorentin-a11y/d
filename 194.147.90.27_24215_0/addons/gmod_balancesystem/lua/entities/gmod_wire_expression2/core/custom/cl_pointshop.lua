-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/entities/gmod_wire_expression2/core/custom/cl_pointshop.lua
CreateClientConVar("classicbox_pointsfunctions","0",true,true,"DANGER! Enables points sending via chips. Do not enable this if you don't know what you're doing!")

E2Helper.Descriptions["getPoints(e:)"]="Returns the number of points the player has"
E2Helper.Descriptions["hasShopItem(e:s)"]="Returns 1 if the player has the item, 0 if not"
E2Helper.Descriptions["sendPoints(e:n)"]='Sends a certain amount of points to the player. The client must enable this in the console with "classicbox_pointsfunctions 1"'
E2Helper.Descriptions["requestPoints(e:)"]='Requests a certain amount of points from the player. The client must enable this in the console with "classicbox_pointsfunctions 1"'
