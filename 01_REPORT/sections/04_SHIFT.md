# 4. Ajout du décalage immédiat (LSL et LSR)

## 4.1 Ce que le décalage doit faire

Les instructions ADD, SUB, AND et ORR utilisent maintenant un deuxième opérande qui peut être décalé. Les deux types de décalage ajoutés sont `Rm, LSL #shamt` et `Rm, LSR #shamt`.

Le décalage sert uniquement à modifier la valeur envoyée à l'ALU. La valeur contenue dans le registre Rm reste la même. Le décaleur ne modifie pas non plus les indicateurs du processeur.

Selon le guide, nous devons respecter les conditions suivantes : Rm = Instr(3:0), shamt = Instr(11:7), et le décalage doit être immédiat (bit 4 = 0). La quantité de décalage peut aller de 0 à 31. Seuls les décalages LSL et LSR sont demandés.

Par exemple, l'instruction `ADD R4, R7, R2, LSL #1` correspond au code 0xE0874082.

| Bits | Champ | Rôle |
|---|---|---|
| 11:7 | shamt | Quantité de décalage, de 0 à 31 |
| 6:5 | sh | Type : 00 = LSL, 01 = LSR (10 = ASR et 11 = ROR sont hors portée) |
| 4 | — | 0 = décalage immédiat ; 1 = décalage par registre (hors portée) |
| 3:0 | Rm | Registre à décaler |

## 4.2 Ce que faisait le processeur avant l'ajout du décalage

Dans le processeur réalisé à la Tâche 2, après l'ajout de CMP, le signal RD2 était envoyé directement au multiplexeur ALUSrc. Le processeur ne tenait donc pas compte des bits 11:4 des instructions registre.

Par exemple, l'instruction `ADD R4, R7, R2, LSL #1` était exécutée comme une simple instruction `ADD R4, R7, R2`. Le résultat obtenu était donc 3 au lieu de 6.

Nous avons lancé la suite de tests SHIFT dans Vivado 2022.2 avec cette ancienne version du processeur : elle échoue sur 27 cycles sur 32, exactement comme le prévoyait le modèle de référence.

Les erreurs commencent dès la construction de la constante 0x12345678, puisque cette opération utilise elle-même le décalage LSL #8.

Cette simulation permet donc de montrer le comportement du processeur avant la modification, comme nous l'avons fait précédemment pour CMP (preuve : `04_RESULTS/SHIFT/simulation_SHIFT_sur_CMP_ECHEC.log`).

## 4.3 Réponses aux questions du guide (§7.3)

**1. Où le décaleur est-il inséré ?**

Le décaleur est placé entre la sortie RD2 du banc de registres et l'entrée d0 du multiplexeur ALUSrc.

Le chemin devient donc :

RD2 → décaleur → mux ALUSrc → entrée B de l'ALU.

Dans `datapath.vhd`, c'est le seul chemin que nous avons modifié.

**2. Pourquoi cet emplacement est-il préférable ?**

Nous avons choisi cet emplacement parce que c'est à cet endroit que passe l'opérande provenant du registre.

Si nous avions placé le décaleur après le multiplexeur, il aurait également reçu ExtImm. Il aurait alors fallu ajouter un signal de contrôle pour éviter de décaler cette valeur.

Avec notre choix, aucun signal supplémentaire venant du décodeur n'est nécessaire. Lorsque ALUSrc = 1, le multiplexeur sélectionne simplement ExtImm au lieu de la sortie du décaleur.

Le décodeur principal, le décodeur ALU et la logique conditionnelle restent donc inchangés.

**3. Comment le chemin immédiat est-il préservé ?**

Le signal ExtImm reste connecté à l'entrée d1 du multiplexeur. Il ne passe pas par le décaleur.

Pour les instructions immédiates, LDR, STR et B, le décodeur principal met ALUSrc = 1. Le multiplexeur envoie donc directement ExtImm à l'ALU, comme dans le Lab 4.

Le test S10 permet de vérifier que ce fonctionnement est toujours correct, même avec des instructions dont les bits 11:4 ressemblent à un champ de décalage.

**4. Quels bits donnent Rm ?**

Le registre Rm est déterminé par les bits Instr(3:0).

Ces bits étaient déjà utilisés pour sélectionner l'adresse RA2 dans le Lab 4 lorsque RegSrc(1) = 0. Nous n'avons donc pas eu besoin de modifier cette partie.

**5. Quels bits donnent shamt ?**

La quantité de décalage est donnée par les bits Instr(11:7).

Il s'agit de cinq bits, ce qui permet d'avoir une quantité de décalage comprise entre 0 et 31.

**6. Quel champ permet de distinguer LSL de LSR ?**

Le type de décalage est déterminé par les bits Instr(6:5).

- `00` correspond à LSL.
- `01` correspond à LSR.

**7. Que doit produire LSL #0 ?**

Avec LSL #0, la valeur de l'opérande ne doit pas changer.

C'est important pour conserver la compatibilité avec le Lab 4. En effet, une instruction registre normale possède Instr(11:4) = 0, ce qui correspond à LSL #0.

Nous avons vérifié que les neuf instructions registre utilisées dans le programme du Lab 4 possèdent toutes ce champ à 0.

**8. Comment garantir un LSR logique ?**

Pour réaliser un décalage LSR, le décaleur convertit d'abord RD2 en type `unsigned`, puis utilise la fonction `shift_right` de la bibliothèque `numeric_std`.

Cette conversion est importante parce qu'avec le type `unsigned`, des zéros entrent à gauche pendant le décalage. Avec le type `signed`, le bit de signe serait recopié, ce qui donnerait un résultat différent.

Le test S5 permet de vérifier ce fonctionnement avec deux exemples :

- 0x80000000 LSR #1 doit donner 0x40000000 et non 0xC0000000.
- 0xFFFFFFFF LSR #4 doit donner 0x0FFFFFFF et non 0xFFFFFFFF.

**9. Pourquoi le décaleur ne doit-il pas produire de carry ?**

Dans le fonctionnement ARM, un opérande décalé peut aussi produire un bit C. Ce bit correspond au dernier bit qui sort du registre pendant le décalage, notamment pour certaines instructions logiques avec S = 1.

Cependant, cette fonctionnalité n'est pas demandée dans le guide (§1.4).

Dans notre processeur, l'ALU ne produit déjà aucun indicateur C pour les instructions AND et ORR (FlagW = S & 0). Les indicateurs C et V sont uniquement mis à jour par ADD, SUB et CMP.

Dans ces trois cas, les indicateurs proviennent de l'additionneur et non du décaleur.

Il n'est donc pas nécessaire d'ajouter un carry au décaleur pour respecter le fonctionnement demandé.

**10. Quelles fonctions du Lab 4 faut-il retester ?**

Après l'ajout du décaleur, nous devons vérifier toutes les fonctions qui utilisent l'entrée B de l'ALU ou le signal RD2.

Les tests à refaire sont les suivants :

- Les instructions registre sans décalage (S9).
- Les instructions immédiates (S10).
- Les instructions LDR et STR, puisque STR doit toujours stocker la valeur originale de RD2 (S10).
- Le programme complet du Lab 4.

Nous devons également relancer les tests CMP, car cette instruction utilise le même chemin registre.

## 4.4 Modules touchés

| Module | Changement | Pourquoi |
|---|---|---|
| shifter.vhd | Nouveau bloc combinatoire : LSL, LSR, sinon opérande inchangé | Produire Rm décalé |
| datapath.vhd | Nouveau signal ShiftedRD2 ; l'entrée d0 du mux ALUSrc reçoit ShiftedRD2 au lieu de RD2 | Insérer le décaleur sur le seul chemin registre |
| Autres modules | Aucun changement (décodeurs, condlogic, PC logic, ALU, banc de registres, Extend, mémoires, top_lab4) | Le décaleur est commandé directement par les champs de l'instruction |

Le signal `WriteData`, utilisé pour transmettre la donnée à stocker avec STR, reste connecté à RD2 avant le décaleur.

Cela signifie que STR utilise toujours la valeur originale du registre Rd pour effectuer le stockage, même si les bits 11:4 ressemblent à un champ de décalage.

## 4.5 Extraits HDL

**Décaleur (shifter.vhd) :**

```vhdl
if RegSh = '0' and Sh = "00" then
  Y <= std_logic_vector(shift_left(unsigned(A), n));    -- LSL : des zeros entrent a droite
elsif RegSh = '0' and Sh = "01" then
  Y <= std_logic_vector(shift_right(unsigned(A), n));   -- LSR : unsigned, donc des zeros entrent a gauche
else
  Y <= A;                                               -- hors portee : operande inchange
end if;
```

**Insertion dans le datapath (datapath.vhd) :**

```vhdl
dec:     shifter port map(WriteData_i, Instr(6 downto 5), Instr(11 downto 7), Instr(4), ShiftedRD2);
srcbmux: mux2 generic map(32) port map(ShiftedRD2, ExtImm, ALUSrc, SrcB_i);
```

Dans le décaleur, le cas `else` permet de gérer les autres types de décalage, comme ASR, ROR et le décalage par registre.

Ces fonctionnalités ne font pas partie du travail demandé et ne sont pas utilisées dans nos programmes de test. Dans ces cas, le décaleur laisse simplement passer la valeur originale de l'opérande.

## 4.6 Programme de test

Avant de lancer les simulations, nous avons calculé les résultats attendus à l'aide du modèle de référence `03_TESTBENCH/tools/isa.py`. Pour cela, nous avons utilisé la nouvelle suite `suite_shift` présente dans `gen_tests.py`.

Le programme de test utilise les 32 mots disponibles dans la mémoire d'instructions. Le registre R7 n'est jamais modifié et sert de registre contenant zéro.

Comme nous disposons seulement d'un immédiat de 8 bits, nous devons construire la constante 0x12345678 octet par octet avec l'instruction `ORR R1, R2, R1, LSL #8`.

La constante 0x80000000 est construite en utilisant le décalage `R9 LSL #31`.

Nous avons également ajouté le test C5, qui était prévu dans la suite CMP. Il a été déplacé ici parce que la construction de la constante 0x80000000 nécessite l'utilisation du décalage.

## 4.7 Validation

| Test | Instruction(s) | Attendu | Observé | Statut |
|---|---|---|---|---|
| S1 | ADD R3, R7, R1, LSL #0 | 0x12345678, identique à R1 | Conforme | PASS |
| S2 | ADD R4, R7, R2, LSL #1 (R2 = 3) | 0x00000006 | Conforme| PASS|
| S3 | ADD R5, R7, R2, LSL #4 ; ADD R10, R7, R9, LSL #31 | 0x00000030 ; 0x80000000 (shamt = 31) |Conforme | PASS|
| S4 | ADD R8, R7, R6, LSR #1 (R6 = 0x20) | 0x00000010 | Conforme| PASS|
| S5 | R10 LSR #1 ; R12 LSR #4 (R12 = 0xFFFFFFFF) | 0x40000000 ; 0x0FFFFFFF | Conforme| PASS|
| S6 | ADDS R13, R7, R10, LSL #1 ; R9 LSR #1 | 0 aux deux cycles ; NZCV = 0100 après ADDS |Conforme | PASS|
| S7 | AND R13, R1, R12, LSL #8 (R12 = 0xFF) | 0x00005600 (sans décalage : 0x78) |Conforme |PASS |
| S8 | ORR R13, R12, R12, LSL #8 | 0x0000FFFF (sans décalage : 0xFF) | Conforme| PASS|
| S9 | ADD R13, R1, R2 ; SUB R13, R1, R2 | 0x1234567B ; 0x12345675 | Conforme| PASS|
| S10 | ADD R13, R7, #0x81 ; STR R1, [R7, #0x80] ; LDR R14, [R7, #0x80] | 0x81 ; adresse 0x80, WriteData = 0x12345678, MemWrite = 1 ; R14 relu = 0x12345678 | Conforme| PASS|
| C5 | CMP R10, R9 ; ADDVS ; ADDMI | 0x7FFFFFFF ; NZCV = 0011 ; ADDVS exécutée, ADDMI ignorée | Conforme|PASS |

Le test C5 mérite une petite explication.

Lorsque le processeur effectue l'opération 0x80000000 − 1, le résultat obtenu est 0x7FFFFFFF.

Ce résultat est positif (N = 0), alors que le véritable résultat signé de l'opération (−2³¹ − 1) ne peut pas être représenté sur 32 bits.

Le processeur positionne donc V = 1.

Dans cette situation, l'instruction ADDVS est exécutée, tandis que ADDMI est ignorée. Cela permet de vérifier que le débordement ne doit pas être déterminé uniquement à partir du bit de signe.

Les différents tests ont été choisis pour vérifier précisément le fonctionnement du décaleur.

D'après le modèle de référence, si le décaleur recopie le bit de signe pendant un LSR, ce qui correspond à une erreur de type ASR, les deux cycles du test S5 échouent.

Résultats obtenus dans Vivado 2022.2 :

| Simulation | Résultat |
|---|---|
| Suite SHIFT sur l'ancien processeur (sans décaleur) | 32 cycles, 27 en erreur (attendu) |
| Suite SHIFT sur le nouveau processeur | 32 cycles, 0 erreur : validation réussie |
| Suite CMP sur le nouveau processeur (régression) | 23 cycles, 0 erreur : validation réussie |
| Suite REG sur le nouveau processeur (régression, Blandine) | 27 cycles, 0 erreur : validation réussie |

Le programme complet du Lab 4 a été simulé sur la version intégrée, sous Vivado 2022.2 : les 20 instructions sont vérifiées, sans erreur (`04_RESULTS/REGRESSION/vivado_LAB4_integration.log`). Les chemins qu'il utilise (registre sans décalage, immédiat, LDR, STR, branchement) sont aussi couverts par S9, S10, la suite CMP et la suite REG (27 sur 27).

Les fichiers utilisés comme preuves sont disponibles dans les répertoires suivants :

- `04_RESULTS/SHIFT/` : journaux de simulation (`simulation_SHIFT_sur_CMP_ECHEC.log`, `vivado_SHIFT_final_REUSSI.log`, `vivado_CMP_regression_apres_SHIFT.log`, `vivado_REG_regression_apres_SHIFT.log`), captures (`SHIFT_chronogramme.png`, `S5_LSR_MSB1.png`) et fichier `diff_CMP_vers_SHIFT.txt`.
- `03_TESTBENCH/instructions/SHIFT_listing.txt` : liste des instructions utilisées pour les tests.
- `03_TESTBENCH/expected_results/SHIFT_attendu.txt` : résultats attendus.

## 4.8 Limites connues

Dans le fonctionnement ARM, l'instruction `LSR #0` correspond en réalité à un décalage de 32 positions. Le résultat devrait donc être égal à zéro.

Dans notre décaleur, ce cas est traité comme un décalage nul, c'est-à-dire que la valeur reste inchangée.

Cependant, ce cas ne fait pas partie du sous-ensemble demandé, puisque la quantité de décalage doit être comprise entre 0 et 31. Pour un opérande sans décalage, l'assembleur utilise LSL #0.

Enfin, les fonctionnalités ASR, ROR, RRX, le décalage par registre et le carry du décaleur ne sont pas implémentés, conformément aux limites indiquées dans le guide (§1.4).