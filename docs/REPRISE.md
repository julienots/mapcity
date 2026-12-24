# Reprendre le projet

État au 24 décembre 2026.

## Fait
- Les chapitres (Pensée, Prison, Terre, Tribunal), les deux fins, le générique et le jeu libre après la fin.
- Prologue de 58,6 s monté dans `game/assets/film/prologue.ogv`. Deux plans (`prison`, `proces`) ont été montés avec une image sur deux, interpolée.
- Formats 20:9 et 4:3 vus sur le titre, la prison, la pause, les pouvoirs et les réglages.

## Reste à faire
1. Voir à l'écran la nouvelle boule de feu du météore et la Fusion.
2. Tester la lecture du prologue dans le jeu et le bouton « Passer » (Nouvelle partie).
3. Repasser le bot sur tous les chapitres : des shaders, le HUD et des caméras ont changé depuis son dernier passage.
4. Exporter l'APK final avec `tools/exporter.sh`, puis vérifier la signature et le poids.
5. Essayer sur un vrai téléphone : fluidité, chauffe, tactile.
6. En option : calculer les images manquantes de `prison` et `proces` (`tools/banc/film_tout.sh`), puis relancer `tools/montage.py`.

## Outils
- Godot 4.6.3, Blender 4.5, SDK Android (build-tools 35), Java 21, Python avec PIL, scipy et soundfile.
- `tools/banc/` : scripts de la machine de travail. Mettre `essai`, `planche`, `botte`, `tactile` et `gvk` dans le PATH, et adapter les chemins `/opt/src` et `/tmp`.
- La clé de signature n'est pas dans le dépôt, qui est public. `tools/exporter.sh` l'attend dans `/root/cles/`. Aucun APK n'ayant été distribué, une nouvelle clé convient.
