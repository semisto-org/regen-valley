--[[
	ReplicatedStorage.Shared.Themes.Neutre  (ModuleScript)

	Thème « gabarit » : affiche des libellés neutres. Pour un nouveau thème, DUPLIQUER ce module,
	le renommer (ex. « Heros ») et remplir chaque clé depuis 03-theme-<nom>/correspondance.md.
	Mêmes clés obligatoires dans tous les thèmes : Theme.validate() signale les oublis au démarrage.

	Images : "rbxassetid://<id>" ou "" (pas d'image : l'UI affiche le texte seul).
	Sons   : "rbxassetid://<id>" ou "" (silence).
]]

return {
	meta = {
		title = "Jeu Neutre",
	},

	palette = {
		bg = Color3.fromRGB(18, 20, 28),
		panel = Color3.fromRGB(32, 36, 50),
		panelAlt = Color3.fromRGB(44, 49, 68),
		primary = Color3.fromRGB(82, 140, 255),
		secondary = Color3.fromRGB(255, 196, 64),
		accent = Color3.fromRGB(255, 92, 120),
		text = Color3.fromRGB(245, 247, 255),
		textDim = Color3.fromRGB(170, 176, 196),
		success = Color3.fromRGB(80, 210, 120),
		danger = Color3.fromRGB(235, 80, 80),
		stroke = Color3.fromRGB(10, 12, 18),
		soft = Color3.fromRGB(255, 210, 70),
		premium = Color3.fromRGB(120, 220, 255),
	},

	-- Dégradés optionnels (attribut ThemeGradient)
	gradients = {
		button = { Color3.fromRGB(110, 165, 255), Color3.fromRGB(60, 110, 235) },
		gold = { Color3.fromRGB(255, 225, 110), Color3.fromRGB(240, 160, 40) },
	},

	rarityColors = {
		r1 = Color3.fromRGB(170, 176, 190),
		r2 = Color3.fromRGB(90, 200, 110),
		r3 = Color3.fromRGB(70, 150, 255),
		r4 = Color3.fromRGB(175, 95, 255),
		r5 = Color3.fromRGB(255, 190, 40),
	},

	fonts = {
		title = Enum.Font.FredokaOne,
		body = Enum.Font.GothamMedium,
		number = Enum.Font.GothamBold,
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

	sounds = {
		click = "",
		buy = "",
		error = "",
		roll = "",
		rare = "",
		unlock = "",
	},

	-- Textes de l'UI (clé -> texte ; %s / %d acceptés)
	strings = {
		["currency.soft"] = "Pièces",
		["currency.premium"] = "Gemmes",
		["leaderstats.soft"] = "Pièces",
		["leaderstats.rebirths"] = "Rebirths",
		["hud.per_second"] = "+%s/s",
		["menu.units"] = "Unités",
		["menu.gacha"] = "Tirages",
		["menu.upgrades"] = "Améliorations",
		["menu.rebirth"] = "Rebirth",
		["menu.zones"] = "Zones",
		["starter.title"] = "Choisis ton unité",
		["starter.pick"] = "Choisir",
		["units.title"] = "Unités",
		["units.equip"] = "Équiper",
		["units.equipped"] = "Équipé",
		["units.buy"] = "Acheter",
		["units.gacha_only"] = "Tirage",
		["units.income"] = "+%s/s",
		["upgrades.title"] = "Améliorations",
		["upgrades.level"] = "Niv. %d",
		["upgrades.max"] = "MAX",
		["upgrades.buy"] = "Acheter",
		["upgrades.buy_max"] = "Max",
		["gacha.title"] = "Tirages",
		["gacha.roll"] = "x%d",
		["gacha.odds"] = "Probabilités",
		["gacha.result"] = "Obtenu !",
		["rebirth.title"] = "Rebirth",
		["rebirth.desc"] = "Recommence avec un multiplicateur permanent.",
		["rebirth.mult"] = "Multiplicateur : x%s → x%s",
		["rebirth.button"] = "Rebirth",
		["rebirth.cost"] = "Coût : %s",
		["zones.title"] = "Zones",
		["zones.unlock"] = "Débloquer",
		["zones.unlocked"] = "Débloquée",
		["zones.mult"] = "Gains x%s",
		["zones.cost"] = "%s",
		["common.close"] = "X",
		["err.funds"] = "Pas assez de ressources !",
		["err.max"] = "Niveau maximum atteint.",
		["err.inventory_full"] = "Inventaire plein.",
		["err.zone_locked"] = "Zone verrouillée.",
		["err.too_far"] = "Approche-toi.",
		["err.invalid"] = "Action impossible.",
		["err.loading"] = "Chargement…",
		["err.rate"] = "Doucement !",
		["err.server"] = "Erreur, réessaie.",
		["ok.unlocked"] = "Débloqué !",
		["ok.rebirth"] = "Rebirth réussi !",
		["sys.load_error"] = "Impossible de charger ta sauvegarde (%s). Réessaie dans quelques minutes.",
	},

	rarities = {
		r1 = "Commun",
		r2 = "Peu commun",
		r3 = "Rare",
		r4 = "Épique",
		r5 = "Légendaire",
	},

	-- model : nom du modèle dans ServerStorage.UnitModels (optionnel)
	units = {
		u01 = { name = "Unité 01", desc = "", icon = "", model = "u01" },
		u02 = { name = "Unité 02", desc = "", icon = "", model = "u02" },
		u03 = { name = "Unité 03", desc = "", icon = "", model = "u03" },
		u04 = { name = "Unité 04", desc = "", icon = "", model = "u04" },
		u05 = { name = "Unité 05", desc = "", icon = "", model = "u05" },
		u06 = { name = "Unité 06", desc = "", icon = "", model = "u06" },
		u07 = { name = "Unité 07", desc = "", icon = "", model = "u07" },
		u08 = { name = "Unité 08", desc = "", icon = "", model = "u08" },
		u09 = { name = "Unité 09", desc = "", icon = "", model = "u09" },
	},

	upgrades = {
		up_income = { name = "Revenus", desc = "+10 % de gains par niveau" },
		up_luck = { name = "Chance", desc = "+5 % de chance par niveau" },
	},

	gacha = {
		cap1 = { name = "Capsule 1", desc = "" },
		cap2 = { name = "Capsule 2", desc = "" },
	},

	zones = {
		z1 = { name = "Zone 1", color = Color3.fromRGB(110, 170, 90) },
		z2 = { name = "Zone 2", color = Color3.fromRGB(200, 170, 90) },
		z3 = { name = "Zone 3", color = Color3.fromRGB(120, 130, 200) },
	},

	gamepasses = {
		gp_x2income = { name = "Gains x2" },
		gp_luck = { name = "Chance +50 %" },
	},

	products = {
		dp_soft_small = { name = "Sac de pièces" },
	},
}
