-- oink.industries
-- lua source: addons/pp_equipment/lua/mvp/packages/perfecthands/languages/en.lua
local l = {}

l["section.perfecthands"] = "Perfect Hands"
l["section.ph_appearance"] = "Appearance"
l["section.ph_appearance.appearance"] = "Appearance"
l["section.ph_animations"] = "Animation"
l["section.ph_animations.animations"] = "Animations System"
l["section.ph_interactions"] = "Interaction"
l["section.ph_interactions.interactions"] = "Interactions System"

l["value.phands.useIcons"] = "Use Icons"
l["value.phands.useIcons.description"] = "If enabled, animations will be using icons, otherwise they will use text."
l["value.phands.useModels"] = "Use Player Models"
l["value.phands.useModels.description"] = "If enabled, animations will be using player model, FPS heavy. Themes will be ignored."
l["value.phands.iconsTheme"] = "Icons Theme"
l["value.phands.iconsTheme.description"] = "The theme of the icons."

l["value.phands.hintMargin"] = "Hint Margin"
l["value.phands.hintMargin.description"] = "Controls the margin for the hint text."

l["value.phands.useAnimations"] = "Enable Animations"
l["value.phands.useAnimations.description"] = "Enable or disable the animation system."
l["value.phands.animationAllowFreelook"] = "Allow Freelook"
l["value.phands.animationAllowFreelook.description"] = "Allow the player to freelook while playing animations."
l["value.phands.animationSpeed"] = "Animation Speed"
l["value.phands.animationSpeed.description"] = "The speed of the animations."
l["value.phands.animationVelocityCutoff"] = "Animation Velocity Cutoff"
l["value.phands.animationVelocityCutoff.description"] = "Controls the maximum velocity at which the animation will play. If the player's velocity is higher than this value, the animation will not play."

l["value.phands.useInteractions"] = "Enable Interactions"
l["value.phands.useInteractions.description"] = "Enable or disable the interaction system."
l["value.phands.interactionDistance"] = "Interaction Distance"
l["value.phands.interactionDistance.description"] = "The distance at which the player can interact with objects."
l["value.phands.interactionWeightMultiplier"] = "Interaction Weight Multiplier"
l["value.phands.interactionWeightMultiplier.description"] = "Controls the weight multiplier for the interaction system. This will affect how heavy the objects feel when the player is holding them."

l["phands.name"] = "Hands"

l["phands.mouse_buttons.MOUSE1"] = "LMB"
l["phands.mouse_buttons.MOUSE2"] = "RMB"
l["phands.mouse_buttons.MOUSE3"] = "MMB"

l["phands.hint.drag"] = "Press and hold {{btn:%s}} to grab this entity."
l["phands.hint.rmb"] = "Press {{btn:%s}} to open animations menu."
l["phands.hint.rmb.stop"] = "Press {{btn:%s}} or {{btn:%s}} button to stop the animation."
l["phands.hint.freelook"] = "Hold {{btn:%s}} button to freelook."

l["phands.cant_use_animation"] = "You can't use \"%s\" animation right now."

l["phands.animation.surrender"] = "Surrender"
l["phands.animation.surrender.description"] = "You raise your hands and accept your fate."
l["phands.animation.armsinfront"] = "Arms in front"
l["phands.animation.armsinfront.description"] = "You put your arms in front of you."
l["phands.animation.armsbehind"] = "Arms behind"
l["phands.animation.armsbehind.description"] = "You put your arms behind you."
l["phands.animation.armsbehindhead"] = "Arms behind head"
l["phands.animation.armsbehindhead.description"] = "You put your arms behind your head."
l["phands.animation.armsonbelt"] = "Arms on belt"
l["phands.animation.armsonbelt.description"] = "You put your arms on your belt."
l["phands.animation.comlink"] = "Comlink"
l["phands.animation.comlink.description"] = "You use your comlink."
l["phands.animation.hololink"] = "Hololink"
l["phands.animation.hololink.description"] = "You use your hololink."
l["phands.animation.highfive"] = "High five"
l["phands.animation.highfive.description"] = "You raise your hand for a high five."
l["phands.animation.point"] = "Point"
l["phands.animation.point.description"] = "You point at something."
l["phands.animation.salute"] = "Salute"
l["phands.animation.salute.description"] = "You salute."
l["phands.animation.pensive"] = "Pensive"
l["phands.animation.pensive.description"] = "You look pensive."
l["phands.animation.typing"] = "Typing"
l["phands.animation.typing.description"] = "You type on a keyboard."
l["phands.animation.middlefinger"] = "Middle Finger"
l["phands.animation.middlefinger.description"] = "Show someone the middle finger."
l["phands.animation.attention"] = "Attention"
l["phands.animation.attention.description"] = "You stand at attention."
l["phands.animation.kneel"] = "Kneel Down"
l["phands.animation.kneel.description"] = "You kneel down on one knee."

l["phands.animation.dance"] = "Dance"
l["phands.animation.robot"] = "Robot dance"
l["phands.animation.muscle"] = "Show muscles"
for _, id in ipairs({"dance", "robot", "muscle"}) do
    l["phands.animation." .. id .. ".description"] = "Garry's Mod gesture with free movement and no automatic camera."
end

return l

