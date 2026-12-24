# Recette

Machine de test : Linux sans carte graphique (rendu Vulkan logiciel) et bot automatique. **Aucun téléphone physique n'a été utilisé.**

## Outils
- `game/outils/essai.gd` : banc d'essai scénarisé (captures, téléportation, bot de combat).
- `game/outils/tactile.gd` : lance la vraie scène principale et simule des touchers.
- `game/outils/verif.gd` : compile tous les scripts et tous les shaders.

## Parcours joués par le bot
| Chapitre | Résultat |
|---|---|
| 1. La Pensée | terminé en 77 s, sans mort |
| 2. La Prison, Korvane compris | 30 parties sur 30 terminées |
| 3. La Terre, départ aux étapes 0, 4, 7 et 10 | juges, comète, armée, siège et Failles atteints |
| 4. Le Tribunal | terminé, 1 à 4 morts pour un bot qui n'esquive presque pas |
| Enchaînement 1 → 2 → 3 et 4 → générique → monde libre | validé dans la scène principale |

## Défauts trouvés puis corrigés pendant la recette
- Gel complet au chargement de la Terre après un autre chapitre : trop de chargements parallèles bloquaient les fils du moteur. Chargement passé à la file.
- Tanhel trop dur : points de vie réduits, reprise au début de la phase atteinte, dégâts adoucis après chaque défaite.
- Juge que rien n'atteint pendant 30 s : il revient au centre de son arène.
- Fenêtres de la Cité en aplats, nuit trop noire, herbe devant la caméra, motif répété au sol, fêlures du ciel roses en plein jour.
- Menus : jeu visible derrière, texte superposé au bouton d'amélioration, tuto sous le titre de chapitre.

## Sauvegarde
Fichier coupé, illisible ou vide : la copie de secours reprend. Les deux perdus : nouvelle partie propre, sans plantage.

## À vérifier sur un vrai téléphone
1. Fluidité dans la Cité et pendant le siège (Réglages : qualité basse, moyenne, haute ; 30 ou 60 images par seconde).
2. Chauffe après 20 minutes.
3. Appel entrant, verrouillage, retour dans le jeu.
4. Confort des pouces et sensibilité de la caméra.
5. Encoche et barre de gestes.
