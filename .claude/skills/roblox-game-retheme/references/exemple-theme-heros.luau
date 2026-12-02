--[[
	ReplicatedStorage.Shared.Themes.Heros  (ModuleScript)
	Thème « Héros » — exemple de correspondance animaux -> héros, contenu 100 % original.
	Noms d'exemple : passer la checklist IP (recherche web de chaque nom) avant publication.
	Promesse : recruter des héros de plus en plus puissants, du vigile de quartier à l'entité cosmique.
]]

return {
	meta = { title = "Ascension des Capes" },

	palette = {
		bg = Color3.fromRGB(12, 14, 32),
		panel = Color3.fromRGB(26, 30, 64),
		panelAlt = Color3.fromRGB(38, 44, 90),
		primary = Color3.fromRGB(40, 200, 255),
		secondary = Color3.fromRGB(255, 200, 40),
		accent = Color3.fromRGB(255, 60, 160),
		text = Color3.fromRGB(245, 248, 255),
		textDim = Color3.fromRGB(160, 170, 210),
		success = Color3.fromRGB(70, 230, 140),
		danger = Color3.fromRGB(255, 70, 90),
		stroke = Color3.fromRGB(6, 8, 20),
		soft = Color3.fromRGB(60, 230, 255),
		premium = Color3.fromRGB(200, 120, 255),
	},

	gradients = {
		button = { Color3.fromRGB(70, 220, 255), Color3.fromRGB(20, 140, 230) },
		gold = { Color3.fromRGB(255, 230, 120), Color3.fromRGB(240, 150, 30) },
	},

	rarityColors = {
		r1 = Color3.fromRGB(150, 160, 180), -- Recrue : acier
		r2 = Color3.fromRGB(70, 220, 120), -- Justicier
		r3 = Color3.fromRGB(40, 170, 255), -- Gardien
		r4 = Color3.fromRGB(190, 80, 255), -- Titan
		r5 = Color3.fromRGB(255, 200, 40), -- Cosmique
	},

	fonts = {
		title = Enum.Font.LuckiestGuy,
		body = Enum.Font.GothamMedium,
		number = Enum.Font.GothamBlack,
	},

	images = {
		soft = "",
		premium = "",
		menu_units = "",
		menu_gacha = "",
		menu_upgrades = "",
		menu_rebirth = "",
		menu_zones = "",
	},

	sounds = { click = "", buy = "", error = "", roll = "", rare = "", unlock = "" },

	lighting = { ClockTime = 19.5, Brightness = 2 },

	strings = {
		["currency.soft"] = "Énergie",
		["currency.premium"] = "Éclats",
		["leaderstats.soft"] = "Énergie",
		["leaderstats.rebirths"] = "Ascensions",
		["hud.per_second"] = "+%s/s",
		["menu.units"] = "Héros",
		["menu.gacha"] = "Éveil",
		["menu.upgrades"] = "QG",
		["menu.rebirth"] = "Ascension",
		["menu.zones"] = "Secteurs",
		["starter.title"] = "Choisis ton premier héros",
		["starter.pick"] = "Recruter",
		["units.title"] = "Mes héros",
		["units.equip"] = "Déployer",
		["units.equipped"] = "En mission",
		["units.buy"] = "Recruter",
		["units.gacha_only"] = "Éveil",
		["units.income"] = "+%s/s",
		["upgrades.title"] = "Quartier général",
		["upgrades.level"] = "Niv. %d",
		["upgrades.max"] = "MAX",
		["upgrades.buy"] = "Améliorer",
		["upgrades.buy_max"] = "Max",
		["gacha.title"] = "Capsules d'éveil",
		["gacha.roll"] = "x%d",
		["gacha.odds"] = "Chances",
		["gacha.result"] = "Éveillé :",
		["rebirth.title"] = "Ascension",
		["rebirth.desc"] = "Repars de zéro, revient plus fort pour toujours.",
		["rebirth.mult"] = "Puissance : x%s → x%s",
		["rebirth.button"] = "S'élever",
		["rebirth.cost"] = "Coût : %s",

		["zones.title"] = "Secteurs",
		["zones.unlock"] = "Libérer",
		["zones.unlocked"] = "Libéré",
		["zones.mult"] = "Énergie x%s",
		["zones.cost"] = "%s",
		["common.close"] = "X",
		["err.funds"] = "Pas assez d'énergie !",
		["err.max"] = "Entraînement maximal.",
		["err.inventory_full"] = "QG plein.",
		["err.zone_locked"] = "Secteur verrouillé.",
		["err.too_far"] = "Rapproche-toi.",
		["err.invalid"] = "Action impossible.",
		["err.loading"] = "Chargement…",
		["err.rate"] = "Doucement, héros !",
		["err.server"] = "Erreur, réessaie.",
		["ok.unlocked"] = "Secteur libéré !",
		["ok.rebirth"] = "Ascension réussie !",
		["sys.load_error"] = "Impossible de charger ta sauvegarde (%s). Réessaie dans quelques minutes.",
	},

	rarities = { r1 = "Recrue", r2 = "Justicier", r3 = "Gardien", r4 = "Titan", r5 = "Cosmique" },

	units = {
		u01 = { name = "Vigile de Quartier", desc = "Patrouille sa rue, lampe torche au poing.", icon = "", model = "u01" },
		u02 = { name = "Coursière Éclair", desc = "Livre plus vite que son ombre.", icon = "", model = "u02" },
		u03 = { name = "Mécano Blindé", desc = "Une armure bricolée au garage.", icon = "", model = "u03" },
		u04 = { name = "Capitaine Néon", desc = "Ses poings brillent dans la nuit.", icon = "", model = "u04" },
		u05 = { name = "Dame Gravité", desc = "Fait léviter les voitures mal garées.", icon = "", model = "u05" },
		u06 = { name = "Sentinelle Ardente", desc = "Un bouclier de flammes bleues.", icon = "", model = "u06" },
		u07 = { name = "Brise-Tempête", desc = "Commande la foudre au-dessus des docks.", icon = "", model = "u07" },
		u08 = { name = "Colosse d'Obsidienne", desc = "Un géant de roche volcanique.", icon = "", model = "u08" },
		u09 = { name = "Entité Aurore", desc = "Venue d'au-delà des étoiles.", icon = "", model = "u09" },
	},

	upgrades = {
		up_income = { name = "Entraînement", desc = "+10 % d'énergie par niveau" },
		up_luck = { name = "Instinct", desc = "+5 % de chance d'éveil rare par niveau" },
	},

	gacha = {
		cap1 = { name = "Capsule d'éveil", desc = "" },
		cap2 = { name = "Capsule cosmique", desc = "" },
	},

	zones = {
		z1 = { name = "Quartier Néon", color = Color3.fromRGB(40, 40, 70), material = Enum.Material.Asphalt },
		z2 = { name = "Docks Rouillés", color = Color3.fromRGB(110, 80, 60), material = Enum.Material.CorrodedMetal },
		z3 = { name = "Station Orbitale", color = Color3.fromRGB(190, 200, 220), material = Enum.Material.DiamondPlate },
	},

	gamepasses = {
		gp_x2income = { name = "Double Énergie" },
		gp_luck = { name = "Instinct héroïque" },
	},

	products = {
		dp_soft_small = { name = "Batterie d'énergie" },
	},
}
