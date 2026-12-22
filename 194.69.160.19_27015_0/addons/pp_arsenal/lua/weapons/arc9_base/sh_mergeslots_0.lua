-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_mergeslots.lua
function SWEP:BuildMergeSlots(tree)
    for i, slot in pairs(tree or {}) do
        if slot.ARC9RemovedSlot then slot.MergeSlotAddresses = nil continue end
        if slot.MergeSlots then
            slot.MergeSlotAddresses = {}

            for _, merge in pairs(slot.MergeSlots) do
                local mergeslot = tree[merge]

                if !mergeslot or mergeslot.ARC9RemovedSlot or !mergeslot.Address or !slot.Address then continue end

                mergeslot.MergeSlots = {i}
                mergeslot.MergeSlotAddresses = {slot.Address}

                table.insert(slot.MergeSlotAddresses, mergeslot.Address)
            end
        else
            slot.MergeSlotAddresses = nil
        end

        self:BuildMergeSlots(slot.SubAttachments)
    end
end
