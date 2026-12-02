---
name: "roblox-ui-board"
description: "Roblox : recréer les interfaces d'un jeu à partir de son nom ou d'une capture, et tenir le board du projet (feuille blanche) que l'utilisateur modifie pour faire évoluer le jeu."
---

# Interfaces Roblox et board du projet

À utiliser pour : « refais les UI de <jeu> », « l'UI doit ressembler à ça » (image, vidéo), « j'ai mis un truc dans le board », et à la fin d'un projet de jeu (appelé par `roblox-jeu-par-genre`).

Règles : réponses en français, très brèves ; utiliser d'abord les packs UI de l'utilisateur (MEGA_PACK_UI, STUD_UI, STYLIZEDGUI ; les chercher dans le place) ; reprendre le style d'un jeu, jamais ses images, logos ou textes ; sauvegarder après chaque lot.

## 1. Inventaire des écrans du jeu cible
À partir de son seul nom : page Roblox (vignettes), recherche d'images (« <jeu> shop UI », « settings », « inventory »…), vidéos YouTube / TikTok de gameplay (skill `watch` : garder les images où chaque menu est ouvert), ou y jouer (`roblox-game-retheme`). Lister tous les écrans : HUD, boutique, inventaire, réglages, quêtes, récompense quotidienne, rebirth, échanges, notifications, chargement.

## 2. Feuille de style UI
Dans un repo SG : partir de `docs/STYLE.md` (palette, kit, police) et y reporter ce qu'on relève ici. Vérifier ensuite la section « UI et direction artistique » de `docs/REGLES.md`.
Référence (vidéo de l'utilisateur) : panneau « Settings » façon simulateur. Titre en police cartoon épaisse avec gros contour sombre, en-tête à damier, bouton X rouge, lignes sombres texturées avec titre + sous-titre (« Music — Play background music »…), interrupteurs On vert / Off rouge qui s'animent au clic, bouton rond « Settings » (engrenage) sur le côté de l'écran.
Relever : polices (Luckiest Guy, Fredoka One, Bangers, Gotham Black…), contour (`UIStroke`), dégradés (`UIGradient`), coins (`UICorner`), textures (damier, grain), palette, ombres, tailles, espacements, icônes, états des boutons (normal, survol, appui, désactivé, actif), animations (pop à l'ouverture, rebond au clic, interrupteur qui change de couleur), sons d'interface.

## 3. Règles qui marchent
- **Boutique** comme une boutique de jeu mobile ou un menu de fast-food : hiérarchie visuelle, peu de choix, produit phare en avant ; pour chaque objet on comprend d'un coup d'œil ce qu'il fait, combien il coûte et pourquoi le vouloir ; les objets se comparent facilement.
- **Jamais de pop-up de boutique à l'arrivée** ; une offre seulement au bon moment (inventaire plein, défaite, juste après un palier).
- **Retour visuel et sonore sur chaque action** (achat, upgrade, tâche terminée, refus) ; hauteur aléatoire 0,92–1,08 sur les sons répétés.
- **Prochain objectif toujours visible** (prochain perso, prochain palier).
- **Pas d'info en double** (erreur déjà faite : « GAINS ×2 » et « BONUS ×2 » l'un sous l'autre) ; **une icône = un sens** (erreur déjà faite : même billet pour les yens et le bouton Bonus).
- **Mobile d'abord** : zones tactiles d'au moins 44 px, marges de sécurité, rien sous le joystick ni le bouton de saut.
- Ne pas cacher l'action : panneaux et bannières ne couvrent ni le perso ni l'impact ; boîtes de dialogue masquées quand un panneau est ouvert.

## 4. Reconstruction
- Composants réutilisables (bouton, interrupteur, panneau, ligne de réglage, carte d'objet, onglet, barre de progression), puis chaque écran.
- Option : maquette d'abord dans le type Design de Claude pour itérer vite, puis portage dans Roblox.
- Prix des produits lus avec `GetProductInfo`, « POSSÉDÉ » affiché si déjà acheté.

## 5. Vérifier
- Ouvrir et fermer **chaque panneau** en jeu, cliquer chaque bouton (bug déjà vu : une variable utilisée avant sa déclaration empêchait la boutique de s'ouvrir).
- Capture de chaque écran et de chaque état, côte à côte avec la référence ; console sans erreur.

## 6. Board du projet (la « feuille blanche »)
**Avant de le créer la 1re fois** : `list_types` puis `describe_type` du type Whiteboard pour savoir s'il accepte les images et comment le relire ; sinon utiliser le type Design. Noter ici ce qu'on a appris (à revérifier tant que ce n'est pas fait).
Créer « <Jeu> — board » avec **tout ce qui a servi**, rangé en sections :
- Références : captures du jeu cible, images et vidéos de l'utilisateur.
- Style : tableau de style, palette, polices.
- UI : chaque écran et composant (captures), avec leur nom dans Studio.
- Map et modèles : captures, origine (fourni, Toolbox + id, Claude Design).
- Persos, animations, VFX, cinématiques : captures clés, fiches, storyboards.
- Sons : noms et ids.
- Économie et rétention : chiffres, plan J1/J7.
Quand l'utilisateur dit « j'ai mis un nouveau truc dans le board » ou « l'UI doit ressembler plus à ça » (dans le board ou dans le chat) :
1. relire le board (fichiers ou données, et commentaires) et repérer ce qui a été ajouté ou déplacé ;
2. mettre à jour la feuille de style concernée (UI, map, VFX…) ;
3. appliquer dans le jeu, vérifier par captures côte à côte ;
4. remettre le board à jour pour qu'il reste le reflet exact du jeu.

## 7. Apprendre
En fin de travail, proposer d'ajouter ici les nouveaux pièges ou règles d'UI rencontrés (`propose_skills`, `kind: improvement`).