# UMNA — Le Cœur d'Obsidienne
Cahier des charges. Android (arm64), hors ligne, paysage, Godot 4.6.

## 1. Vision
Tu n'es pas le héros. Tu es l'Umna, ce que les Juges ont enfermé avant même que l'univers existe.
150 milliards d'années dans une prison d'obsidienne. Le jeu commence dans ta tête : tu es une pensée.
- Références de qualité : God of War (poids des coups, mise en scène), Prototype / inFamous (liberté de mouvement et pouvoirs),
  Shadow of the Colossus (échelle des Juges), Genshin Impact (monde ouvert lisible au doigt).
- Interdits : look cubique, dégradé violet-bleu générique, emoji dans l'interface, boutons morts, impasse de progression.

## 2. Direction artistique
- Palette : obsidienne #0B0A0D, rouge sang-lumière #FF2A1A, blanc d'œil #F4F1EA, or des Juges #C9A35A, cendre #6E6A66.
- Motif récurrent : la fêlure lumineuse. Elle est sur le corps, le HUD, la carte, les titres.
- Matières photo (Poly Haven / ambientCG CC0). Corps : obsidienne cuite depuis un modèle haute définition.
- Rouge = l'Umna. Or = les Juges. Noir liquide = le symbiote. Lisible sans texte.

## 3. Histoire
0. **Le Procès** (film précalculé) : cinq Juges arrachent le Cœur et changent l'Umna en obsidienne.
1. **La Pensée** : dans la tête. On vole dans l'esprit mort, on rallume cinq synapses-souvenirs, on échappe au Silence.
   Éveil : lumière rouge, yeux blancs, l'obsidienne casse.
2. **La Prison** : citadelle au bord d'un trou noir. Combat, pouvoirs, Korvane le Geôlier, reprise du Cœur.
3. **La Terre** (monde ouvert) : bâtie autour d'un éclat du Cœur. Ensorceler, lever une armée, briser les Sceaux.
   Juges : Iskara la Balance, Othmar le Poids, Vespre l'Aiguille.
4. **La Comète** : Vhorr, symbiote cosmique, plus vieux que les Juges. Fusion. Puissance éternelle.
5. **Le Tribunal** : Tanhel, Premier Juge. Fin au choix : briser la Terre ou régner.
6. **Après** : monde libre, Failles infinies à difficulté croissante, collection.

## 4. Boucles
- 30 s : approcher, frapper / lancer un pouvoir, esquiver, absorber l'essence.
- 5 min : un lieu (village, avant-poste, Sceau, faille, souvenir) → essence → pouvoir amélioré.
- Partie : trame + domination de la région par région.

## 5. Systèmes
| Système | Exigence |
|---|---|
| Déplacement | marche, course, saut, vol libre, plané, esquive-téléport ; animations mélangées par vitesse |
| Mêlée | combo 4 coups, lourd chargé, arrêt sur image, secousse, recul |
| Pouvoirs | Regard blanc, Singularité, Éclats, Onde, Météore, Arrêt du temps, Vrilles de Vhorr, Fusion |
| Ensorcellement | parler, choisir ses mots, ensorceler ; fidèles qui suivent et se battent ; ordres |
| Progression | niveaux, essence, 3 rangs par pouvoir, 3 formes (Obsidienne, Cœur, Symbiote) |
| Ennemis | Sentinelle, Lancier, Veilleur volant, Colosse, soldats humains, 5 Juges à phases |
| Monde | 2 km × 2 km, 5 biomes, cité destructible, villages, cycle jour/nuit, météo |
| Carte | plein écran, repères, voyage rapide |
| Sauvegarde | automatique, versionnée, écriture atomique + secours |
| Options | qualité, sensibilité, volumes, vibrations, sous-titres |

## 6. Technique
- Rendu Mobile (Vulkan) avec repli OpenGL. Cible 60 i/s, échelle de résolution dynamique, repli 30.
- Squelette unique pour tous les humanoïdes → mêmes animations. PNJ sans physique (hauteur échantillonnée).
- Végétation en MultiMesh par tuile. Terrain : grille déplacée par le GPU, LOD.
- Voix françaises (Qwen3-TTS, Apache 2.0) ; bruitages et musique synthétisés.

## 7. Recette
Voir `docs/RECETTE.md`. Rien n'est déclaré testé sans l'avoir été.
