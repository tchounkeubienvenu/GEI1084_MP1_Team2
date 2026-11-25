# Project scope

## Lab-4 baseline

Notre point de départ est notre processeur ARM monocycle du lab 4, conservé sans modification dons `02_HDL/baseline_lab4/` (19 fichiers VHDL, étiquette Git `baseline-lab4`).

Cette base exécute déjà bien les opérations ADD, SUB, AND et ORR (avec opérande registre ou immédiat de 8 bits, avec ou sans S), LDR, STR et B. Son programme de test contient 20 instructions (`03_TESTBENCH/instructions/baseline_lab4/`, testbench `tb_top_lab4`).

## Mandatory extensions
- CMP : c'est en fait soustraction qui mett à jour les indicateurs N, Z, C et V, sans écrire de registre. Les fichiers modifiés sont : `aludec.vhd`, `condlogic.vhd`, `top_lab4.vhd`. Étiquette `tache2-cmp`.
- Immediate Shifted Register: LSL/LSR : deuxième opérande registre décalé, pour ADD, SUB, AND et ORR, d'une quantité de 0 à 31. Ici, nous avons créer un nouveau fichier : `shifter.vhd` et modifier le fichier : `datapath.vhd` (l'Étiquette de la branche relative est `tache3-shift`).
- BL : Le branchement qui écrit PC + 4 dans R14, sans effet quand la condition est fausse. L'extension de signe du déplacement de 24 bits est ajoutée pour les branchements vers l'arrière. Fichiers modifiés : `maindec.vhd`, `datapath.vhd`, `extend.vhd`, `top_lab4.vhd`. Étiquette `tache4-bl`.

La version intégrée, avec les trois extensions, porte l'étiquette `v1.0.0`. Elle se trouve dans `02_HDL/final_design/` (20 fichiers VHDL).

## Explicit exclusions

Les éléments suivants sont hors de la portée du projet d'après le guide étudiant, et ne sont pas réalisés :

- les décalages ASR, ROR et RRX ;
- le décalage dont la quantité vient d'un registre ;
- la retenue issue du décaleur ;
- BX et BLX ;
- Thumb et le passage d'un jeu d'instructions à l'autre ;
- les exceptions ;
- le pipeline ;
- le retour automatique par le registre de lien ;
- le jeu d'instructions ARM complet.

## Optional extensions actually implemented

Aucune : Le dossier `02_HDL/optional_extensions/` est vide.
