# Pattern — Gacha et raretés

Fichiers : `shared/Lib/GachaMath.luau` (maths partagées), `server/Services/GachaService.luau` (tirage), `client/UI/Screens/Panels.luau` (affichage des taux).

## Modèle
- Raretés ordonnées `r1…rN` dans `M.Rarities` (`rank` = index). `luckAffected` indique les raretés dont le poids est multiplié par la chance.
- Chaque gacha : `price`, `counts` (×1, ×3…), `zone` requise, `anchor` optionnel (part du monde près de laquelle il faut être), `pity` optionnelle, `pool = { { unit, weight } }`.
- Poids effectif = `weight × luck` si la rareté est `luckAffected`, sinon `weight` ; probabilité = poids effectif / somme. **La même fonction** (`GachaMath.weights`) sert au tirage et à l'affichage : les taux affichés sont exacts par construction.

## Reproduire l'original
1. Taux affichés relevés → poids = pourcentages (ex. 60/25/12/3). Vérifiés avec `scripts/drops.py`.
2. Chance : comparer les taux affichés avec et sans bonus. Si seuls les rares augmentent et que le total reste 100 %, c'est le modèle « poids × chance puis renormalisation » du kit. Si l'original ajoute des points de pourcentage fixes, adapter `GachaMath.weights`.
3. Pity : seuil et rareté minimale garantie (compteur remis à zéro quand la rareté est obtenue, naturellement ou par pity).
4. Doublons : `M.UniqueUnits = true` si l'original n'accorde qu'un exemplaire ; sinon inventaire d'instances. Conversion de doublons (en monnaie, en XP) : ajouter dans `Units.grant`.
5. Animation de tirage : purement client, déclenchée **après** la réponse serveur (le résultat est déjà accordé et sauvegardé). Reproduire sa durée (mesurée) : elle fait partie du rythme.

## Tirage serveur (extrait)
```lua
local rng = Random.new() -- jamais math.random partagé avec d'autres systèmes
function Gacha.rollOne(data, gachaId, luck)
	local def = M.Gacha[gachaId]
	local counter = (data.pity[gachaId] or 0) + 1
	local pool = def.pool
	if def.pity and counter >= def.pity.threshold then
		pool = pityPools[gachaId] -- sous-pool des raretés >= minRarity
	end
	local unitId = GachaMath.pick(pool, luck, M, rng).unit
	if def.pity and rank(unitId) >= M.RaritiesById[def.pity.minRarity].rank then counter = 0 end
	data.pity[gachaId] = counter
	return unitId
end
```

## Ordre des vérifications d'un tirage
type/ID valide → nombre de tirages autorisé → données chargées → zone débloquée → distance (si `anchor`) → place en inventaire → **débit** → tirages → attribution → réponse `{ ok, results }`. Aucun yield entre le débit et l'attribution.

## Robux et objets aléatoires
- Tirage vendu contre des Robux (produit développeur) : afficher les probabilités **avant** l'achat (exigence Roblox), attribuer dans `ProcessReceipt` (idempotent).
- `PolicyService:GetPolicyInfoForPlayerAsync(player).ArePaidRandomItemsRestricted` : si vrai (ex. Belgique, Pays-Bas), ne pas proposer d'objet aléatoire payant à ce joueur (masquer l'offre côté client, refuser côté serveur).
- Les tirages contre monnaie soft ne sont pas concernés, mais afficher les taux reste une bonne pratique (et c'est souvent ce que fait l'original).
