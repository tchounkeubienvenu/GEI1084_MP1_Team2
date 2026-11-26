# 2. Architecture du Lab 4

Dans cette section, nous décrivons le processeur tel qu'il était à la fin du Lab 4, avant les trois extensions.

## 2.1 Vue d'ensemble

Le processeur du Lab 4 est un processeur ARM monocycle : chaque instruction s'exécute en un seul cycle d'horloge. Il est fait de deux parties. D'un côté, le chemin de données transporte et calcule les valeurs ; de l'autre, l'unité de contrôle lit l'instruction et commande le chemin de données.

La figure 2.1 montre ce processeur. Nous avons dessiné ce schéma à partir de notre code VHDL, et nous l'avons vérifié bloc par bloc. Les noms des blocs et des signaux sont donc ceux du code. Le schéma est adapté des figures 7.13 (page 398) et 7.14 (page 399) du manuel de Harris et Harris.

[Figure 2.1 : `05_ARCHITECTURE/baseline_lab4/baseline_lab4_architecture.drawio.png`. Schéma de référence du processeur du Lab 4.]

## 2.2 Le chemin de données

Le chemin de données est décrit dans `datapath.vhd`. Il contient les blocs suivants.

- Le registre PC donne l'adresse de l'instruction. Un premier additionneur calcule PCPlus4, l'adresse de l'instruction suivante, et un second calcule PCPlus8.
- La mémoire d'instructions (`imem.vhd`) contient 32 mots et donne l'instruction placée à l'adresse du PC.
- Le banc de registres (`regfile.vhd`) lit deux registres à la fois, sur RD1 et RD2, et il écrit un registre au front montant de l'horloge quand RegWrite vaut 1. Le registre R15 n'est pas stocké : quand on le lit, on obtient PCPlus8, comme le veut l'architecture ARM.
- Le bloc Extend (`extend.vhd`) transforme l'immédiat de l'instruction en un mot de 32 bits. Il a trois modes : un immédiat de 8 bits, un immédiat de 12 bits, et un immédiat de 24 bits multiplié par 4 pour les branchements.
- L'ALU (`alu32_flags.vhd`) fait quatre opérations (l'addition, la soustraction, le ET et le OU) et calcule les quatre indicateurs N, Z, C et V.
- La mémoire de données (`dmem.vhd`) contient 64 mots.
- Il y a cinq multiplexeurs. Celui que commande ALUSrc choisit le deuxième opérande de l'ALU : le registre lu sur RD2 ou l'immédiat ExtImm. Celui que commande MemtoReg choisit le résultat : la sortie de l'ALU ou la donnée lue en mémoire. Celui que commande PCSrc choisit le prochain PC : PCPlus4 ou le résultat. Enfin, les deux derniers, commandés par RegSrc, choisissent les adresses de lecture du banc de registres.

## 2.3 L'unité de contrôle

L'unité de contrôle est faite de quatre blocs, reliés dans `top_lab4.vhd`.

- Le décodeur principal (`maindec.vhd`) lit le champ Op de l'instruction et deux bits du champ Funct. Il reconnaît trois familles : le traitement de données, la mémoire et le branchement. Il produit les signaux Branch, MemtoReg, MemW, ALUSrc, ImmSrc, RegW, RegSrc et ALUOp.
- Le décodeur ALU (`aludec.vhd`) lit le champ Funct d'une instruction de traitement de données et choisit l'opération de l'ALU (ALUControl). Il dit aussi quels indicateurs l'instruction peut modifier (FlagW).
- La PC logic (`pclogic.vhd`) demande un changement du PC quand l'instruction est un branchement, ou quand elle écrit dans R15.
- La logique conditionnelle (`condlogic.vhd`) garde les indicateurs N, Z, C et V dans deux registres de 2 bits. Le bloc `condcheck.vhd` compare ces indicateurs à la condition de l'instruction et calcule CondEx.

Si CondEx vaut 0, l'instruction ne doit rien changer. La logique conditionnelle bloque donc toutes les écritures :

```
FlagWrite = FlagW · CondEx
RegWrite  = RegW  · CondEx
MemWrite  = MemW  · CondEx
PCSrc     = PCS   · CondEx
```

L'exécution conditionnelle tient dans ces quatre équations. Les trois extensions du mini-projet les réutilisent d'ailleurs.

## 2.4 Les fichiers de la base

La base du Lab 4 contient 19 fichiers VHDL, dans `02_HDL/baseline_lab4/`.

| Rôle | Fichiers |
|---|---|
| Niveau supérieur | `top_lab4.vhd` |
| Unité de contrôle | `maindec.vhd`, `aludec.vhd`, `pclogic.vhd`, `condlogic.vhd`, `condcheck.vhd` |
| Chemin de données | `datapath.vhd`, `regfile.vhd`, `extend.vhd`, `alu32_flags.vhd`, `adder_n.vhd`, `flag_logic.vhd`, `adder.vhd` |
| Mémoires | `imem.vhd`, `dmem.vhd` |
| Blocs de base | `mux2.vhd`, `mux4.vhd`, `flopr.vhd`, `flopenr.vhd` |

## 2.5 La validation de la base

Avant toute modification, nous avons simulé la base dans Vivado 2022.2, avec le testbench `tb_top_lab4` et le programme du Lab 4. Ce programme contient 20 instructions : 17 instructions de traitement de données et 3 instructions de mémoire. Le résultat est de 20 instructions vérifiées sur 20, sans erreur. Cette version de départ porte l'étiquette Git `baseline-lab4`.

## 2.6 Trois constats avant les extensions

En lisant le code de la base, nous avons fait trois constats.

D'abord, le programme du Lab 4 ne contient aucun branchement. Il ne peut donc pas servir à vérifier le chemin de branchement, et nous avons écrit une nouvelle suite de régression, avec un branchement ordinaire (test R7, section 7.3).

Ensuite, le bloc Extend remplit l'immédiat de branchement avec des zéros, sans recopier le bit de signe. Un branchement vers l'arrière calcule donc une mauvaise adresse. Ce défaut est étudié dans le cas de diagnostic (section 7.6), et il est corrigé avec BL (section 5).

Enfin, le décodeur principal ne reçoit pas le bit 24 de l'instruction. Or c'est ce bit qui distingue B de BL : il a fallu l'ajouter pour BL (section 5).
