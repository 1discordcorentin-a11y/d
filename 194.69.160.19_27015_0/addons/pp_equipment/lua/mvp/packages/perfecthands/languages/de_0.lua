-- oink.industries
-- lua source: addons/pp_equipment/lua/mvp/packages/perfecthands/languages/de.lua
local l = {}

l["section.perfecthands"] = "Perfdect Hands"
l["section.ph_appearance"] = "Aussehen"
l["section.ph_appearance.appearance"] = "Aussehen"
l["section.ph_animations"] = "Animationen"
l["section.ph_animations.animations"] = "Animationssystem"
l["section.ph_interactions"] = "Interaktion"
l["section.ph_interactions.interactions"] = "Interaktionssystem"

l["value.phands.useIcons"] = "Symbole verwenden"
l["value.phands.useIcons.description"] = "Wenn aktiviert, werden Animationen mit Symbolen statt Text angezeigt."
l["value.phands.useModels"] = "Spielermodelle verwenden"
l["value.phands.useModels.description"] = "Wenn aktiviert, werden für Animationen Spielermodelle verwendet. Kann die FPS stark beeinträchtigen. Designs werden ignoriert."
l["value.phands.iconsTheme"] = "Symbolthema"
l["value.phands.iconsTheme.description"] = "Das Thema der verwendeten Symbole."

l["value.phands.hintMargin"] = "Hinweisabstand"
l["value.phands.hintMargin.description"] = "Steuert den Abstand für den Hinweistext."

l["value.phands.useAnimations"] = "Animationen aktivieren"
l["value.phands.useAnimations.description"] = "Aktiviert oder deaktiviert das Animationssystem."
l["value.phands.animationAllowFreelook"] = "Freies Umschauen erlauben"
l["value.phands.animationAllowFreelook.description"] = "Erlaubt dem Spieler, sich während einer Animation frei umzusehen."
l["value.phands.animationSpeed"] = "Animationsgeschwindigkeit"
l["value.phands.animationSpeed.description"] = "Die Wiedergabegeschwindigkeit der Animationen."
l["value.phands.animationVelocityCutoff"] = "Geschwindigkeitsgrenze für Animationen"
l["value.phands.animationVelocityCutoff.description"] = "Legt die maximale Geschwindigkeit fest, bei der Animationen abgespielt werden. Überschreitet der Spieler diesen Wert, wird die Animation nicht abgespielt."

l["value.phands.useInteractions"] = "Interaktionen aktivieren"
l["value.phands.useInteractions.description"] = "Aktiviert oder deaktiviert das Interaktionssystem."
l["value.phands.interactionDistance"] = "Interaktionsreichweite"
l["value.phands.interactionDistance.description"] = "Die Entfernung, aus der der Spieler mit Objekten interagieren kann."
l["value.phands.interactionWeightMultiplier"] = "Gewichtsmultiplikator für Interaktionen"
l["value.phands.interactionWeightMultiplier.description"] = "Steuert den Gewichtsmultiplikator des Interaktionssystems. Beeinflusst, wie schwer sich Objekte beim Halten anfühlen."

l["phands.name"] = "Hände"

l["phands.mouse_buttons.MOUSE1"] = "LMT"
l["phands.mouse_buttons.MOUSE2"] = "RMT"
l["phands.mouse_buttons.MOUSE3"] = "MMT"

l["phands.hint.drag"] = "Halte {{btn:%s}} gedrückt, um dieses Objekt zu greifen."
l["phands.hint.rmb"] = "Drücke {{btn:%s}}, um das Animationsmenü zu öffnen."
l["phands.hint.rmb.stop"] = "Drücke {{btn:%s}} oder {{btn:%s}}, um die Animation zu beenden."
l["phands.hint.freelook"] = "Halte {{btn:%s}} gedrückt, um dich frei umzusehen."

l["phands.cant_use_animation"] = "Du kannst die Animation \"%s\" derzeit nicht verwenden."

l["phands.animation.surrender"] = "Ergeben"
l["phands.animation.surrender.description"] = "Du hebst die Hände und ergibst dich deinem Schicksal."
l["phands.animation.armsinfront"] = "Arme vor dem Körper"
l["phands.animation.armsinfront.description"] = "Du hältst deine Arme vor dir."
l["phands.animation.armsbehind"] = "Arme hinter dem Rücken"
l["phands.animation.armsbehind.description"] = "Du legst deine Arme hinter den Rücken."
l["phands.animation.armsbehindhead"] = "Arme hinter dem Kopf"
l["phands.animation.armsbehindhead.description"] = "Du legst deine Arme hinter den Kopf."
l["phands.animation.armsonbelt"] = "Hände am Gürtel"
l["phands.animation.armsonbelt.description"] = "Du legst deine Hände an deinen Gürtel."
l["phands.animation.comlink"] = "Komlink"
l["phands.animation.comlink.description"] = "Du benutzt deinen Komlink."
l["phands.animation.hololink"] = "Hololink"
l["phands.animation.hololink.description"] = "Du benutzt deinen Hololink."
l["phands.animation.highfive"] = "High Five"
l["phands.animation.highfive.description"] = "Du hebst deine Hand für ein High Five."
l["phands.animation.point"] = "Zeigen"
l["phands.animation.point.description"] = "Du zeigst auf etwas."
l["phands.animation.salute"] = "Salutieren"
l["phands.animation.salute.description"] = "Du salutierst."
l["phands.animation.pensive"] = "Nachdenklich"
l["phands.animation.pensive.description"] = "Du wirkst nachdenklich."
l["phands.animation.typing"] = "Tippen"
l["phands.animation.typing.description"] = "Du tippst auf einer Tastatur."
l["phands.animation.middlefinger"] = "Mittelfinger"
l["phands.animation.middlefinger.description"] = "Du zeigst jemandem den Mittelfinger."
l["phands.animation.attention"] = "Achtung"
l["phands.animation.attention.description"] = "Du stehst stramm."
l["phands.animation.kneel"] = "Niederknien"
l["phands.animation.kneel.description"] = "Du gehst auf ein Knie."

return l

