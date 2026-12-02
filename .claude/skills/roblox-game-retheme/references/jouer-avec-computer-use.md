# Jouer à un jeu Roblox avec computer use

## Sommaire
1. Mise en place
2. Lancer le jeu
3. Contrôles dans le client
4. Captures d'écran sur disque
5. Lire les chiffres à l'écran
6. Économiser les screenshots
7. Plan B : vidéos ou jeu guidé

## 1. Mise en place

- Charger le skill `computer-use` s'il est listé et suivre son flux d'accès (`computer_resolve_access` → `computer_request_access` avec l'app **Roblox** ; ajouter **RobloxStudio** pour la Phase 5).
- Les outils « background » (`computer_app_*`) suffisent pour lire l'écran et cliquer l'UI. Un jeu 3D a souvent besoin du focus clavier (déplacements, maintien de touche) : si les touches ne sont pas prises en compte en background, demander le contrôle plein écran (`computer_request_full_control`) en expliquant pourquoi — l'utilisateur a explicitement demandé que Claude joue via le contrôle d'écran.
- Prévenir l'utilisateur : pendant le contrôle plein écran, il ne doit pas toucher souris/clavier.
- Client en **fenêtré**, taille fixe (ex. 1280×800) pour des captures comparables d'une session à l'autre. Paramètres du jeu : graphismes bas si la machine rame (la fluidité fausse les chronos).
- Compte : un compte secondaire neuf pour l'étape « nouveau joueur » ; sinon noter dans le journal que l'onboarding n'a pas pu être observé à froid.

## 2. Lancer le jeu

Dans l'ordre :
1. Shell de l'appareil (macOS) : `open "roblox://experiences/start?placeId=<PLACE_ID>"`. Windows : `start "" "roblox://experiences/start?placeId=<PLACE_ID>"`.
2. Navigateur (Claude in Chrome, pas computer use — les navigateurs sont en lecture seule pour computer use) : ouvrir `https://www.roblox.com/games/<PLACE_ID>` et cliquer **Play** ; accepter l'ouverture de l'app Roblox si le navigateur la propose.
3. Sinon : demander à l'utilisateur de lancer le jeu, puis prendre la main.

Le placeId est le nombre dans l'URL `roblox.com/games/<placeId>/nom`. Vérifier par une capture que le bon jeu est chargé (titre, écran de chargement).

## 3. Contrôles dans le client

| Action | Entrée |
|---|---|
| Avancer / reculer / gauche / droite | maintenir `w` `s` `a` `d` (durée = distance ; ~16 studs/s par défaut, à vérifier) |
| Sauter | `space` |
| Tourner la caméra | clic droit maintenu + glisser |
| Zoom | molette |
| Interagir (ProximityPrompt) | `e` (ou la touche affichée) |
| Menu Roblox | `Escape` (ne jamais cliquer « Leave » sans le vouloir) |
| Liste des joueurs / classement | `Tab` |
| Chat | `/` (inutile ; ne rien écrire dans le chat) |

Se déplacer par courtes impulsions (0,5–2 s) suivies d'une capture : plus fiable que de longs maintiens à l'aveugle. Pour rejoindre un point précis, tourner d'abord la caméra pour l'avoir en face.

## 4. Captures d'écran sur disque

Le screenshot de computer use arrive dans le contexte de Claude mais n'est pas un fichier. Pour archiver dans `01-jeu/captures/` (dossier projet connecté) :
- macOS, via le shell de l'appareil : `screencapture -x <chemin>.png` (écran principal) ou `screencapture -x -R x,y,w,h <chemin>.png` (zone de la fenêtre Roblox, coordonnées en points). Le Terminal/l'app Claude doit avoir l'autorisation « Enregistrement de l'écran » ; sinon l'image ne montre que le fond d'écran — le vérifier sur la première capture.
- Windows (PowerShell) :
  ```powershell
  Add-Type -AssemblyName System.Windows.Forms,System.Drawing
  $b=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp=New-Object System.Drawing.Bitmap $b.Width,$b.Height
  [System.Drawing.Graphics]::FromImage($bmp).CopyFromScreen($b.Location,[System.Drawing.Point]::Empty,$b.Size)
  $bmp.Save("<chemin>.png")
  ```
- Sans shell : demander à l'utilisateur d'utiliser la capture intégrée de Roblox (menu Roblox → Capture) et de déposer les fichiers dans le dossier.

Nommer `NNN_slug.png` (`014_shop-capsules-ouvert.png`) et référencer chaque nom dans le journal, à la ligne de l'observation.

## 5. Lire les chiffres à l'écran

- Utiliser le zoom de computer use sur les compteurs : une erreur de lecture se propage dans toutes les formules.
- Noter la précision d'affichage (`1.23K` = ±5 unités) : elle fixe la durée minimale de mesure (voir `mesures-economie-drops.md`).
- Horodater chaque lecture : heure système au moment de la capture (`date +%H:%M:%S` sur l'appareil, ou l'heure de l'outil `current_time`). Les écarts entre captures donnent les durées.
- Si une valeur bouge pendant la capture (compteur animé), reprendre une capture une fois l'animation finie.

## 6. Économiser les screenshots

Chaque capture coûte cher. Capturer : à chaque nouvel écran, avant/après chaque action mesurée, et pour vérifier une position. Ne pas capturer en boucle pendant une attente : utiliser `computer_wait` puis une seule capture. Pour une mesure de gain passif sur 2 minutes : capture à t0, attente, capture à t1.

## 7. Plan B : vidéos ou jeu guidé

Annoncer tout de suite que computer use n'est pas disponible, puis proposer :

**(a) Enregistrements vidéo.** L'utilisateur enregistre (macOS : Cmd+Shift+5 ; Windows : Win+Alt+R ; ou OBS) en suivant le protocole de la Phase 1, une vidéo par étape, en lisant à voix haute ce qu'il fait si possible. Analyse :
- Si le skill `watch` est disponible, l'utiliser.
- Sinon : `ffmpeg -i partie.mp4 -vf fps=1 frames/f_%05d.png` (1 image/s, l'index = la seconde) et `ffmpeg -i partie.mp4 -vf "select='gt(scene,0.3)'" -vsync vfr frames/sc_%04d.png` (changements d'écran = nouveaux menus).
- Lire les compteurs sur les frames : t = index de frame / fps. Mêmes calculs qu'en direct.

**(b) Jeu guidé.** Donner à l'utilisateur une liste d'actions numérotées courte (5–10), avec pour chacune ce qu'il doit capturer ou noter (valeur, heure). Exemple : « 3. Note ton argent et l'heure exacte, attends 2 minutes sans rien acheter, note à nouveau ». Recommencer par lots.
