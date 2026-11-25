# Cas de diagnostic : branchement vers l'arrière et extension de Imm24

Auteure : Blandine (Tâche5). Relecture : Bienvenu.

## Résumé

| Étape | Contenu |
|---|---|
| Symptôme | La suite DEBUG échoue aux cycles 3 à 6 (Vivado 2022.2) : le PC vaut 0x04000008 au lieu de 0x00000008 après un branchement vers l'arrière. Les registres finaux sont pourtant corrects (R3 = 1). |
| Hypothèse | (a) Le test est faux : mauvais codage de l'offset. (b) Le chemin de données calcule mal la cible : l'immédiat Imm24 n'est pas étendu avec son signe. |
| Preuve | L'instruction 0xEAFFFFFC est correcte (cible 0x08 = 0x10 + 8 − 16). Les deux branchements vers l'avant réussissent. Au cycle 3, le chronogramme montre ExtImm = 0x03FFFFF0 au lieu de 0xFFFFFFF0, et ALUResult = 0x04000008 = PC + 8 (0x18) + 0x03FFFFF0. |
| Cause | Dans `extend.vhd`, le mode ImmSrc = 10 concatène `"000000"` devant Imm24 : les 6 bits de poids fort valent 0 au lieu de recopier le bit de signe Instr(23). |
| Correction | `Signe6 <= (others => Instr(23))`, puis `Signe6 & Instr(23 downto 0) & "00"` (`extend_corrige.vhd`). |
| Retest | Avec `extend_corrige.vhd`, la suite DEBUG passe : 6 cycles sur 6 (ExtImm = 0xFFFFFFF0). |
| Régression | Suite REG (R1 à R7) relancée avec la correction : 27 cycles sur 27. CMP et le programme du Lab 4 seront relancés à l'intégration de la Tâche4. |

## 1. Symptôme

Le programme de la suite DEBUG (`03_TESTBENCH/instructions/DEBUG_listing.txt`) fait deux branchements vers l'avant et un branchement vers l'arrière :

| Adresse | Code | Instruction | Rôle |
|---|---|---|---|
| 0x00 | E2871020 | ADD R1, R7, #0x20 | préparation (voir section 2.1) |
| 0x04 | EA000001 | B 0x10 | vers l'avant |
| 0x08 | E2822001 | ADD R2, R2, #1 | cible du branchement arrière |
| 0x0C | EA000000 | B 0x14 | vers l'avant |
| 0x10 | EAFFFFFC | B 0x08 | vers l'arrière : Imm24 = 0xFFFFFC, soit −4 mots |
| 0x14 | E2823000 | ADD R3, R2, #0 | relit R2 |

L'ordre d'exécution attendu est 0x00, 0x04, 0x10, 0x08, 0x0C, 0x14. Sur le processeur actuel, le testbench `tb_debug` signale quatre cycles en erreur (extrait de `vivado_DEBUG_avant_correction_ECHEC.log`) :

```
DBG  cycle 3 : PC=00000010 Instr=EAFFFFFC ALUResult=04000008 ... | ALUResult attendu 00000008  ERREUR
DBG  cycle 4 : PC=04000008 Instr=E2822001 ALUResult=00000001 ... | PC attendu 00000008  ERREUR
DBG  cycle 5 : PC=0400000C Instr=EA000000 ALUResult=04000014 ... | PC attendu 0000000C | ALUResult attendu 00000014  ERREUR
DBG  cycle 6 : PC=04000014 Instr=E2823000 ALUResult=00000001 ... | PC attendu 00000014  ERREUR
```

Ce symptôme est trompeur : les **bonnes instructions** s'exécutent dans le **bon ordre**, et R1, R2 et R3 finissent tous à 1. Un test qui ne vérifierait que les registres à la fin du programme passerait. Seule la comparaison du PC à chaque cycle révèle le défaut.

## 2. Hypothèses

Le guide (§8.1) demande de séparer un défaut d'implémentation d'un défaut de la méthode de vérification. Deux hypothèses étaient possibles :

- **(a) Défaut du test.** L'offset du branchement arrière serait mal codé dans le programme ou mal calculé par le modèle de référence `isa.py`.
- **(b) Défaut du processeur.** Le chemin de données calculerait mal la cible lorsque l'offset est négatif.

### 2.1 Premier essai : un défaut de la méthode de vérification

Le premier essai dans Vivado (`vivado_DEBUG_essai1_artefact_reset.log`) a donné **5 cycles en erreur au lieu des 4 prévus**. Le cycle 1 échouait aussi : WriteData = 0x00000001 alors que le modèle attendait 0x00000000. À ce moment-là, la première instruction était `ADD R1, R7, #1` (0xE2871001).

- **Ce n'était pas un défaut du processeur.** Le signal Reset ne remet à 0 que le registre PC (`flopr`). Le banc de registres, lui, n'est pas remis à zéro et continue d'écrire quand RegWrite = 1. Pendant le reset (de 0 à 22 ns), le PC reste à 0 : l'instruction de l'adresse 0 s'exécute donc déjà aux fronts montants de 5 ns et de 15 ns, et R1 vaut 1 avant le premier cycle vérifié (20 ns).
- **Pourquoi seul ce test était touché.** WriteData est la sortie RD2 du banc de registres. Pour une instruction immédiate, RD2 est lu à l'adresse Instr(3:0). Avec Imm8 = 0x01, ces 4 bits valent 1 : l'instruction relisait le registre R1 qu'elle venait d'écrire. Le modèle `isa.py`, qui part de registres à 0, ne pouvait pas le prévoir. Les suites CMP et REG ne sont pas touchées : leur première instruction ne relit pas son registre destination.
- **Correction de la méthode.** La première instruction devient `ADD R1, R7, #0x20` : Instr(3:0) = 0, donc WriteData lit R0, qui n'est jamais écrit. `gen_tests.py` vérifie maintenant automatiquement (fonction `verifier_reset`) qu'aucune suite ne commence par une instruction qui relit son propre registre destination. Les suites CMP et REG régénérées restent identiques octet par octet.

Ce premier essai montre concrètement la distinction demandée par le guide : un échec de test ne prouve pas un défaut du processeur. Ici, l'analyse a placé un des cinq échecs du côté de la méthode et les quatre autres du côté du processeur.

## 3. Preuve diagnostique

**Le test est correct.** Le codage 0xEAFFFFFC se vérifie à la main : cond = 1110 (AL), bits 27 à 24 = 1010 (B), Imm24 = 0xFFFFFC = −4. La cible vaut PC + 8 + (−4) × 4 = 0x10 + 8 − 16 = 0x08, ce qui est bien l'adresse voulue. Les deux branchements vers l'avant (cycles 2 et 5) utilisent le même chemin et la même fonction `br_to`, et le cycle 2 réussit. L'hypothèse (a) est rejetée.

**Le défaut est dans le calcul de la cible.** Au cycle 3, l'ALU additionne SrcA = R15 = PC + 8 = 0x18 et SrcB = ExtImm. Le chronogramme (`DEBUG_chronogramme_avant.png`, signal `dut/dp/ext/ExtImm`) montre directement ExtImm = 0x03FFFFF0. Le résultat observé, 0x04000008, le confirme :

SrcB = 0x04000008 − 0x18 = 0x03FFFFF0

La valeur correcte est SignExt(0xFFFFFC) × 4 = 0xFFFFFFF0. Les 28 bits de poids faible sont identiques ; seuls les 6 bits de poids fort diffèrent (000000 au lieu de 111111). Le seul bloc qui produit ces bits est `extend`, en mode ImmSrc = 10.

**Pourquoi le programme continue quand même.** La mémoire d'instructions n'utilise que A(6 downto 2) (32 mots). L'adresse 0x04000008 donne le même numéro de mot (2) que 0x00000008. Le processeur lit donc la bonne instruction à une mauvaise adresse, et tous les branchements suivants, relatifs au PC, restent décalés de 0x04000000. Ce repliement d'adresse masque le défaut.

## 4. Cause racine

Dans `02_HDL/final_design/extend.vhd` (identique à `baseline_lab4/extend.vhd`) :

```vhdl
"000000"  & Instr(23 downto 0) & "00"  when "10",     -- Imm24 : 6 zeros + 24 bits + 2 zeros (x4)
```

L'offset Imm24 est un nombre signé en complément à deux. Il doit être étendu par son bit de signe Instr(23), et non par des zéros. Le défaut existe depuis le Lab 4, mais le programme du Lab 4 ne contenait aucun branchement : il n'avait jamais été exercé. Bienvenu l'avait déjà relevé en lisant le code (journal, Tâche1, constat 2). La suite DEBUG le reproduit, le mesure et le corrige.

Conséquences si le défaut n'était pas corrigé :

- tout branchement vers l'arrière (boucle) placerait le PC hors de la mémoire réelle ; avec une mémoire d'instructions plus grande, le processeur exécuterait une mauvaise instruction ;
- avec BL, le registre R14 recevrait PC + 4 calculé à partir d'un PC faux (par exemple 0x0400000C) : l'adresse de retour serait fausse (test B4 de la Tâche4) ;
- une lecture de R15 (PC + 8) après un tel branchement donnerait aussi une valeur fausse.

## 5. Correction

Fichier `04_RESULTS/DEBUG_CASE/extend_corrige.vhd`. Une seule ligne fonctionnelle change :

```vhdl
signal Signe6: STD_LOGIC_VECTOR(5 downto 0);      -- 6 copies du bit de signe de Imm24
...
Signe6 <= (others => Instr(23));
...
Signe6    & Instr(23 downto 0) & "00"  when "10",     -- Imm24 : 6 bits de signe + 24 bits + 2 zeros (x4)
```

Les modes Imm8 et Imm12 restent étendus par des zéros, comme l'exige l'ARM pour ADD/SUB/AND/ORR immédiats et pour LDR/STR. Le test R3 (ADD R11, R7, #0xFF → 0x000000FF) le vérifie.

La correction définitive dans `02_HDL/final_design/extend.vhd` est intégrée avec la Tâche4 (Owen, BL et extension de signe), qui en a besoin pour les tests B4 et B8.

## 6. Retest

Avec `extend_corrige.vhd` à la place de `extend.vhd`, la suite DEBUG passe dans Vivado 2022.2 : 6 cycles sur 6, 0 en erreur (« VALIDATION REUSSIE »). Au cycle 3, ExtImm vaut 0xFFFFFFF0 et ALUResult 0x00000008 ; le PC vaut 0x08, 0x0C et 0x14 aux cycles 4 à 6.

Une difficulté pratique est apparue pendant le retest : après l'ajout de `extend_corrige.vhd` au projet, la commande `relaunch_sim` a recompilé l'ancienne version et la suite échouait encore. Il a fallu fermer la simulation (`close_sim`) et en lancer une nouvelle (`launch_simulation`). Le fichier `tb_debug_vhdl.prj` de Vivado confirme ensuite que c'est bien `04_RESULTS/DEBUG_CASE/extend_corrige.vhd` qui est compilé.

Preuves :

- prédiction du modèle de référence, avant et après correction : `DEBUG_prediction.txt` (généré par `predire_symptome.py`) ;
- premier essai, avec l'artefact du reset au cycle 1 : `vivado_DEBUG_essai1_artefact_reset.log`. Il se rejoue avec le testbench `tb_debug_essai1` et les fichiers de `essai1/` (ancienne première instruction 0xE2871001) ;
- simulation Vivado avant correction : `vivado_DEBUG_avant_correction_ECHEC.log` ;
- simulation Vivado après correction : `vivado_DEBUG_apres_correction_REUSSI.log` ;
- chronogramme du cycle 3 au cycle 6 (PC, Instr, SrcB, ALUResult, PCSrc), avant et après : `DEBUG_chronogramme_avant.png` et `DEBUG_chronogramme_apres.png`.

## 7. Régression associée

La correction touche `extend`, donc tous les chemins qui passent par ExtImm. La suite REG couvre les trois modes de `extend` (Imm8, Imm12 et Imm24 vers l'avant) ; elle a été relancée avec la correction :

| Suite | Ce qu'elle protège | Résultat |
|---|---|---|
| REG (R1 à R7) | Immédiats Imm8 (R3), adresses Imm12 de LDR/STR (R4, R5), branchement vers l'avant (R7) | 27 cycles sur 27 (`04_RESULTS/REGRESSION/vivado_REG_apres_correction_extend.log`) |
| CMP (C1 à C7) | Opérandes immédiats de la préparation | À relancer à l'intégration de la Tâche4 |
| Programme du Lab 4 | Ligne de base complète | À relancer à l'intégration de la Tâche4 |

## 8. Ce que ce cas nous apprend sur la vérification

Un test de branchement doit vérifier le PC à chaque cycle, et pas seulement les registres à la fin. Le repliement d'adresse de la mémoire d'instructions peut rendre un mauvais PC invisible. C'est pourquoi `tb_mp1` compare le PC à chaque cycle, et pourquoi les tests B de la Tâche4 doivent inclure un branchement vers l'arrière (B4).
