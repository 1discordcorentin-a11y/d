-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/shared/sh_pp_native_effects.lua
-- Adaptation de positions uniquement : le moteur GMod dessine les effets.
-- Aucun modèle de douille, objet physique ni système de particules du pack.
if CLIENT then
    CreateClientConVar("arc9_native_shell_others", "0", true, false,
        "Afficher les douilles natives des autres joueurs.", 0, 1)
end

function ARC9.GetNativeShellEffect(ammo)
    ammo = string.lower(ammo or "")
    if ammo == "buckshot" then return "ShotgunShellEject" end
    if ammo == "pistol" or ammo == "357" then return "ShellEject" end
    return "RifleShellEject"
end

local function attachment(weapon, index, kind)
    local owner, localPlayer = weapon:GetOwner(), LocalPlayer()
    if not IsValid(owner) or not IsValid(localPlayer) then return end
    local world = owner != localPlayer or localPlayer:ShouldDrawLocalPlayer()
    local model = world and weapon:GetWM() or weapon:GetVM()
    if kind == "muzzle" and weapon.GetMuzzleDevice then
        local device = weapon:GetMuzzleDevice(world)
        if IsValid(device) then model = device end
    end
    if not IsValid(model) then model = weapon end
    if world then
        local named = model:LookupAttachment(kind == "muzzle" and "muzzle" or "shell")
        index = named and named > 0 and named or 1
    end
    local transform = model:GetAttachment(index or 1)
    if not transform then return end
    return model, transform, world
end

function ARC9.EmitNativeMuzzle(weapon, index)
    if not CLIENT or not IsValid(weapon) then return end
    local other = weapon:GetOwner() != LocalPlayer()
    local setting = GetConVar("arc9_muzzle_others")
    if other and (not setting or not setting:GetBool()) then return end
    if weapon:GetProcessedValue("NoMuzzleEffect", true)
        or weapon:GetProcessedValue("NoFlash", true)
        or weapon:GetProcessedValue("Silencer", true) then return end
    local model, transform = attachment(weapon, index, "muzzle")
    if not transform then return end
    local data = EffectData()
    data:SetEntity(model)
    data:SetOrigin(transform.Pos)
    data:SetAngles(transform.Ang)
    data:SetScale(1)
    util.Effect("MuzzleEffect", data, true, true)
end

function ARC9.EmitNativeShell(weapon, index)
    if not CLIENT or not IsValid(weapon) then return end
    if weapon:GetProcessedValue("NoShellEject", true) then return end
    if weapon:GetOwner() != LocalPlayer() then
        local setting = GetConVar("arc9_native_shell_others")
        if not setting or not setting:GetBool() then return end
    end
    local model, transform = attachment(weapon, index, "shell")
    if not transform then return end
    local data = EffectData()
    data:SetEntity(model)
    data:SetOrigin(transform.Pos)
    data:SetAngles(transform.Ang)
    local ammo = weapon:GetProcessedValue("Ammo", true)
        or (weapon.Primary and weapon.Primary.Ammo)
    util.Effect(ARC9.GetNativeShellEffect(ammo), data, true, true)
end

