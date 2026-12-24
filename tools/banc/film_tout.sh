#!/bin/bash
# deux passes : une image sur deux partout, puis les manquantes (rien n'est recalculé)
for PAS in 2 1; do export PAS; for p in vide iskara othmar vespre tanhel coeur pensee prison proces; do nice -n 19 blender -b -t 3 -P /home/user/umna/tools/blender/film.py -- $p > /opt/src/film/$p.log 2>&1; echo "passe $PAS $p $(ls /opt/src/film/$p | wc -l) $(date +%H:%M)"; done; done
