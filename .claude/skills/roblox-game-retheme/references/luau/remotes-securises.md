# Pattern — Remotes sécurisés

Fichiers : `shared/Lib/Net.luau` (déclaration), `server/Guard.luau` (garde), handlers dans chaque service.

## Principe
Le client exprime une **intention** (« je veux acheter u04 »). Le serveur vérifie tout et décide. Un exploiteur peut appeler n'importe quel remote avec n'importe quels arguments, à n'importe quelle fréquence : chaque handler est écrit en partant de cette hypothèse.

## Squelette d'un handler
```lua
Guard.event("BuyUnit", { rate = 3, burst = 5 }, function(player, unitId)
	-- 1. types et domaines (jamais faire confiance au client)
	if not Guard.oneOf(unitId, M.UnitsById) then return end
	-- 2. état chargé
	local data = Data.get(player); if not data then return end
	-- 3. règles du jeu (prix lu dans la config serveur, pas envoyé par le client)
	local def = M.UnitsById[unitId]
	if not def.price then return end
	-- 4. vérifier ET débiter sans yield entre les deux (atomique)
	if not Economy.spend(player, def.price) then
		Economy.notify(player, "err.funds")
		return
	end
	-- 5. appliquer, répliquer
	Units.grant(player, unitId)
end)
```

## Ce que fournit Guard
| Fonction | Rôle |
|---|---|
| `Guard.event(nom, {rate, burst}, fn)` | branche un RemoteEvent avec seau à jetons par joueur et par remote + `pcall` (une erreur ne casse pas le handler) |
| `Guard.invoke(nom, opts, fn)` | idem pour RemoteFunction, retourne toujours `{ ok, … }` |
| `Guard.allow(player, clé, perSec, burst)` | limitation manuelle (prompts, touches de parts) |
| `Guard.num / int / str / oneOf` | validation de type + bornes (refuse NaN, ±inf, chaînes géantes) |
| `Guard.near(player, pos, dist)` | l'action vise un objet du monde : le joueur doit être à côté |

## Régler les limites
`rate` = cadence maximale qu'un joueur honnête peut atteindre (mesurée sur l'original : cooldown, vitesse de clic), `burst` = petite marge. Un cooldown de jeu (ex. 0,5 s entre deux coups) se vérifie **en plus** côté serveur avec un horodatage par joueur (`os.clock()`), pas seulement dans l'UI.

## Règles
- Déclarer chaque remote une seule fois dans `Net.DEFINITIONS` ; le serveur les crée, le client les attend.
- RemoteFunction uniquement client → serveur (`InvokeServer`). **Jamais** `InvokeClient` (un client peut bloquer le thread serveur indéfiniment).
- Serveur → client : `RemoteEvent:FireClient` ; effets cosmétiques à haute fréquence : `UnreliableRemoteEvent` (`Fx`).
- Ne jamais transmettre de montant, prix, résultat ou position « de confiance » du client au serveur.
- Les `ProximityPrompt.Triggered` et `ClickDetector.MouseClick` arrivent côté serveur avec le joueur : brancher la logique là (distance déjà vérifiée par Roblox), avec `Guard.allow`.
- `Touched` côté serveur pour les collectes : vérifier que la part touchée appartient au personnage du joueur et ajouter un cooldown par objet.
