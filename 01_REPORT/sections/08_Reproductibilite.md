# 8. Reproductibilité

Cette section explique comment une autre personne peut refaire nos simulations. Le fichier `00_README/README.md` donne la même procédure, avec plus de détails.

## 8.1 Ce qu'il faut

- Vivado 2022.2. Tous les fichiers VHDL doivent être compilés en VHDL 2008.
- Python 3, seulement pour régénérer les programmes de test. Aucune bibliothèque externe n'est nécessaire.
- Le dépôt, placé dans un dossier dont le chemin ne contient pas d'espace.

## 8.2 Relancer toutes les simulations

Le script `03_TESTBENCH/tools/sim_bl.tcl` fait tout le travail. Il crée un projet Vivado à côté du dépôt, ajoute les sources et les testbenchs, copie les fichiers de test, puis lance les six suites l'une après l'autre. Il suffit donc de taper trois lignes dans la console Tcl de Vivado. Dans cet exemple, le dépôt est dans `C:/GEI1084/` ; la troisième ligne doit donner son emplacement réel.

```
set etiquette essai
set avec_e3 0
source C:/GEI1084/GEI1084_MP1_Team2/03_TESTBENCH/tools/sim_bl.tcl
```

Ensuite, le script écrit un journal par suite et un bilan dans `04_RESULTS/BL/`. Les fichiers portent le suffixe choisi avec `etiquette`, ici `essai`. Les journaux de référence ne sont donc pas écrasés.

## 8.3 Le résultat attendu

Le bilan doit contenir six lignes « REUSSIE » : une pour chacune des suites BL, SHIFT, CMP, REG et DEBUG, et une pour le programme du Lab 4. Chaque journal contient, à la fin, la ligne « VALIDATION REUSSIE ».

Pour comparer, nos propres résultats sont dans `04_RESULTS/REGRESSION/` : six journaux, dont le nom se termine par `_integration.log`, et le bilan `BILAN_integration.txt`.

## 8.4 Relancer une seule suite

On peut aussi lancer une suite à la main. Pour cela, il faut d'abord ajouter au projet les 20 fichiers de `02_HDL/final_design/` et les testbenchs de `03_TESTBENCH/testbench/`, puis déclarer tous les fichiers en VHDL 2008. Il faut ensuite copier les fichiers de test à côté du fichier `.xpr` du projet, et choisir le testbench voulu comme niveau supérieur de simulation. Le README donne la liste des testbenchs et des fichiers à copier.

## 8.5 Régénérer les programmes de test

Les programmes de test et leurs résultats attendus sont produits par le générateur `03_TESTBENCH/tools/gen_tests.py`, qui utilise le modèle de référence `isa.py`. Depuis le dossier `03_TESTBENCH/tools/` :

```
python gen_tests.py sortie
```

Le générateur crée le dossier `sortie` et y écrit les fichiers `_instr.txt` et `_attendu.txt` des cinq suites. Ces fichiers sont, ligne pour ligne, ceux du dépôt.

## 8.6 Retrouver chaque étape du projet

Chaque étape du projet porte une étiquette Git. On peut donc revenir à n'importe quelle version du processeur.

| Étiquette | Version |
|---|---|
| `baseline-lab4` | Base du Lab 4 |
| `tache1-schema` | Schéma de référence |
| `tache2-cmp` | Processeur avec CMP |
| `tache5-verif` | Suites de régression et cas de diagnostic |
| `tache3-shift` | Processeur avec CMP et le décalage |
| `tache4-bl` | Processeur avec CMP, le décalage et BL |
| `v1.0.0` | Version intégrée, avec sa régression complète |

## 8.7 Deux points à surveiller

Le premier point est le standard VHDL. En effet, notre toute première simulation a échoué parce que les fichiers n'étaient pas déclarés en VHDL 2008. La commande `set_property file_type {VHDL 2008} [get_files *.vhd]` règle ce problème, et le script la lance lui-même.

Le second est la version de Vivado. Le testbench `tb_top_lab4` utilise la fonction `to_string` de VHDL 2008, que Vivado 2017.4 ne reconnaît pas. Pour le programme du Lab 4, il faut donc Vivado 2022.2 ; en revanche, les cinq autres suites fonctionnent avec les deux versions.
