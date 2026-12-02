# Assets du Toolbox (Creator Store) — sourcer, filtrer, nettoyer, intégrer

Source **par défaut** des modèles 3D du nouveau thème (unités/personnages, contenants gacha, décor de chaque zone, props). Les parts simples (`tools/BuildMap.luau`) restent la structure (sols, portes, murs) ; le Toolbox l'habille. Repli si rien de convenable : outils de génération de Studio (`generate_procedural_model`, `generate_mesh`…), puis parts simples.

## Sommaire
1. Liste de besoins
2. Recherche
3. Filtre (avant insertion)
4. Quarantaine et contrôle visuel
5. Nettoyage et normalisation (`tools/PrepareToolboxModel.luau`)
6. Intégration au jeu
7. Journal des assets
8. Pièges observés

## 1. Liste de besoins

Depuis `03-theme-<nom>/correspondance.md`, une ligne par élément visuel :

| ID | Besoin | Mots-clés de recherche (anglais) | Destination | Taille cible (studs) |
|---|---|---|---|---|
| u04 | héros rare, néon, poings lumineux | `hero rig`, `armored character`, `neon suit` | ServerStorage.UnitModels.u04 | hauteur 5 |
| cap1 | capsule d'éveil | `capsule`, `pod`, `sci-fi container` | Workspace.Map (anchor) | hauteur 8 |
| z1 | décor de quartier néon | `neon sign`, `city street`, `street lamp` | Workspace.Map.Decor.z1 | zone 160×160 |

Chercher des **objets génériques** (« armored character », « sci-fi pod »), jamais le nom d'un personnage ou d'une franchise : la recherche par nom de franchise ne renvoie que des copies non autorisées.

## 2. Recherche

Outil Studio MCP `search_asset` :
```
search_asset(studio_id, query = "sci-fi pod", scope = "creator_store", assetType = "Model",
             priceFilter = "free", maxResults = 10, facets = { "low poly" })
```
- `priceFilter = "free"` toujours (aucun achat).
- `scope = "auto"` cherche d'abord dans l'inventaire de l'utilisateur et de son groupe : utile s'il a déjà des modèles à lui. Un résultat d'un autre propriétaire (`creatorId` ≠ `context.creatorId`) : nommer la source et demander l'accord avant d'insérer.
- `assetType = "Audio"` pour les sons du thème (bibliothèque Roblox), `"Image"` / `"Decal"` pour icônes et textures, `"MeshPart"` pour des meshes isolés.
- 2–3 requêtes par besoin (synonymes) ; garder 2–3 candidats par besoin.

## 3. Filtre (avant insertion)

Ordre de préférence des sources : inventaire de l'utilisateur / de son groupe (`scope = "auto"`) > créateurs vérifiés > reste du Creator Store > génération Studio.

Rejeter un résultat si **un seul** de ces critères est vrai :

| Critère | Où le voir |
|---|---|
| Nom ou description cite une franchise / un personnage protégé : marvel, dc, avengers, iron man, ironman, spider, hulk, thor, captain america, batman, superman, joker, wonder woman, flash, deadpool, wolverine, x-men, venom, thanos, naruto, goku, dragon ball, one piece, my hero academia, pokemon, pikachu, sonic, mario, minecraft, fortnite, disney, pixar, star wars, harry potter, transformers… | `name`, `description` |
| Ressemble à un élément du **jeu original** (même nom, même design) | nom + contrôle visuel |
| Créateur supprimé (`Content Deleted - …`) ou anonyme douteux, description du type « DON'T USE COPIES / may contain virus » | `creatorName`, `description` |
| Description indique « Includes scripts » pour un modèle qui ne devrait pas en avoir (décor, personnage statique) — pas éliminatoire, mais nettoyage obligatoire | `description` |
| Trop lourd : > 2 000 parts pour un prop, > 15 000 pour une map entière (mobile) | `description` (« 1154 parts… ») ou après insertion |
| Profil de compte « usine » : pseudo mot + chiffres généré (`Nagubofi330`, `Remetedu976`), description bourrée de mots-clés (« Tags (Ignore): … », « Please Like, Favorite… »), dizaines de variantes du même objet | `creatorName`, `description` |
| « Map entière » prête à l'emploi d'un autre jeu | `description` |

Préférer : créateurs vérifiés (`verifiedCreatorsOnly = true` ; filtre parfois peu sélectif, revérifier), style cohérent entre tous les assets du thème (low poly avec low poly). **La mention « No scripts » de la description n'est pas fiable** (voir §8) : seule l'inspection après insertion compte.

## 4. Quarantaine et contrôle visuel

1. **Accord de l'utilisateur** avant toute insertion dans une place existante (la place est la sienne) ; idéalement une place de travail dédiée au clone.
2. Insérer dans un dossier de quarantaine, hors du jeu :
   ```
   insert_asset(studio_id, assetId = "...", assetType = "Model",
                assetName = "<ID>_<assetId>", parentPath = "game.ServerStorage._Quarantine")
   ```
   (créer `ServerStorage._Quarantine` avant avec `execute_luau`). Si l'insertion échoue (asset restreint) : candidat suivant, ne pas réessayer.
3. Exécuter `tools/PrepareToolboxModel.luau` en mode **rapport** (`DRY_RUN = true`) : scripts, remotes, motifs suspects, parts, taille, présence d'un Humanoid.
   - **Charge cachée détectée** (scripts dans un prop « No scripts », motif `IsStudio()`, `require(<id>)`, RemoteFunction imbriquée…) : **rejeter l'asset et tous ceux du même créateur**, le supprimer de la quarantaine, ne pas lire ni exécuter son code au-delà de l'identification, et le signaler à l'utilisateur (asset ID + créateur ; il peut le signaler à Roblox via « Report » sur la page de l'asset). On ne « nettoie » pas un asset piégé : la géométrie serait inoffensive, mais le créateur n'est pas digne de confiance.
   - Insérer via le MCP Studio met les scripts en *sandbox* (`Sandboxed = true`) ; une insertion manuelle depuis le Toolbox ne le fait pas. Dans les deux cas, rien ne s'exécute en mode Edit ni depuis ServerStorage : la quarantaine est sûre tant qu'on ne lance pas de playtest avec elle.
4. Contrôle visuel : cloner temporairement dans Workspace à l'écart (ex. x = 2000), `screen_capture` avec la caméra pointée dessus, puis supprimer le clone. Vérifier : pas de logo/emblème protégé, style cohérent avec la direction artistique du thème.

Les vignettes `thumbnailUrl` ne sont souvent pas accessibles depuis l'environnement de Claude : le contrôle visuel passe par Studio.

## 5. Nettoyage et normalisation

`assets/starter-kit/tools/PrepareToolboxModel.luau` (mode Edit, via `execute_luau`) — modifier les constantes en tête :
- supprime **tous** les scripts (Script, LocalScript, ModuleScript) — backdoors fréquentes (`require(<id>)`, `getfenv`, `loadstring`, `InsertService`) — et liste ceux qui contenaient ces motifs ;
- signale et supprime les objets suspects (`RemoteEvent`/`RemoteFunction` intégrés, `Sound` à volume excessif) ;
- regroupe dans un `Model`, définit le `PrimaryPart`, met à l'échelle (`Model:ScaleTo`) pour la hauteur cible, ancre (décor) ou désancre (unités), désactive les collisions des petits props ;
- renomme selon l'ID du thème (`u04`, `cap1`…) et pose les attributs `SourceAssetId`, `SourceCreator`, `SourceName` ;
- déplace vers la destination (`ServerStorage.UnitModels`, `Workspace.Map.Decor.<zone>`…).

Un modèle refusé au contrôle visuel est supprimé de la quarantaine et retiré du journal. Avant chaque playtest et avant publication : `tools/ScanPlace.luau` (lecture seule) sur toute la place — zéro motif suspect et zéro script hors des dossiers de code du jeu attendus.

Mesure de taille : `Model:GetExtentsSize()` mesure dans le repère du PrimaryPart (souvent tourné de 90° sur les assets du Toolbox) ; l'outil utilise la boîte englobante monde.

## 6. Intégration au jeu

| Élément | Destination | Lien avec le code |
|---|---|---|
| Unité / personnage | `ServerStorage.UnitModels.<model>` | `Theme.units[id].model = "<nom>"` ; `UnitService.applyVisual` le clone et le soude au joueur |
| Contenant gacha physique | `Workspace.Map.<anchor>` | `M.Gacha[id].anchor = "<nom>"` ; distance vérifiée par le serveur |
| Décor de zone | `Workspace.Map.Decor.<zoneId>` | aucun code ; rester à l'intérieur de la zone, ne pas bloquer les portes |
| Sons | `Theme.sounds.<clé> = "rbxassetid://<id>"` | `UIKit.sound(clé)` |
| Icônes / images | `Theme.images.<clé>` ou `Theme.units[id].icon` | appliqués par `ThemeApplier` |

Un nouveau thème = de nouveaux assets dans les mêmes emplacements et sous les mêmes noms : le code ne change pas.

## 7. Journal des assets

`03-theme-<nom>/assets.md`, une ligne par asset gardé — c'est ce qui permet de vérifier les licences et de remplacer un modèle plus tard :

| ID thème | Asset ID | Nom d'origine | Créateur | Lien Creator Store | Scripts supprimés | Parts | Échelle | Destination |
|---|---|---|---|---|---|---|---|---|

Les assets gratuits du Creator Store peuvent être utilisés dans ses expériences ; ils restent la création de leur auteur (pas de revente, pas de re-publication comme siens). Un asset retiré par la modération disparaît du jeu : le journal permet de le remplacer vite.

## 8. Pièges observés

- **Charge cachée dans des assets « No scripts » (test du 2026-11-04)** : 2 modèles gratuits sur 2 retenus (une capsule sci-fi et un lampadaire néon, deux créateurs différents à pseudo généré, descriptions bourrées de mots-clés) contenaient la même structure enfouie sous une Part : Script `Runtime` actif seulement dans Studio (`if RunService:IsStudio() then … else return end`), LocalScript `ScreenBuilder` qui construit une fenêtre « procédure + exemple de code », RemoteFunction `InputBindingPlatform`. Signature typique d'un leurre visant le développeur. D'où : quarantaine systématique, rapport avant tout usage, rejet du créateur.
- Une recherche « superhero » gratuite renvoie surtout des copies de personnages Marvel (Iron Man, Spider-Man, Hulk), souvent de comptes supprimés : chercher des descripteurs génériques et filtrer systématiquement.
- `verifiedCreatorsOnly` ne garantit pas des résultats « propres » : le filtre §3 s'applique quand même.
- Les « morphs » incluent presque toujours des scripts : nettoyage obligatoire, puis le kit gère la transformation lui-même.
- Les grandes maps du Toolbox (> 1 000 parts, scripts inclus) alourdissent le jeu et cassent la lisibilité du flux de joueur mesuré : préférer des props assemblés sur le blockout.
