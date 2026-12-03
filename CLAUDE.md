# CLAUDE.md

Roblox game, Luau, synced to Studio with Rojo. Regen Valley: Michael's solo project for Semisto (no Eliott), audience 11+. Reply in French.

## Map
- `src/server/` → ServerScriptService.Server. `Main.server.luau` boots every module in `Services/`.
- `src/client/` → StarterPlayerScripts.Client. `Main.client.luau` boots every module in `Controllers/`.
- `src/shared/` → ReplicatedStorage.Shared. `Config.luau` (tuning values), `Remotes.luau` (all RemoteEvents), `Modules/` (pure helpers).
- `docs/GAME.md`: game design spec. Read it only when the task is about gameplay rules.
- `docs/REGLES.md`: studio rules as a checklist (first session, mobile, UI/art, ethical monetization). Read it before delivering anything players see.
- `docs/STYLE.md`: art direction (references, palette, UI kit, models, lighting). Read it before any visual task.
- Existing services: `DataService` (ProfileStore: Get/Set/Increment/IsLoaded), `LeaderstatsService`, `ShopService` (passes + products from `Config.Shop`, prices read live, idempotent receipts). Client: `DataController` (Get/OnChanged).
- Regen Valley grey-box of the first 5 minutes (tuning in `Config`, no buttons: every gesture is walking onto an object): `FarmService` (one plot per player: ruin, brambles, apple tree grown by real elapsed time with plaque and bird, 4 radish beds, sell stand; first-session steps `Config.Steps` saved in `Step`; proximity poll; GetPlot/SetTarget/AddBasket/GetBasket/ChaseDone), `RaccoonService` (server humanoid raccoon that steals the basket and flees inside the plot, caught by distance; Steal/Band/IsChased), `SessionService` (per-player timeline through the `Phase` player attribute: Day, Night with the band of three, End banner). Saved data: Coins, Level, Step, AppleAt, Beds, WateredDay, Chases, Caught. Player attributes read by the client: `Basket`, `Phase`, `ChaseEnd`, `ChaseTotal`, `Intro`, `PlotCenter`, `PlotReady`, `Bird`; ObjectValue `Target` under the player.
- 3D models: imported by hand into `ServerStorage.Models.<Raccoon|Radish|AppleTree>` (sizes and yaw in `Config.Models`); `src/server/Models.luau` (clone/fit/weldTo) dresses the raccoon, radishes and apple tree with them, code blocks remain the fallback. Radishes with a model carry `HasVisual` and are grown client-side with `ScaleTo`.
- Controllers: `HudController` (coins, basket, chase countdown disc, toasts, end banner; UIScale on 720 px; Toast), `GuideController` (yellow beam to `Target`), `PlantViewController` (radish growth tween from `RipeAt`), `AmbianceController` (per-player lighting from `Config.Light`: golden haze, dull ruin until something is planted, night; ambient loops wind/birdsong/night), `EffectsController` (leaf and harvest puffs, fireflies at night, one-shot sounds; watches the player's `Plot_<UserId>` folder and the `Toast` sound argument), `IntroController` (first-arrival fly-over). `src/client/Sfx.luau`: sounds from `Config.Sounds` (0 = silent; play/loop). Shared: `Modules/Growth` (tree height, bird, radish ripeness; `Config.StudioTimeScale` speeds the tree up in Studio).
- Remotes: `DataChanged` (server→client), `ShopPrompt` (client→server), `Toast` (server→client, text, optional sound key).
- Packages: Wally (`wally.toml`) → `ServerPackages/` (gitignored, `wally install`). Never edit packages.
- `.claude/skills/`: Eliott's skills (genre game, retheme, animations/VFX, UI, idea review committee). `.claude/agents/comite-*`: the committee's subagents. Inside this repo, code goes in `src/` per these conventions, not into the place.

## Conventions
- One system = one file. New server feature → `Services/XService.luau`; client → `Controllers/XController.luau`. No edits to `Main.*` needed.
- Module shape: table with optional `:Init(all)` (grab other modules, no yielding) and `:Start()` (connect events, loops).
- `--!strict` by default. PascalCase modules/methods, camelCase locals, UPPER_SNAKE constants.
- Numbers players see or we tune go in `Config.luau`, not inline.
- New remote: add its name to `NAMES` in `Remotes.luau`, use `Remotes.get("Name")`.
- Server is authoritative: validate every client remote arg (type, range, cooldown). Never trust client values for currency.
- Player data only through `DataService` (never DataStoreService directly). Never hard-code Robux prices.
- Wrap DataStore/HTTP/MarketplaceService calls in `pcall`.
- Use `task.wait/spawn/delay`, never `wait/spawn/delay`.
- In-game strings (everything players see: UI, prompts, leaderstats, names) in English by default, for every game of the studio. Comments stay in French. Keep data keys unchanged when translating (saved data).

## Workflow
- Before a PR that changes what players see: check it against `docs/REGLES.md`, test at phone size, attach before/after screenshots when the look changes. Say in the PR which rule you break on purpose, and why.
- Check: `./scripts/check.sh` (stylua --check, selene, rojo build). Run it after edits, fix only what fails.
- Studio MCP (if connected): use it to inspect the scene, playtest, read console. Write code as files in `src/` (Rojo syncs), not via `multi_edit`.
- Format: `stylua src`. Live sync: `rojo serve` (human runs it, not you).
- Don't read `*.rbxl`, `sourcemap.json`, `build/`. Don't scan the whole repo: the map above is accurate; open only files the task touches.
- Keep this file updated when you add a service, controller or remote (one line each in Map).
- Small commits, message in French, imperative ("Ajoute le double saut").
