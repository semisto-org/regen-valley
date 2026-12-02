# Architecture Studio, kit de départ et injection

## Sommaire
1. Kit de départ
2. Arborescence dans Studio
3. Conventions qui rendent le jeu « re-thémable »
4. Adapter le kit au Blueprint (où changer quoi)
5. Ordre de construction
6. Injection : Roblox Studio MCP / Rojo / manuel
7. Map
8. Réglages Studio et lecture de l'Output

## 1. Kit de départ

`assets/starter-kit/` contient un petit jeu complet et fonctionnel « choisis ton perso et progresse » (choix de départ, unités, revenu passif, upgrades, gacha avec chance et pity, zones avec portes, rebirth, gamepasses/produits, sauvegarde) : le point de départ de la Phase 4. **On ne repart pas de zéro, on adapte** : remplacer les valeurs de `Mechanics`, écrire le module de thème, caler l'UI sur les captures, ajouter/retirer des systèmes selon le Blueprint.

Copier le kit dans `04-build/` avant de le modifier (le skill reste intact pour le prochain jeu). Après chaque modification : autotest serveur `python3 scripts/selftest_kit.py 04-build --luau <luau>` (voir SKILL.md), et vérification des types si luau-lsp est disponible (`python3 scripts/build_rbxmx.py 04-build --sourcemap 04-build/sourcemap.json` puis `luau-lsp analyze --platform=roblox --sourcemap=… --definitions=@roblox=globalTypes.d.luau 04-build/src`).

## 2. Arborescence dans Studio

```
ReplicatedStorage
└── Shared (Folder)
    ├── Config
    │   ├── Mechanics      ModuleScript  toutes les valeurs mesurées, IDs neutres, aucun texte
    │   └── ActiveTheme    ModuleScript  return "<NomDuThème>"
    ├── Themes
    │   ├── Neutre         ModuleScript  gabarit (libellés neutres)
    │   └── <Nom>          ModuleScript  habillage complet du thème
    └── Lib
        ├── Theme          accès unique à l'habillage + Theme.validate()
        ├── Formulas       coûts, revenus, multiplicateurs (partagé serveur/client)
        ├── GachaMath      poids/probabilités (même source pour tirage et affichage)
        ├── NumberFormat   1.23K, pourcentages, multiplicateurs
        ├── Net            déclaration unique des remotes
        └── Util           deepCopy, reconcile, resetPath
ServerScriptService
└── Server (Folder)
    ├── Main               Script        init puis start des services
    ├── Guard              ModuleScript  rate limit + validation de toutes les entrées client
    └── Services
        ├── DataService          sauvegarde, verrou de session, réplication (remote State)
        ├── EconomyService       monnaies, revenu passif, upgrades, leaderstats, notifications
        ├── UnitService          choix de départ, achat, équipement, visuel
        ├── GachaService         tirages (chance, pity)
        ├── ZoneService          déblocage + portes à ProximityPrompt
        ├── RebirthService       reset + multiplicateur
        └── MonetizationService  gamepasses, ProcessReceipt idempotent
ServerStorage
└── UnitModels (Folder)    modèles 3D des unités du thème (nom = Theme.units[id].model)
StarterPlayer.StarterPlayerScripts
└── Client (Folder)
    ├── Main               LocalScript   monte l'UI, demande l'état
    ├── State              ModuleScript  miroir lecture seule des données
    └── UI
        ├── UIKit          composants responsive + panneaux + toasts
        ├── ThemeApplier   attributs Theme* -> couleurs/textes/polices/images
        └── Screens        Hud, Starter, Panels, Common
Workspace
└── Map (Folder)           Zones, Gates (portes = zoneId), Bounds, Spawn  (tools/BuildMap.luau)
ReplicatedStorage.Remotes  créé au lancement par Net (ne pas créer à la main)
```

## 3. Conventions qui rendent le jeu « re-thémable »

- **IDs neutres** partout (`u04`, `r3`, `z2`, `cap1`, `up_income`). Le code compare des IDs, jamais des noms.
- **Aucune chaîne affichée dans le code de jeu** : tout texte passe par `Theme.text(clé)` / `Theme.name(type, id)` ou l'attribut `ThemeText`. Les notifications serveur envoient une clé (`"err.funds"`), le client la traduit.
- **Aucune couleur/police/image en dur dans l'UI** : attributs `ThemeBg`, `ThemeTextColor`, `ThemeStroke`, `ThemeFont`, `ThemeImage`… (voir `luau/ui-responsive.md`). Une couleur manquante s'affiche en magenta : impossible de la rater.
- **Autorité serveur** : prix, gains, tirages, distances, déblocages sont calculés et vérifiés côté serveur ; le client envoie des intentions (« acheter u04 »), jamais des montants.
- **Services** : `init(services)` (références croisées, sans yield) puis `start()` (connexions, boucles). Ajouter un service = l'ajouter à `ORDER` dans `Main`.
- **Réplication** : les services modifient `DataService.get(player)` puis appellent `DataService.push(player, "clé1", "clé2")` ; le client écoute avec `State.on({ "clé1" }, fn)`.
- **`Theme.validate(M)`** au démarrage : liste les IDs sans habillage. Zéro warning attendu avant toute livraison.

## 4. Adapter le kit au Blueprint (où changer quoi)

| Le Blueprint dit… | Modifier |
|---|---|
| valeurs, coûts, poids, tick, multiplicateurs | `Config/Mechanics` uniquement |
| formule de revenu différente (cumul, zone courante au lieu de meilleure zone) | `Lib/Formulas.incomePerSecond`, `zoneMultiplier` |
| le rebirth déduit le coût sans reset de la monnaie | `RebirthService` (commentaire dans le code) |
| gain par action (clic, coup, récolte) au lieu de passif | nouveau remote dans `Net` + handler dans `EconomyService` avec `Guard.allow` calé sur le cooldown mesuré, et `Guard.near` si l'action vise un objet du monde |
| combat / ennemis / PV | nouveau service (`CombatService`) : PV et dégâts côté serveur, client = animations |
| quêtes, récompenses quotidiennes | nouveau service + champs dans `dataTemplate()` (incrémenter `_v`, migration) |
| le perso joué EST l'unité (morph) au lieu d'un compagnon | `UnitService.applyVisual` : remplacer le personnage (`Players.CharacterAutoLoads` + modèle de StarterCharacter, ou `HumanoidDescription`) |
| UI de l'original | positions/tailles dans `Screens/*` (relevées sur les captures, en px à 1280×720) |
| nouvel écran | nouveau module dans `Screens` + bouton dans `Hud.MENU` + `UIKit.panel` |

## 5. Ordre de construction

1. `Mechanics` rempli depuis le Blueprint (chaque valeur commentée `-- M07, A`).
2. Module de thème `Themes/<Nom>` depuis la table de correspondance ; `ActiveTheme`.
3. Autotest vert, injection du code, playtest « à vide » : zéro erreur, `Theme.validate` sans warning.
4. Systèmes un par un dans l'ordre de la boucle (choix de départ → gain → achat → upgrade → gacha → zones → rebirth), playtest après chacun.
5. UI calée sur les captures (HUD d'abord, puis chaque panneau).
6. Map (`tools/BuildMap.luau`, puis habillage du thème).
7. Monétisation (IDs créés par l'utilisateur sur le Creator Hub ; tant qu'ils valent 0, tout est désactivé proprement).
8. Phase 5.

## 6. Injection

### 6a. Roblox Studio MCP (préféré)

Outils `mcp__…Roblox_Studio__*` (charger leurs schémas via ToolSearch).
1. `list_roblox_studios` → `studio_id` ; `get_studio_state` → doit être en Edit (sinon `start_stop_play(false)`).
2. Lister ce qu'il faut créer : `python3 scripts/build_rbxmx.py 04-build --list` (chemin Roblox, classe, fichier, dans l'ordre parent → enfant).
3. Créer les dossiers d'un coup avec `execute_luau` (datamodel `Edit`) :
   ```lua
   local function ensureFolder(path)
   	local cur = game
   	for name in string.gmatch(path, "[^%.]+") do
   		if name ~= "game" then
   			local nxt = cur:FindFirstChild(name)
   			if not nxt then
   				nxt = Instance.new("Folder")
   				nxt.Name = name
   				nxt.Parent = cur
   			end
   			cur = nxt
   		end
   	end
   end
   for _, p in { "ReplicatedStorage.Shared.Config", "ReplicatedStorage.Shared.Themes", "ReplicatedStorage.Shared.Lib",
   	"ServerScriptService.Server.Services", "StarterPlayer.StarterPlayerScripts.Client.UI.Screens", "ServerStorage.UnitModels" } do
   	ensureFolder(p)
   end
   return "ok"
   ```
4. Chaque script : `multi_edit` avec `file_path` = chemin (`game.ReplicatedStorage.Shared.Config.Mechanics`), `className`, et une seule édition `old_string: ""`, `new_string: <contenu complet du fichier>`. Créer dans l'ordre de la liste (modules partagés d'abord).
5. Modifier un script existant : `multi_edit` avec des `old_string` exacts (lire d'abord avec `script_read`). Remplacer tout un fichier : `execute_luau` pour `Destroy()` l'ancien, puis recréer comme en 4.
6. Vérifier : `search_game_tree` (path `ReplicatedStorage`, `ServerScriptService`, `StarterPlayer`, max_depth 6).
7. Tester : `start_stop_play(true)`, attendre quelques secondes, `get_console_output`, inspecter l'état serveur avec `execute_luau` datamodel `Server` (ex. `return game:GetService("HttpService"):JSONEncode(require(game.ServerScriptService.Server.Services.DataService).get(game.Players:GetPlayers()[1]))`), `screen_capture` pour voir l'UI, puis `start_stop_play(false)`.
8. Rappeler à l'utilisateur de **sauvegarder la place** (Fichier → Enregistrer / Publier) : les changements MCP vivent dans la session Studio ouverte.

### 6b. Rojo

Le kit a la structure Rojo (`default.project.json`, `.server.luau`, `.client.luau`). L'utilisateur installe Rojo + le plugin Studio, lance `rojo serve` dans `04-build/` et clique Connect dans Studio. Les fichiers restent la source de vérité.

### 6c. Manuel

1. `python3 scripts/build_rbxmx.py 04-build` → `04-build/build/Shared.rbxmx`, `Server.rbxmx`, `Client.rbxmx`.
2. Dans Studio : clic droit sur **ReplicatedStorage** → *Insert from File…* → `Shared.rbxmx` ; **ServerScriptService** → `Server.rbxmx` ; **StarterPlayer > StarterPlayerScripts** → `Client.rbxmx`.
3. Écrire `04-build/guide-installation.md` : ces 3 étapes + la Map (coller `tools/BuildMap.luau` dans la Command Bar, ou fournir un `.rbxmx`) + réglages (§8) + test. Si l'utilisateur préfère créer chaque script à la main, le guide liste pour chaque script : emplacement exact, type, nom, fichier source (sortie de `--list`).

## 7. Map

- `tools/BuildMap.luau` (via `execute_luau` en Edit, ou Command Bar) génère un blockout : une plateforme par zone, portes à ProximityPrompt sur toute la largeur, murs invisibles, spawn. Ajuster `ZONE` aux distances relevées sur l'original.
- Habillage : modèles Toolbox du thème + matériaux + `Lighting` (`Theme.data.lighting`).
  - Outils de génération de Studio via MCP si présents (`generate_procedural_model`, `generate_mesh`, `generate_material`, `generate_texture`, `generate_scene`) : prompts décrivant le **nouveau** thème, jamais l'original.
  - **Toolbox / Creator Store : source par défaut des modèles**, procédure complète (recherche, filtre IP, quarantaine, contrôle visuel, nettoyage, journal) dans `toolbox-assets.md`, outil `tools/PrepareToolboxModel.luau`. Vérification finale qu'aucun script ne traîne dans la map :
    ```lua
    local removed = 0
    for _, d in workspace.Map:GetDescendants() do
    	if d:IsA("LuaSourceContainer") then d:Destroy(); removed += 1 end
    end
    return removed .. " script(s) supprimé(s)"
    ```
- Modèles d'unités : `ServerStorage.UnitModels.<model>` (Model avec PrimaryPart, ancré ou non : `UnitService` soude et désancre).

## 8. Réglages Studio et lecture de l'Output

- **DataStore en Studio** : publier la place, puis *Game Settings → Security → Enable Studio Access to API Services*. Sans ça, `DataService` passe en « données temporaires » (warning explicite) — normal pour un premier test.
- *Game Settings → Security → Allow HTTP Requests* : inutile pour ce kit.
- Lecture de l'Output : `[Theme] … entrée(s) manquante(s)` → compléter le module de thème ; `[Guard:<Remote>]` → erreur dans un handler (trace jointe) ; `[DataService]` → sauvegarde ; `Infinite yield possible on 'ReplicatedStorage:WaitForChild("Remotes")'` → le serveur n'a pas démarré (erreur plus haut dans l'Output).
