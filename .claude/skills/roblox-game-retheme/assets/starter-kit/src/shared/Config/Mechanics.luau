--[[
	ReplicatedStorage.Shared.Config.Mechanics  (ModuleScript)

	TOUTE la mécanique du jeu, indépendante du thème :
	  - valeurs MESURÉES sur le jeu original (cf. 02-blueprint/blueprint.md), indexées par IDs neutres ;
	  - AUCUN texte affiché, couleur ou asset ID ici (tout ça vit dans Shared.Themes.<Nom>).

	Les valeurs ci-dessous sont un EXEMPLE de petit jeu « choisis ton perso et progresse ».
	Les remplacer par celles du Blueprint ; commenter chaque valeur avec sa mesure (Mxx) et sa confiance.
]]

local M = {}

-- Changer DataKey = nouvelle base de sauvegarde (tous les joueurs repartent de zéro).
M.DataKey = "v1"

----------------------------------------------------------------------------- Monnaies
M.Currencies = {
	soft = { start = 0 }, -- monnaie principale (gagnée en boucle)
	premium = { start = 0 }, -- monnaie rare (rebirth, quêtes, achats)
}

----------------------------------------------------------------------------- Raretés (ordre = rang, r1 = la plus commune)
-- luckAffected : les bonus de chance multiplient le poids de ces raretés (cf. mesures §7).
M.Rarities = {
	{ id = "r1", luckAffected = false },
	{ id = "r2", luckAffected = false },
	{ id = "r3", luckAffected = true },
	{ id = "r4", luckAffected = true },
	{ id = "r5", luckAffected = true },
}

----------------------------------------------------------------------------- Unités / personnages
-- income : gain de soft par seconde quand l'unité est équipée.
-- price  : nil = non achetable directement (gacha uniquement).
M.Units = {
	{ id = "u01", rarity = "r1", income = 1, price = nil }, -- unités de départ (choix gratuit)
	{ id = "u02", rarity = "r1", income = 1, price = nil },
	{ id = "u03", rarity = "r1", income = 1, price = nil },
	{ id = "u04", rarity = "r2", income = 4, price = { currency = "soft", amount = 150 } },
	{ id = "u05", rarity = "r2", income = 10, price = { currency = "soft", amount = 600 } },
	{ id = "u06", rarity = "r3", income = 25, price = nil },
	{ id = "u07", rarity = "r3", income = 40, price = nil },
	{ id = "u08", rarity = "r4", income = 120, price = nil },
	{ id = "u09", rarity = "r5", income = 500, price = nil },
}

-- Choix gratuit au premier lancement (écran « choisis ton perso »). Vide = pas d'écran de choix.
M.StarterChoice = { "u01", "u02", "u03" }
-- Unités données d'office si StarterChoice est vide.
M.StarterUnits = { "u01" }
M.MaxEquipped = 1
M.MaxInventory = 50
M.UniqueUnits = false -- true : un seul exemplaire de chaque unité (les doublons ne créent rien)
M.AutoEquipBetter = true -- une nouvelle unité plus rentable remplace automatiquement la moins rentable équipée
M.UnitVisual = "follow" -- "follow" : le modèle de l'unité équipée suit le joueur ; "none" : aucun

----------------------------------------------------------------------------- Upgrades
-- stat : "income" | "luck" ; mode : "add" (bonus additifs entre eux) | "mult" (composés)
-- cost.curve : "geometric" {base, growth} | "linear" {base, step} | "quadratic" {a, b, c}
--              | "power" {base, power} | "table" {costs = {...}}
-- cost.rounding : "floor" | "round" | "ceil" | "none"  (cf. scripts/economy.py curve)
M.Upgrades = {
	{
		id = "up_income",
		stat = "income",
		mode = "add",
		perLevel = 0.10,
		maxLevel = 50,
		cost = { currency = "soft", curve = "geometric", base = 50, growth = 1.15, rounding = "round" },
	},
	{
		id = "up_luck",
		stat = "luck",
		mode = "add",
		perLevel = 0.05,
		maxLevel = 20,
		cost = { currency = "soft", curve = "geometric", base = 200, growth = 1.35, rounding = "round" },
	},
}

----------------------------------------------------------------------------- Gacha
-- counts : nombres de tirages autorisés en une fois (comme l'original).
-- anchor : nom d'une part de Workspace près de laquelle il faut être (nil = depuis le menu).
-- pity   : nil ou { threshold = N, minRarity = "rX" } (rareté minimale garantie au N-ième tirage).
M.Gacha = {
	cap1 = {
		price = { currency = "soft", amount = 250 },
		counts = { 1, 3 },
		zone = "z1",
		anchor = nil,
		maxDistance = 20,
		pity = nil,
		pool = {
			{ unit = "u04", weight = 60 },
			{ unit = "u05", weight = 25 },
			{ unit = "u06", weight = 12 },
			{ unit = "u07", weight = 3 },
		},
	},
	cap2 = {
		price = { currency = "soft", amount = 5000 },
		counts = { 1, 3 },
		zone = "z2",
		anchor = nil,
		maxDistance = 20,
		pity = { threshold = 50, minRarity = "r4" },
		pool = {
			{ unit = "u06", weight = 60 },
			{ unit = "u07", weight = 30 },
			{ unit = "u08", weight = 9 },
			{ unit = "u09", weight = 1 },
		},
	},
}

----------------------------------------------------------------------------- Zones
-- Ordre = progression. unlock = nil pour la zone de départ.
M.Zones = {
	{ id = "z1", unlock = nil, incomeMult = 1 },
	{ id = "z2", unlock = { currency = "soft", amount = 5000 }, incomeMult = 1.5 },
	{ id = "z3", unlock = { currency = "soft", amount = 50000 }, incomeMult = 2 },
}

----------------------------------------------------------------------------- Rebirth
M.Rebirth = {
	cost = { currency = "soft", curve = "geometric", base = 10000, growth = 2.5, rounding = "ceil" },
	multMode = "add", -- "add" : 1 + k*n ; "mult" : k^n
	multPerRebirth = 0.5,
	-- Chemins remis à la valeur du template (le reste est conservé).
	reset = { "currencies.soft", "upgrades", "zones", "units", "equipped" },
	reward = { currency = "premium", amount = 1 },
}

----------------------------------------------------------------------------- Revenu passif
M.Income = {
	tick = 1, -- secondes entre deux crédits (mesuré : M01)
}

----------------------------------------------------------------------------- Monétisation (IDs à remplir après création sur le Creator Hub ; 0 = désactivé)
M.GamePasses = {
	gp_x2income = { id = 0, incomeMult = 2 },
	gp_luck = { id = 0, luckMult = 1.5 },
}
M.Products = {
	dp_soft_small = { id = 0, grant = { currency = "soft", amount = 1000 } },
}

----------------------------------------------------------------------------- Index (ne pas modifier)
local function index(list)
	local byId = {}
	for rank, def in list do
		def.rank = rank
		byId[def.id] = def
	end
	return byId
end
M.RaritiesById = index(M.Rarities)
M.UnitsById = index(M.Units)
M.UpgradesById = index(M.Upgrades)
M.ZonesById = index(M.Zones)

-- Données sauvegardées d'un nouveau joueur. Incrémenter _v + ajouter une migration
-- dans DataService si la structure change après publication.
function M.dataTemplate()
	local currencies = {}
	for id, def in M.Currencies do
		currencies[id] = def.start
	end
	return {
		_v = 1,
		currencies = currencies,
		units = {}, -- [uid] = { id = "u01" }
		equipped = {}, -- { uid, ... }
		starter = "", -- unité choisie au départ ("" = pas encore choisie)
		upgrades = {}, -- [upgradeId] = niveau
		zones = { [M.Zones[1].id] = true },
		rebirths = 0,
		pity = {}, -- [gachaId] = tirages depuis la dernière rareté garantie
		receipts = {}, -- PurchaseId déjà traités (idempotence)
		stats = { rolls = 0, playTime = 0 },
	}
end

return M
