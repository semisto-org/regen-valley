# Pattern — DataStore (sauvegarde)

Fichier : `assets/starter-kit/src/server/Services/DataService.luau`.

## Ce que fait le module
| Mécanisme | Pourquoi |
|---|---|
| `UpdateAsync` uniquement (jamais `SetAsync`) | lecture-modification-écriture atomique, pas d'écrasement d'une écriture concurrente |
| Verrou de session `_lock = { id, t }` | deux serveurs ne chargent jamais la même sauvegarde en même temps → pas de duplication d'objets par « rejoin rapide » |
| Retries exponentiels (2, 4, 8 s, max 10) | les DataStores échouent ponctuellement et ont des budgets de requêtes |
| Autosave 120 s, sauvegarde à la sortie, `BindToClose` (≤ 25 s) | limite la perte en cas de crash ; `BindToClose` a 30 s au total |
| `reconcile` avec `M.dataTemplate()` | les nouveaux champs apparaissent chez les anciens joueurs sans migration |
| `_v` + `MIGRATIONS[v]` | changer la *structure* d'un champ existant sans casser les sauvegardes |
| Repli « données temporaires » en Studio | tester sans publier ni activer l'accès API |
| `push(player, …)` | réplication par clés de premier niveau vers `Client.State` |

## Règles de données
- Tables : clés **toutes chaînes** (dictionnaire) ou **toutes 1..n** (tableau), jamais mélangées ; pas de clé numérique éparse (`[5] = …` dans un dictionnaire) — convertir en chaîne.
- Valeurs : nombres finis (pas de NaN/inf : `Guard.num` les refuse), chaînes, booléens, tables. Pas d'Instance, de Vector3, de Color3 (stocker les composantes).
- Taille ≤ 4 Mo par clé : ne jamais stocker d'historique illimité (ex. `receipts` gardé à 50).
- Inventaire : `units[uid] = { id = "u04" }` avec `uid = HttpService:GenerateGUID(false)` → chaque exemplaire est unique, équipement par uid.

## Ajouter un champ
1. L'ajouter dans `M.dataTemplate()` : `reconcile` le crée chez tout le monde. Rien d'autre à faire.
2. Changer le type/sens d'un champ existant : incrémenter `_v` dans le template, écrire `MIGRATIONS[ancienne_v] = function(data) … end`.
3. Ne jamais renommer `M.DataKey` en production sauf pour un reset volontaire.

## Pièges
- Lire/modifier les données d'un joueur via `DataService.get(player)` uniquement ; ne jamais garder une copie : un rebirth ou une migration remplacerait la table.
- `onLoaded` doit rester sans yield (les listeners passent avant le premier envoi au client).
- Les achats Robux appellent `DataService.saveNow` avant de retourner `PurchaseGranted`.
- Classement global : `OrderedDataStore` séparé, écrit par le serveur toutes les quelques minutes (pas à chaque tick), lecture avec `GetSortedAsync` mise en cache.
- Pour un jeu à fort trafic, ProfileStore (open source, MIT) est l'alternative éprouvée ; mêmes principes.
