# Regen Valley

> Fiche de conception. Projet de Michael pour Semisto, public 11 ans et plus.
> La fiche de construction complète des 5 premières minutes : https://claude.ai/artifact/FZtKLhxKamaJyRq2ckPSN3

## Le pitch
Tu arrives dans une ruine au sol pauvre, tu plantes, et chaque jour ta vallée revit un peu plus : un arbre planté aujourd'hui sera plus grand que toi demain.

## Boucle de jeu
1. Le joueur dégage, plante et récolte en marchant sur les objets (aucun bouton, aucun texte à lire).
2. Il gagne des pièces en vendant sa récolte à l'étal.
3. Un raton laveur vole son panier : il le rattrape en le touchant avant la fin du compte à rebours.

## Ce que cette version contient (les 5 premières minutes)
- 0:00 survol de la ruine (5 s).
- 0:10 ronces à dégager, bouture de pommier.
- 0:25 radis « graine éclair » (mûrs en 8 s).
- 0:40 première récolte, le raton vole le panier, poursuite de 15 s. Le premier raton ralentit à mi-parcours. Raté : il mange un seul radis.
- 1:15 panier rendu, première vente.
- 3:00 la nuit tombe, trois ratons arrivent en bande.
- 5:00 « Come back tomorrow. It will be taller than you. »

## Revenir demain
- Le pommier grandit au temps réel, même hors ligne (plus grand que le joueur après 24 h).
- Une plaque « Planted by [nom] », un premier oiseau après 12 h.
- Deux gestes prêts au retour : récolter les radis mûrs, arroser l'arbre (une fois par jour).
- Le prochain arbre est annoncé.

## Pas dans cette version
Voisins, échanges, saisons, Field Guide, générations, nouveau rôle du raton, boutique, espèces rares.

## Monétisation
Rien pour l'instant. Jamais de tirage payant.

## Test (2 jours, enfants du réseau Semisto)
- Jour 1 : au moins 80 % vivent une poursuite avant 1:00, 50 à 70 % la réussissent du premier coup.
- Jour 2 : qui demande à rejouer, réaction devant l'arbre.

## Version 1 (le minimum à tester)
- [x] Les 5 premières minutes en formes brutes
- [ ] Réglage de la poursuite en jouant
- [ ] Ambiance (lumière, sons, premier chant d'oiseau)
- [ ] Trois modèles soignés : raton, radis, pommier
