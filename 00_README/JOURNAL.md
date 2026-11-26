# Journal de bord GEI1084 : mini-projet 1, équipe 2

## À quoi sert ce journal

Ce journal retrace comment l'équipe a fait évoluer le processeur du Lab 4. Pour chaque séance, il dit qui a travaillé, ce qui a été fait, ce qui a été obtenu, et quels problèmes ont été rencontrés et résolus.

**Règle :** vous devez ajouter une ligne à la fin de votre travail pour indiquer les actions que vous avez réalisées. Veuillez ne pas modifier les lignes des autres.

## Quelques mots utiles

| Mot | Sens dans ce journal |
|---|---|
| Base du Lab 4 | Le processeur ARM monocycle réalisé et validé au Lab 4. C'est notre point de départ. |
| CMP, décalage, BL | Les trois extensions demandées : comparaison de deux valeurs (CMP), décalage d'un opérande vers la gauche ou vers la droite (LSL et LSR), et branchement avec sauvegarde de l'adresse de retour (BL). |
| Régression | Le fait de relancer les anciens tests après une modification, pour vérifier que rien n'a été cassé. |
| Commit, tag | Un commit est une version enregistrée dans Git. Un tag est un nom donné à une version importante. |

## Organisation de l'équipe

Ce tableau dit ce que fait chaque membre. Chacun a une partie technique (une extension du processeur, la vérification ou les schémas d'architecture) et un document de pratique de l'ingénierie (E1 à E6).

La dernière colonne indique **le travail que chaque membre relit**.

| Membre | Partie technique | Document | Relecture technique du travail de |
|---|---|---|---|
| Bienvenu | Instruction CMP ; intégration du dépôt ; régression finale | E1 et E2 ; assemblage du rapport, de la carte des preuves et de la présentation ; remise | Blandine (la vérification) |
| Paniol | Décalage LSL et LSR (tests S1 à S10, et test C5) | E5 | Owen (l'instruction BL) |
| Owen | Instruction BL et extension de signe (tests B1 à B8) | E3 | Paniol (le décalage) |
| Blandine | Vérification (tests R1 à R7, fichiers CSV, cas de diagnostic) | E6 | Bienvenu (l'instruction CMP) |
| Olivier | Schémas d'architecture des extensions et schéma intégré, vérifiés contre le code VHDL ; tableau d'impact des modules ; essai du README sur un poste neuf | E4 | Bienvenu (l'intégration et le README) |

Chaque membre écrit aussi sa propre proposition E7 et prépare ses diapositives.

## Les douze tâches du projet

Le travail est découpé en douze tâches. La colonne « Responsable » indique le membre qui doit mener la tâche à terme.

| Tâche | Contenu | Responsable |
|---|---|---|
| Tâche0 | Mise en place du dépôt et de la base du Lab 4 | Bienvenu |
| Tâche1 | Carte du Lab 4 et schéma de référence | Bienvenu |
| Tâche2 | Instruction CMP | Bienvenu |
| Tâche3 | Décalage LSL et LSR | Paniol |
| Tâche4 | Instruction BL et extension de signe | Owen |
| Tâche5 | Intégration finale, fichiers CSV des tests, schéma intégré, étiquette `v1.0.0` | Bienvenu pour l'intégration ; Blandine pour les fichiers CSV et le cas de diagnostic ; Olivier pour le schéma intégré et le tableau d'impact des modules |
| Tâche6 | Document E3 : réponse à un défaut de BL déjà publié | Owen |
| Tâche7 | Documents E4 (provenance et licence), E5 (risque FPGA) et E6 (économie) | E4 : Olivier ; E5 : Paniol ; E6 : Blandine |
| Tâche8 | Document E7 : recherche autonome | Chaque membre pour sa proposition (cinq propositions) ; Bienvenu pour le développement de l'idée retenue |
| Tâche9 | Documents E1 (README et reproductibilité) et E2 (contribution de l'équipe) | Bienvenu ; Olivier essaie le README sans aide |
| Tâche10 | Rapport final, carte des preuves, présentation | Bienvenu pour l'assemblage ; chaque membre pour sa section et ses diapositives |
| Tâche11 | Gel de la version finale et remise | Bienvenu |

## Entrées

Chaque ligne regroupe le travail fait sur une même tâche. La dernière colonne donne la version enregistrée dans Git, quand il y en a une.

| Date | Tâche | Auteur | Ce qui a été fait | Résultat | Problème rencontré et résolution | Commit ou étiquette |
|---|---|---|---|---|---|---|
| 2026-11-16 au 2026-11-20 | Organisation | Bienvenu | Lecture complète du guide et du gabarit de remise ; plan de travail en douze tâches ; répartition du travail entre les cinq membres ; calendrier de travail | Plan, répartition des rôles et calendrier établis. | | |
| 2026-11-18 | Tâche0 | Bienvenu | Création du dépôt Git avec l'arborescence du projet ; copie de la base du Lab 4 ; création du projet Vivado 2022.2 ; simulation de la base | 20 instructions vérifiées sur 20, aucune erreur | La première simulation a échoué, car les fichiers n'étaient pas en VHDL 2008. Résolution : passage de tous les fichiers en VHDL 2008 | `f408176`, étiquette `baseline-lab4` |
| 2026-11-18 au 2026-11-19 | Tâche1 | Bienvenu | Dessin du schéma de référence, vérifié bloc par bloc par rapport au code VHDL ; recherche des figures du manuel dont il s'inspire ; réalisation du schéma dans draw.io ; lecture du code de la base pour préparer les extensions | Schéma conforme au code, adapté de Harris et Harris, figure 7.13 (page 398) et figure 7.14 (page 399).<br>Trois constats sur la base : (1) le programme du Lab 4 ne contient aucun branchement ; (2) le bloc `extend` remplit l'offset de branchement avec des zéros au lieu de recopier son signe ; (3) le décodeur principal ne reçoit pas le bit 24, qui distingue B de BL | | étiquette `tache1-schema` |
| 2026-11-18 | Tâche2 | Bienvenu | Écriture d'un modèle de référence qui calcule à l'avance les résultats attendus (`03_TESTBENCH/tools/isa.py`) ; écriture du testbench `tb_mp1` et de la suite de tests CMP (23 cycles) ; lancement de cette suite sur la base, puis ajout de CMP : nouveau signal NoWrite dans le décodeur ALU, qui bloque l'écriture du registre dans la logique conditionnelle | Le modèle retrouve les 20 résultats du Lab 4.<br>Sur la base, la suite CMP échoue sur 21 cycles sur 23 : les tests détectent bien l'absence de CMP.<br>Après l'ajout de CMP : 23 cycles sur 23 (tests C1, C2, C3, C4, C6 et C7), et le programme du Lab 4 reste à 20 sur 20 | Le test C5 a besoin de la valeur 0x80000000, qu'on ne peut pas construire sans le décalage. Il est reporté à la Tâche3 | étiquette `tache2-cmp` |
| 2026-11-22 | Tâche2 | Bienvenu | Simulation de la suite CMP et du programme du Lab 4 dans Vivado 2022.2 ; captures du chronogramme pour les tests C1 à C7 | Suite CMP : 23 cycles sur 23 ; programme du Lab 4 : 20 instructions sur 20 | Aucun chronogramme ne s'affichait. Résolution : ajout manuel des signaux dans une configuration de chronogramme enregistrée | étiquette `tache2-cmp` |
| 2026-11-23 | Tâche5 | Blandine | Écriture de la suite de régression REG (tests R1 à R7) et de la suite DEBUG (branchement vers l'arrière) dans `gen_tests.py` ; testbenchs `tb_reg` et `tb_debug` ; dossier du cas de diagnostic (`04_RESULTS/DEBUG_CASE/`) avec `extend_corrige.vhd` ; remplissage de `ExpectedResults.csv` et `RegressionSummary.csv` (tests C et R ; S et B en attente) ; première version de la section 7 du rapport. Travail fait avec l'aide d'une IA (Claude), relu et vérifié | Attendus calculés avant simulation : REG 27 cycles, DEBUG 6 cycles. Les attendus de REG sont identiques aux 16 étapes possibles du processeur (vérifié par `gen_tests.py`). La suite CMP régénérée est identique octet par octet à celle de la Tâche2.<br>Prévu sur le processeur actuel : REG réussie ; DEBUG en échec sur 4 cycles (PC = 0x04000008 au lieu de 0x08), réussie avec `extend_corrige.vhd` | Le défaut d'extension de signe (constat 2 de la Tâche1) laisse tous les registres corrects : le repliement d'adresse de la mémoire d'instructions le masque. Seule la comparaison du PC le détecte. Simulation Vivado des suites REG et DEBUG à faire | |
| 2026-11-23 | Tâche5 | Blandine | Simulation des suites REG et DEBUG dans Vivado 2022.2 (projet de vérification) ; captures des chronogrammes ; retest de DEBUG avec `extend_corrige.vhd`, puis régression REG avec la correction ; retour à `extend.vhd` | REG : 27 cycles sur 27.<br>DEBUG avant correction : 4 cycles sur 6 en erreur (ExtImm = 0x03FFFFF0, PC = 0x04000008).<br>DEBUG après correction : 6 sur 6 ; REG avec la correction : 27 sur 27 | (1) Compilation impossible au départ : fichiers pas en VHDL 2008. Résolution : passage de tous les fichiers en VHDL 2008.<br>(2) Premier essai de DEBUG : 5 erreurs au lieu de 4. Le cycle 1 venait du test : pendant le reset, seul le PC est remis à 0 et l'instruction 0 écrit déjà R1, qu'elle relisait. Résolution : nouvelle première instruction et contrôle `verifier_reset` dans `gen_tests.py`.<br>(3) Après l'ajout de `extend_corrige.vhd`, `relaunch_sim` compilait encore l'ancien fichier. Résolution : `close_sim` puis `launch_simulation` | |
| 2026-11-24 | Tâche3 | Paniol | Ajout du décaleur `shifter.vhd` (LSL et LSR) entre RD2 et le multiplexeur ALUSrc dans `datapath.vhd` ; Conception et intégration du décaleur logique shifter.vhd (LSL et LSR) entre RD2 et le multiplexeur ALUSrc dans datapath.vhd ; écriture de la suite de tests SHIFT (32 cycles : S1 à S10 et C5) dans gen_tests.py. Exécution des simulations sous Vivado 2022.2 avant et après la modification matérielle, validation par régression CMP, compilation des résultats dans les lignes S1 à S10 et C5 des fichiers CSV, et rédaction de la section 4 du rapport, relus et vérifiés par simulation ; simulation dans Vivado 2022.2 avant et après la modification ; régression CMP ; remplissage des lignes S1 à S10 et C5 des fichiers CSV ; rédaction de la section 4 du rapport | Sur le processeur sans décaleur, la suite SHIFT échoue sur 27 cycles sur 32 (preuve en capture) : les tests détectent bien l'absence du décalage.<br>Après l'ajout du décaleur : 32 cycles sur 32 (preuve en capture) ; suite CMP toujours à 23 sur 23 ; suite REG (Blandine) : 27 sur 27 | (1) Le testbench ne trouvait pas `SHIFT_instr.txt`. Résolution : copie des fichiers `.txt` à côté du fichier `.xpr` du projet Vivado.<br>(2) Windows ouvrait les fichiers `.vhd` comme des disques virtuels. Résolution : ouverture des fichiers dans VS Code.<br>(3) Conflit Git avec `main` (Tâche5 de Blandine) dans `gen_tests.py`, les deux CSV et ce journal. Résolution : fusion qui garde les suites REG et DEBUG et la suite SHIFT ; suites CMP et SHIFT régénérées identiques | `539278c` ; fusion de main : `7dcf47c` et `ebed574` |
| 2026-11-25 | Tâche4 | Owen | Ajout de BL : signal Link dans maindec, 2 mux devant le banc de registres pour écrire PC+4 dans R14 ; extension de signe de Imm24 reprise de la correction de Blandine ; fusion de feat/shift ; suite BL B1 à B8 dans gen_tests.py et tb_bl ; lignes B1 à B8 dans les CSV ; section 5 du rapport ; E3 et E7 | Vivado 2017.4 : BL 25 sur 25, SHIFT 32 sur 32, CMP 23 sur 23, REG 27 sur 27, DEBUG 6 sur 6. Sur la copie défectueuse de E3, B6 échoue au cycle 22 alors que le PC reste juste | Conflit dans datapath.vhd à la fusion de feat/shift : les signaux des deux côtés ont été gardés.<br>tb_top_lab4 ne se compile pas sous Vivado 2017.4 à cause de to_string. Résolution : programme du Lab 4 simulé sous Vivado 2022.2 sur la version intégrée (20 sur 20) |  db2f10f ; 4ec2c6e ; 94456f2 ; 5c86fe1 ; 4da85cc |