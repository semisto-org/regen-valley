# Table de correspondance thématique

## 1. Méthode

1. **Promesse du thème original** en une phrase (« collectionner des animaux de plus en plus rares et puissants »). Écrire la promesse équivalente du nouveau thème (« recruter des héros de plus en plus puissants, du justicier de quartier à l'entité cosmique »).
2. **Axes mécaniques → métaphores.** Chaque axe du Blueprint reçoit UNE métaphore cohérente, qui doit se lire sans explication :

| Axe mécanique | Question à se poser | Exemple animaux → super-héros |
|---|---|---|
| Échelle de rareté r1…rN | Quelle hiérarchie de puissance le joueur comprend instantanément ? | Commun → Recrue de quartier ; Rare → Justicier ; Épique → Gardien ; Légendaire → Titan ; Mythique → Entité cosmique |
| Unité / personnage | Qu'est-ce qu'on collectionne ? | animal → héros |
| Stat principale | Quel chiffre « fait » la puissance ? | force → puissance héroïque |
| Capacité spéciale | Quel verbe du nouveau thème ? | capacité → super-pouvoir |
| Monnaie soft | Que récolte-t-on en boucle ? | nourriture → Énergie |
| Monnaie premium | Quelle rareté précieuse ? | gemmes → Éclats de météorite |
| Contenant gacha | D'où sort une unité aléatoire ? | œuf → Capsule d'éveil |
| Zones (progression) | Quel voyage de plus en plus épique ? | forêt → quartier ; savane → docks ; jungle → centre-ville ; montagne → station orbitale |
| Rebirth | Quel récit de recommencement plus fort ? | « renaître » → « Ascension » |
| Upgrades | Quel entraînement / équipement ? | enclos plus grand → QG plus grand |
| Ennemis / obstacles | Contre quoi on se bat ? | prédateurs → robots de gang |

3. **Ordre de l'échelle visuelle = ordre de la mécanique.** Plus c'est rare, plus c'est lumineux / grand / animé. Couleurs de rareté : garder la convention du genre (gris, vert, bleu, violet, or, rouge/arc-en-ciel) — c'est un code commun, pas un élément protégé — mais avec des teintes de la nouvelle palette.
4. **Chiffres intouchables.** Si une association sonne faux (« un héros de quartier qui rapporte plus qu'un titan »), on renomme ou on réordonne les *noms*, jamais les valeurs.
5. **Écrire le texte de l'UI** dans le ton du thème (boutons courts, ≤ 12 caractères sur mobile).

## 2. Template

Copier dans `03-theme-<nom>/correspondance.md`.

```markdown
# Correspondance — <original (réf. interne)> → <nouveau thème>

Promesse originale : …
Promesse nouvelle : …

## Direction artistique
- Palette : primary #…, secondary #…, accent #…, background #…, text #…, success #…, danger #…
- Couleurs de rareté : r1 #…, r2 #…, r3 #…, r4 #…, r5 #…
- Polices (Enum.Font) : titres …, corps …, chiffres …
- Style d'icône : (ex. aplats + contour épais, fond rond coloré par rareté)
- Ambiance map : ciel, lumière (Lighting.ClockTime, Atmosphere), matériaux, sons d'ambiance
- Sons : clic, achat, erreur, tirage, rareté haute, level-up (source : bibliothèque audio Roblox / Creator Store, libres de droits)

## Table
| ID | Catégorie | Réf. originale (interne) | Nom nouveau thème | Description / lore (1 ligne) | Visuel (modèle, couleurs) | Icône | Son | Statut |
|---|---|---|---|---|---|---|---|---|
| r1 | rareté | | Recrue | | gris acier | | | ✅ |
| u01 | unité | | Vigile de Quartier | « Il patrouille sa rue avec une lampe torche. » | sweat à capuche gris, brassard jaune | | | ✅ |
| soft | monnaie | | Énergie | | éclair cyan | | ding | ✅ |
| cap1 | gacha | | Capsule d'éveil | | capsule chromée, halo bleu | | | ✅ |
| z1 | zone | | Quartier Néon | | rues, enseignes néon, nuit | | | ✅ |
| S03 | écran | | « QG — Recrutement » | | | | | ✅ |

## Textes de l'UI (clé → texte)
| Clé | Texte |
|---|---|
| hud.rebirth | Ascension |

## Vérification IP
| Nom | Recherche web faite | Conflit trouvé | Action |
|---|---|---|---|
```

## 3. Checklist IP (avant de construire)

- [ ] Aucun nom de personnage, d'équipe, de lieu ou d'objet d'une franchise existante (Marvel, DC, Image, The Boys, My Hero Academia, One Punch Man, Pokémon, Nintendo, Disney…). Vérifier chaque nom inventé par une recherche web rapide ; changer au moindre doute.
- [ ] Aucun costume iconique reconnaissable (toile d'araignée rouge/bleu, emblème chauve-souris, « S » dans un losange, bouclier étoilé rond…), aucun symbole ou logo proche.
- [ ] « Super Heroes / Super Hero » est une marque déposée conjointe de Marvel et DC : ne pas l'utiliser dans le titre ni comme nom de produit. Préférer « Héros », « Justiciers », « Capes », « Gardiens ».
- [ ] Aucun texte, nom, logo, icône, son ou modèle repris de l'original (même renommé).
- [ ] Titre du jeu et icône originaux, pas une variation du titre original.
- [ ] Musiques et sons : uniquement bibliothèque Roblox / Creator Store libres, ou créations de l'utilisateur.

## 4. Sortie attendue pour le code

La table se traduit 1:1 en module `ReplicatedStorage.Shared.Themes.<Nom>` (format dans `architecture-studio.md` §Module de thème). Chaque ID de `Config.Mechanics` doit y avoir une entrée ; `Theme.validate()` le vérifie au lancement.
