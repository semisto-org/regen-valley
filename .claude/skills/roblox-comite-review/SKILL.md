---
name: "roblox-comite-review"
description: "Roblox : passer une ou plusieurs idées de jeu devant Eliott et un comité ancré dans les vrais joueurs (voix des joueurs, joueur, Robux, TikTok, rétention, charts, tech), puis un directeur : Go / Pivot / Kill, note /100, 3 changements."
---

# Comité de review des idées de jeux

À utiliser pour : « passe cette idée au comité », « review nos idées », « on fait lequel ? », avant de choisir le prochain jeu ou après une grosse modification du pitch. Pas pour critiquer un jeu déjà jouable (étape 5 de `roblox-jeu-par-genre`).

Principe : le comité juge avec les mots des vrais joueurs Roblox, pas avec ceux de consultants adultes. **Eliott est membre du comité, sa note compte double, et il reste le juge final.**

## Fichiers à lire (dans ce dossier)
- `joueurs.md` : les profils de joueurs écrits par Eliott. Chaque agent le lit avant de répondre. Une fiche vide = l'agent garde son profil par défaut et le signale.
- `calibration.md` : les leçons tirées des jeux connus. Le directeur le lit avant de noter.

## Le comité (`.claude/agents/`)
| Agent | Angle | Web |
| --- | --- | --- |
| `comite-voix` | Collecte ce que disent vraiment les joueurs du genre (YouTube, TikTok, Reddit, Discord) | oui |
| `comite-joueur` | Joueur de 12 ans sur mobile : fun en 30 s, invite-t-il ses potes ? | non |
| `comite-robux` | Joueur qui dépense ses Robux : qu'est-ce que j'achète vraiment, à quel prix ? | non |
| `comite-tiktok` | Créateur TikTok/YouTube Shorts : est-ce que ça fait un clip ? | non |
| `comite-retention` | Raison de revenir à J1, J7, J28 | non |
| `comite-charts` | Tendances, saturation, clone qui existe déjà. Pas de données, pas de vote | oui |
| `comite-tech` | Risques techniques bloquants seulement (mobile, triche, latence). Pas de délais, pas de vote | non |
| `comite-directeur` | Arbitre Eliott + comité : Go / Pivot / Kill, note /100, 3 changements | non |

## Déroulé
1. **Fiche de l'idée** (une par idée, 150 mots max) : pitch, boucle 10 s / 10 min / 1 jour, twist, monétisation prévue. La prendre dans Notion (base Jeux) ou `docs/GAME.md`. Ne pas envoyer les anciennes notes au comité : il juge à neuf.
   Joindre les sections « Première session », « Revenir » et « Monétisation » de `docs/REGLES.md` : chaque agent signale la règle que l'idée enfreint.
2. **Note d'Eliott, avant les agents** (il ne lit aucun avis avant). Pour chaque idée, 5 notes sur 10 et une phrase :
   - Fun dans les 30 premières secondes
   - Mes potes y joueraient avec moi
   - J'y reviendrais demain
   - J'y mettrais mes Robux
   - Ça ferait un clip que je partagerais
   Si Eliott n'est pas là, continuer et marquer le verdict « provisoire, sans Eliott ».
   Demander aussi à Eliott (facultatif) de coller 3 à 10 messages de joueurs vus sur Discord ou en jeu : ils vont dans le dossier voix.
3. **Vague 1** (3 en parallèle) : `comite-voix`, `comite-charts`, `comite-tech`. Chacun reçoit **toutes les idées du lot** en un appel.
4. **Vague 2** (4 en parallèle) : `comite-joueur`, `comite-robux`, `comite-tiktok`, `comite-retention`. Chacun reçoit les fiches **et le dossier voix brut**. Règle : chaque avis cite au moins une vraie phrase de joueur du dossier (avec sa source) par idée. Un avis sans citation est renvoyé une fois.
5. **Synthèse** : `comite-directeur` reçoit les fiches, la note d'Eliott, le dossier voix et les six avis bruts, sans résumé intermédiaire.
6. **Rendu** : pour chaque idée, verdict + note + 3 changements dans sa page Notion (section « Verdict du comité », datée) ; classement sur la page comparatif s'il y a plusieurs idées. Réponse : un tableau (idée, note Eliott, note comité, note finale, verdict) et une phrase par idée.

Si un agent tombe, le relancer une fois, sinon couvrir l'angle soi-même et le dire. Coût : 8 agents par lot, quel que soit le nombre d'idées (6 idées max par lot).

## Calibration (une fois, puis tous les 3 mois)
Eliott choisit **3 jeux Roblox qui ont cartonné et 3 qui ont floppé**, qu'il connaît bien. Pour chacun, écrire une fiche anonyme (sans le nom, sans les chiffres) et la passer au comité comme une idée normale. Comparer la note finale à la réalité dans `calibration.md`. Si le comité se trompe (succès < 70 ou flop > 60), écrire la leçon en une ligne dans `calibration.md` (ce que le comité a surestimé ou raté). Le directeur applique ces leçons à chaque review.

## Pièges
- Ne pas laisser le directeur faire la moyenne : il arbitre et dit qui il suit.
- Ne jamais parler de temps de développement ni de délais : ce n'est pas un critère pour nous.
- Les chiffres de revenus et de rétention sont des estimations, jamais des mesures : l'écrire.
- Une citation de joueur inventée est pire que pas de citation : seulement des phrases trouvées, avec lien.
- Idées originales seulement. Si les charts trouvent un clone, c'est un signal de marché, pas une invitation à copier.
