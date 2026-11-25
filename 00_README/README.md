# GEI1084 Mini-project 1 - Team2

## Project objective

Notre projet étend notre processeur ARM monocycle du lab 4 avec trois fonctions :

- l'instruction CMP ;
- un deuxième opérande registre décalé (LSL et LSR) pour les instructions ADD, SUB, AND et ORR ;
- l'instruction BL (Branch with Link).

Le processeur final reste celui du laboratoire 4 : les blocs existants sont conservés, et une régression montre que les fonctions du laboratoire 4 marchent toujours après les trois ajouts.

## Supported instruction subset

| Famille | Instructions | Détail |
|---|---|---|
| Traitement de données | ADD, SUB, AND, ORR | Avec ou sans S. Le deuxième opérande est un immédiat de 8 bits, un registre, ou un registre décalé par LSL ou LSR d'une quantité de 0 à 31. |
| Comparaison | CMP | Soustraction qui met à jour les indicateurs N, Z, C et V, sans écrire de registre. |
| Mémoire | LDR, STR | Adresse = Rn + immédiat de 12 bits. |
| Branchement | B, BL | Déplacement signé de 24 bits. BL écrit aussi PC + 4 dans R14. |

Les quinze conditions, de EQ à AL, sont reconnues pour toutes ces instructions. ADDS et SUBS mettent à jour N, Z, C et V. ANDS et ORRS mettent à jour N et Z.

## Known limitations

- Les décalages ASR, ROR et RRX, ainsi que le décalage dont la quantité vient d'un registre, ne sont pas réalisés. Avec ces codages, l'opérande passe sans être décalé.
- Le décaleur ne produit pas de retenue : l'indicateur C vient toujours de l'ALU.
- LSR #0 laisse l'opérande inchangé. Dans l'architecture ARM complète, ce codage représente un décalage de 32 positions.
- L'immédiat de 8 bits est utilisé sans rotation.
- LDR et STR n'ont qu'un seul mode d'adressage : Rn + immédiat de 12 bits.
- BX et BLX ne sont pas réalisés. Le retour d'un sous-programme se fait par `ADD R15, R14, #0`.
- La mémoire d'instructions contient 32 mots, et la mémoire de données 64 mots.
- Le testbench `tb_top_lab4` utilise la fonction `to_string` de VHDL 2008. Il se compile sous Vivado 2022.2, mais pas sous Vivado 2017.4.

## Repository structure

- `00_README/` : README, portée du projet, index de remise, déclaration sur l'intelligence artificielle générative, journal de bord.
- `01_REPORT/` : rapport final et ses sections.
- `02_HDL/` : `baseline_lab4/` (base du laboratoire 4), `final_design/` (processeur final), `optional_extensions/` (vide).
- `03_TESTBENCH/` : testbenchs (`testbench/`), programmes de test (`instructions/`), résultats attendus (`expected_results/`), bilan de régression (`regression/`), outils (`tools/`).
- `04_RESULTS/` : journaux Vivado et chronogrammes, dans les dossiers `CMP/`, `SHIFT/`, `BL/`, `REGRESSION/` et `DEBUG_CASE/`.
- `05_ARCHITECTURE/` : schémas de la base du laboratoire 4, de CMP, du décalage, de BL et de la version intégrée.
- `06_ENGINEERING_PRACTICE/` : documents E2 à E7.
- `07_PRESENTATION/` : présentation.
- `08_GRADING_EVIDENCE/` : carte des preuves.

## Tool environment

- Vivado 2022.2, avec son simulateur. Tous les fichiers VHDL sont compilés en VHDL 2008.
- Les journaux de `04_RESULTS/BL/` ont été produits avec Vivado 2017.4. Ceux de `04_RESULTS/REGRESSION/` portant le suffixe `_integration` ont été produits avec Vivado 2022.2.
- Python 3, sans bibliothèque externe, pour le générateur de tests `03_TESTBENCH/tools/gen_tests.py`.
- Système : Windows.

## Compilation/build

Le projet se vérifie par simulation. Aucune synthèse n'est demandée.

- Sources du processeur : les 20 fichiers de `02_HDL/final_design/`. Le niveau supérieur est `top_lab4`.
- Dans Vivado, tous les fichiers doivent être déclarés en VHDL 2008 :

```
set_property file_type {VHDL 2008} [get_files *.vhd]
```

## Simulation

**Méthode automatique.** Le script `03_TESTBENCH/tools/sim_bl.tcl` crée un projet Vivado à côté du dépôt, ajoute les sources et les testbenchs, copie les fichiers de test et lance les six suites. Le chemin du dépôt ne doit pas contenir d'espace. Dans la console Tcl de Vivado :

```
set etiquette essai
set avec_e3 0
source <chemin du dépôt>/03_TESTBENCH/tools/sim_bl.tcl
```

Le script écrit un journal par suite, `04_RESULTS/BL/vivado_<SUITE>_essai.log`, et un bilan, `04_RESULTS/BL/BILAN_essai.txt`. La variable `etiquette` donne le suffixe des fichiers : elle évite d'écraser les journaux de référence. Avec `set avec_e3 1`, le script simule aussi la version défectueuse du document E3.

**Méthode manuelle.**

1. Créer un projet Vivado et ajouter les 20 fichiers de `02_HDL/final_design/` comme sources de conception.
2. Ajouter les fichiers de `03_TESTBENCH/testbench/` comme sources de simulation.
3. Déclarer tous les fichiers en VHDL 2008 (commande de la section précédente).
4. Copier à côté du fichier `.xpr` les fichiers `*_instr.txt` de `03_TESTBENCH/instructions/`, les fichiers `*_attendu.txt` de `03_TESTBENCH/expected_results/`, ainsi que `Instructions.txt` et `ExpectedData.txt` de `03_TESTBENCH/instructions/baseline_lab4/`.
5. Choisir un testbench comme niveau supérieur de simulation, puis lancer la simulation comportementale.

| Testbench | Suite | Tests couverts |
|---|---|---|
| `tb_cmp` | CMP | C1 à C4, C6 et C7 |
| `tb_shift` | SHIFT | S1 à S10 et C5 |
| `tb_bl` | BL | B1 à B8 |
| `tb_reg` | REG | R1 à R7 |
| `tb_debug` | DEBUG | cas de diagnostic (branchement vers l'arrière) |
| `tb_top_lab4` | programme du laboratoire 4 | 20 instructions de la base |

Le testbench `tb_debug_essai1` rejoue le premier essai du cas de diagnostic. Il lit les fichiers `DEBUG_essai1_instr.txt` et `DEBUG_essai1_attendu.txt` de `04_RESULTS/DEBUG_CASE/essai1/`, et il signale 5 cycles en erreur : c'est le résultat décrit dans `04_RESULTS/DEBUG_CASE/DEBUG_CASE.md`.

Les testbenchs `tb_cmp`, `tb_shift`, `tb_bl`, `tb_reg` et `tb_debug` utilisent le même testbench générique, `tb_mp1`. À chaque cycle, il compare sept signaux aux valeurs attendues : PC, ALUResult, WriteData, les indicateurs NZCV, RegWrite, MemWrite et PCSrc.

## Regression

La régression complète du processeur final correspond aux six suites du tableau précédent. Les journaux de référence sont dans `04_RESULTS/REGRESSION/` : `vivado_BL_integration.log`, `vivado_SHIFT_integration.log`, `vivado_CMP_integration.log`, `vivado_REG_integration.log`, `vivado_DEBUG_integration.log`, `vivado_LAB4_integration.log` et le bilan `BILAN_integration.txt`.

Les programmes de test et les résultats attendus sont produits par un modèle de référence, avant la simulation. Pour les régénérer, depuis `03_TESTBENCH/tools/` :

```
python gen_tests.py <dossier de sortie>
```

Le générateur écrit, pour chaque suite, les fichiers `<SUITE>_instr.txt`, `<SUITE>_attendu.txt` et `<SUITE>_listing.txt`. Le détail de chaque test est dans `03_TESTBENCH/expected_results/ExpectedResults.csv`, et la synthèse dans `03_TESTBENCH/regression/RegressionSummary.csv`.

## Expected success criterion

- Chaque journal se termine par la ligne « VALIDATION REUSSIE ». Elle suit le décompte des erreurs : « 0 cycle(s) en erreur » pour les suites BL, SHIFT, CMP, REG et DEBUG, et « 0 erreur(s) » pour le programme du laboratoire 4.
- Le bilan contient six lignes « REUSSIE ».
- Nombre de cycles vérifiés : BL 25, SHIFT 32, CMP 23, REG 27, DEBUG 6. Le programme du laboratoire 4 vérifie 20 instructions.
- Les 32 tests demandés (C1 à C7, S1 à S10, B1 à B8, R1 à R7) ont le statut PASS dans `ExpectedResults.csv`.

## References and provenance

- Le manuel n°1 Harris et D. M. Harris, *Digital Design and Computer Architecture, ARM Edition*, chapitres 6 et 7.
- l'énoncé du Mini-projet 1, guide étudiant, automne 2026.
- la base du laboratoire 4 : `02_HDL/baseline_lab4/`.
- Provenance de chaque élément du dépôt : `06_ENGINEERING_PRACTICE/E4_Provenance_License/THIRD_PARTY_AND_PROVENANCE.md`.

## Submission mode / Mode de remise

Submit both the complete `GEI1084_MP1_Team2.zip` archive and an accessible Git repository URL. Both must correspond to the same final commit/tag recorded in `SUBMISSION_INDEX.md`.

Remettre à la fois l'archive complète `GEI1084_MP1_Team2.zip` et une URL Git accessible. Les deux doivent correspondre au même commit/tag final consigné dans `SUBMISSION_INDEX.md`.

## Generative AI / IAg - UQTR Level 1

Complete `AI_USE_DECLARATION.md`. AI may be used before production for understanding, retention, or the research process. AI-generated or AI-revised submitted production is not permitted.

Compléter `AI_USE_DECLARATION.md`. L'IAg peut être utilisée avant la production pour la compréhension, la rétention ou la démarche de recherche. La génération ou la révision par IAg de la production remise n'est pas permise.
