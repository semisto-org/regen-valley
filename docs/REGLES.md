# Règles du studio

> Ce qu'on a appris (veille 2026, base Notion « Ressources », page « Nos techniques »), en checklist.
> Claude la relit avant de livrer une fonctionnalité visible. Le comité s'en sert comme grille.
> Une règle qu'on enfreint exprès : l'écrire dans la PR, avec la raison.

## Première session (rétention J1)
- [ ] Le premier moment fun arrive en **moins de 5 min**, idéalement moins d'une minute.
- [ ] Pas de tutoriel bloquant de plus de 3 min. On apprend en jouant (flèche, surbrillance, une phrase).
- [ ] Le joueur comprend quoi faire **sans lire** : un seul objectif visible à l'écran.
- [ ] Rien ne pousse à payer pendant les 5 premières minutes.

## Revenir (J7, J28)
- [ ] La raison de revenir demain est écrite dans `docs/GAME.md` (progression, minuteur, collection, événement).
- [ ] Le jeu à plusieurs vaut mieux qu'en solo (coop, défi, classement, récompense pour inviter un ami).
- [ ] Il y a au moins un moment « filmable » (une surprise, un raté drôle, un gros gain).

## Mobile d'abord (90 % des joueurs)
- [ ] Testé au format téléphone (Studio > Device Emulator) avant chaque PR visible.
- [ ] Toute l'UI passe par une `UIScale` ou des tailles en `Scale` : pas de tailles fixes en pixels pour les écrans entiers.
- [ ] Boutons tactiles d'au moins 44 px, loin des bords et de la manette virtuelle.
- [ ] Texte lisible sur téléphone : 18 px minimum, contraste fort, contour (`UIStroke`) sur fond chargé.

## UI et direction artistique
- [ ] Le jeu suit son `docs/STYLE.md` (palette, références, kit UI, lumière).
- [ ] Icônes et panneaux en **images** (kit Magnific, space « SG Game Studio ») : les emojis et cadres gris ne sont qu'un brouillon.
- [ ] Les boutons réagissent (rebond, son), les gains se voient (chiffre qui monte, particules).
- [ ] Une capture avant/après (PC + téléphone) accompagne chaque PR qui change le look.

## Monétisation (public enfant)
- [ ] Rétention faible : on travaille le jeu, pas la boutique.
- [ ] Achat direct seulement : pas de tirage payant (loot box).
- [ ] On vend du confort, du style ou de la vitesse, jamais l'accès au fun.
- [ ] Aucun prix Robux en dur : lu via `MarketplaceService:GetProductInfo` (déjà fait par `ShopService`).

## Technique
- [ ] Serveur autoritaire, données via `DataService` (voir CLAUDE.md).
- [ ] Le statique est ancré, les effets visuels et tweens tournent côté client, rien de lourd dans `Heartbeat`.
- [ ] Mesurer (F9, MicroProfiler) avant d'optimiser.

## Vitrine et lancement (quand on publie)
- [ ] Icône 512×512, un seul sujet, lisible à 150 px.
- [ ] 5 vignettes 16:9 très différentes qui montrent le vrai jeu, gardées 7 jours avant de trier.
- [ ] Jamais « Robux gratuits » ni vignette trompeuse.
- [ ] Après 72 h : J1 sous 20 % = retravailler le jeu, 30 % et plus = sain. Corriger la rétention avant de payer de la pub.
