# Pattern — Rebirth / prestige

Fichier : `server/Services/RebirthService.luau` (+ `Formulas.rebirthCost`, `Formulas.rebirthMultiplier`).

## Configuration (`M.Rebirth`)
```lua
M.Rebirth = {
	cost = { currency = "soft", curve = "geometric", base = 10000, growth = 2.5, rounding = "ceil" },
	multMode = "add",        -- "add" : 1 + k·n   |   "mult" : k^n
	multPerRebirth = 0.5,
	reset = { "currencies.soft", "upgrades", "zones", "units", "equipped" }, -- chemins remis au template
	reward = { currency = "premium", amount = 1 },
}
```
- `reset` liste **exactement** ce que l'original remet à zéro (comparer les captures avant/après de chaque écran). Tout ce qui n'est pas listé est conservé.
- Coût : la monnaie est remise à zéro par le reset, donc pas de débit séparé (modèle le plus courant). Si l'original déduit le coût et garde le reste : remplacer la vérification par `Economy.spend` et retirer `currencies.soft` du reset.
- Après reset : `Units.ensureStarter` redonne l'unité de départ si l'inventaire est vide (sinon le joueur serait bloqué).

## Variantes fréquentes
| Variante | Adaptation |
|---|---|
| Rebirths multiples d'un coup (×1, ×5, max) | paramètre `count` validé (`Guard.int`), coût cumulé via `Formulas.bulkCost(M.Rebirth.cost, data.rebirths, count)` |
| Monnaie de rebirth + boutique de rebirth | nouvelle monnaie dans `M.Currencies` + upgrades `cost.currency = "rebirthToken"` non listés dans `reset` |
| Paliers (super-rebirth) | second niveau `M.SuperRebirth` qui reset aussi `rebirths` |
| Condition supplémentaire (zone atteinte, unité possédée) | vérifier dans `doRebirth` avant le reset, notifier une clé d'erreur dédiée |

## Pièges
- Tout le reset se fait sans yield, puis `Data.push(player)` (état complet) : le client ne voit jamais un état à moitié remis à zéro.
- Ne pas oublier les effets visuels liés aux données remises à zéro (`applyVisual`, portes de zones côté client via `State.on("zones")`).
- Limite de débit très basse (`rate = 0.5`) : un double clic ne doit pas déclencher deux rebirths.
