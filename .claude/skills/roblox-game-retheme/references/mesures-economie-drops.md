# Mesurer l'économie et les taux de drop en jouant

## Sommaire
1. Règles de mesure
2. Niveaux de confiance
3. Gains (passifs, par action)
4. Courbes de coût
5. Multiplicateurs et cumul des bonus
6. Cooldowns, durées, vitesses
7. Taux de drop / gacha
8. Rebirth et paliers
9. Courbe de progression (jalons)
10. Format des fichiers de mesure

## 1. Règles de mesure

- **Une mesure = une grandeur isolée.** Ne rien acheter, équiper ni déplacer pendant une fenêtre de mesure ; noter l'état complet (unité équipée, upgrades, zone, rebirths, bonus actifs, événement serveur, boost « x2 » affiché).
- **Horodater chaque lecture** (heure système) et l'écrire immédiatement dans `01-jeu/mesures/<id>.csv`.
- **Répéter** : 3 fenêtres minimum pour une valeur clé. L'écart entre fenêtres est l'incertitude.
- **Précision d'affichage** : `1.23K` = ±5 ; une mesure de taux doit durer assez pour que cette erreur soit < 1 % (`economy.py rate --resolution 0.01K` donne la durée minimale).
- **Rythme humain** : pas de macro. Si une mesure exige des milliers d'actions, prendre les valeurs affichées / wiki et ne vérifier que leur compatibilité.
- **Valeurs affichées d'abord** : beaucoup de jeux affichent prix, taux, multiplicateurs. Les relever (capture) puis vérifier par une mesure courte : affiché + vérifié = confiance A.

## 2. Niveaux de confiance

| Niveau | Critère | Usage au Blueprint |
|---|---|---|
| A | Affiché en jeu ET cohérent avec une mesure, ou mesuré ≥3× avec écart < 2 %, ou formule reproduisant exactement tous les points | valeur définitive |
| B | Mesuré 1–2×, ou wiki récent cohérent avec une observation partielle | valeur retenue, à re-vérifier en Phase 5 |
| C | Wiki/guide seul, ou extrapolation d'une formule au-delà des points mesurés | valeur provisoire, signalée |
| D | Hypothèse (rien d'observé) | valeur par défaut justifiée, listée en §9 du Blueprint |

## 3. Gains

**Passif (par seconde)** : lecture à t0, attente (≥ 60 s, plus si l'affichage est arrondi), lecture à t1 ; 3 fenêtres.
```
python3 scripts/economy.py rate 01-jeu/mesures/M01.csv --resolution 0.01K
```
R² < 0,99 → gain non linéaire (paliers, tick toutes les N s, bonus temporaire) : réduire l'intervalle entre lectures pour voir le tick.

**Tick** : si le compteur saute par paliers, mesurer l'intervalle entre sauts (10 sauts) et le montant de chaque saut : gain = montant/intervalle. Reproduire le tick tel quel (il fait partie du feeling).

**Par action** (clic, coup, récolte) : faire N = 20 actions, noter le gain de chacune. Si constant → valeur fixe. Sinon → min/max/moyenne : probablement un aléatoire uniforme ou un critique (fréquence = nb de crits / N, IC avec `drops.py`).

**Gains hors ligne / récompenses de connexion** : noter les règles affichées (plafond, durée) ; ne mesurer que si l'occasion se présente (déconnexion de durée connue).

## 4. Courbes de coût

Relever le coût affiché à chaque niveau acheté (au moins 6–10 points consécutifs ; plus si le budget de jeu le permet).
```
python3 scripts/economy.py curve 01-jeu/mesures/M02.csv --predict 5
```
Lecture rapide sans script :
- ratios successifs constants → géométrique `base * r^n` (le plus courant dans les simulators) ;
- différences constantes → linéaire ;
- différences secondes constantes → quadratique ;
- sauts irréguliers → table explicite (`curve = "table"` dans `Mechanics`).
Le script cherche aussi des paramètres « ronds » qui reproduisent tous les points avec le bon arrondi (floor / round / ceil) : c'est presque toujours ce que le développeur a écrit.

Attention : l'affichage `K/M` tronque. Pour un coût affiché `1.2K`, la vraie valeur est dans [1 200 ; 1 210[ (ou [1 150 ; 1 250[ si arrondi). Mesurer les niveaux bas (valeurs exactes) en priorité, extrapoler ensuite (confiance B ou C pour les niveaux non vus).

## 5. Multiplicateurs et cumul des bonus

1. Gain de base G0 (sans bonus).
2. Avec le bonus A seul : Ga. Avec B seul : Gb. Avec A et B : Gab.
3. `python3 scripts/economy.py mult --base G0 --a Ga --b Gb --ab Gab`
   - additif : Gab = G0·(1 + (Ga/G0−1) + (Gb/G0−1))
   - multiplicatif : Gab = G0·(Ga/G0)·(Gb/G0)
Un jeu mélange souvent les deux (upgrades additifs entre eux, puis × rebirth × gamepass × zone). Tester chaque famille de bonus et noter la formule complète dans le Blueprint, par exemple : `gain = base_unité × (1 + Σ upgrades) × (1 + 0,5 × rebirths) × mult_zone × (2 si gp_x2)`.

Bonus de gamepasses non possédées : prendre l'effet décrit sur la page/le shop (confiance B si la description est chiffrée, C sinon).

## 6. Cooldowns, durées, vitesses

- Chronométrer avec deux captures horodatées ou la vidéo (précision ±0,5 s en direct, ±1/fps en vidéo). 5 répétitions, garder la médiane.
- Durées d'animation d'UI (ouverture de shop, tirage) : mesurer en vidéo si possible ; à défaut estimer (≈0,2–0,4 s typique) et noter confiance C.
- Vitesse de marche : temps pour parcourir une distance connue (ex. entre deux portes) ; la vitesse par défaut de Roblox est 16 studs/s. Distances de map : estimer par temps de marche × vitesse.

## 7. Taux de drop / gacha

**Toujours chercher d'abord les taux affichés** (bouton « i », survol de l'œuf/capsule, écran de pool). Roblox exige l'affichage des probabilités pour les objets aléatoires payants ; beaucoup de jeux les affichent aussi pour la monnaie soft.

- **Taux affichés** : les relever, puis faire un échantillon raisonnable (50–200 tirages selon le prix) et vérifier :
  ```
  python3 scripts/drops.py --counts "r1=162,r2=31,r3=6,r4=1" --expected "r1=80,r2=15,r3=4,r4=1"
  ```
  p-value ≥ 0,05 → compatible (confiance A). p < 0,05 → chercher pourquoi (bonus de chance, pity, taux affichés arrondis, pool qui change avec la zone).
- **Taux non affichés** : estimer p̂ avec intervalle de Wilson (`drops.py --counts …`). Taille d'échantillon nécessaire : `drops.py --plan 0.05 --margin 0.01`. Au-delà de ~500 tirages, compléter avec wiki/communauté (confiance B/C).
- **Jamais obtenu** : `drops.py --zero 300` donne la borne supérieure (≈ 3/n).
- **Pity** : noter si un compteur est affiché ; sinon chercher une série anormalement régulière d'obtentions de rareté haute (ex. toujours ≤ 50 tirages d'écart).
- **Chance** (luck) : comparer les taux avec et sans bonus de chance ; déterminer quelles raretés sont affectées (souvent seulement les hautes, poids × chance puis renormalisation).
- **Doublons** : que se passe-t-il (fusion, conversion en monnaie, level-up) ?
- Journaliser chaque tirage (une ligne par tirage) : `drops.py --csv tirages.csv --column resultat`.

## 8. Rebirth et paliers

- Coût du rebirth n (affiché) pour chaque rebirth réalisé ; extrapoler avec `economy.py curve`.
- Multiplicateur après chaque rebirth (affiché ou mesuré via le gain passif avant/après à configuration égale).
- Inventaire exact de ce qui est remis à zéro et de ce qui reste (comparer captures avant/après de chaque écran).
- Récompenses de rebirth (monnaie premium, slot, cosmétique).

## 9. Courbe de progression (jalons)

C'est la cible principale de la Phase 5. Depuis un compte neuf, noter `t+` pour chaque jalon : premier gain, premier achat, première unité de rareté r2, chaque nouvelle zone, premier rebirth, etc. Si le budget de jeu ne permet pas d'atteindre un jalon, le **calculer** à partir des gains et coûts mesurés (simulation simple : acheter dès que possible ce que le jeu suggère) et le marquer confiance C.

## 10. Format des fichiers de mesure

Un CSV par mesure dans `01-jeu/mesures/`, nommé par son ID :
```
# M01 — gain passif, u01 équipé, z1, 0 upgrade, 0 rebirth
t,valeur
22:10:00,1.20K
22:12:00,1.44K
```
```
# M02 — coût up_income
niveau,cout
0,50
1,58
```
```
# M05 — tirages cap1 (une ligne par tirage)
resultat
r1
r2
```
Les lignes commençant par `#` sont des commentaires ignorés par les scripts.
