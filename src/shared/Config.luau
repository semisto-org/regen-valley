--!strict
-- Réglages du jeu modifiables sans toucher à la logique (équilibrage, prix, durées).

local Config = {
	-- Nom du DataStore ProfileStore. Le changer = tous les joueurs repartent de zéro.
	DataStoreName = "PlayerProfiles_v1",

	DefaultData = {
		Coins = 0,
		Level = 1,
		Step = 1, -- étape de la première session (voir Config.Steps)
		AppleAt = 0, -- os.time() de la plantation du pommier, 0 = pas encore planté
		Beds = { 0, 0, 0, 0 }, -- os.time() de plantation de chaque radis, 0 = vide
		WateredDay = 0, -- dernier jour UTC où l'arbre a été arrosé
		Chases = 0, -- poursuites vécues
		Caught = 0, -- ratons attrapés
	},

	StartCoins = 0,

	-- Boutique. Les IDs viennent du Creator Dashboard (0 = pas encore créé, ignoré).
	-- Les prix ne sont jamais écrits ici : ShopService les lit chez Roblox.
	Shop = {
		PromptCooldown = 1, -- secondes entre deux demandes d'achat d'un même joueur
		GamePasses = {
			VIP = 0,
		},
		-- Produit = achat répétable. Reward : clés de DefaultData à augmenter.
		Products = {
			Coins100 = { Id = 0, Reward = { Coins = 100 } },
		},
	},

	-- Étapes de la première session, dans l'ordre.
	Steps = {
		Brambles = 1,
		PlantApple = 2,
		PlantRadish = 3,
		Harvest = 4,
		Chase = 5,
		Sell = 6,
		Free = 7,
	},

	Plot = {
		Size = 120, -- côté du terrain d'un joueur, en studs
		Spacing = 170, -- distance entre deux terrains
		Slots = 8, -- terrains par serveur
		Reach = 3, -- distance (à plat) entre le joueur et le bord d'un objet pour agir dessus
		PollRate = 0.15, -- secondes entre deux vérifications de proximité
	},

	Intro = {
		FlyOver = 5, -- secondes de survol à l'arrivée
	},

	Radish = {
		GrowTime = 8, -- secondes (graine éclair)
		Price = 5, -- pièces par radis vendu
	},

	Tree = {
		StartHeight = 1.5, -- bouture
		MaxHeight = 16,
		GrowSeconds = 3 * 24 * 3600, -- temps réel pour atteindre MaxHeight (à 24 h : plus grand que le joueur)
		BirdAfter = 12 * 3600, -- premier oiseau sur l'arbre
		WaterReward = 5, -- pièces pour l'arrosage du jour
		NextTree = "Pear", -- prochain arbre annoncé
	},

	Raccoon = {
		Speed = 14, -- vitesse de croisière (le joueur court à 16)
		DashSpeed = 20, -- sprint quand le joueur est tout près
		DashDistance = 12, -- distance qui déclenche le sprint
		SlowSpeed = 11, -- vitesse du premier raton à la toute fin (il ralentit peu à peu)
		TiredAt = 0.5, -- part du temps après laquelle il commence à se fatiguer
		Duration = 20, -- secondes pour l'attraper
		CatchRadius = 5, -- zone large : toucher suffit
		HeadStart = 1.5, -- secondes d'avance avant qu'on puisse l'attraper
		FleeDistance = 30, -- il change de cap si le joueur lui coupe la route à moins de ça
		WallWeight = 1.5, -- poids de « rester loin des bords » dans le choix du trajet
		WallCap = 20, -- au-delà de cette distance au bord, plus de bonus
		AvoidRadius = 10, -- il évite les trajets qui passent à moins de ça du joueur
		Noise = 8, -- part de hasard dans le choix du trajet
		HopMin = 16, -- longueur d'un bond de fuite
		HopMax = 30,
		BandSize = 3, -- ratons de la nuit
		BandDuration = 30,
		StealDelay = 1.2, -- secondes entre la première récolte et le vol
	},

	Session = {
		NightAt = 180, -- secondes de jeu avant la nuit
		BandDelay = 6, -- secondes entre la tombée de la nuit et la bande
		EndAt = 300, -- « Come back tomorrow »
		EndBanner = 10, -- durée d'affichage du message de fin
	},

	-- Lumière réglée côté client (chaque joueur a sa propre heure).
	Light = {
		DayClock = 16.8, -- fin d'après-midi : lumière dorée, ombres longues
		NightClock = 22,
		Transition = 6, -- secondes
		Latitude = 38, -- incline le soleil pour des ombres en biais
		DayBrightness = 2.6,
		NightBrightness = 1.2,
		DayTint = Color3.fromRGB(255, 238, 214),
		NightTint = Color3.fromRGB(170, 190, 255),
		-- La ruine est terne ; la couleur revient quand on plante (étape PlantRadish), puis à chaque palier.
		DeadSaturation = -0.35,
		AliveSaturation = 0.12,
		HazeColor = Color3.fromRGB(255, 214, 170),
		HazeDensity = 0.32,
		BloomIntensity = 0.5,
		SunRays = 0.12,
	},

	Effects = {
		Fireflies = 14, -- lucioles la nuit autour du terrain
		PuffCount = 14, -- particules d'un petit nuage (ronce arrachée, récolte)
	},

	-- Modèles 3D importés à la main dans ServerStorage.<Folder>.<Nom> (blocs tant qu'ils manquent).
	-- Height : hauteur en studs. Yaw : rotation en degrés si le modèle regarde du mauvais côté.
	Models = {
		Folder = "Models",
		Raccoon = { Height = 3.4, Yaw = 180 },
		Radish = { Height = 3, Yaw = 0 },
		AppleTree = { Yaw = 0 }, -- sa hauteur suit la croissance (Config.Tree)
	},

	-- Sons (Magnific, dossier « Regen Valley - sons »). Importés sous la communauté Roblox Semisto. 0 = silence.
	Sounds = {
		Birdsong = 70620700713504, -- boucle : premier oiseau sur le pommier
		Wind = 111615719893198, -- boucle : vent dans la ruine, tant que rien ne pousse
		Night = 100843324658647, -- boucle : grillons et chouette
		Harvest = 112396310770342,
		Coin = 76553111933284,
		Bramble = 138080042477542,
		RaccoonSteal = 135847670850884,
		RaccoonCaught = 101333283260644,
	},
	SoundVolume = {
		Birdsong = 0.5,
		Wind = 0.45,
		Night = 0.5,
		Effects = 0.7,
	},

	-- Test dans Studio seulement : 1 seconde réelle = TimeScale secondes pour la croissance de l'arbre.
	-- Mettre 3600 pour voir « le lendemain » en 24 secondes. Ignoré hors Studio.
	StudioTimeScale = 1,

	Text = {
		EndBanner = "Come back tomorrow. It will be taller than you.",
		Plaque = "Planted by %s",
		NextTree = "Next tree: %s",
		Gain = "+%d",
		Caught = "Got it!",
		Missed = "It got away...",
	},

	Messages = {
		DataLoadFailed = "Couldn't load your data. Come back in a minute!",
		SessionEnded = "Your game was opened on another server.",
	},
}

export type PlayerData = typeof(Config.DefaultData)

return table.freeze(Config)
