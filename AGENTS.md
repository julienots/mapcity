# UMNA : dossier de passation

À lire en premier par l'IA (ou la personne) qui termine le projet. Le jeu est écrit et jouable de bout en bout par morceaux. Il reste à contrôler, exporter et livrer. **Ne pas repartir de zéro, ne pas réécrire ce qui marche.**

## Message à donner à l'IA
> Tu reprends le jeu Android UMNA (Godot 4.6.3). Lis `AGENTS.md`, puis `docs/CAHIER_DES_CHARGES.md` et `docs/RECETTE.md`. Fais les tâches 1 à 7 de `AGENTS.md` dans l'ordre. Après chaque tâche, coche-la dans ce fichier, commite et pousse. Regarde vraiment les captures. Corrige ce que tu trouves, puis refais le test concerné. Termine par un APK signé et dis honnêtement ce qui a été testé et ce qui ne l'a pas été.

## Le jeu en bref
Action 3D en monde ouvert, hors ligne, écran paysage. On joue l'Umna, être cosmique changé en obsidienne depuis 150 milliards d'années.
Prologue filmé → 1 La Pensée → 2 La Prison → 3 La Terre → 4 Le Tribunal (deux fins) → générique → monde libre.

## Règles du propriétaire
- Tout en français, ton direct. Pas de formules creuses, pas d'emoji dans le jeu.
- Qualité avant tout : rien d'inachevé, de bâclé ou « trop cubique ». Comparer aux bons jeux du genre.
- **Jamais d'argent** : aucun achat, abonnement ou service payant.
- Intro « Super Essence Studio » obligatoire. Le logo actuel est provisoire (voir tâche 7).
- Le dépôt est public : aucune clé, aucun mot de passe, aucune donnée personnelle dans les commits.

## Refonte 1.1.0 (27 décembre 2026)
Demande du propriétaire : personnage plus proche, plus stylé, plus réaliste, vrais mouvements. Ce qui a changé :
- **Héros** (`tools/blender/umna.py`) : plaques taillées, masque, couronne, cape à os. La texture `R` contient un champ de distance des fêlures, c'est `umna.gdshader` qui trace le trait.
- **Mouvements captés** (`tools/blender/bvh.py`, `mocap.py`) : clips `Mo_*`, vitesse calée sur la foulée réelle. Après un nouveau `mocap.glb` : `godot --headless -s outils/construire.gd -- anims`.
- **Cape** : `SpringBoneSimulator3D` dans `perso.gd`, vent dans `joueur.gd`, bord de braise dans `cape.gdshader`.
- **Caméra** : 3,5 m, champ 60°, recule un peu en combat et en vol rapide (`camera.gd`).
- **Image finale** : `cinema.gd` et `cinema.gdshader` (rais, étalonnage, netteté, vignette), réglés par lieu.
- **Contrôle** : `outils/studio.gd` fait le portrait du héros dans le moteur ; `essai` connaît `repere` et `ennemi:<mètres>`.

## Passage au noir 1.2.0 (27 décembre 2026)
Demande du propriétaire : « Plus dark ».
- **Terre sous l'éclipse** (`ciel_terre.gdshader`, `terre.gd` fonction `heure`) : disque noir et couronne, ciel de cendre, étoiles en plein jour, végétation et tuiles sous la suie, cendres qui tombent, fenêtres et lampes toujours allumées.
- Brume (`fog_light_color`) : la couleur est en sRGB, celle du ciel en linéaire. Les garder accordées, sinon une bande apparaît à l'horizon.
- **Lisibilité** : liseré or sur le camp des Juges (paramètre `juges` de `perso.gdshader`), liseré froid sur le héros. Ne pas assombrir la nuit sans regarder un camp de soldats à `heure` 0.95.
- Réglage « Luminosité » (`clarte`, 0.5 = image voulue), appliqué dans `cinema.gdshader`.

## Tâches restantes
Fait le 24 décembre 2026 : tâches 1, 3, 4 et 6. APK 1.0.0 signé et remis au propriétaire (277 Mo). Bot sans erreur de script : Prison 0 mort, Tribunal 4 morts, Terre 4 à 8 morts selon l'étape de départ, objectifs qui avancent mais pas de fin atteinte dans le temps donné. La fin normale du film (sans « Passer ») reste à voir.

- [x] **1. Météore et Fusion.** Le shader de la boule de feu a été refait et n'a pas été vu à l'écran, la Fusion non plus.
  ```
  tools/banc/essai set:etape=2 set:niv=14 set:coeur=true set:symbiote=true 'set:pouvoirs={"regard":2,"singularite":1,"eclats":1,"onde":2,"meteore":1,"temps":1,"vrilles":1,"legion":1}' 'set:emplacements=["regard","eclats","onde","meteore"]' set:heure=0.40 niv:monde w:1.5 immortel tp:602,-999,-218 w:2.5 a:verrou w:.4 a:p3 w:.8 s:n1 w:.3 s:n2 w:.3 s:n3 w:1.5 'x:N.joueur.set("fusion_j",100.0)' w:.2 a:fusion w:.75 s:n4 w:1.2 s:n5
  tools/banc/planche n1 n2 n3 n4 n5
  ```
  Attendu : une boule de feu orange lisible, sans carré ni blanc brûlé ; un héros plus grand, couvert de symbiote noir, yeux blancs visibles.
- [ ] **2. Tuto du symbiote.** Le texte passait sur le titre du pouvoir « Vrilles de Vhorr » ; la mise en page a été corrigée dans `hud.gd`, pas revue. Vérifier à la fin de la scène de la comète, avec `set:etape=4 set:niv=9 set:coeur=true 'set:juges=["iskara","vespre"]'`, `niv:monde`, `tp:-60,-999,683` `a:interagir` (à moins de quelques mètres du cratère), puis `skip`.
- [x] **3. Prologue dans le jeu.** Fichier monté (58,6 s, Theora 1120×468), jamais lu dans la vraie scène. Tester avec `tools/banc/tactile go w:3 pret w:.6 t:600,400 w:2 zone:nouvelle …` : image, son, sous-titres. Premier toucher : « Passer » apparaît. Second toucher en haut à droite : le film s'arrête et la Pensée démarre. Vérifier aussi la fin normale du film.
- [x] **4. Bot sur tous les chapitres.** Le HUD, des caméras et des shaders ont changé depuis son dernier passage complet. Seule la Pensée a été relancée depuis.
  - `tools/banc/botte set:coeur=false niv:prison bot:400`
  - `tools/banc/botte set:niv=16 set:coeur=true set:symbiote=true niv:tribunal bot:500`
  - `tools/banc/botte set:etape=E set:niv=N set:coeur=true niv:monde bot:420` avec (E, N) = (0, 5), (4, 9), (7, 13), (10, 17)
  - Attendu : `TERMINE`, ou des objectifs qui avancent, sans `SCRIPT ERROR`. Sur la Terre, 420 s ne suffisent pas à tout finir.
- [ ] **5. Enchaînement réel.** Avec `tactile` : nouvelle partie, passage d'un chapitre au suivant, Tribunal → générique → monde libre, puis Continuer après relance.
- [x] **6. APK.** Voir « Exporter ». Contrôler la signature (`apksigner verify --print-certs`), `aapt dump badging` et le poids. L'essai précédent faisait 313 Mo ; des fichiers inutiles ont été retirés depuis. GitHub refuse les fichiers de plus de 100 Mo dans le dépôt : livrer l'APK directement ou dans une *Release*.
- [ ] **7. Demander au propriétaire** les fichiers officiels du logo et les poser ici : `game/assets/studio/super-essence-mot.png` et `super-essence-point.png` (720×152, fond transparent). L'intro les prend toute seule. Lui demander aussi d'essayer l'APK sur son téléphone avec la liste de fin de `docs/RECETTE.md` : personne n'a encore testé sur un vrai appareil.

## Installer
- Godot **4.6.3 stable** (commande `godot` dans le PATH) et ses modèles d'export Android, SDK Android avec build-tools 35, Java 17 ou plus.
- Sans carte graphique : `apt install xvfb mesa-vulkan-drivers`. Avec une carte et un écran : `export UMNA_GPU=1`.
- Python 3 avec Pillow pour `planche`.
- Premier lancement, obligatoire (les ressources importées ne sont pas dans le dépôt) : `cd game && godot --headless --import`, puis `godot --headless -s outils/verif.gd`, qui doit afficher `VERIF ko=0`.

## Tester (`tools/banc/`)
| Commande | Rôle |
|---|---|
| `essai …` | ouvre un chapitre, prend des captures dans `/tmp/umna_vues` (ou `UMNA_VUES`) |
| `botte …` | pareil sans image et en accéléré, pour le bot |
| `tactile …` | vraie scène principale avec touchers simulés |
| `planche a b c` | réunit les captures dans `pl.png` |
| `v.py` | import et compilation ; il peut réécrire `var x:=` en `var x=` si le type n'est pas déduit |

Commandes d'`essai` : `set:clé=json`, `niv:pensee|prison|monde|tribunal`, `w:secondes`, `s:nom` (capture), `tp:x,-999,z` (posé au sol), `a:action` (`attaque`, `saut`, `esquive`, `p0` à `p3`, `fusion`, `verrou`, `interagir`), `cam:lacet,tangage`, `immortel`, `tue`, `skip`, `parler`, `bot:secondes`, `x:expression`, `taille:1600x720`.
- **Mettre `niv:` après les `set:`** et écrire du JSON valide : `0.42`, pas `.42`.
- `TMO=600` allonge la durée maximale, `LG=200` le nombre de lignes affichées. Les lignes ne sortent qu'à la fin.
- `XDG_DATA_HOME=/tmp/xx` isole la sauvegarde. Pas plus de deux rendus logiciels à la fois sur 4 cœurs.

## 1.3.0 « Réalisme »
- **`shaders/profondeur.gdshader`** (posé par `cinema.gd`) : ombres de contact et brume au ras du sol, à partir de la profondeur de l'image. Actif en Belle et Ultra. `cinema.brume(couleur, force, hauteur)` règle la nappe par lieu, `cinema.coupe` la désactive.
- **Ne jamais remettre le MSAA** : avec lui, le moteur mobile rend une profondeur vide, donc plus d'ombres de contact et de la brume devant le héros. L'anticrénelage est le SMAA (`jeu.gd`).
- Arbres : `tools/blender/arbres.py` (vraies ramifications, carte `veg/rameau.png`). Écorce Poly Haven `bark_brown_02` (CC0).
- Fenêtres des maisons : `terre.gd` `_fenetres()` refait les UV de chaque carreau, `vitre.gdshader` dessine une pièce derrière.
- Umna : `perso.gd` `_repos()` garde la position de repos dans `CUSTOM0`, pour que le grain de la pierre suive le corps.
- Sol : flaques, terre mouillée, marquages usés dans `terrain.gdshader`. Foyers `_foyer()`, tentes `_tente()` (`monde.gd`, `toile.gdshader`).
- Coût mesuré de la passe de profondeur en rendu logiciel : environ 8 % du temps d'image. Jamais mesuré sur un vrai téléphone.

## 1.4.0 « Tout détailler »
- Personnages refaits : `tools/blender/humains.py` (habitants, Maëlle, soldat équipé) et `cast.py` (Juges, Sentinelle, Colosse). Après `cast.py`, lancer `tools/blender/combler.py <nom>` (texels jamais cuits). `perso.gdshader` lit une classe de matière par sommet (peau, étoffe, métal, pierre, ivoire...). Les habitants tiennent debout grâce à `_greffe()` dans `perso.gd` (jambes captées + buste animé).
- Pré : `brins.gdshader` + `terre.gd` (`_brins`, `_suivre_pre`). Brins modélisés, deux couronnes de carreaux rangés autour de la caméra ; `_pousse` écarte les carreaux sans herbe et doit garder les mêmes seuils que le shader. Au-delà, les cartes de `herbe.gdshader`. Densités dans le tableau de `_brins`, par qualité.
- `patine.gdshader`, posé par `Decor.patiner()` : fissures, coulures, cendre, flaques (villages, Prison, Tribunal).
- `details.gd` : mobilier et gravats des villages, de la cité, des forêts et des camps. `litiere.gdshader` : cailloux, brindilles, feuilles.
- Mesure en plein pré (triangles par image) : Légère 0,55 M, Belle 0,98 M, Ultra au-delà de 1,5 M. `essai cache:brins` (ou detail, litiere, gens, maisons, arbres) donne le coût d'une famille. `outils/mobilier_vue.gd` fait la planche des objets.
- Après tout nouveau modèle dans `assets/decor` : `tools/banc/textures.py` puis réimport. Sinon Godot garde ses textures non compressées en mémoire vidéo.
- Jamais mesuré sur un vrai téléphone.

## 1.4.1 « Vivant »
Retour du propriétaire : « le personnage est droit comme un piquet, immobile et en avançant ». Mesuré : les captures ne bougeaient le dos que de 1 à 2°.
- `scripts/vie.gd` (`Vie`, un `SkeletonModifier3D`) passe **après** l'AnimationTree et **avant** la cape. Repère du squelette : +Z devant, +X à sa gauche, +Y en haut. Au repos : garde de prédateur, jambes placées par cinématique inverse, poids qui passe d'une jambe à l'autre, souffle, tics. En marche : épaules contre bassin, bras, plongée du buste en course. En vol : `_voler` (tout flotte, traîne, ondule). `leger=true` pour habitants et soldats.
- `joueur.gd` lui donne `sol`, `vol`, `allure`, `loco`, `avance`, `pousse`, `elan`, `regard`. Pendant un coup, `sol` et `vol` passent à 0. En scène (`arbre.active=false`), c'est `Perso.jouer()` qui règle tout : posture seulement sur `Mo_Repos` et `Vol_Stat`.
- Cadence des pas et longueur de foulée vont ensemble (`fo` dans joueur.gd, `all` dans vie.gd) : toucher l'une sans l'autre fait patiner les pieds. Vérifier avec `outils/mesure_pas.gd`.
- Contrôle : `outils/film_marche.gd -- cote|face [vol]` (planches de poses), `outils/mesure_pas.gd` (glisse des pieds), `outils/cout_vie.gd` (µs par image).
- Caméra : la visée verrouillée tirait la vue contre le doigt. Le doigt commande toujours (`doigt` dans camera.gd). `tactile_vue.gd` exige maintenant 50° sur 59°.

## 1.4.2 : Korvane adouci
Demande du propriétaire : premier boss moins fort. Dégâts 15 → 10, vie 1500 → 1200, déplacement plus lent, pauses plus longues (`calme`), charge annoncée 0,9 s au lieu de 0,62 (`elan`), deuxième phase sans la croix de piliers. Les autres Juges n'ont pas changé.
Mesure : `outils/duel.gd -- <niveau> <graine>` (joueur moyen, un coup esquivé sur trois). Avant : une mort dans 3 essais sur 4. Après : aucune sur 8, 36 à 78 dégâts reçus sur 144.

## Exporter
**L'APK (1.4.2, code 10) a été remis au propriétaire : toute mise à jour doit utiliser la même clé**, qu'il a reçue à part. La lui demander. N'en créer une neuve que si elle est perdue (il faudra alors désinstaller le jeu, sauvegarde comprise).
```
mkdir -p ~/cles && (umask 077; openssl rand -hex 16 | tr -d '\n' > ~/cles/mdp)
keytool -genkeypair -keystore ~/cles/umna.keystore -alias umna -keyalg RSA -keysize 2048 -validity 10000 -storepass "$(cat ~/cles/mdp)" -keypass "$(cat ~/cles/mdp)" -dname "CN=Super Essence Studio"
UMNA_CLE=~/cles/umna.keystore UMNA_MDP=~/cles/mdp tools/exporter.sh sortie/UMNA.apk
```
Les chemins du SDK et de Java se règlent dans les paramètres de l'éditeur Godot (`export/android/android_sdk_path`, `export/android/java_sdk_path`).

## Où est quoi (`game/scripts/`)
- `main.gd` : lancement, chapitres, film. `jeu.gd` : état, sauvegarde, pouvoirs. `niveau.gd` : base des chapitres.
- `pensee.gd`, `prison.gd`, `monde.gd` (quêtes) + `terre.gd` (décor), `tribunal.gd`.
- `joueur.gd`, `perso.gd`, `etre.gd` (ennemis et habitants), `juge.gd` (boss), `camera.gd`, `cine.gd`, `hud.gd`, `menus.gd`, `fx.gd`, `son.gd`.

## Pièges déjà payés
- **Charger les ressources une par une** (`main.gd`, `_charger`). Des chargements parallèles bloquent tout le moteur.
- Dans `_draw`, ne jamais faire `load()` d'une texture à chaque image : elle s'affiche en blanc. Utiliser `preload` ou un cache.
- **`if A: …; if B: …` sur une ligne, suivi d'un `elif`/`else` : le `elif` s'accroche au `if B`.** Ce piège a cassé la caméra tactile. `tools/banc/piege.py` (depuis `game/`) le détecte ; seul `joueur.gd:19` est voulu.
- Tactile : `outils/tactile_vue.gd` (attendu 70/70) et `outils/tactile_vol.gd`, à lancer avec `godot --headless --fixed-fps 60 -s`.
- GDScript : pas de ligne qui commence par `;`, pas de `else` après un `if` imbriqué écrit sur une seule ligne.
- Une position d'os lue dans `_process` date de l'image d'avant : la lire après l'animation (`process_priority` haut, voir `trainee.gd`).
- `VERTEX` est déjà animé dans les shaders : pour viser une zone du corps, passer par les UV (exemple : les yeux dans `umna.gdshader`).
- Une vue de l'`essai` montre la version du code au moment du lancement : relancer après chaque correction.

## Ce qui ne peut pas être refait depuis le dépôt
Les scripts Blender, voix, textures et montage de `tools/` lisent des sources brutes (`/opt/src/…`) restées sur la machine d'origine. Leurs résultats sont tous dans `game/assets/`. Il n'y a pas besoin de les relancer. Dans le prologue, les plans `prison` et `proces` ont une image sur deux calculée et l'autre interpolée ; le rendu contrôlé est bon.
