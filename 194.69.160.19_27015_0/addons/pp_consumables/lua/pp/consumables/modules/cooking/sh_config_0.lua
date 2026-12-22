-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/cooking/sh_config.lua
PPCooking.Config={
    PotModel="models/props_interiors/pot01a.mdl",
    CookSeconds=5, EatCooldown=3, Lifetime=600,
    MaxPerCook=8, MaxGlobal=80,

    Heal=0,
    EatSound="npc/barnacle/barnacle_crunch2.wav",

    Recipes={
        {id="chips",name="Chips",model="chipslays.mdl",snack=true,description="Une portion de chips salées."},
        {id="pretzel",name="Bretzel",model="pretzel.mdl",snack=true,description="Bretzel doré, prêt à partager."},
        {id="fries",name="Frites",model="mcdfrenchfries.mdl",snack=true,description="Frites croustillantes."},
        {id="sandwich",name="Sandwich",model="sandwich.mdl",snack=true,description="Sandwich garni."},
        {id="pizza_slice",name="Part de pizza",model="pizzaslice.mdl",snack=true,description="Une part chaude à emporter."},
        {id="donut",name="Donut",model="donut.mdl",snack=true,description="Beignet sucré."},
        {id="croissant",name="Croissant",model="croissant.mdl",snack=true,description="Viennoiserie croustillante."},
        {id="cookies",name="Cookies",model="cookies.mdl",snack=true,description="Biscuits pour accompagner le service."},
        {id="birthday_cake",name="Gâteau d'anniversaire entier",model="cake.mdl",snack=true,description="Un gâteau complet pour fêter un anniversaire, à partager au bar."},
        {id="steak",name="Steak grillé",model="steak2.mdl",description="Pièce de viande grillée."},
        {id="fish",name="Pavé de poisson",model="fishsteak.mdl",description="Poisson préparé en cuisine."},
        {id="burger",name="Burger",model="burgergtaiv.mdl",snack=true,description="Burger complet."},
        {id="hotdog",name="Hot-dog",model="hotdog.mdl",snack=true,description="Pain garni et saucisse grillée."},
        {id="calamari",name="Calamars frits",model="plate.mdl",snack=true,description="Anneaux de calamar frits, servis en assiette."},
        {id="chicken_wrap",name="Wrap au poulet",model="chicken_wrap.mdl",description="Poulet et garniture dans une galette."},
        {id="fried_chicken",name="Poulet croustillant",model="mcdfriedchickenlegs.mdl",description="Une portion de poulet frit."},
        {id="ribs",name="Travers grillés",model="meat_ribs.mdl",description="Travers de viande dorés."},
        {id="salmon",name="Saumon",model="salmon.mdl",description="Saumon préparé en cuisine."},
        {id="corn",name="Maïs chaud",model="corn.mdl",description="Épi de maïs à déguster."},
        {id="pizza",name="Pizza entière",model="pizza.mdl",description="Pizza chaude à partager."},
        {id="bacon",name="Bacon grillé",model="baconcooked.mdl",description="Tranches croustillantes."},
        {id="apple",name="Pomme",model="apple.mdl",description="Fruit frais."},
        {id="grapes",name="Raisin",model="grapes1.mdl",description="Une grappe de raisin."},
        {id="melon",name="Part de pastèque",model="watermelon_slice.mdl",description="Une tranche de pastèque fraîche."},
        {id="cake",name="Part de gâteau",model="cakeslice1.mdl",description="Dessert préparé par la cuisine."},
        {id="chocolatine",name="Pain au chocolat",model="chocolatine.mdl",description="Viennoiserie au chocolat."},
        {id="turkey",name="Cuisse de dinde",model="turkeyleg.mdl",description="Dinde rôtie."},
        {id="lobster",name="Homard",model="lobster.mdl",description="Homard préparé à la casserole."},
        {id="pancakes",name="Pancakes",model="pancakes.mdl",description="Pancakes pour le petit-déjeuner."}
    }
}

