-- oink.industries
-- lua source: addons/pp_equipment/lua/mvp/packages/perfecthands/languages/fr.lua
local l = {}

l["section.perfecthands"] = "Perfect Hands"
l["section.ph_appearance"] = "Apparence"
l["section.ph_appearance.appearance"] = "Apparence"
l["section.ph_animations"] = "Animations"
l["section.ph_animations.animations"] = "Système d'animations"
l["section.ph_interactions"] = "Interactions"
l["section.ph_interactions.interactions"] = "Système d'interactions"

l["value.phands.useIcons"] = "Utiliser les icônes"
l["value.phands.useIcons.description"] = "Si cette option est activée, les animations utiliseront des icônes. Sinon, elles utiliseront du texte."
l["value.phands.useModels"] = "Utiliser les modèles des joueurs"
l["value.phands.useModels.description"] = "Affiche un aperçu animé de votre personnage au centre de la roue."
l["value.phands.iconsTheme"] = "Thème des icônes"
l["value.phands.iconsTheme.description"] = "Le thème des icônes."
l["value.phands.hintMargin"] = "Marge du texte d'aide"
l["value.phands.hintMargin.description"] = "Contrôle la marge du texte d'aide."

l["value.phands.useAnimations"] = "Activer les animations"
l["value.phands.useAnimations.description"] = "Active ou désactive le système d'animations."
l["value.phands.animationAllowFreelook"] = "Autoriser la vue libre"
l["value.phands.animationAllowFreelook.description"] = "Autorise le joueur à regarder librement pendant les animations."
l["value.phands.animationSpeed"] = "Vitesse des animations"
l["value.phands.animationSpeed.description"] = "La vitesse des animations."
l["value.phands.animationVelocityCutoff"] = "Seuil de vitesse des animations"
l["value.phands.animationVelocityCutoff.description"] = "Contrôle la vitesse maximale à laquelle l'animation peut se jouer. Si la vitesse du joueur dépasse cette valeur, l'animation ne se jouera pas."

l["value.phands.useInteractions"] = "Activer les interactions"
l["value.phands.useInteractions.description"] = "Active ou désactive le système d'interactions."
l["value.phands.interactionDistance"] = "Distance d'interaction"
l["value.phands.interactionDistance.description"] = "La distance à laquelle le joueur peut interagir avec les objets."
l["value.phands.interactionWeightMultiplier"] = "Multiplicateur de poids des interactions"
l["value.phands.interactionWeightMultiplier.description"] = "Contrôle le multiplicateur de poids du système d'interactions. Cela influence la sensation de lourdeur des objets lorsque le joueur les tient."

l["phands.name"] = "Mains"

l["phands.mouse_buttons.MOUSE1"] = "Clic gauche"
l["phands.mouse_buttons.MOUSE2"] = "Clic droit"
l["phands.mouse_buttons.MOUSE3"] = "Clic molette"

l["phands.hint.drag"] = "Maintenez {{btn:%s}} pour saisir cet objet."
l["phands.hint.rmb"] = "Appuyez sur {{btn:%s}} pour ouvrir le menu des animations."
l["phands.hint.rmb.stop"] = "Appuyez sur {{btn:%s}} ou sur {{btn:%s}} pour arrêter l'animation."
l["phands.hint.freelook"] = "Maintenez {{btn:%s}} pour regarder librement."

l["phands.cant_use_animation"] = "Vous ne pouvez pas utiliser l'animation \"%s\" pour le moment."

l["phands.animation.surrender"] = "Se rendre"
l["phands.animation.surrender.description"] = "Vous levez les mains et acceptez votre sort."
l["phands.animation.armsinfront"] = "Bras devant"
l["phands.animation.armsinfront.description"] = "Vous placez vos bras devant vous."
l["phands.animation.armsbehind"] = "Bras derrière"
l["phands.animation.armsbehind.description"] = "Vous placez vos bras derrière vous."
l["phands.animation.armsbehindhead"] = "Bras derrière la tête"
l["phands.animation.armsbehindhead.description"] = "Vous placez vos bras derrière votre tête."
l["phands.animation.armsonbelt"] = "Mains à la ceinture"
l["phands.animation.armsonbelt.description"] = "Vous placez vos mains sur votre ceinture."
l["phands.animation.comlink"] = "Montre"
l["phands.animation.comlink.description"] = "Vous regardez votre montre."
l["phands.animation.hololink"] = "Tendre"
l["phands.animation.hololink.description"] = "Vous tendez quelque chose."
l["phands.animation.highfive"] = "High five"
l["phands.animation.highfive.description"] = "Vous levez la main pour taper dans celle de quelqu'un."
l["phands.animation.point"] = "Pointer"
l["phands.animation.point.description"] = "Vous pointez quelque chose du doigt."
l["phands.animation.salute"] = "Salut militaire"
l["phands.animation.salute.description"] = "Vous faites un salut militaire."
l["phands.animation.pensive"] = "Pensif"
l["phands.animation.pensive.description"] = "Vous avez l'air pensif."
l["phands.animation.typing"] = "Écrire"
l["phands.animation.typing.description"] = "Vous tapez sur un clavier."
l["phands.animation.middlefinger"] = "Doigt d'honneur"
l["phands.animation.middlefinger.description"] = "Vous faites un doigt d'honneur à quelqu'un."
l["phands.animation.attention"] = "Garde-à-vous"
l["phands.animation.attention.description"] = "Vous vous tenez au garde-à-vous."
l["phands.animation.kneel"] = "S'agenouiller"
l["phands.animation.kneel.description"] = "Vous posez un genou à terre."

l["phands.animation.dance"] = "Danser"
l["phands.animation.robot"] = "Danse du robot"
l["phands.animation.muscle"] = "Montrer ses muscles"
for _, id in ipairs({"dance", "robot", "muscle"}) do
    l["phands.animation." .. id .. ".description"] = "Vous pouvez vous déplacer pendant cette animation."
end

return l

