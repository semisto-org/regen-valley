--!strict
-- Réglages du jeu modifiables sans toucher à la logique (équilibrage, prix, durées).

local Config = {
	-- Nom du DataStore ProfileStore. Le changer = tous les joueurs repartent de zéro.
	DataStoreName = "PlayerProfiles_v1",

	DefaultData = {
		Coins = 0,
		Level = 1,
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

	Messages = {
		DataLoadFailed = "Couldn't load your data. Come back in a minute!",
		SessionEnded = "Your game was opened on another server.",
	},
}

export type PlayerData = typeof(Config.DefaultData)

return table.freeze(Config)
