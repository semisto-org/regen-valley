# SG Game Studio · modèle de jeu Roblox

Le point de départ de chaque jeu du **Super Génial Game Studio**. Le code Luau vit dans `src/`, Rojo le synchronise avec Roblox Studio, et Claude Code peut travailler dessus.

## Installation (une seule fois par Mac)

1. Installe [Roblox Studio](https://create.roblox.com/docs/studio/setup) et ouvre-le une fois.
2. Dans ce dossier, lance :
   ```bash
   ./scripts/setup-mac.sh
   ```
   Le script installe Homebrew, Git, GitHub CLI, Rokit, Rojo, Selene, StyLua, Wally, le plugin Rojo pour Studio, Claude Code et les extensions de Cursor ou VS Code.
3. Ouvre un **nouveau terminal** (sinon `zsh: command not found: rokit`), puis connecte-toi : `gh auth login` puis `claude`.

## Créer un nouveau jeu

Sur GitHub, bouton **Use this template** > nouveau repo (ex. `sg-obby-lave`), puis :

```bash
gh repo clone supergenial-be/sg-obby-lave && cd sg-obby-lave
rokit install
wally install
```

Remplis `docs/GAME.md` avec Eliott avant d'écrire la première ligne de code.

Dès que le jeu est publié une première fois (**File > Publish to Roblox**) : **File > Experience Settings > Security**, active **Enable Studio Access to API Services**. Sans ça, les données ne se sauvegardent pas en test dans Studio.

## Travailler au quotidien

1. `rojo serve` dans le terminal.
2. Dans Studio : ouvre ton jeu, onglet **Plugins > Rojo > Connect**. À refaire chaque fois que tu relances `rojo serve`.
3. Code dans Cursor (ou demande à Claude), Studio se met à jour tout seul.
4. En Play, l'Explorer montre la vue **Client** : clique sur l'onglet **Server** pour voir le code et les messages serveur.
5. Avant de committer : `./scripts/check.sh`.

## Brancher Claude sur Studio (MCP)

Claude peut alors lire la scène, lancer un playtest, lire la console et faire des captures. Le code, lui, reste dans `src/` et passe par Rojo et Git.

1. Dans Studio : **Assistant > … > Manage MCP Servers**, active **Enable Studio as MCP server**.
2. Juste en dessous, **Quick connect** : active **Claude Code** et **Claude Desktop**.
3. Redémarre Studio et Claude. Le voyant vert indique le nombre de clients connectés.

Sans Quick connect, la commande du serveur est `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP` (à mettre dans la config MCP du client, entrée `Roblox_Studio`). Doc : [Connect to the Roblox Studio MCP server](https://create.roblox.com/docs/studio/mcp).

Toujours demander un **plan** à Claude avant qu'il construise dans la scène, et sauvegarder le place avant un gros changement.

## Données et boutique

- **Données joueur** : `DataService` s'appuie sur [ProfileStore](https://madstudioroblox.github.io/ProfileStore/) (installé par `wally install`). Il verrouille la sauvegarde sur un seul serveur, ce qui empêche la duplication d'objets. Dans une place non publiée, les données sont simulées et rien n'est sauvegardé.
- **Boutique** : crée les game passes et produits dans le Creator Dashboard, puis colle leurs IDs dans `Config.Shop`. Les prix ne s'écrivent jamais dans le code : `ShopService` les lit chez Roblox, on peut donc les changer sans republier.

## Skills d'Eliott

Dans `.claude/skills/`, Claude les charge tout seul quand la demande correspond :

| Skill | Pour quoi |
|---|---|
| `roblox-jeu-par-genre` | Créer un jeu complet d'un genre (recherche, boucle, construction, tests, publication) |
| `roblox-game-retheme` | Jouer à un jeu pour en tirer les mécaniques, puis les refaire avec un thème 100 % original |
| `roblox-animations-vfx` | Attaques, animations, VFX, cinématiques, créatures, modèles 3D |
| `roblox-ui-board` | Interfaces d'après un style, et le board du projet |

## Où mettre quoi

| Dossier | Dans Studio | Pour quoi |
|---|---|---|
| `src/server/Services/` | ServerScriptService | Logique serveur (données, achats, règles) |
| `src/client/Controllers/` | StarterPlayerScripts | Interface, caméra, effets |
| `src/shared/` | ReplicatedStorage | Réglages, remotes, utilitaires communs |

Les décors, modèles 3D et interfaces se construisent dans Studio. Seul le code passe par Git.

## Bien utiliser Claude (et économiser des tokens)

- **Une tâche par session**, précise : « Ajoute un double saut dans un nouveau `MovementController` ».
- **`/clear`** entre deux tâches, **`/compact`** si une session s'allonge.
- **Sonnet** pour le code courant, **Opus** pour concevoir un gros système, **Haiku** pour les petites retouches (`/model`).
- Ne colle pas des logs entiers : seulement l'erreur et la ligne concernée.
- Le `CLAUDE.md` décrit le projet à Claude. Garde-le à jour, c'est lui qui évite de tout relire à chaque fois.
