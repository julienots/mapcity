# UMNA — Le Cœur d'Obsidienne

Jeu d'action Android en monde ouvert (Godot 4.6, hors ligne, sans pub ni achat). Super Essence Studio.

Tu es l'Umna. Cinq Juges t'ont arraché le Cœur et changé en obsidienne il y a 150 milliards d'années.
Le jeu commence dans ta tête : tu n'es plus qu'une pensée.

1. **Le Procès** : prologue en images de synthèse, avec voix.
2. **La Pensée** : rallumer l'esprit mort, ouvrir les yeux, casser la pierre.
3. **La Prison** : la citadelle, Korvane, le Cœur.
4. **La Terre** : monde ouvert de 2 km de côté. Cinq villages à ensorceler, une Cité destructible, trois Juges, Vhorr le symbiote.
5. **Le Tribunal** : Tanhel, deux fins.
6. **Après** : monde libre, Failles sans fin, camps, souvenirs, coffres.

## Installer
Récupérer `UMNA.apk` (voir la page *Releases* si elle existe, sinon le construire), l'ouvrir sur le téléphone et autoriser la source.
Android 7 ou plus, processeur 64 bits, Vulkan.

## Construire
- Godot 4.6.3 avec ses modèles d'export Android, SDK Android 35, Java 17 ou plus.
- Ouvrir `game/` une fois dans l'éditeur (import des ressources), puis `tools/exporter.sh sortie/UMNA.apk`.
- La clé de signature n'est **pas** dans le dépôt : `UMNA_CLE` et `UMNA_MDP` indiquent où elle se trouve.

## Dossiers
- `game/` : le jeu. `scripts/`, `shaders/`, `assets/`, `data/`. `outils/` contient les bancs d'essai et le bot.
- `tools/` : fabrication des ressources (Blender, sons, musiques, voix, textures, montage du film).
- `docs/` : cahier des charges et recette.

**Pour terminer le projet : [AGENTS.md](AGENTS.md).**

Licences des ressources : [LICENCES.md](LICENCES.md).
