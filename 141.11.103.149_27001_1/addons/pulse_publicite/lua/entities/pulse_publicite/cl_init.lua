-- oink.industries
-- lua source: addons/pulse_publicite/lua/entities/pulse_publicite/cl_init.lua
include("shared.lua")

--[[---------------------------------------------------------
    Texte 3D sur la cabine.
    Je n'ai pas pu tester l'orientation exacte du modèle, donc tout se règle
    en jeu avec ces commandes (à taper dans la console) :

      pulse_pub_ox     avance / recule le texte (sortir du plastique)
      pulse_pub_oy     décale gauche / droite
      pulse_pub_oz     monte / descend
      pulse_pub_rot    0 1 2 3 = change la face de la cabine utilisée
      pulse_pub_scale  taille du texte
      pulse_pub_debug  1 = affiche les axes (rouge = sens du texte, bleu = face)

    Quand c'est bon, tu reportes tes valeurs dans les defaults ci-dessous.
-----------------------------------------------------------]]

local cv_ox    = CreateClientConVar("pulse_pub_ox",    "6",    true, false)
local cv_oy    = CreateClientConVar("pulse_pub_oy",    "0",    true, false)
local cv_oz    = CreateClientConVar("pulse_pub_oz",    "50.30", true, false)
local cv_rot   = CreateClientConVar("pulse_pub_rot",   "0",    true, false)
local cv_scale = CreateClientConVar("pulse_pub_scale", "0.04", true, false)
local cv_debug = CreateClientConVar("pulse_pub_debug", "0",    false, false)

surface.CreateFont("PULSE_PUB_3D_Title", { font = "Roboto", size = 64, weight = 800, extended = true })
surface.CreateFont("PULSE_PUB_3D_Price", { font = "Roboto", size = 30, weight = 600, extended = true })
surface.CreateFont("PULSE_PUB_3D_Hint",  { font = "Roboto", size = 22, weight = 500, extended = true })

local DRAW_DIST = 600 ^ 2
local HINT_DIST = 150 ^ 2

function ENT:Draw()
    self:DrawModel()

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local distSqr = lp:GetPos():DistToSqr(self:GetPos())
    if distSqr > DRAW_DIST then return end

    local rot = cv_rot:GetInt() * 90

    -- position : décalage exprimé dans le repère de la cabine
    local off = Vector(cv_ox:GetFloat(), cv_oy:GetFloat(), cv_oz:GetFloat())
    off:Rotate(Angle(0, rot, 0))
    local pos = self:LocalToWorld(off)

    -- orientation : le texte regarde vers l'avant de la cabine (+ rotation choisie)
    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Up(), 90 + rot)
    ang:RotateAroundAxis(ang:Forward(), 90)

    if cv_debug:GetBool() then
        render.DrawLine(pos, pos + ang:Forward() * 6, Color(255, 0, 0), true) -- sens de lecture
        render.DrawLine(pos, pos + ang:Up() * 6, Color(0, 0, 255), true)      -- face (normale)
    end

    local C = PULSE_PUB or {}
    local priceTxt = "Prix de la publicité : " .. (C.Price or 70) .. "$"

    cam.Start3D2D(pos, ang, cv_scale:GetFloat())
        surface.SetFont("PULSE_PUB_3D_Price")
        local pw = surface.GetTextSize(priceTxt)
        local w  = math.max(pw, 260) + 50
        local h  = 150

        draw.RoundedBox(12, -w / 2, -10, w, h, Color(10, 8, 16, 235))
        surface.SetDrawColor(C.Accent or Color(150, 90, 255))
        surface.DrawRect(-w / 2 + 14, -10, w - 28, 3)

        draw.SimpleText("Publicité", "PULSE_PUB_3D_Title", 0, 0, C.Accent or Color(150, 90, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(priceTxt, "PULSE_PUB_3D_Price", 0, 76, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        if distSqr < HINT_DIST then
            draw.SimpleText("Appuie sur E", "PULSE_PUB_3D_Hint", 0, 114, Color(150, 150, 165), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    cam.End3D2D()
end

