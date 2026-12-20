-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/zmlab/sh/zmlab_enttable.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839

zmlab = zmlab or {}
zmlab.f = zmlab.f or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864


-- List of all the zmlab Entities on the server
if zmlab.EntList == nil then
	zmlab.EntList = {}
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1bbec087da02709c8c9af9e10051a2d4e355eb3eb70aad1a918c94ae3e872bc0
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f6244d299fb5b9238406aecb708c65decf8a9547f8074bf76fd4ec2ecf678467
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f6244d299fb5b9238406aecb708c65decf8a9547f8074bf76fd4ec2ecf678467

function zmlab.f.EntList_Add(ent)
	table.insert(zmlab.EntList, ent)
end

