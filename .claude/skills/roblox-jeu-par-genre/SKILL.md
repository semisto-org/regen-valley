---
name: "roblox-jeu-par-genre"
description: "Créer ou recréer un jeu Roblox complet « comme X » ou d'un genre, en maximisant la rétention J1/J7 : recherche, style, boucle, construction, tests, critiques, publication."
---

# Créer ou recréer un jeu Roblox complet

À utiliser pour un **jeu entier** : « fais-moi un jeu comme Knockout », « comme Steal a Brainrot », « un simulateur de destruction style anime », « un jeu de lancer de nourriture aux animaux », « trouve-moi une idée de jeu ».

Skills associés, à charger seulement au moment où on en a besoin :
- `roblox-animations-vfx` : attaques, animations, VFX, cinématiques, créatures, kits de pouvoirs, modèles 3D (Toolbox, Claude Design).
- `roblox-ui-board` : interfaces recréées à partir d'un jeu, boutique, board du projet (« feuille blanche »).
- `roblox-game-retheme` : jouer à un jeu précis pour le décortiquer et le refaire avec un autre thème (peut servir pour l'étape 1).
- Architecture, sécurité, données : le `CLAUDE.md` du repo (conventions du template SG).
- Règles du studio (première session, mobile, UI, monétisation éthique) : `docs/REGLES.md`. Chaque critique coche la checklist de son aspect.

Demande isolée (une attaque, un modèle, un écran) → utiliser directement le skill associé, pas celui-ci.

But : **recréer ce qui marche** dans le jeu de référence (même ressenti visuel, même boucle, mêmes ressorts de plaisir pour les enfants, sans copier ses fichiers) et **maximiser la rétention J1 et J7**.

## Profil de l'utilisateur
(Skill partagé ? Remplacer cette section par son propre profil.)
- Réponses en français, très brèves. Il ne veut rien avoir à faire.
- Code du jeu : le repo GitHub créé depuis `sg-game-template` (Git + Rojo). Place Studio : `~/Claude/<NomDuJeu>.rbxl`, sauvegardé souvent. Ne jamais toucher à ses fichiers hors du dossier du projet.
- Assets importés : supprimer les scripts malveillants ou inutiles.
- Ses packs : MEGA_PACK_UI, STUD_UI, STYLIZEDGUI (UI), 600_ASSETS_STUDS (décor), plus des packs VFX et d'animations. Les chercher dans le place (`search_game_tree`) ; s'ils manquent, lui demander de les réimporter. Les utiliser avant d'en chercher d'autres, et seulement ceux dont on a besoin.
- Packs à télécharger : seulement au moment où le projet en a besoin (liste dans « Ressources »). Il les range dans `~/Claude/Assets/<sons|vfx|ui|modeles>/` ; Claude les importe dans Studio (via son écran) ou il glisse le fichier dans Studio, puis Claude supprime les scripts suspects.
- Âge visé, langue par défaut du jeu, ID de son groupe Roblox : inconnus → les demander une fois au 1er projet, puis proposer de les ajouter ici. Par défaut : textes en anglais et en français.

## Budget et points d'étape
- **Priorités si la limite d'usage est juste** : 1) boucle jouable + test des 10 s ; 2) rétention J1/J7 ; 3) UI et sensations ; 4) monétisation ; 5) finitions.
- **Agents** : 4 max en parallèle, environ 8 par projet (8 en parallèle ont déjà épuisé la limite). Si un agent tombe, couvrir l'aspect soi-même.
- **Captures** : seulement pour vérifier quelque chose de précis ; planches de petites images quand c'est possible.
- **Points d'étape** (si l'utilisateur est absent : annoncer et continuer) :
  1. après la fiche du genre et le cahier des charges (résumé en 10 lignes) ;
  2. quand le jeu est jouable ;
  3. avec la liste des critiques, avant de corriger.

---

## Déroulé type (exemple : « recréons Steal an Egg »)
1. Charger ce skill ; 1er projet → demander une fois l'âge visé, la langue et l'ID du groupe.
2. Chercher la fiche du genre ; sinon recherche (1a) : top 10-20 du genre, vidéos, wikis, DevForum.
3. Style (1b), dopamine (1c), storyboard de la boucle (1d).
4. Cahier des charges, plan J1/J7, 3 idées de monétisation (2).
5. ⏸ Point d'étape 1 : résumé en 10 lignes. On garde la boucle et le style, pas le nom ni les images de l'original.
6. L'utilisateur ouvre Studio avec un place vide.
7. Construction (3) : code, données, boucle, map, modèles (ses packs → Toolbox → Claude Design), UI, cinématiques, tuto, traduction, sons ; sauvegardes et copies datées. Ne lui demander un pack que si le projet en a besoin.
8. ⏸ Point d'étape 2 : jeu jouable.
9. Tests mesurés, puis simulés (4).
10. Critiques par aspect, 4 agents max (5).
11. ⏸ Point d'étape 3 : il choisit ce qu'on corrige ; corrections par lots.
12. Board du projet (`roblox-ui-board`).
13. Publication (6) : il publie, remplit le questionnaire, crée passes et produits (ou Claude via Chrome s'il le demande) ; Claude met les IDs dans Config.
14. Chaque semaine : stats J1/J7, correction de la plus grosse chute, petit événement.
15. Fin : proposer d'ajouter au skill la fiche du genre et les nouveaux pièges.
Un jeu complet prend plusieurs sessions : si la limite coupe, reprendre grâce au fichier du jeu et au registre d'erreurs.

## 0. Pas encore d'idée précise ?
- Chercher sur X/Twitter les jeux indés qui décollent (#indiedev, posts les plus récents) et qui pourraient marcher sur Roblox **avant que quelqu'un d'autre ne le fasse**.
- Prendre une mécanique addictive d'un jeu populaire hors Roblox et construire un concept autour.
- 15 métiers réels insolites → la tâche la plus stressante, drôle ou satisfaisante de chacun → les 5 meilleures transformées en concepts multijoueur.
- Trier les idées avec des modèles mentaux : effets de second ordre, inversion (« qu'est-ce qui ferait échouer ce jeu ? »), premiers principes.

## 1. Recherche et style

### 1a. Fiche du genre
1. Chercher le jeu ou le genre dans la **Bibliothèque des genres** (bas de ce fichier).
   - **Fiche trouvée** : la reprendre comme base. Ne refaire qu'une recherche de mise à jour : nouveaux jeux du top, ce qui a changé depuis la date de la fiche.
   - **Pas de fiche** : faire la recherche ci-dessous et rédiger une fiche au format du « Modèle de fiche ». Une fiche coûte cher en limite : n'en faire qu'une à la fois, quand on en a besoin.
2. Protocole de recherche (sources citées, rien d'inventé ; si une info n'est pas vérifiable, l'écrire) :
   - Les 10 à 20 jeux les plus joués du genre : pages roblox.com/games, RoWatcher, Rotrends, Bloxodes, wikis Fandom, articles (allthings.how, Sportskeeda, Destructoid…).
   - Pour chacun : boucle à 10 s / 10 min / 1 jour, structure de la map, progression (zones, portes, rebirth), économie, monétisation (passes, produits, prix), tutoriel et 60 premières secondes, style visuel, social (pourquoi inviter un ami), ce qui fait revenir le lendemain.
   - Développeurs de ces jeux : interviews, DevForum, posts publics → conseils concrets.
   - Vidéos YouTube / TikTok de gameplay et de game design Roblox (skill `watch` ; pour TikTok, les sous-titres se lisent dans le JSON `__UNIVERSAL_DATA_FOR_REHYDRATION__` de la page via le navigateur).
   - Dépôts GitHub de connaissances en game design (ressources libres) : en tirer des règles pour ce jeu.
   - Miniatures des 20 premiers jeux du genre : ce qui fait cliquer.
   - Docs Roblox à jour (create.roblox.com) : monétisation, comptes Kids/Select, propriété intellectuelle, analytics.
3. Transformer le tout en **checklist** que Claude coche pendant la construction.

### 1b. Style visuel, élément par élément
1. Récupérer des images de la référence : page Roblox (vignettes), recherche d'images, vidéos de gameplay (skill `watch`), ou y jouer (`roblox-game-retheme`). Les images de référence de l'utilisateur sont prioritaires.
2. Remplir ce tableau :

| Élément | Style observé dans la référence | Ce qu'on fait |
|---|---|---|
| Personnages | R6 / R15, blocky, proportions, têtes, accessoires | |
| Modèles / props | studs ? lisse low-poly ? mesh détaillé ? biseaux ? | |
| Map : sol, murs, routes | texture studs partout / sur certains éléments seulement / lisse | |
| Palette, saturation | | |
| Éclairage, ciel, brouillard | | |
| VFX | | |
| UI | formes, contours, polices, pack | |
| Sons, musique | | |

3. Règle : **reprendre le style là où la référence l'utilise, et seulement là.**
   - Ex. Knockout : les modèles sont en style stud → on crée nos propres modèles en blocs stud du même style (mêmes proportions, taille de bloc, couleurs).
   - Pas de texture stud sur toute la map si la référence ne le fait pas ; si toute sa map est en stud, toute la nôtre aussi.
   - Jamais plusieurs styles mélangés (erreur déjà faite : voxel + matériaux réalistes + nuages en blocs).
4. **On reprend le style, jamais les images, logos, textes ou fichiers du jeu de référence.** Nos modèles : par script, avec les packs de l'utilisateur, la Toolbox ou Claude Design (`roblox-animations-vfx`), scripts nettoyés.
5. Vérifier : capture de notre jeu à côté d'une capture de la référence, même angle ; « même style ? » élément par élément, corriger jusqu'au oui.

### 1c. Ce qui plaît aux enfants (dopamine)
Pour chaque jeu du top, noter quels leviers il utilise et **comment exactement** (timing, effets, sons, caméra) :
- **RNG / rareté** : tirages, raretés en couleurs, chances affichées, rareté qu'on peut montrer aux autres.
- **Anticipation → révélation** : silhouette, roulement, 1 à 3 s de suspense, explosion d'effets, nom + rareté en gros.
- **Boucle courte relancée en un seul geste**, comme un swipe TikTok : geste → spectacle → récompense → retour au joueur → on recommence.
- **Chiffres qui montent** : multiplicateurs, pluie de monnaie.
- **Collection / index** à compléter.
- **Surprise et variété** : récompense rare imprévue, événements.
- **Statut social** : montrer ce qu'on a, classements, échanges.
- **Prochain objectif toujours visible** à l'écran.
Écrire ensuite quels leviers on reprend et à quel moment de la boucle ils apparaissent.

### 1d. Storyboard de la boucle principale
Décomposer la boucle de la référence **temps par temps**, puis la reproduire avec les mêmes durées :

| t | Geste du joueur | Ce qu'on voit | Caméra | Effets / son | Émotion visée |
|---|---|---|---|---|---|

Exemple : fiche « Lancer de nourriture aux animaux » dans la bibliothèque. Pendant la construction, chronométrer notre boucle (captures successives ou `video_capture`) et la comparer à la référence.

## 2. Cahier des charges

### 2a. Une page
Concept en 1 phrase, tableau de style (1b), leviers (1c), storyboard (1d), plan de rétention (2b), progression, économie chiffrée, map, UI, tuto, monétisation, social. Ambiguïté : une seule question si l'utilisateur est là ; sinon annoncer la lecture retenue et avancer.

### 2b. Rétention J1 et J7 (priorité n°1)
Chaque choix est jugé sur une question : **est-ce que ça fait revenir le joueur demain (J1) et dans la semaine (J7) ?**
Les 5 règles (vidéo @momentumcash) :
1. **Un objectif clair dans les 10 premières secondes.**
2. **Montrer ce qui arrive ensuite** : prochaines récompenses, upgrades, paliers visibles (grisés) avant d'être débloqués.
3. **Petites victoires tout de suite**, pas après 20 minutes.
4. **Nouveautés introduites petit à petit** : pas tout dans les 5 premières minutes ; déblocages à J1, J2, J3 et J7.
5. **Une affaire en cours au moment de partir** : œuf qui éclot dans 8 h, récolte prête demain, cadeau du jour 2, série à ne pas perdre.
À prévoir dans tous les jeux :
- Récompense quotidienne en série sur 7 jours, jour 7 exceptionnel, série visible.
- Quêtes du jour et de la semaine qui se réinitialisent.
- Progression pendant l'absence (ce qui pousse, éclot, se remplit).
- Du neuf au retour : zone, objet, événement de week-end, classement hebdomadaire remis à zéro.
- Notifications d'expérience (13 ans et +, sur accord du joueur, 1 par jour max) : « ton œuf a éclos ».
- Bonus de retour après une absence, récompense d'invitation (`LaunchData`).
- Une 1re session riche : les sessions longues retiennent mieux.
Mesure : `AnalyticsService` (`LogOnboardingFunnelStepEvent` à chaque étape du tuto, `LogFunnelStepEvent`, `LogEconomyEvent`, `LogProgressionEvent`, `LogCustomEvent`) → Creator Dashboard.

### 2c. Monétisation (vidéo @momentumcash)
1. Étudier comment Blox Fruits, Steal a Brainrot et Dress to Impress gagnent des Robux, plus les jeux du top du genre : passes, produits, prix, moment où l'offre apparaît, ce qui pousse à acheter.
2. Si le budget le permet : 3 agents défendent chacun une méthode pour **ce** jeu et débattent (un tour d'arguments, un tour de réponses) ; sinon un seul agent.
3. Conclusion : **3 fonctionnalités précises et réalisables** (nom, prix en Robux, effet, moment où on la propose), conformes aux règles Roblox et sans nuire à J1/J7.

## 3. Construction dans Roblox Studio
- Architecture : celle du `CLAUDE.md` du repo. Code dans `src/` (Rojo) : `Services/`, `Controllers/`, **un seul `Config.luau`** pour tout l'équilibrage, remotes dans `Remotes.luau`, validés et limités en débit. Données via `DataService` (ProfileStore, verrou de session), achats via `ShopService`. Studio MCP sert à la scène, à la map et aux tests, pas au code.
- **Sauvegardes de sécurité** : avant chaque gros lot, copie datée du place (`~/Claude/<Jeu>_backup_AAAAMMJJ_HHMM.rbxl`) ; garder les 5 dernières.
- Map et modèles : tableau de style (1b), un seul style ; trouver ou créer les modèles avec `roblox-animations-vfx`.
- Boucle : storyboard (1d) avec les mêmes durées, la même caméra et les mêmes effets, plus les leviers choisis (1c).
- Rétention : tout le plan 2b dès la 1re version.
- Tuto : un PNJ qui guide et réagit aux actions, textes de 2 lignes max, adapté PC / manette / mobile, **toujours ignorable**.
- UI, boutique, offres : `roblox-ui-board`.
- Attaques, VFX, cinématiques, créatures : `roblox-animations-vfx`.
- Retour visuel et sonore sur **chaque** action : achat, upgrade, tâche terminée, refus.
- **Traduction** : textes dans un module de langue (anglais + français) ; traduction automatique Roblox activée à la publication.
- **Budget de perfs** (repères à mesurer, pas des limites officielles) : 60 FPS sur PC, 30 FPS ou plus sur téléphone bas de gamme ; environ 500 particules actives max à l'écran ; environ 20 lumières dynamiques visibles max ; StreamingEnabled pour les grandes maps ; ombres coupées sur le petit mobilier ; effets visuels côté client.
- **Sons** : Creator Store uniquement (sons sous licence comme APM ou Pro Sound Effects), jamais de son extérieur non autorisé ; musique calme pour explorer, intense pour les combats et ultimes ; SoundGroups Musique / Effets / UI avec un réglage chacun ; hauteur aléatoire 0,92–1,08 sur les coups, pas et ramassages.
- Sauvegarder (`save_place`) après chaque gros lot.

## 4. Tests

### Mesurés (en priorité)
1. **Bot joueur** (commande de test réservée à Studio) : temps jusqu'au 1er, 2e, 3e achat, plateaux de gains. Cibles : 1re récompense en quelques secondes, 1er achat < 60 s, jamais plus de 60 s sans progrès visible.
2. **Deux joueurs** : Studio multi-clients (Test > Clients et serveurs) si l'outil le permet, sinon deux bots côté serveur ; noter où ils se gênent ou s'ennuient ; créer des moments pour inviter, se défier et frimer.
3. **Test des 10 s** sur un profil neuf : chronologie par captures ; un nouveau joueur comprend-il quoi faire sans lire ?
4. **Perfs** : FPS et mémoire (service Stats) pendant une vraie partie, qualité graphique basse, comparés au budget.
5. **Retour visuel** : script qui déclenche chaque action et vérifie qu'un effet et un son se produisent.
6. **Rétention** : commandes de test qui avancent l'horloge (J+1, J+7) pour vérifier chaque mécanique de retour.

### Simulés (avis, pas mesures : faits par un agent qui n'a pas construit le jeu)
7. Enfant de 10 ans qui joue pour la 1re fois : tout ce qui est confus ou ennuyeux.
8. Captures d'un enfant pour ses amis : angles où la map paraît vide ou ennuyeuse → éclairage, arrière-plans, décor.
9. Ado de 16 ans persuadé que c'est fait par une IA : UI génériques, styles incohérents, modèles qui détonnent.
10. Groupe de 4 à 5 enfants qui hésitent entre notre jeu et ceux du top (vidéo @momentumcash) : chaque objection (« c'est moche », « on peut pas jouer ensemble », « y a rien à gagner »…) → corriger, relancer le débat jusqu'à ce que tous choisissent le nôtre.
11. Enfant qui relance la boucle 20 fois : la révélation donne-t-elle encore envie ? Temps entre geste et récompense ? Assez de variété ?
12. Récit J1 / J2 / J7 : quelle raison de revenir, quoi de neuf au retour ? Corriger tant qu'une réponse est « rien ».
13. Comparaison côte à côte avec la référence (style et boucle), mêmes angles, mêmes moments.
14. Map vivante : animations d'environnement, sons d'ambiance, détails qui réagissent au joueur, sans nuire aux perfs.

## 5. Critiques par aspect (agents)
- Dossier `critique/` : `CONTEXTE.md` (règles, format, chiffres du bot), `captures/` aux noms explicites, `code/` (export des scripts), cahier des charges, références de l'utilisateur, captures du jeu de référence.
- Un critique par aspect, chacun **compare au jeu de référence et aux jeux du genre, avec sources** : UI (emplacements, mobile, boutique), map, tuto, gameplay / sensations, économie / progression (calculs), rétention / monétisation / social, direction artistique / animations / son (même style de modèles et de map ?), boucle et dopamine, audit technique (conventions du `CLAUDE.md`, checklist anti-exploit de `roblox-game-retheme`).
- Format : `[GRAVE / MOYEN / DÉTAIL] titre` → constat avec preuve (capture, fichier:ligne, chiffre) → comparaison sourcée → correction concrète ; puis les 3 changements les plus utiles pour J1/J7.
- Vérifier chaque remarque dans le jeu ou le code avant de la transmettre ; écarter les fausses ; dire ce qui est estimé et non mesuré.
- Liste triée du plus grave au moins grave à l'utilisateur, puis corriger ce qu'il valide.

## 6. Livraison, publication, suite
- Corriger par lots, tester en jeu (console sans erreur, chaque panneau ouvert), sauvegarder après chaque lot.
- `REGISTRE_ERREURS.md` dans le dossier du projet : erreur → correction → leçon.
- Board du projet : `roblox-ui-board`.
- Brancher les événements d'analytics (2b).
- **Avant publication** :
  - icône et 3 miniatures : psychologie des miniatures de MrBeast (écart de curiosité, contraste, réactions de visage) + miniatures des 20 premiers jeux du genre → 5 concepts originaux classés → les 3 meilleurs, sans personnage ni marque protégés ;
  - titre et description avec mots-clés ; questionnaire de maturité ; taille des serveurs ; StreamingEnabled ;
  - jeu détenu par le groupe de l'utilisateur ; badges ;
  - passes et produits créés, leurs IDs mis dans Config, prix vérifiés ;
  - réglages impossibles par script (ex. `Lighting.Technology`) listés pour l'utilisateur.
- **Après publication, chaque semaine** : rétention J1/J7, entonnoirs et durée de session dans le Creator Dashboard ; corriger l'étape où le plus de joueurs partent ; un petit événement ou une petite mise à jour régulière.
- **Le skill apprend** : à la fin du projet, proposer d'ajouter ici (et dans les skills associés) les nouveaux pièges du registre et la fiche du genre (`propose_skills`, `kind: improvement`, la fiche insérée avant « Modèle de fiche »).
- Rapport final bref : ce qui marche, ce qui reste à faire de son côté, ce qui n'a pas été testé.

---

## Ressources (relevé le 25/11/2026 ; prix et licences à revérifier)
Règle : seulement des sons et images dont la licence autorise un jeu commercial (CC0, ou libres de droits avec licence lue) ; jamais de sons ou VFX extraits d'autres jeux.

**Gratuits**
- Sons : Sonniss GDC Game Audio Bundle 2026 (sonniss.com, ~7,5 Go, libre de droits, sans crédit ; licence https://sonniss.com/gdc-bundle-license) ; Kenney UI Audio, RPG Audio, Sci-fi Sounds (CC0 : https://kenney.nl/assets/ui-audio, https://kenney.nl/assets/rpg-audio, https://kenney.nl/assets/sci-fi-sounds) ; FilmCow et Nox_Sound_Design « Essentials » sur itch.io (licence à lire) ; Ultimate 8-Bit SFX Pack d'iGottic (https://devforum.roblox.com/t/ultimate-8-bit-sfx-pack-free/2804202).
- Musique : Clippsly (cité sur le DevForum).
- Textures de particules : Kenney Particle Pack et Smoke Particles (CC0 : https://kenney.nl/assets/particle-pack, https://kenney.nl/assets/smoke-particles).
- UI : RBLX Essentials, Studded UI + Sound System + General UI Kit Lite (https://rblx-essentials.itch.io/general-ui-kit-lite) ; [FREE] Cartoony Roblox UI Pack (https://zxgly.itch.io/free-roblox-ui-pack) ; Roblox Simulator GUI Pack (https://builtbybit.com/resources/roblox-simulator-gui-pack.105322/, gratuit « pour l'instant » selon son auteur).
- Modèles 3D : packs Kenney (CC0, gratuits un par un ; le All-in-1 est payant).

**Payants**
- Ultimate VFX Pack, 15 $ (https://builtbybit.com/resources/ultimate-vfx-pack.58033/) : explosions, orbes, trous noirs, éclats d'énergie.
- 30+ Fire VFX, 3,99 $ (https://builtbybit.com/resources/30-fire-vfx-asset-pack.115027/).
- Mega VFX Pack, 50+ effets, prix non vérifié (https://builtbybit.com/resources/mega-vfx-pack.116248/).
- VFX Forge, plugin à 16,67 $ (https://zilibobi.itch.io/vfx-forge).
- Vendeurs inconnus : lire les avis avant d'acheter.

**Import dans Studio**
- Sons et images : importés comme assets (Asset Manager), puis leurs IDs sont utilisés dans le jeu.
- `.rbxm` / `.rbxmx` : glissés dans Studio ou insérés depuis un fichier, puis audit des scripts.
- Modèles 3D (FBX, OBJ, GLB) : importateur 3D.

## Pièges techniques déjà rencontrés (Roblox Studio via MCP)
- `execute_luau` tourne dans une VM à part : on ne peut pas appeler les fonctions d'un module du jeu ; passer par une BindableFunction de test (Studio seulement) ou un RemoteFunction depuis le Client.
- `require` est mis en cache en Edit : cloner le module puis `require` le clone.
- Le datamodel Edit n'existe pas pendant Play : arrêter le test avant de modifier les scripts.
- `Lighting.Technology` et certains réglages ne se changent pas par plugin : le dire à l'utilisateur.
- Patcher un script : `find(…, 1, true)` + `assert` sur chaque ancre ; attention aux accents dans les ancres.
- Bugs déjà vus : variable utilisée avant sa déclaration (la boutique ne s'ouvrait plus) ; mauvais nom de champ (`name` au lieu de `display`) → `--!strict` ou relire les champs de Config ; après chaque patch d'UI, ouvrir chaque panneau en jeu.
- Piège Lua `a and nil or b` (renvoie toujours b) : utiliser un `if`.
- Captures en Edit : SurfaceGui / Billboard parfois absents ; vérifier en Play.
- `zip` interdit dans les dossiers connectés : utiliser `tar`.
- Transcription audio : sans clé Whisper et avec les modèles Hugging Face bloqués, une vidéo locale n'est lisible qu'en images ; TikTok est bloqué depuis le shell mais lisible dans le navigateur.
- Grosse map (~30 000 blocs) : risque de lag mobile et de réseau saturé ; mesurer tôt.

## Règles qui reviennent dans tous les genres
- **Propriété intellectuelle** :
  - animer ou intégrer un modèle que l'utilisateur a importé (ex. son Tanjiro) : oui, avec un seul avertissement sur le risque de retrait (DMCA) ;
  - créer soi-même un perso, une créature ou un logo reconnaissable d'une licence (Claude Design, blocs, images) : non → équivalent original, annoncé en une phrase ;
  - noms déformés = toujours un risque ; vendre en Robux un perso reconnaissable aggrave fortement le risque.
- **Recopier un jeu** : style, boucle et ressorts oui ; images, logos, textes et fichiers du jeu de référence non.
- **Monétisation** : un seul `ProcessReceipt`, historique des achats sauvegardé, `PurchaseGranted` seulement après sauvegarde réussie ; prix lus avec `GetProductInfo` ; produits répétables en plus des passes ; RNG gratuit OK ; RNG payant (Robux ou monnaie achetable) = chances affichées et `PolicyService` `ArePaidRandomItemsRestricted` respecté ; un pass ne doit pas rendre inutile la progression gratuite.
- **Données** : Studio n'écrit jamais dans le DataStore de production ; un échec de chargement n'écrase jamais un profil.

## À revérifier (relevé le 25/11/2026, ça peut changer)
- Repères GameAnalytics : J1 médian 10,3 % (top 1 % : 22,2 %), J7 médian 1,6 % (top 1 % : 9,1 %), session médiane 9,8 min.
- Publication : depuis juin 2026, comptes Kids (5-8 ans) et Select (9-15 ans) ; un nouveau jeu est d'abord montré aux 16 ans et + vérifiés et doit atteindre 100 joueurs engagés en 60 jours ; le créateur doit vérifier son identité, activer la double authentification, payer 1 000 R$ remboursables ou avoir Roblox Plus.
- Durées du storyboard « Lancer de nourriture aux animaux » (estimées).

---

## Bibliothèque des genres

### Simulateur de destruction (thème anime) — fiche du 25/11/2026
Sources : Destruction Simulator (fandom Areas), Smash the City (allthings.how), +1 Laser Destruction, Anime Destruction Simulator (Breaking Blocks), Destroy The City, RoWatcher « Simulator Blueprint », wikis PS99 / Blox Fruits.
- **Boucle** : casser des blocs → monnaie → nouveau perso/arme plus puissant (rayon plus grand) → zone plus rentable → rebirth.
- **Map** : pas une grande ville ouverte mais des **zones compactes à thème débloquées par niveau/prix** (Destruction Simulator ≈ 13 zones, une tous les 5 niveaux ; Smash the City 13 villes de 0 à 70 000 pièces). Chaque zone est **dense** (« grille dense de gratte-ciel »), a sa barre de %, ses paliers (25/50/75/95 %) et un écran « ville détruite ». Valeur des blocs plus forte dans la zone suivante.
- **Régénération** : locale et fréquente (zone ou bâtiment), jamais seulement à 100 % de toute la map ; ne jamais reconstruire sur un joueur.
- **Spawn** : hub compact (stands, classements, portail), objets cassables à moins de 10 studs, minimap et noms de quartiers.
- **Style** : un seul style cartoon propre (façades détaillées, fenêtres encadrées, auvents, skyline nette). Éviter le mélange voxel + PBR réaliste + nuages en blocs ; brouillard léger.
- **Feel** : contour sur le perso du joueur (Highlight), flash qui ne cache pas le perso, gravats qui ne recouvrent pas la caméra, son différent par matériau, musique calme/intense, effondrement physique quand on casse le bas d'un immeuble.
- **Économie testée** : 1er perso à ~44 s, 2e à ~86 s ; le creux arrive quand les blocs proches sont épuisés → zones + régénération locale. Les persos payants doivent suivre la progression (un cran au-dessus du meilleur perso gratuit) et le rayon doit être plafonné en serveur public, sinon un acheteur rase la map de tout le serveur.
- **Social** : blocs partagés = jouer à plusieurs fait perdre ; compenser par objectifs communs au serveur, bonus duo, invitation récompensée, ×2 offert au serveur.
- **Tuto** : 5 étapes max (attaque → aller à un bâtiment + sprint → spéciale → ultime → acheter), texte de 2 lignes, PNJ qui marche à côté du joueur, ne pas couper le tuto au 1er achat.
- **Monétisation repère** : passes ×2 monnaie (~299 R$), VIP (~199), auto-destruction (~249), aimant (~99) ; produits boosts 25/79/349 R$, sacs de monnaie 49/149/499 R$, ×2 serveur 99 R$.
- **Pièges** : ~30 000 blocs = risque de lag mobile (StreamingEnabled, CastShadow coupé sur le mobilier, réplication minimale par bloc) ; persos d'anime connus = risque DMCA.

### Lancer de nourriture aux animaux (type « Throw Food for Animals ») — boucle décrite par l'utilisateur le 25/11/2026, à compléter par recherche
- **Principe** : boucle très courte qui marche comme un swipe TikTok. Chaque lancer est une petite « vidéo » qui finit sur une révélation, puis on relance.
- **Storyboard** (durées estimées, à mesurer sur le vrai jeu) :

| t | Joueur | Ce qu'on voit | Caméra | Effets | Émotion |
|---|---|---|---|---|---|
| 0 s | geste de lancer (comme un swipe) | la carotte part | suit la carotte | | élan |
| ~1 s | — | la carotte tombe au sol | reste sur la carotte | impact | attente |
| ~2 s | — | un animal arrive, **seulement en silhouette** | cadre la silhouette | effets d'animaux un peu partout | suspense |
| ~3 s | — | **révélation** de l'animal obtenu | gros plan | explosion d'effets, son | dopamine |
| ~4 s | — | retour à la vue du joueur (= fin de la « vidéo ») | caméra joueur | | prêt à relancer |
| ensuite | nouveau lancer (= re-swipe) | | | | |

- **Leviers** : RNG à chaque lancer, anticipation par la silhouette, révélation spectaculaire, collection d'animaux, relance en un seul geste.
- **À rechercher** : raretés et chances, ce qu'on fait des animaux (collection, revenus, échanges), progression, ce qui fait revenir à J1/J7, monétisation, style des modèles et de la map.

### Modèle de fiche (pour un nouveau genre)
```
### <Jeu ou genre> — fiche du <date>
Sources : <jeux et pages consultés>
- Boucle (10 s / 10 min / 1 jour) :
- Storyboard de la boucle principale (t / geste / vue / caméra / effets / émotion) :
- Leviers de dopamine utilisés et comment :
- Ce qui fait revenir à J1 et à J7 :
- Map / structure / zones :
- Progression et économie (chiffres) :
- Spawn et 60 premières secondes :
- Style visuel élément par élément (persos, modèles, map, palette, éclairage, VFX, UI, sons) :
- Feel (sons, effets, caméra) :
- Social (pourquoi jouer à plusieurs / inviter) :
- Tuto :
- Boutique et monétisation (passes, produits, prix, moments où l'offre apparaît) :
- Miniatures (ce qui fait cliquer) :
- Pièges propres au genre :
```