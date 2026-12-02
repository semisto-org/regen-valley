# Pattern — UI responsive et thémable

Fichiers : `client/UI/UIKit.luau`, `client/UI/ThemeApplier.luau`, `client/UI/Screens/*`.

## Reproduire le layout de l'original
1. Sur chaque capture (taille de fenêtre connue), relever pour chaque élément : position et taille en **% de l'écran**, ancrage visuel (coin, bord, centre), ordre des éléments.
2. Convertir en pixels à la résolution de référence 1280×720 (x% × 1280, y% × 720) et les écrire dans les `Screens` (Offset), avec l'`AnchorPoint` correspondant à l'ancrage visuel (haut-gauche = (0,0), centre = (0.5,0.5), bas-droite = (1,1)).
3. Chaque bloc ancré reçoit `UIKit.autoScale(bloc)` : un `UIScale` = min(largeur/1280, hauteur/720), borné [0,55 ; 1,35]. Le bloc grandit/rétrécit autour de son AnchorPoint → même composition sur PC, tablette et téléphone.
4. Listes et grilles : `UIKit.grid` / `UIKit.list` (ScrollingFrame + `AutomaticCanvasSize`), cellules en Offset comme l'original.
5. Texte : `TextScaled` + `UITextSizeConstraint` (taille max), jamais de taille fixe qui déborde sur mobile.
6. `ScreenGui.ScreenInsets = CoreUISafeInsets` : rien sous l'encoche ni sous les boutons Roblox ; `ResetOnSpawn = false` pour ne pas reconstruire l'UI à chaque mort.
7. Zones tactiles ≥ 44 px (référence) pour le mobile.

## Habiller avec le thème (sans toucher au layout)
Attributs posés à la création (`UIKit.new(…, { ["@ThemeBg"] = "panel" })`) ou à la main dans Studio :

| Attribut | Valeur = clé du thème | Propriété appliquée |
|---|---|---|
| `ThemeBg` | palette / rarityColors | BackgroundColor3 |
| `ThemeTextColor` | palette / rarityColors | TextColor3 |
| `ThemeImageColor` | palette | ImageColor3 |
| `ThemeStroke` | palette | UIStroke.Color |
| `ThemeGradient` | gradients | UIGradient.Color |
| `ThemeText` | strings | Text |
| `ThemeFont` | fonts | FontFace |
| `ThemeImage` | images | Image |

`ThemeApplier.bind` réapplique quand un attribut change : un bouton passe de « Acheter » à « Équipé » en changeant `ThemeText`/`ThemeBg`, jamais en écrivant une couleur ou un texte en dur.

UI construite à la main dans Studio (pour coller pixel près à l'original) : la placer dans `StarterGui`, poser les attributs Theme* dans Properties ; `Main` appelle `ThemeApplier.watch(PlayerGui)`. Les scripts d'écran la retrouvent par nom (`gui:WaitForChild("Shop")`).

## Comportements à reproduire (relevés en Phase 1)
- Ouverture/fermeture des panneaux : `UIKit.open/close/toggle` (un seul panneau ouvert, pop `Back` 0,25 s depuis 85 %) — ajuster durée/style à la mesure.
- Retour tactile des boutons (rétrécit à 92 % à l'appui) + son `click`.
- « +X » flottant au gain, toasts d'erreur/réussite (clé de texte envoyée par le serveur).
- États : verrouillé, max, pas assez d'argent (couleur `panel` au lieu de `primary`), vide.

## Icônes et images
Recréées pour le nouveau thème (jamais celles de l'original) : générées (outils de génération si disponibles), dessinées par l'utilisateur, ou formes simples (pastille de couleur de rareté — c'est ce que fait le kit quand `icon = ""`). Uploader via le Creator Hub / Asset Manager, puis renseigner `rbxassetid://…` dans le module de thème.
