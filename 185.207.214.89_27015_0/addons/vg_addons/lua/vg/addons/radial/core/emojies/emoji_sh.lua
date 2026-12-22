-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/radial/core/emojies/emoji_sh.lua
local radialMenu = vg.addons.radialMenu
radialMenu.emojis = {}

local data = {
    { name = 'Ржака', file = 'Rolling on the Floor Laughing.png', sound = 'https://www.myinstants.com/media/sounds/cartoon-high-pitched-laugh-sound-effect.mp3' },
    { name = 'Дьявол', file = 'Angry Face with Horns.png', sound = 'https://www.myinstants.com/media/sounds/mk-evil-laugh.mp3' },
    { name = 'Тревога', file = 'Anxious Face with Sweat.png', sound = 'https://www.myinstants.com/media/sounds/3-metal-gear-solid-alert.mp3' },
    { name = 'Сдержал слёзы', file = 'Face Holding Back Tears.png', sound = 'https://www.myinstants.com/media/sounds/tf_nemesis.mp3' },
    { name = 'Ухмылка', file = 'Cat with Wry Smile.png', sound = 'https://www.myinstants.com/media/sounds/cat-purr.mp3' },
    { name = 'Клоун', file = 'Clown Face.png', sound = 'https://www.myinstants.com/media/sounds/clown-horn-short.mp3' },
    { name = 'Какашка', file = 'Pile of Poo.png', sound = 'https://www.myinstants.com/media/sounds/perfect-fart.mp3' },
    { name = 'Обезьянка', file = 'See-No-Evil Monkey.png', sound = 'https://www.myinstants.com/media/sounds/bruh-sound-effect_WstdzdM.mp3' },
    { name = 'Череп', file = 'Skull and Crossbones.png', sound = 'https://www.myinstants.com/media/sounds/roblox-death-sound_1_DTdcw6q.mp3' },
    { name = 'Дурак', file = 'Zany Face.png', sound = 'https://www.myinstants.com/media/sounds/boink-classic-meme.mp3' },
}

for i, v in ipairs(data) do
    radialMenu.emojis[i] = {
        name = v.name,
        url = ('https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Smilies/' .. v.file:gsub(' ', '%%20')),
        sound = v.sound,
    }
end
