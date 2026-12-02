---
name: roblox-game-retheme
description: Rétro-ingénierie d'un jeu Roblox existant en y JOUANT réellement (computer use, comme un testeur QA - explorer, tester, chronométrer, mesurer économie et taux de drop), puis Blueprint indépendant du thème et reconstruction du même jeu dans Roblox Studio (Luau modulaire, DataStore, remotes sécurisés, UI, map) avec un nouveau thème. À utiliser dès que l'utilisateur veut jouer à un jeu Roblox pour l'analyser, le décortiquer, le refaire, le cloner, s'en inspirer, l'adapter, le reskin ou changer son thème (ex. « refais ce simulator avec des super-héros », « analyse ce jeu Roblox et recrée-le »), ou ajouter un 3e/4e thème à un jeu déjà refait, même s'il ne dit ni « skill » ni « retheme ».
---

# Roblox Game Retheme

Refaire un jeu Roblox existant avec un autre habillage : même boucle, même progression, même économie, même équilibrage, même structure d'UI — noms, visuels, lore, sons et textes 100 % nouveaux.

Le principe qui guide tout : **MÉCANIQUE** (règles, chiffres, flux, layout) ≠ **THÉMATIQUE** (tout ce que le joueur voit, lit, entend). La mécanique se mesure et se conserve à l'identique ; la thématique se recrée de zéro. Cette séparation rend le clone légal (on ne copie aucune expression protégée) et réutilisable (un 3e thème = un nouveau module de thème, pas un nouveau jeu).

## Règles (et pourquoi elles comptent)

- **Jouer comme un joueur.** Pas d'exploit, d'injecteur, de décompilation, de `saveinstance`, de lecture mémoire, d'extraction de scripts/modèles, de macro ou d'auto-clicker. Ça viole les Conditions de Roblox (le compte de l'utilisateur risque un ban) et un Blueprint doit venir de l'observation, pas du code d'autrui. Les mesures se font à rythme humain : si un taux exige 5 000 essais, on s'appuie sur les taux affichés/wiki et on le note en confiance basse plutôt que de farmer en boucle.
- **Zéro dépense réelle.** Aucune confirmation d'achat Robux, jamais. Si une fenêtre d'achat s'ouvre : la fermer, noter prix + effet décrit. Les gamepasses se lisent, ne s'achètent pas.
- **Zéro copie d'assets.** Aucun asset, nom, logo, son, texte, icône ou modèle de l'original. Le *layout* de l'UI (position et rôle des éléments) est une mécanique et se reproduit ; son *rendu* (art, icônes, couleurs, police distinctive) se recrée.
- **Contenu 100 % original dans le nouveau thème.** Pas de personnages, costumes iconiques, noms ou marques protégés (Marvel, DC, Nintendo, anime…). Voir la checklist IP dans `references/correspondance-thematique.md`.
- **Logique séparée du thème** dans le code : aucune chaîne affichée, couleur ou asset ID dans les modules de mécanique.

## Arborescence du projet

Demander (ou créer) un dossier projet sur l'ordinateur de l'utilisateur, puis :

```
<projet>/
├── 01-jeu/            journal.md, captures/NNN_slug.png, mesures/*.csv, sources.md
├── 02-blueprint/      blueprint.md
├── 03-theme-<nom>/    correspondance.md, palette + direction artistique
├── 04-build/          src/ (code Luau, structure Rojo), guide-installation.md
└── 05-tests/          comparaison.md, bugs.md
```

## Phase 0 — Cadrage (2 minutes)

1. Récupérer : le jeu (lien, placeId ou nom exact), le nouveau thème, le dossier projet, le temps de jeu accordé (30–90 min typique), et s'il dispose d'un **compte secondaire** (indispensable pour un vrai « nouveau joueur » si son compte a déjà une sauvegarde dans ce jeu). S'il manque le jeu ou le thème, poser une seule question courte.
2. Vérifier les outils, dans cet ordre, et annoncer le résultat en une ligne :
   - **Computer use** : charger le skill `computer-use` s'il est listé, puis l'activer (`enable__mcp__remote-devices__computer` ou outils `mcp__computer-use__*`).
   - **Client Roblox** installé sur la machine.
   - **Roblox Studio MCP** (`list_roblox_studios`) ou **Rojo** (`rojo --version` via le shell de l'appareil).
3. **Ordinateur injoignable** (« device not connected », erreurs de bridge) : réessayer une fois, puis dire que l'ordinateur est peut-être en veille, éteint ou que l'app Claude desktop est fermée, et avancer en attendant sur ce qui n'en dépend pas : page du jeu, wikis et guides (étape 6 de la Phase 1, en marquant ces valeurs confiance C), préparation du dossier, copie du kit, autotest.
4. **Si computer use est indisponible : le dire immédiatement**, puis proposer, au choix : (a) l'utilisateur enregistre ses parties en vidéo et on les analyse image par image ; (b) jeu guidé : on lui dicte les actions et ce qu'il doit capturer/noter. Détails dans `references/jouer-avec-computer-use.md` §Plan B.

## Phase 1 — Jouer au jeu (reverse engineering par le gameplay)

Lire `references/jouer-avec-computer-use.md` avant la première action (lancement du client, contrôles, captures sur disque, économie de screenshots). Ouvrir `01-jeu/journal.md` à partir de `references/template-journal.md` et le remplir **au fil de l'eau**, horodaté — un journal reconstitué de mémoire perd les chiffres.

Suivre le protocole dans l'ordre ; chaque étape a un livrable dans le journal :

1. **Nouveau joueur.** Depuis un compte sans sauvegarde : onboarding, tutoriel, ce que le jeu pousse à faire (flèches, pulsations, popups), la première minute seconde par seconde, le premier achat (à t+?, coût, gain). C'est ce qui fait la rétention ; ça doit être reproduit au plus près.
2. **Exploration complète.** Chaque zone de la map, chaque menu, bouton, onglet, shop, paramètre. Une capture par écran et par état (vide/plein, verrouillé/déverrouillé). Pour chaque UI : layout (positions en % de l'écran), couleurs dominantes, type de police, icônes, animations d'ouverture, sons repérables. Remplir l'inventaire des écrans et des zones.
3. **Test de chaque système.** Choix de perso/créature, combat, récolte, achat, amélioration, rebirth, quêtes, événements, classement, gamepasses (observer seulement). Pour chacun : règle observée, entrées/sorties, conditions, cas limites (argent insuffisant, inventaire plein, max level).
4. **Mesures chiffrées.** Méthodes dans `references/mesures-economie-drops.md` ; calculs avec `scripts/economy.py` (taux de gain, courbes de coût) et `scripts/drops.py` (taux de drop, intervalles de confiance, comparaison aux taux affichés). Chaque valeur = méthode + n + formule déduite + **niveau de confiance A/B/C/D**. Une valeur sans confiance n'est pas utilisable au Blueprint.
5. **Progression longue.** Jouer jusqu'aux paliers suivants dans le budget de temps : relever le temps pour atteindre chaque jalon (1er upgrade, zone 2, 1er rebirth…). Ces temps sont la mesure n°1 du « feeling » à reproduire.
6. **Sources secondaires.** Page du jeu (description, gamepasses + prix, badges, taille serveur, date de MAJ), wikis, guides, vidéos. Tout ce qui en sort est confronté aux observations et noté dans `01-jeu/sources.md` ; observé > affiché en jeu > wiki récent > inféré.

**Critère de sortie** : chaque système a règle + valeurs + confiance, ou figure explicitement dans « Trous / non observé » avec la valeur par défaut qu'on retiendra. Faire un point court à l'utilisateur (systèmes couverts, trous, temps passé) avant la Phase 2.

## Phase 2 — Blueprint (indépendant du thème)

Remplir `02-blueprint/blueprint.md` depuis `references/template-blueprint.md`. Points clés :

- Boucle de gameplay (core loop + méta-loop) et motivations du joueur (collection, puissance, statut, social).
- Chaque système : règles, table de paramètres (valeur, unité, formule, source, confiance), états, cas limites, remotes nécessaires.
- UI : arborescence des écrans, layout de chaque écran en coordonnées Scale, comportements (ouverture, animation, son, état vide).
- Map et flux du joueur : zones, distances, positions des shops/portes, chemin du nouveau joueur.
- **Identifiants neutres partout** (`u01`, `r3`, `z2`, `soft`, `cap1`, `up_income`) : ce sont les clés qui relieront mécanique et thème dans le code.
- Table **MÉCANIQUE / THÉMATIQUE** : chaque élément classé M (conservé) ou T (remplacé).
- Hypothèses : pour chaque trou, la valeur retenue et pourquoi.

Le Blueprint ne contient aucun nom, texte ou visuel de l'original sauf dans la colonne « référence interne » de la table M/T (nécessaire pour la correspondance, jamais livré dans le jeu).

## Phase 3 — Adaptation au nouveau thème

Suivre `references/correspondance-thematique.md` :

1. Trouver la « promesse » du thème original (fantasme du joueur) et son équivalent dans le nouveau thème, puis mapper chaque **axe mécanique** sur une métaphore du nouveau thème (échelle de rareté → échelle de puissance, monnaie, contenant gacha, zones, rebirth, stats, capacités).
2. Remplir `03-theme-<nom>/correspondance.md` : chaque ID neutre → nom, description, direction visuelle, couleur, icône/modèle, son. Niveau de détail attendu du module de thème qui en découle : `references/exemple-theme-heros.luau` (exemple — inventer de nouveaux noms à chaque projet, ne pas le recopier).
3. Définir palette, polices (polices Roblox intégrées), style des icônes et ambiance de map.
4. **Équilibrage identique** : aucun chiffre ne bouge. Si le thème « appelle » un changement (ex. un héros cosmique devrait rapporter plus), c'est le nom qui s'adapte au chiffre, pas l'inverse.
5. Passer la checklist IP (noms vérifiés par recherche web, pas de costume iconique, attention au mot « Super Heroes », marque déposée).

Montrer la table à l'utilisateur avant de construire : c'est le moment où un changement coûte le moins.

## Phase 4 — Construction dans Roblox Studio

**Dans un repo créé depuis `sg-game-template`** : garder son architecture (`CLAUDE.md`), y porter les systèmes du kit en `Services/` et `Controllers/`, et garder son `DataService` (ProfileStore) et son `ShopService` au lieu de ceux du kit. Injection par Rojo. Hors repo : **partir du kit** `assets/starter-kit/` : un petit jeu complet « choisis ton perso et progresse » (choix de départ, unités, revenu passif, upgrades, gacha chance/pity, zones à portes, rebirth, gamepasses, sauvegarde, UI responsive thémable), vérifié par l'analyseur de types Luau. Le copier dans `04-build/`, puis l'adapter au Blueprint plutôt que tout réécrire. Architecture, conventions, « où changer quoi » et ordre de construction : `references/architecture-studio.md` (à lire en premier). Patterns expliqués dans `references/luau/` :

| Besoin | Fichier |
|---|---|
| Sauvegarde, verrou de session, migrations | `luau/datastore.md` |
| Remotes, rate limit, validation | `luau/remotes-securises.md` |
| Gacha, raretés, pity, chance, affichage des taux | `luau/gacha-raretes.md` |
| Monnaies, revenus, coûts, formatage des nombres | `luau/economie.md` |
| Rebirth / prestige | `luau/rebirth.md` |
| UI responsive + application du thème | `luau/ui-responsive.md` |
| Revue de sécurité avant livraison | `checklist-anti-exploit.md` |

Principes :

- `ReplicatedStorage.Shared.Config.Mechanics` porte **tous** les chiffres du Blueprint, indexés par IDs neutres, sans aucun texte affiché. `ReplicatedStorage.Shared.Themes.<Nom>` porte **tout** l'habillage. `Config.ActiveTheme` choisit le thème. `Theme.validate()` signale au démarrage tout ID mécanique sans entrée de thème.
- Le serveur décide de tout (gains, coûts, tirages, distances) ; le client affiche et demande.
- UI : reproduire le layout mesuré sur les captures (positions/tailles en Scale), puis habiller via attributs `ThemeBg`, `ThemeText`, `ThemeFont`… appliqués par `ThemeApplier`. Changer de thème ne touche jamais au layout.
- **Assets 3D : Toolbox (Creator Store) par défaut** pour les unités/personnages, contenants gacha, décor et props ; parts simples pour la structure (sols, portes, murs) ; outils de génération de Studio en repli. Procédure obligatoire dans `references/toolbox-assets.md` : liste de besoins tirée de la table de correspondance → `search_asset` (gratuit uniquement, mots-clés génériques, jamais un nom de franchise) → filtre (franchises protégées, éléments de l'original, comptes supprimés, poids) → accord de l'utilisateur puis insertion en quarantaine (`ServerStorage._Quarantine`) → contrôle visuel (`screen_capture`) → `tools/PrepareToolboxModel.luau` (suppression de tous les scripts, échelle, PrimaryPart, nom = ID du thème) → destination → journal `03-theme-<nom>/assets.md` → `tools/ScanPlace.luau` avant chaque playtest. Des assets gratuits annoncés « No scripts » cachent des charges actives dans Studio : un asset piégé est rejeté avec tout son créateur, jamais simplement nettoyé.

**Injection**, par ordre de préférence (détails dans `references/architecture-studio.md` §6) :
1. **Roblox Studio MCP** connecté : `python3 scripts/build_rbxmx.py 04-build --list` donne chemins et classes ; dossiers via `execute_luau` (datamodel `Edit`), scripts via `multi_edit` (+ `className`), vérification `search_game_tree`, test `start_stop_play` + `get_console_output`. Rappeler à l'utilisateur de sauvegarder la place.
2. **Rojo** : le kit a déjà la structure (`default.project.json`) ; l'utilisateur lance `rojo serve`.
3. **Manuel** : `python3 scripts/build_rbxmx.py 04-build` produit 3 fichiers `.rbxmx` à insérer (clic droit sur le service → *Insert from File…*) + `04-build/guide-installation.md` pas à pas (emplacement exact, type, nom de chaque script).

Map de départ : `assets/starter-kit/tools/BuildMap.luau` (zones, portes à ProximityPrompt, murs, spawn) exécuté en mode Edit, puis habillage avec les assets Toolbox du thème (`Workspace.Map.Decor.<zone>`).

**Autotest avant chaque injection** : `python3 scripts/selftest_kit.py 04-build --luau <binaire luau>` exécute tout le code serveur hors de Studio (API Roblox simulée, horloge virtuelle) et lance ~65 tests génériques lus depuis `Mechanics` : choix de départ, revenu par tick, entrées malveillantes (NaN, inf, types faux), limitation de débit, débits d'upgrades = formule, gacha (vérifications, fréquences = taux affichés sur 20 000 tirages, pity), zones dans l'ordre, rebirth (chemins remis à zéro), ProcessReceipt idempotent, sauvegarde (verrou de session, BindToClose), format des nombres. Zéro FAIL avant d'injecter : ça coûte quelques secondes et évite des allers-retours dans Studio. Runtime : archive `luau-<os>.zip` des releases GitHub de luau-lang/luau. Ajouter un test dans `scripts/selftest/tests.luau` pour chaque système ajouté au kit. L'autotest ne couvre ni l'UI ni la physique : le playtest reste indispensable.

## Phase 5 — Test et comparaison

1. **Boucle d'erreurs** : autotest vert, puis lancer le playtest, lire l'Output (`get_console_output` ou copie de l'utilisateur), corriger, relancer, jusqu'à zéro erreur/warn non expliqué. Faire aussi tester l'utilisateur : il juge le feeling mieux que des logs.
2. **Rejouer les deux jeux** avec le même protocole et la même liste de métriques (temps jusqu'aux jalons, gain/s aux mêmes stades, coûts des N premiers niveaux, taux affichés, durées d'animation, cooldowns). Pour la version Studio : playtest + `character_navigation` / `user_mouse_input`, ou `execute_luau` en datamodel `Server` pour lire l'état du joueur.
3. Remplir `05-tests/comparaison.md` : métrique | original | clone | écart | verdict. Tolérance : ±5 % sur les chiffres, ±10 % sur les temps. Corriger les écarts **dans `Mechanics` uniquement** (jamais dans un module de thème), re-mesurer.
4. Passer `references/checklist-anti-exploit.md` avant de déclarer le jeu prêt.

## Livrables finaux

Journal + captures + mesures, Blueprint, table de correspondance, code (dans Studio et/ou `04-build/src/`), guide d'installation, rapport de comparaison, liste des écarts restants et hypothèses. Message final : ce qui est identique, ce qui diffère et pourquoi, la prochaine étape utile.

## Ajouter un 3e, 4e thème

Phases 1, 2 et 4 (code) sont déjà faites. Refaire uniquement la Phase 3 → créer `Themes/<NouveauNom>` (copie du module existant, mêmes clés) → nouveaux assets Toolbox aux mêmes emplacements et sous les mêmes noms (`references/toolbox-assets.md`) → `ActiveTheme = "<NouveauNom>"` → `Theme.validate()` sans warning (il compare aussi chaque clé au gabarit `Neutre` : texte, couleur ou police oubliés sont listés) → autotest → rejouer la Phase 5 en version courte (UI + map, les chiffres n'ont pas bougé).
