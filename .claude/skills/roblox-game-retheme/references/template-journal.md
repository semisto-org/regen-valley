# Template — Journal de jeu

Copier dans `01-jeu/journal.md`. Remplir pendant le jeu, jamais après coup. Les heures sont celles de l'horloge système ; `t+` = temps écoulé depuis le début de la session.

```markdown
# Journal de jeu — <Nom du jeu> (placeId <id>)

| Champ | Valeur |
|---|---|
| Testeur | Claude (computer use) / utilisateur (vidéo) / jeu guidé |
| Compte | neuf / existant (préciser l'état de la sauvegarde) |
| Date | AAAA-MM-JJ |
| Dernière MAJ du jeu (page) | |
| Résolution / fenêtre | ex. 1280×800 fenêtré |
| Budget de jeu | ex. 60 min |

Légende confiance : A = affiché en jeu ou mesuré ≥3× (écart <2 %) · B = mesuré 1–2× ou wiki cohérent avec l'observation · C = wiki/guide seul ou inférence · D = hypothèse (valeur par défaut)

---

## Session 1 — Nouveau joueur

| Heure | t+ | Écran / zone | Action | Observation | Valeurs lues | Capture |
|---|---|---|---|---|---|---|
| 22:14:05 | 00:00 | Spawn | Arrivée | Popup de choix de perso ouverte d'office, 3 choix, 2 verrouillés | soft=0 | 001_choix-perso.png |
| | | | | | | |

### Synthèse première minute
- Ce que le jeu pousse à faire (flèches, surbrillances, popups, NPC) :
- Premier gain (t+, montant, source) :
- Premier achat (t+, objet, coût) :
- Tutoriel : étapes, sautable ?, récompense de fin :
- Points de friction / confusion :

---

## Session 2 — Exploration

### Inventaire des écrans
| ID | Écran | Ouvert par | Contenu | Layout (positions en % écran) | Couleurs | Police | Animations / sons | Capture |
|---|---|---|---|---|---|---|---|---|
| S01 | HUD | toujours | monnaie haut-gauche, boutons menu gauche (×5) | monnaie : x 2–20 %, y 3–9 % | | arrondie grasse | +X flotte au gain | 010_hud.png |

### Inventaire des zones
| ID | Zone | Accès (coût / condition) | Contenu (shops, pads, PNJ, ennemis) | Multiplicateur / bonus | Capture |
|---|---|---|---|---|---|
| Z1 | Zone de départ | libre | | | |

---

## Session 3 — Systèmes

### <Nom du système> (ex. Choix de personnage)
- Règle observée :
- Entrées → sorties :
- Conditions / prérequis :
- Cas limites testés (argent insuffisant, inventaire plein, max) :
- Valeurs relevées :
- Questions ouvertes :

(un bloc par système : personnages, combat/récolte, achat, upgrades, gacha, rebirth, quêtes, événements, classement, gamepasses — observation seule)

---

## Mesures
Données brutes dans `mesures/<id>.csv`.

| ID | Grandeur | Méthode | n | Résultat | Formule déduite | Confiance |
|---|---|---|---|---|---|---|
| M01 | gain passif u01 (soft/s) | 2 lectures à 120 s, 3 fenêtres | 3 | 2,00 ± 0,02 | constante | A |
| M02 | coût up_income niv. 0→9 | relevé à chaque achat | 10 | 50, 57.5, … | 50·1,15^n arrondi | A |

---

## Progression longue — jalons
| Jalon | t+ depuis compte neuf | Monnaie possédée | Débloquage | Remarque |
|---|---|---|---|---|
| 1er upgrade | | | | |
| Zone 2 | | | | |
| 1er rebirth | | | | |

---

## Sources secondaires
| Information | Source (URL) | Date de la source | Cohérente avec l'observation ? |
|---|---|---|---|

---

## Trous / non observé
| Élément | Pourquoi non observé | Valeur retenue pour le Blueprint | Confiance |
|---|---|---|---|
```
