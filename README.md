# Pong

Jeu **Pong** Win32 GDI, en assembleur x86 (TASM 5). Affichage en double tampon, sons `waveOut`, mode solo contre l'ordinateur ou mode à deux joueurs.

Copyright © PetiK (2026)

![Partie de Pong après un but](pong.png)

## Fichiers

- `pong.asm` : code source
- `pong.rc` / `pong.ico` : ressource et icône
- `build.bat` : compilation sous Windows XP avec TASM 5
- `pong.png` : capture de la fenêtre

## Compilation

Sous Windows XP, avec TASM 5 installé. Si TASM n'est pas dans `C:\TASM`, ajustez `TASM_DIR` dans `build.bat`.

```bat
build.bat
```

Manuellement :

```bat
brcc32 pong.rc
tasm32 /ml /m3 /z pong.asm
tlink32 /Tpe /aa /c /x pong.obj,pong.exe,,import32.lib,,pong.res
```

`import32.lib` doit fournir les fonctions `winmm` utilisées pour le son (`waveOutOpen`, `waveOutWrite`, etc.).

## Lancement

Téléchargez `pong.exe` depuis les [Releases](https://github.com/petikvx/pong-xp/releases), ou compilez-le. Double-cliquez ensuite l'exécutable. La fenêtre client fait 640×400.

Au menu :

- `1` : contre l'ordinateur, puis choix de la difficulté
- `2` : deux joueurs
- `Echap` : quitter

Difficulté :

- `1` : facile
- `2` : normal
- `3` : difficile
- `Echap` : retour au menu

## Contrôles

Contre l'ordinateur, vous jouez la raquette de gauche :

- Flèches haut / bas : bouger la raquette
- `Espace` : servir
- `P` : pause / reprise
- `M` : couper / remettre les bips
- `Echap` : retour au menu

À deux joueurs :

- `Z` / `S` : raquette de gauche
- Flèches haut / bas : raquette de droite
- `Espace` : servir
- `P` : pause / reprise
- `M` : couper / remettre les bips
- `Echap` : retour au menu

Après une victoire, `Espace` ramène au menu.

## Règles

- Le premier à 11 points gagne
- `Espace` lance un compte à rebours 3, 2, 1, puis la balle part
- Un rebond sur une raquette renvoie la balle avec un effet selon le point d'impact
- Les murs du haut et du bas renvoient la balle
- Un bip accompagne les rebonds sur les raquettes et les murs, ainsi que les buts
- `M` coupe ou remet ces bips ; `SON COUPE` s'affiche alors dans le bandeau
- Le compte à rebours est silencieux

## Ordinateur

La raquette de droite est pilotée par le programme :

- Facile : plus lente, ne suit la balle que lorsqu'elle arrive de son côté, et hésite parfois
- Normal : suit la balle quand elle vient vers elle
- Difficile : plus rapide, anticipe la trajectoire

## Binaire

Un exécutable précompilé est disponible dans les [Releases](https://github.com/petikvx/pong-xp/releases) GitHub (`pong.exe`).
