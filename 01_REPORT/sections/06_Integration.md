# 6. Processeur intégré

Les sections 3, 4 et 5 ont présenté les extensions une par une. Celle-ci décrit le processeur une fois les trois extensions en place.

## 6.1 Ce que réunit le processeur final

Le processeur final réunit, dans une seule implémentation, les fonctions du Lab 4, l'instruction CMP, les décalages LSL et LSR, et l'instruction BL. Son code est dans `02_HDL/final_design/` (20 fichiers VHDL). Il porte l'étiquette Git `v1.0.0`.

Ce processeur reste pourtant celui du Lab 4. En effet, sur les 19 fichiers de la base, 13 n'ont pas changé, 6 ont été modifiés, et un seul fichier est nouveau : le décaleur. Les ports du niveau supérieur `top_lab4` sont aussi les mêmes qu'au Lab 4. Le testbench du Lab 4 fonctionne donc sans aucune modification sur le processeur final.

## 6.2 Tableau d'impact sur les modules

Le tableau suivant dit, pour chaque module, ce que le mini-projet a changé et pour quelle extension. Il suit la forme demandée par le guide (section 7.5.1), adaptée à notre code.

| Module | Rôle au Lab 4 | Action | CMP | Décalage | BL |
|---|---|---|---|---|---|
| ALU (`alu32_flags.vhd`) | Calcule le résultat et les indicateurs | Inchangé | Réutilise la soustraction | | Réutilise l'addition pour la cible |
| Décodeur ALU (`aludec.vhd`) | Choisit l'opération de l'ALU et les indicateurs à sauver | Modifié | Reconnaît CMP ; nouvelle sortie NoWrite | | |
| Décodeur principal (`maindec.vhd`) | Produit les signaux de contrôle selon le type d'instruction | Modifié | | | Nouvelle entrée L (bit 24) ; nouvelle sortie Link ; RegW = 1 pour BL |
| Chemin de données (`datapath.vhd`) | Relie le PC, le banc de registres, l'ALU et les mémoires | Modifié | | Décaleur placé entre RD2 et le multiplexeur ALUSrc | Deux multiplexeurs devant le banc de registres |
| Interface du banc de registres | Destination Rd et donnée Result | Modifiée | | | Destination : Rd ou R14. Donnée : Result ou PCPlus4 |
| Banc de registres (`regfile.vhd`) | Lit deux registres et en écrit un | Inchangé | | | |
| Décaleur (`shifter.vhd`) | Absent | Nouveau | | Décale Rm par LSL ou LSR, de 0 à 31 | |
| Extend (`extend.vhd`) | Étend l'immédiat à 32 bits | Modifié | | | Extension de signe de l'immédiat de 24 bits |
| Logique conditionnelle (`condlogic.vhd`) | Garde les indicateurs et bloque les écritures si la condition est fausse | Modifiée | RegWrite = RegW · CondEx · ¬NoWrite | | Réutilisée sans changement : elle bloque aussi l'écriture de R14 |
| PC logic (`pclogic.vhd`) | Demande un changement du PC | Inchangée | | | |
| Niveau supérieur (`top_lab4.vhd`) | Relie tous les blocs | Modifié | Relie NoWrite | | Relie le bit 24 et Link |

Les autres fichiers n'ont pas changé : `condcheck.vhd`, `imem.vhd`, `dmem.vhd`, `adder.vhd`, `adder_n.vhd`, `flag_logic.vhd`, `mux2.vhd`, `mux4.vhd`, `flopr.vhd` et `flopenr.vhd`.

## 6.3 Les nouveaux signaux

| Signal | D'où il vient | Où il va | À quoi il sert |
|---|---|---|---|
| NoWrite | Décodeur ALU | Logique conditionnelle | Vaut 1 pour CMP : le résultat n'est pas écrit |
| ShiftedRD2 | Décaleur | Entrée 0 du multiplexeur ALUSrc | Opérande registre après le décalage |
| L | Bit 24 de l'instruction | Décodeur principal | Distingue BL (1) de B (0) |
| Link | Décodeur principal | Chemin de données | Vaut 1 pour BL : choisit R14 et PCPlus4 |
| Regdestination | Multiplexeur commandé par Link | Adresse d'écriture du banc de registres | Rd, ou R14 pour BL |
| Donneeaecrire | Multiplexeur commandé par Link | Donnée d'écriture du banc de registres | Result, ou PCPlus4 pour BL |

Le décalage n'a demandé aucun nouveau signal de contrôle. En effet, le décaleur est commandé directement par les bits de l'instruction : le type de décalage (bits 6 et 5), la quantité (bits 11 à 7) et le bit 4.

## 6.4 Pourquoi les trois extensions ne se gênent pas

Chaque extension touche une partie différente du processeur. D'abord, CMP agit sur le décodage et sur l'écriture du résultat. Ensuite, le décalage agit sur le deuxième opérande, avant le multiplexeur ALUSrc ; l'immédiat et la donnée de STR ne passent pas par le décaleur. Enfin, BL agit autour du banc de registres, où il change la destination et la donnée à écrire.

Cependant, les trois extensions se rejoignent en un seul point, le signal RegWrite. Ce signal vaut RegW · CondEx · ¬NoWrite. Pour un BL, NoWrite reste à 0, et l'écriture de R14 dépend donc seulement de la condition. Pour un CMP, au contraire, NoWrite vaut 1, et rien n'est écrit. L'exécution conditionnelle du Lab 4 protège ainsi toutes les écritures, anciennes et nouvelles.

Nos tests exercent aussi les extensions ensemble. Par exemple, le test C5 construit la valeur 0x80000000 avec un décalage, puis la compare avec CMP. De même, les tests B5 et B6 préparent les indicateurs avec CMP, puis exécutent un BL conditionnel.

## 6.5 L'ordre de l'intégration

Nous avons intégré les extensions une par une dans la branche principale. Chaque étape porte une étiquette Git.

| Étape | Contenu | Étiquette |
|---|---|---|
| 1 | Base du Lab 4 | `baseline-lab4` |
| 2 | CMP | `tache2-cmp` |
| 3 | Suites de régression et cas de diagnostic | `tache5-verif` |
| 4 | Décalage | `tache3-shift` |
| 5 | BL et extension de signe | `tache4-bl` |
| 6 | Régression de la version intégrée | `v1.0.0` |

L'intégration du décalage a produit un conflit Git dans quatre fichiers partagés : le générateur de tests, les deux fichiers CSV et le journal de bord. En effet, la branche du décalage était partie d'une version de la branche principale qui ne contenait pas encore les suites de régression. Le conflit a été résolu en gardant les deux contributions, puis les suites SHIFT, CMP et REG ont été relancées. Ce problème est décrit dans le document E2.

Pour BL, Owen a d'abord réuni son travail avec la branche du décalage. Un conflit est apparu dans les déclarations de signaux de `datapath.vhd`, et les signaux des deux côtés ont été gardés (section 5.9). La fusion de BL dans la branche principale s'est ensuite faite sans conflit.

## 6.6 La régression de la version intégrée

Après la dernière fusion, nous avons relancé les six suites sur le processeur final, dans Vivado 2022.2.

| Suite | Testbench | Tests | Résultat | Journal |
|---|---|---|---|---|
| CMP | `tb_cmp` | C1 à C4, C6, C7 | 23 cycles sur 23 | `vivado_CMP_integration.log` |
| SHIFT | `tb_shift` | S1 à S10, C5 | 32 cycles sur 32 | `vivado_SHIFT_integration.log` |
| BL | `tb_bl` | B1 à B8 | 25 cycles sur 25 | `vivado_BL_integration.log` |
| REG | `tb_reg` | R1 à R7 | 27 cycles sur 27 | `vivado_REG_integration.log` |
| DEBUG | `tb_debug` | Cas de diagnostic | 6 cycles sur 6 | `vivado_DEBUG_integration.log` |
| Programme du Lab 4 | `tb_top_lab4` | 20 instructions | 20 sur 20 | `vivado_LAB4_integration.log` |

Les journaux sont dans `04_RESULTS/REGRESSION/`. Le fichier `BILAN_integration.txt` du même dossier résume les six résultats. Enfin, les 32 tests demandés par le guide (C1 à C7, S1 à S10, B1 à B8 et R1 à R7) ont le statut PASS dans `03_TESTBENCH/expected_results/ExpectedResults.csv`.
