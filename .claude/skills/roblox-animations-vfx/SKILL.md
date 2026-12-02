---
name: "roblox-animations-vfx"
description: "Roblox : créer ou recréer une attaque, une animation, des VFX, une cinématique, une créature ou un modèle 3D (depuis une vidéo ou une phrase), dosé et vérifié en jeu."
---

# Animations, VFX, cinématiques, créatures et modèles 3D (Roblox)

À utiliser pour : une attaque ou un pouvoir (« recrée l'attaque X de Tanjiro », ou une vidéo envoyée), un kit de pouvoirs à thème, une cinématique de révélation, une créature qui accompagne le joueur, un modèle précis (« un pont comme ça »). Aussi appelé par `roblox-jeu-par-genre`.

Règles :
- Réponses en français, très brèves. **Demande courte = aucune question** : déduire, construire, vérifier en jeu, livrer.
- Recréer **ni plus ni moins** que ce qu'on voit dans la vidéo ou ce qui est décrit.
- Sauvegarder le place après chaque lot ; copie datée avant un gros changement.
- Limite d'usage : captures ciblées, planches de petites images.
- Propriété intellectuelle : animer un modèle que l'utilisateur a importé = oui, avec un seul avertissement sur le risque de retrait ; créer soi-même un perso ou une créature reconnaissable d'une licence (ex. Shenron) = non → équivalent original du même type, annoncé en une phrase.

## 1. Modèles (persos, armes, décor)
0. **Style** : lire `docs/STYLE.md` du repo (style, budget de triangles, palette) avant de chercher ou générer un modèle.
1. **Ordre** : 1) ceux que l'utilisateur a importés ou fournis (`search_game_tree` sur le nom, « sword », « katana », « blade »…) ; 2) sinon la Toolbox, automatiquement (`search_asset` puis `insert_asset`, créateurs vérifiés d'abord) ; 3) en dernier recours, Claude Design (ex. les pingouins d'un jeu type Knockout introuvables dans la Toolbox).
2. **Modèle précis décrit par l'utilisateur** : la Toolbox trouve rarement exactement ça → Claude Design directement, en reprenant chaque détail. Exception : s'il doit se casser bloc par bloc ou être en style stud → construction par script en blocs (un mesh ne se casse pas en morceaux).
3. **Audit antivirus** de tout modèle importé : supprimer tous les scripts, surtout `require(id)`, `getfenv`, `loadstring`, `HttpService`, `MarketplaceService`, `TeleportService`, scripts cachés ou renommés. Puis mise à l'échelle, pivot, collisions.
4. **Style** : celui du jeu (studs, low-poly, lisse…), un seul style.

### Claude Design pour les modèles 3D
Déduit des images d'une vidéo de @vos_studiostt, sans le son : **à revérifier à la 1re utilisation et corriger ici**.
1. claude.ai → Design → modèle « 3D object » (« Model a 3D object: »).
2. Prompt très détaillé : silhouette, parties (lames, crocs, nageoires…), palette précise, expression, inspiration (« tête inspirée d'un requin-marteau, en plus petit »), style du jeu.
3. Itérer dans la conversation (la visionneuse tourne autour du modèle).
4. Les effets de la visionneuse (bloom, particules, pulsations) ne sont pas dans le fichier : télécharger avec les effets désactivés, sinon la luminosité est enregistrée telle quelle.
5. Télécharger en GLB ou OBJ, importer dans Studio (importateur 3D), vérifier taille, pivot, collisions et limites de l'importateur.
6. Refaire les effets dans Roblox (Neon, PointLight, ParticleEmitter, Beam, pulsations par script).
7. Une série de modèles (créatures d'un RNG, animaux…) : même bloc de style dans tous les prompts.

## 2. Attaque ou animation (depuis une vidéo ou une description)
Référence : vidéo @bbstudios4 « Claude makes professional level animations » (rig R6 : charge avec éclat radial, dégainage avec reflet sur la lame, lame qui s'illumine, débris, frappe au sol avec traînées sombres en arc).
1. **Fiche d'animation d'abord** :
   - vidéo : skill `watch` (passage précis avec `--start` / `--end`, 2 images/s) ; TikTok : ouvrir la page dans le navigateur, figer la vidéo à chaque moment clé (`video.currentTime`) et capturer ;
   - description seule : fiche écrite à partir de la description et de recherches (wiki, extraits), sans rien ajouter.

| t | Phase (anticipation / action / impact / retour) | Pose (torse, bras, jambes) | Arme (main, angle, lame) | VFX (type, où, durée) | Son | Caméra |
|---|---|---|---|---|---|---|

2. **Arme tenue en main** : Motor6D `Right Arm` (ou `RightHand`) → `Handle`, poignée alignée sur l'attachement de prise ; l'arme fait partie du rig (son Motor6D peut être animé : dégainage, rotation dans la main). Elle ne quitte la main que si la fiche le dit (lancer) : détachée au bon marqueur, rattachée après.
3. **Animation** : clés sur le rig (R6 ou R15) ; anticipation, arcs, chevauchement, arrêt sur image de 0,05 à 0,1 s à l'impact, retour progressif. Lecture : lecteur Motor6D du jeu (sans publication) ou KeyframeSequence publiée par l'utilisateur depuis l'Animation Editor. L'outil `generate_animation` peut servir de base s'il est disponible (non testé : à évaluer et noter ici). Marqueurs nommés (`charge`, `slash`, `impact`, `end`) pour déclencher VFX, sons et dégâts.
4. **Les meilleurs VFX, dosés** :
   - prendre **les plus beaux effets disponibles** (packs de l'utilisateur, puis Toolbox / Creator Store, puis faits sur mesure) et les superposer : cœur lumineux + halo + particules + onde de choc + lumière + son + tremblement. « Doser » = bonne durée et bonne quantité, **pas des effets au rabais** ;
   - seulement les effets de la fiche, et seulement ceux nécessaires parmi les packs de l'utilisateur ;
   - **rien d'infini** : rafale `ParticleEmitter:Emit(n)`, jamais `Enabled = true` laissé allumé ; chaque instance détruite après sa durée (`Debris:AddItem`) ; seules les auras demandées durent, et s'arrêtent avec l'état qui les déclenche ;
   - durées calées sur les marqueurs, fondu de sortie (Transparency / Size en NumberSequence) ;
   - **les VFX suivent ce qu'ils décorent** : traînée de lame = `Trail` entre deux attachements (base et pointe), activé seulement pendant le coup ; lueur sur la lame ; aura sur le corps ; impact au point touché réel (raycast) ;
   - particules plafonnées, tailles normalisées, qualité réduite sur mobile ; effets côté client, déclenchés par le serveur.
5. **Vérifications automatiques** (script qui parcourt toute l'animation image par image) :
   - arme dans la main : distance poignée ↔ attachement < 0,05 stud et orientation stable à chaque image, sauf entre les marqueurs de lancer ;
   - VFX accrochés à leurs attachements ; plus aucune particule ni partie d'effet 1 s après la fin ;
   - aucun membre ne traverse le corps ou le sol ; retour exact à la pose de départ.
6. **Critique image par image** par un agent qui n'a pas fait l'animation : poses raides, timing, transitions, VFX trop longs, trop gros ou pas assez beaux, comparaison côte à côte avec la vidéo. Corriger jusqu'à validation. Blender reste possible pour les mouvements complexes (dossier dédié).

## 3. Kit de pouvoirs à thème
Référence : vidéo @ropilot__ai « Glitching Entity » : un seul thème → geste de charge (main à la tête), rafale de cubes-pixels magenta et cyan, chaînes violettes et cube sombre qui attrapent une cible, prison en cube de fil de fer néon avec panneaux « glitch » flottants ; testé sur des mannequins.
1. **Grammaire visuelle d'abord** : 2 ou 3 couleurs, 2 ou 3 formes signature, une famille de sons, réutilisées par chaque attaque.
2. **Une idée par attaque**, montée en puissance : coup rapide → projectile → contrôle (attraper, immobiliser) → ultime.
3. **Les cibles réagissent** : recul, étourdissement, saisie, enfermement, avec animation et effet sur la cible.
4. **Effets sur mesure** si aucun pack ne colle : Parts Neon, cubes en grille, arêtes de fil de fer (12 Parts fines), Beams pour les chaînes, SurfaceGui pour les panneaux, décalage RGB.
5. **Banc d'essai** : rangée de mannequins dans une zone de test, touche affichée pour chaque attaque, chaque attaque lancée et capturée.
6. Puis la section 2 pour chaque attaque.

## 4. Créature ou effet en un prompt
Référence : vidéo @bbstudios4 « One opus 5.5 prompt » : un long dragon-serpent oriental qui ondule en 8 autour du joueur. Si l'utilisateur dit juste « un dragon qui tourne autour de moi en flottant » : aucune question.
- **Corps** : 60 à 150 segments qui s'affinent de la tête à la queue ; dos et ventre de deux couleurs ; crête tous les k segments ; 4 pattes fixées à des segments précis ; queue en touffe.
- **Tête** : en Parts (museau, mâchoire, cornes, yeux Neon, moustaches en Beam) ou modèle Claude Design.
- **Mouvement** : la tête suit une trajectoire autour du joueur (cercle, 8 ou lemniscate de 8 à 14 studs + ondulation verticale en sinus) ; chaque segment rejoue l'historique de la tête à espacement fixe ; orientation `CFrame.lookAt(pos, pos + tangente)` avec léger roulis ; ondulation latérale `sin(t - i·k)`.
- **Flotter** : centre = position lissée du HumanoidRootPart (Lerp) ; hauteur par raycast au sol.
- **Perfs** : côté client, Parts ancrées sans collision ni requête, un seul `BulkMoveTo` par image, moins de segments sur mobile ou de loin ; le serveur ne réplique qu'un attribut (« compagnon actif »).
- **Effets** : lueur des yeux, aura légère, Trail sur les moustaches, particules discrètes.
- **Vérifier** : captures sous 3 angles + `video_capture` ; aucun segment ne traverse le joueur.

## 5. Cinématique de révélation
Référence : vidéo @bbstudios4 « Claude is the best cutscene maker » (15 s, analysée image par image et par le volume sonore, sans transcription). À réutiliser pour un perso débloqué, un œuf légendaire, un boss, une nouvelle zone.

| t | Temps | Ce qu'on voit | Caméra | Effets / son |
|---|---|---|---|---|
| 0–1,5 s | Teaser | très gros plan d'un sceau circulaire | plan serré, léger travelling | 2 coups sourds espacés d'environ 1 s, presque silence |
| 1,5–4,5 s | Contexte | la relique enchaînée dans son coffre | orbite lente, puis plans courts | la musique démarre vers 2,6 s |
| ~3 s | Tension | une chaîne casse | plan serré, coupe rapide | étincelles, lignes de vitesse, impact |
| 5–5,5 s | Déverrouillage | le sceau tourne et s'ouvre, les chaînes tombent | plan de face | |
| 6–9,5 s | Explosion d'énergie | ailes / flammes d'énergie | très proche, tremblement, flou | lumière pulsée |
| 10–10,5 s | Noir | presque noir, une étincelle | | respiration avant la révélation |
| 11–15 s | Révélation | l'objet avec un halo sombre au-dessus | poussée lente, puis tenue | lueur qui pulse |

Principes : bandes noires, palette réduite (une couleur d'énergie + argent sur fond très sombre), lumière seulement sur le sujet, une idée par plan, coupes calées sur les coups de musique, noir juste avant la révélation, révélation tenue 3 à 4 s.
Recette Roblox :
- Tout côté client, déclenché par le serveur ; les autres joueurs ne sont jamais bloqués.
- Caméra `Scriptable` : enregistrer CFrame et FOV avant, les restaurer après.
- Plans = clés `{ t, cf, fov, ease }` (TweenService ou Bézier) ; coupe sèche = changement direct de CFrame.
- HUD et PNJ masqués, contrôles désactivés ; ColorCorrection, Bloom, DepthOfField ; décor de la cinématique dans une zone à part ; SpotLight / PointLight, Neon, Highlight sur le sujet.
- Énergie : ParticleEmitter, Beam, Trail, Neon animé, tremblement (bruit de Perlin) ; pas de flou de mouvement dans Roblox → BlurEffect bref + coupes rapides.
- Son calé sur les clés, silence juste avant la révélation.
- 5 à 15 s ; **bouton « Passer »** ; version courte (2 à 3 s) après la 1re fois.
- Vérifier : capture à chaque clé ou `video_capture`, comparer au storyboard ; téléphone bas de gamme (particules plafonnées).

## 6. Livrer
- Captures aux moments clés, `video_capture` pour la fluidité, console sans erreur, sauvegarde.
- Rapport bref : ce qui est fait, ce qui reste (ex. publication d'une animation par l'utilisateur).
- Proposer d'ajouter ici les nouveaux pièges rencontrés (`propose_skills`, `kind: improvement`).

## Pièges déjà rencontrés
- Caméra scriptée : toujours restaurer son CFrame, sinon caméra bloquée.
- VFX importés : normaliser la taille des particules et plafonner leur nombre (sinon écran blanc).
- VFX laissés allumés = particules à l'infini et chute de FPS : `Emit(n)` + `Debris`.
- Conversion R15 → R6 possible (KeyframeSequenceProvider + calcul des axes des membres), mais les poses sans genoux ni coudes cassent : préférer des animations faites pour le rig.
- `require` mis en cache en Edit : cloner le module avant de le relancer ; Edit indisponible pendant Play.
- Captures en Edit : SurfaceGui / Billboard parfois absents ; vérifier en Play.
- PNJ animé à la main (motors) : désactiver les états du Humanoid + PlatformStand, sinon il tombe (état FallingDown).