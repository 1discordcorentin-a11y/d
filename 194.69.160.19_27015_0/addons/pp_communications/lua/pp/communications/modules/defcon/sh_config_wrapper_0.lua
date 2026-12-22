-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/defcon/sh_config_wrapper.lua
function RDV.DEFCON.Config()
    local cfg = {
        SOUND = "buttons/blip1.wav",
        Adjustment = {W = 0, H = 0},
        STAFF = {},
        PREFIX = {Appension = "STATUT", Color = Color(0, 210, 230)},
        MODEL = "models/props_lab/console01b.mdl",
        COMMAND = "/code",
        ShowChanger = true
    }

    function cfg:AddDefcon(id, values)
        id = tonumber(id)
        if id == nil or not istable(values) then return end
        RDV.DEFCON.LIST[id] = values
    end

    function cfg:SetAdjustment(values)
        if not istable(values) then return end
        self.Adjustment = {W = tonumber(values.W) or 0, H = tonumber(values.H) or 0}
    end

    function cfg:SetSound(soundPath)
        self.SOUND = tostring(soundPath or self.SOUND)
    end

    function cfg:SetPrefix(values)
        if not istable(values) then return end
        self.PREFIX = {
            Appension = tostring(values.Appension or "STATUT"),
            Color = IsColor(values.Color) and values.Color or Color(0, 210, 230)
        }
    end

    function cfg:SetAdmins(groups)
        self.STAFF = {}
        for _, group in ipairs(groups or {}) do
            self.STAFF[string.lower(tostring(group))] = true
        end
    end

    function cfg:SetModel(model)
        self.MODEL = tostring(model or self.MODEL)
    end

    function cfg:DisplayChanger(enabled)
        self.ShowChanger = enabled ~= false
    end

    function cfg:SetCommand(command)
        command = string.Trim(tostring(command or ""))
        if command ~= "" then self.COMMAND = command end
    end

    RDV.DEFCON.CFG = cfg
    return cfg
end

