# Pattern — Économie

Fichiers : `shared/Lib/Formulas.luau`, `shared/Lib/NumberFormat.luau`, `server/Services/EconomyService.luau`.

## Règles
- **Un seul point d'entrée** pour créditer/débiter : `Economy.add(player, monnaie, montant)` et `Economy.spend(player, prix)`. Tout le reste (achats, tirages, zones) passe par eux → validation (fini, ≥ 0) et réplication au même endroit.
- **Vérifier et débiter sans yield** entre les deux (`spend` le fait) : Luau est mono-thread, l'opération est donc atomique.
- **Formules partagées** (`Formulas`) : le serveur calcule pour de vrai, le client calcule la même chose pour l'affichage (coût du prochain niveau, gain/s). Une seule source = jamais d'écart entre prix affiché et prix débité.

## Courbes de coût (`Formulas.cost(def, level)`)
| `curve` | Paramètres | Formule (avant arrondi) |
|---|---|---|
| `geometric` | `base`, `growth` | base × growth^level |
| `linear` | `base`, `step` | base + step × level |
| `quadratic` | `a`, `b`, `c` | a + b·level + c·level² |
| `power` | `base`, `power` | base × (level+1)^power |
| `table` | `costs = {…}` | costs[level+1] (nil = max) |
`rounding` : `floor`, `round`, `ceil` ou `none` — celui trouvé par `scripts/economy.py curve`. Les doubles Luau donnent les mêmes résultats que Python pour la même expression : la formule retrouvée se recopie telle quelle.

`bulkCost` (achat ×10) et `maxAffordable` (achat « Max ») réutilisent `cost` ; garder ces boutons seulement si l'original les a.

## Revenu
- Passif : boucle serveur au **tick mesuré** (`M.Income.tick`), crédit = gain/s × tick. Un compteur qui monte « par paliers » chaque seconde fait partie du feeling : ne pas lisser si l'original ne lisse pas.
- Par action : remote dédié + cooldown serveur (horodatage par joueur) calé sur la mesure ; gain calculé côté serveur.
- Formule complète dans `Formulas.incomePerSecond` — l'adapter à la formule mesurée (additif vs multiplicatif, zone courante vs meilleure zone, bonus d'unité, gamepass).

## Affichage des nombres
`NumberFormat.short` (troncature, suffixes K/M/B/T/Qa/Qi…), `smart` (une décimale sous 100), `percent`, `multiplier`, `full` (espaces). Recopier le format de l'original : nombre de décimales, troncature vs arrondi, suffixes (certains jeux passent en notation scientifique au-delà de 1e15).

## Grands nombres
Doubles Luau : entiers exacts jusqu'à 2^53 ≈ 9,007e15, puis approximation (largement suffisante pour un simulator jusqu'à ~1e308). Au-delà ou si l'original affiche des valeurs gigantesques exactes : représentation `{ mantisse, exposant }` dédiée (et DataStore la stocke en table).

## Équilibrage
Aucun chiffre ne se « corrige au feeling » dans `Mechanics` sans mesure : chaque écart constaté en Phase 5 remonte à une mesure (Mxx) refaite ou à une hypothèse (§9 du Blueprint) remplacée.
