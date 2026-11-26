# 7. Vérification, régression et diagnostic

## 7.1 Méthode : prédire avant de simuler

Un test n'est utile que si son résultat attendu est connu avant la simulation (guide, §8.1). Nous avons donc appliqué la même méthode à toutes les suites :

1. Écrire un petit programme qui exerce un comportement précis, avec des valeurs choisies pour qu'une erreur plausible donne un résultat différent.
2. Calculer les résultats attendus, cycle par cycle, avec le modèle de référence `03_TESTBENCH/tools/isa.py`. Ce modèle suit la sémantique ARM du cours. Il reproduit exactement les 20 résultats du programme du Lab 4, ce qui confirme qu'il décrit bien notre processeur.
3. Simuler avec le testbench `tb_mp1`, qui compare à chaque cycle sept signaux : PC, ALUResult, WriteData, Flags, RegWrite, MemWrite et PCSrc. Un cycle n'est conforme que si les sept signaux le sont.

Le générateur `03_TESTBENCH/tools/gen_tests.py` produit, pour chaque suite, trois fichiers : le programme binaire (`<SUITE>_instr.txt`), les attendus (`<SUITE>_attendu.txt`) et un listing lisible (`<SUITE>_listing.txt`). Chaque ligne d'attendus porte l'identifiant du test (C1, R4, etc.), qui apparaît aussi dans la console et dans le chronogramme (signal `TestID`). La traçabilité est donc la même partout : testbench, listings, `ExpectedResults.csv`, `RegressionSummary.csv`, figures et carte des preuves.

## 7.2 Pourquoi la régression R1 à R7 reste valable à toutes les étapes

La suite REG n'utilise que des instructions du Lab 4 : opérandes registre non décalés, immédiats, LDR, STR, conditions et branchement vers l'avant. Ses résultats attendus ne dépendent donc ni de CMP, ni du décalage, ni de BL, ni de l'extension de signe. `gen_tests.py` le vérifie automatiquement : il recalcule la suite pour les 16 combinaisons d'étapes du processeur et s'arrête si un seul attendu diffère. La même suite sert ainsi de régression après chaque extension, sans être réécrite.

## 7.3 Régression du Lab 4 : tests R1 à R7

Programme : `03_TESTBENCH/instructions/REG_listing.txt` (29 instructions, 27 cycles, dont 2 instructions sautées par le branchement). Testbench : `tb_reg`. Tous les registres valent 0 au départ ; R7 reste à 0 et sert de source nulle.

| Test | Instructions | Valeurs choisies et ce qu'elles détectent | Attendu |
|---|---|---|---|
| R1 | ADD R3, R1, R2 ; SUB R4, R2, R1 ; SUBS R5, R1, R2 | R1 = 0xCC et R2 = 0xAA. La somme déborde sur le bit 8 (0x176). SUB sans S ne doit pas changer les flags. | 0x176, 0xFFFFFFDE, 0x22 ; NZCV = 0010 après SUBS seulement |
| R2 | AND R6, R1, R2 ; ORR R8, R1, R2 ; ANDS R9, R1, R7 | Avec 0xCC et 0xAA, ADD, AND et ORR donnent trois valeurs différentes : une erreur d'ALUControl se voit. ANDS donne 0 avec C = 1 déjà sauvé : FlagW doit valoir 10 et garder C. | 0x88, 0xEE, 0 ; NZCV = 0110 (et non 0100) |
| R3 | ADD R11, R7, #0xFF ; SUB, AND et ORR immédiats | Imm8 = 0xFF doit devenir 0x000000FF, pas 0xFFFFFFFF : l'immédiat est étendu par des zéros. Les quatre opérations passent par le chemin ExtImm. | 0xFF, 0xEF, 0x2C, 0x6D |
| R5 | STR R1, [R7, #0x14] ; STR R2, [R7, #0x18] | Adresse = Rn + Imm12, donnée = Rd (et non Rm). | ALUResult = 0x14 puis 0x18 ; WriteData = 0xCC puis 0xAA ; MemWrite = 1 ; RegWrite = 0 |
| R4 | LDR R12, [R7, #0x14] ; ADD R9, R12, #0 | Relit la valeur écrite par R5 : LDR doit écrire la donnée lue, pas l'adresse. | Adresse 0x14 ; R12 relu = 0xCC |
| R6 | SUBS ; ADDLT ; ADDGE ; STRGE ; relectures | Condition signée (N ≠ V) plutôt que EQ/NE déjà testés par C7. La condition fausse doit bloquer une écriture de registre **et** une écriture en mémoire. | ADDLT exécutée (0xFFFFFFDF) ; ADDGE : RegWrite = 0 ; STRGE : MemWrite = 0 ; mem[0x18] relue = 0xAA |
| R7 | BGE 0x70 ; B 0x70 ; deux ADD sautées ; ADD R1, R0, #0 | Branchement conditionnel faux (PC séquentiel), puis branchement pris. Les deux ADD sautées écriraient 0x11 ou 0x22 dans R0 si elles s'exécutaient. | BGE : PCSrc = 0 ; B : ALUResult = 0x70, PCSrc = 1, RegWrite = 0 ; PC = 0x70 ; R0 relu = 0 |

Les tests R4 et R5 sont placés dans cet ordre (STR avant LDR) parce que LDR doit relire une valeur connue et différente de 0, la valeur initiale de la mémoire. Le guide permet de réutiliser B1 pour R7 et S10 pour R3. Nous ne l'avons pas fait : la suite REG reste indépendante des Tâches 3 et 4 et peut être relancée seule à n'importe quelle étape.

**Résultat :** suite REG : 27 cycles sur 27, 0 en erreur, dans Vivado 2022.2 (« VALIDATION REUSSIE »). Les valeurs observées sont identiques, cycle par cycle, à celles prévues par le modèle. Preuves : `04_RESULTS/REGRESSION/vivado_REG_REUSSI.log`, `REG_chronogramme_R3_R7.png` et `REG_chronogramme_R7.png` (figure 7.1).

Sur la figure 7.1, on voit notamment : les deux STR de R5 avec MemWrite = 1 ; les drapeaux qui passent de 0110 à 1000 au SUBS de R6 ; ADDGE et STRGE bloquées (CondEx = 0, RegWrite = 0, MemWrite = 0) ; puis, pour R7, BGE non pris (PCSrc = 0), B pris (PCSrc = 1, ALUResult = 0x70) et le PC qui passe directement de 0x64 à 0x70.

[Figure 7.1 : `04_RESULTS/REGRESSION/REG_chronogramme_R3_R7.png` (et `REG_chronogramme_R7.png`).]


## 7.4 Tests de CMP : C1 à C7

Les tests C1 à C7 sont décrits à la section 3.6. Après l'ajout de CMP, la suite CMP donne 23 cycles sur 23 dans Vivado 2022.2. Le test C5 a besoin de la constante 0x80000000, qui se construit avec un décalage : il fait donc partie de la suite SHIFT.

## 7.5 Tests du décalage (S1 à S10) et de BL (B1 à B8)

Les suites SHIFT (32 cycles, `tb_shift`) et BL (25 cycles, `tb_bl`) sont décrites aux sections 4.7 et 5.8. Sans le décaleur, la première échoue sur 27 cycles ; sans BL, la seconde échoue sur 20 cycles d'après le modèle de référence. Sur le processeur final, elles donnent 32 cycles sur 32 et 25 cycles sur 25.

## 7.6 Diagnostic d'un défaut : branchement vers l'arrière

Le dossier complet est `04_RESULTS/DEBUG_CASE/DEBUG_CASE.md`. Voici la chaîne demandée par le guide (§8.6.1).

**Symptôme.** La suite DEBUG fait un branchement vers l'arrière, `B 0x08` à l'adresse 0x10. Sur le processeur actuel, le testbench signale 4 cycles en erreur : après ce branchement, le PC vaut 0x04000008 au lieu de 0x00000008. Pourtant, les bonnes instructions s'exécutent dans le bon ordre, et R1, R2 et R3 finissent tous à la bonne valeur.

**Hypothèses.** (a) Le test est faux : l'offset serait mal codé. (b) Le processeur calcule mal la cible d'un branchement dont l'offset est négatif.

Le premier essai a d'ailleurs montré qu'un échec ne désigne pas forcément le processeur : il comptait 5 cycles en erreur, dont un venait du test lui-même (section 7.8). Nous avons donc changé la première instruction du programme, puis ajouté à `gen_tests.py` un contrôle qui interdit ce cas dans toutes les suites.

**Preuve.** Le codage 0xEAFFFFFC se vérifie à la main : Imm24 = −4 et la cible vaut 0x10 + 8 − 16 = 0x08. Les branchements vers l'avant du même programme réussissent. L'hypothèse (a) est donc rejetée. Au cycle du branchement, ALUResult = 0x04000008 = 0x18 + 0x03FFFFF0. L'ALU a donc reçu SrcB = 0x03FFFFF0 au lieu de 0xFFFFFFF0 : seuls les 6 bits de poids fort sont faux, et seul le bloc `extend` les produit.

**Cause.** En mode ImmSrc = 10, `extend.vhd` place six zéros devant Imm24 au lieu de recopier le bit de signe Instr(23). Le défaut existe depuis le Lab 4, mais le programme du Lab 4 ne contenait aucun branchement. Le repliement d'adresse le masque : la mémoire d'instructions n'utilise que les bits 6 à 2 du PC, si bien que 0x04000008 désigne le même mot que 0x00000008.

**Correction.** `Signe6 <= (others => Instr(23))`, puis `Signe6 & Instr(23 downto 0) & "00"` (`04_RESULTS/DEBUG_CASE/extend_corrige.vhd`). La correction définitive est intégrée avec la Tâche4.

**Retest et régression.** Avec la correction, la suite DEBUG donne 6 cycles sur 6 (ExtImm = 0xFFFFFFF0, ALUResult = 0x08), et la suite REG relancée donne toujours 27 cycles sur 27. Preuves dans `04_RESULTS/DEBUG_CASE/` : `vivado_DEBUG_avant_correction_ECHEC.log`, `vivado_DEBUG_apres_correction_REUSSI.log`, figure 7.2 ; et `04_RESULTS/REGRESSION/vivado_REG_apres_correction_extend.log`.

[Figure 7.2 : `DEBUG_chronogramme_avant.png` (ExtImm = 03fffff0, ALUResult = 04000008, puis PC = 04000008 alors que ExpPC = 00000008) et `DEBUG_chronogramme_apres.png` (ExtImm = fffffff0, PC = ExpPC à chaque cycle).]

Ce cas justifie un choix de méthode : un test de branchement doit comparer le PC à chaque cycle. Une vérification limitée aux registres finaux aurait déclaré ce processeur correct.

## 7.7 Bilan

Les 32 tests demandés par le guide (C1 à C7, S1 à S10, B1 à B8 et R1 à R7) ont le statut PASS, et le tableau de la section 6.6 donne le résultat de chaque suite sur la version intégrée. Deux résultats s'y ajoutent. D'une part, la suite REG donne encore 27 cycles sur 27 après la correction de `extend`, et la suite DEBUG passe de 4 cycles en erreur avant cette correction à 6 cycles sur 6 après. D'autre part, le programme du Lab 4 (20 instructions, `tb_top_lab4`) est relancé après chaque extension : il donne 20 instructions sur 20 après CMP (`04_RESULTS/CMP/vivado_LAB4_regression_apres_CMP.log`), puis sur la version intégrée.

Le détail de chaque test (état initial, séquence, attendu, observé, statut, preuve) est dans `03_TESTBENCH/expected_results/ExpectedResults.csv`, et la synthèse dans `03_TESTBENCH/regression/RegressionSummary.csv`.

## 7.8 Limites de la vérification

- Le modèle de référence a été écrit par l'équipe. Il a été validé sur les 20 instructions du Lab 4, mais une erreur commune au modèle et au HDL ne serait pas détectée. Les valeurs critiques (C4, C5, R3, DBG) ont donc aussi été vérifiées à la main.
- Le modèle part de registres à 0, alors que le processeur exécute déjà l'instruction de l'adresse 0 pendant le reset (seul le PC est remis à 0). Le contrôle `verifier_reset` de `gen_tests.py` évite ce piège, découvert sur la suite DEBUG (section 7.6).
- La mémoire de données n'est pas observée directement. Ses écritures sont vérifiées par relecture (R4, R6) et par les signaux MemWrite, ALUResult et WriteData.
- Les suites ne couvrent que le sous-ensemble du mini-projet : pas d'ASR, de ROR ni de décalage par registre (hors portée, guide §1.4).
