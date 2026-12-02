# Template — Blueprint (indépendant du thème)

Copier dans `02-blueprint/blueprint.md`. Règle d'écriture : aucun nom, texte ou visuel de l'original hors de la colonne « Réf. interne » de la §8. Tout est désigné par un **ID neutre** qui deviendra une clé dans `Config.Mechanics` et dans chaque module de thème.

Conventions d'ID : monnaies `soft`, `premium` ; raretés `r1…rN` (r1 = la plus commune) ; unités/personnages `u01…` ; zones `z1…` ; gacha `cap1…` ; upgrades `up_<effet>` ; quêtes `q01…` ; gamepasses `gp_<effet>` ; produits `dp_<effet>` ; écrans `S01…`.

````markdown
# Blueprint — <genre> (source : journal du AAAA-MM-JJ)

## 0. Fiche
- Genre / sous-genre :
- Session type (durée, objectif) :
- Joueurs par serveur :
- Plateformes visées (PC / mobile / console) — conséquence UI :
- Résumé en 1 phrase, sans thème : « Le joueur choisit une unité, qui génère de la monnaie ; il achète de meilleures unités et des upgrades, débloque des zones, puis rebirth pour un multiplicateur permanent. »

## 1. Boucles
- Core loop (secondes) : action → récompense → dépense → puissance → action plus rentable
- Loop intermédiaire (minutes) : zones, collection, quêtes
- Méta-loop (heures) : rebirth, classement, événements
- Motivations du joueur et leviers observés (collection, puissance, statut, social, FOMO, récompenses quotidiennes)

## 2. Ressources
| ID | Rôle | Sources (gain) | Puits (dépense) | Persistant ? | Reset au rebirth ? | Valeur de départ |
|---|---|---|---|---|---|---|

## 3. Systèmes
Pour CHAQUE système, ce bloc :

### 3.x <Système> (ID)
- Rôle dans la boucle :
- Règles (numérotées, testables) :
- Paramètres :

| Paramètre | Valeur | Unité | Formule | Source (Mxx / wiki / affiché) | Confiance |
|---|---|---|---|---|---|

- États et transitions :
- Cas limites :
- Écrans liés : S..
- Remotes nécessaires (client → serveur / serveur → client) :
- Données sauvegardées :

Tables de contenu typiques :

| Unité | Rareté | Stat principale | Stat secondaire | Obtention (achat / gacha / quête) | Coût |
|---|---|---|---|---|---|

| Gacha | Prix | Pool (unité : poids) | Pity | Effet chance | Ouvertures possibles (×1 / ×3 / auto) |
|---|---|---|---|---|---|

| Upgrade | Effet | Courbe de coût | Base | Croissance | Max | Additif ou multiplicatif |
|---|---|---|---|---|---|---|

| Rebirth | Coût (formule) | Multiplicateur (formule) | Ce qui reset | Ce qui reste | Récompense |
|---|---|---|---|---|---|

| Zone | Coût / condition | Multiplicateur / contenu | Position sur la map |
|---|---|---|---|

| Gamepass / produit | Prix Robux | Effet mécanique exact |
|---|---|---|

## 4. Courbe de progression (cible de « feeling »)
| Jalon | Temps original (compte neuf) | Monnaie à ce moment | Tolérance clone |
|---|---|---|---|

## 5. UI
### Arborescence
```
HUD (S01)
├── Monnaies (haut-gauche)
├── Barre de menus (gauche) → Inventaire (S02), Shop (S03), Rebirth (S04), Quêtes (S05), Paramètres (S06)
└── Notifications (haut-centre)
```
### Fiche par écran
| Écran | Élément | Position (Scale X,Y) | Taille (Scale X,Y) | AnchorPoint | Comportement | Animation / son |
|---|---|---|---|---|---|---|

États : vide, chargement, verrouillé, max, erreur (texte + couleur). Adaptation mobile observée.

## 6. Map et flux
- Plan schématique (zones, distances en studs estimées, portes, shops, pads, spawn)
- Chemin du nouveau joueur, minute par minute
- Points d'attention placés (flèches, panneaux, lumières)

## 7. Modèle de données sauvegardé
```lua
{ _v = 1, currencies = { soft = 0, premium = 0 }, units = {}, equipped = {}, upgrades = {}, rebirths = 0, zones = { z1 = true }, pity = {}, quests = {}, stats = {} }
```

## 8. MÉCANIQUE / THÉMATIQUE
| ID | Élément | M/T | Réf. interne (original — jamais livré) | Note |
|---|---|---|---|---|
| r1 | rareté la plus commune | M (poids) + T (nom, couleur) | | |
| u01 | unité de départ | M (stats) + T (nom, modèle, icône) | | |
| S03 | shop | M (layout, comportement) + T (couleurs, icônes, textes) | | |

## 9. Hypothèses et valeurs par défaut
| Élément | Pourquoi inconnu | Valeur retenue | Justification |
|---|---|---|---|
````
