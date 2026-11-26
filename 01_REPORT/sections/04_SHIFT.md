# 4. Ajout du décalage immédiat (LSL et LSR)

## 4.1 Ce que le décalage doit faire

Les instructions ADD, SUB, AND et ORR acceptent maintenant un deuxième opérande décalé, sous les formes `Rm, LSL #shamt` et `Rm, LSR #shamt`. Le décalage modifie seulement la valeur envoyée à l'ALU : le registre Rm garde son contenu, et le décaleur ne touche pas aux indicateurs. Le guide fixe le codage : Rm = Instr(3:0), shamt = Instr(11:7), et le décalage est immédiat (bit 4 = 0). Par exemple, l'instruction `ADD R4, R7, R2, LSL #1` a le code 0xE0874082.

| Bits | Champ | Rôle |
|---|---|---|
| 11:7 | shamt | Quantité de décalage, de 0 à 31 |
| 6:5 | sh | Type : 00 = LSL, 01 = LSR (10 = ASR et 11 = ROR sont hors portée) |
| 4 | bit 4 | 0 = décalage immédiat ; 1 = décalage par registre (hors portée) |
| 3:0 | Rm | Registre à décaler |

## 4.2 Ce que faisait le processeur avant l'ajout du décalage

Après l'ajout de CMP, le signal RD2 allait directement au multiplexeur ALUSrc, et le processeur ignorait donc les bits 11:4 des instructions registre. Ainsi, `ADD R4, R7, R2, LSL #1` s'exécutait comme `ADD R4, R7, R2` et donnait 3, alors que le résultat attendu est 6. Nous avons lancé la suite SHIFT dans Vivado 2022.2 sur cette version : elle échoue sur 27 cycles sur 32, comme le prévoyait le modèle de référence (`04_RESULTS/SHIFT/simulation_SHIFT_sur_CMP_ECHEC.log`). Les erreurs commencent dès la construction de la constante 0x12345678, puisque cette construction utilise elle-même LSL #8.

## 4.3 Réponses aux questions du guide (§7.3)

1. Où le décaleur est-il inséré ? Entre la sortie RD2 du banc de registres et l'entrée d0 du multiplexeur ALUSrc. Le chemin devient RD2 → décaleur → multiplexeur ALUSrc → entrée B de l'ALU. C'est le seul chemin modifié dans `datapath.vhd`.

2. Pourquoi cet emplacement est-il préférable ? Parce que seul l'opérande registre y passe. Placé après le multiplexeur, le décaleur aurait aussi reçu ExtImm, et il aurait fallu un signal de contrôle pour ne pas décaler cette valeur. Avec notre choix, le décodeur principal, le décodeur ALU et la logique conditionnelle restent inchangés.

3. Comment le chemin immédiat est-il préservé ? ExtImm reste relié à l'entrée d1 du multiplexeur et ne passe pas par le décaleur. Pour les instructions immédiates, LDR, STR et B, ALUSrc vaut 1 et ExtImm va directement à l'ALU, comme au Lab 4. Le test S10 le vérifie avec des instructions dont les bits 11:4 ressemblent à un champ de décalage.

4. Quels bits donnent Rm ? Les bits Instr(3:0). Ils donnaient déjà l'adresse RA2 au Lab 4 quand RegSrc(1) = 0 ; cette partie n'a donc pas changé.

5. Quels bits donnent shamt ? Les cinq bits Instr(11:7), ce qui permet une quantité de 0 à 31.

6. Quel champ permet de distinguer LSL de LSR ? Les bits Instr(6:5) : 00 pour LSL et 01 pour LSR.

7. Que doit produire LSL #0 ? L'opérande inchangé. La compatibilité avec le Lab 4 en dépend, car une instruction registre ordinaire a Instr(11:4) = 0, c'est-à-dire LSL #0. Nous avons vérifié que les neuf instructions registre du programme du Lab 4 ont toutes ce champ à 0.

8. Comment garantir un LSR logique ? Le décaleur convertit d'abord RD2 en `unsigned`, puis appelle la fonction `shift_right` de `numeric_std` : des zéros entrent alors à gauche. Avec le type `signed`, le bit de signe serait recopié. Le test S5 le vérifie sur deux valeurs : 0x80000000 LSR #1 doit donner 0x40000000 (une copie du signe donnerait 0xC0000000), et 0xFFFFFFFF LSR #4 doit donner 0x0FFFFFFF.

9. Pourquoi le décaleur ne doit-il pas produire de carry ? En ARM, un opérande décalé peut fournir le bit C à certaines instructions logiques quand S = 1. Le guide exclut cette fonction (§1.4). Dans notre processeur, AND et ORR ne mettent d'ailleurs pas C à jour (FlagW = S & 0), et pour ADD, SUB et CMP les indicateurs C et V viennent de l'additionneur.

10. Quelles fonctions du Lab 4 faut-il retester ? Toutes celles qui utilisent l'entrée B de l'ALU ou le signal RD2 : les instructions registre sans décalage (S9), les instructions immédiates (S10), LDR et STR (S10), puisque STR doit toujours stocker la valeur d'origine de RD2, et enfin le programme complet du Lab 4. La suite CMP est relancée aussi, car CMP passe par le même chemin registre.

## 4.4 Modules touchés

| Module | Changement | Pourquoi |
|---|---|---|
| shifter.vhd | Nouveau bloc combinatoire : LSL, LSR, sinon opérande inchangé | Produire Rm décalé |
| datapath.vhd | Nouveau signal ShiftedRD2, relié à l'entrée d0 du mux ALUSrc (qui recevait RD2) | Insérer le décaleur sur le seul chemin registre |
| Autres modules | Aucun changement (décodeurs, condlogic, PC logic, ALU, banc de registres, Extend, mémoires, top_lab4) | Le décaleur est commandé directement par les champs de l'instruction |

Le signal `WriteData`, qui porte la donnée à stocker par STR, reste relié à RD2 avant le décaleur. STR stocke donc toujours la valeur d'origine du registre Rd, même si ses bits 11:4 ressemblent à un champ de décalage.

## 4.5 Extraits HDL

Le décaleur (`shifter.vhd`) :

```vhdl
if RegSh = '0' and Sh = "00" then
  Y <= std_logic_vector(shift_left(unsigned(A), n));    -- LSL : des zeros entrent a droite
elsif RegSh = '0' and Sh = "01" then
  Y <= std_logic_vector(shift_right(unsigned(A), n));   -- LSR : unsigned, donc des zeros entrent a gauche
else
  Y <= A;                                               -- hors portee : operande inchange
end if;
```

Son insertion dans le chemin de données (`datapath.vhd`) :

```vhdl
dec:     shifter port map(WriteData_i, Instr(6 downto 5), Instr(11 downto 7), Instr(4), ShiftedRD2);
srcbmux: mux2 generic map(32) port map(ShiftedRD2, ExtImm, ALUSrc, SrcB_i);
```

La branche `else` du décaleur couvre ASR, ROR et le décalage par registre. Ces cas sont hors portée et absents de nos programmes de test : l'opérande passe alors sans changement.

## 4.6 Programme de test

Les résultats attendus ont été calculés avant la simulation, avec le modèle de référence `03_TESTBENCH/tools/isa.py` et la suite `suite_shift` de `gen_tests.py`. Le programme occupe les 32 mots de la mémoire d'instructions. Le registre R7 n'est jamais écrit et sert de zéro. Comme l'immédiat ne fait que 8 bits, la constante 0x12345678 est construite octet par octet avec `ORR R1, R2, R1, LSL #8`, et la constante 0x80000000 avec `R9 LSL #31`. Le test C5, prévu dans la suite CMP, se trouve ici parce qu'il a besoin de cette dernière constante.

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

Le test C5 calcule 0x80000000 − 1 et obtient 0x7FFFFFFF. Ce résultat est positif (N = 0), alors que le résultat signé exact, −2³¹ − 1, ne tient pas sur 32 bits : le processeur met donc V à 1. ADDVS s'exécute et ADDMI est ignorée, ce qui montre que le débordement ne se déduit pas du seul bit de signe. Le test S5, lui, vise l'erreur la plus probable du décaleur : d'après le modèle de référence, un LSR qui recopie le bit de signe, comme le ferait un ASR, fait échouer ses deux cycles.

Dans Vivado 2022.2, la suite SHIFT donne 32 cycles sur 32 sur le nouveau processeur, alors qu'elle comptait 27 cycles en erreur sans le décaleur. Les régressions passent aussi sur le nouveau processeur : la suite CMP donne 23 cycles sur 23, et la suite REG de Blandine 27 cycles sur 27. Enfin, le programme complet du Lab 4 a été simulé sur la version intégrée, et ses 20 instructions sont vérifiées sans erreur (`04_RESULTS/REGRESSION/vivado_LAB4_integration.log`).

Les preuves sont dans `04_RESULTS/SHIFT/` : les quatre journaux de simulation, les captures `SHIFT_chronogramme.png` et `S5_LSR_MSB1.png`, et le fichier `diff_CMP_vers_SHIFT.txt`. Le listing du programme est `03_TESTBENCH/instructions/SHIFT_listing.txt`, et ses résultats attendus sont dans `03_TESTBENCH/expected_results/SHIFT_attendu.txt`.

## 4.8 Limites connues

En ARM, `LSR #0` désigne en réalité un décalage de 32 positions, dont le résultat est zéro. Notre décaleur le traite comme un décalage nul et laisse donc la valeur inchangée. Ce cas est toutefois hors du sous-ensemble demandé, où la quantité va de 0 à 31, et l'assembleur code un opérande sans décalage par LSL #0. Enfin, ASR, ROR, RRX, le décalage par registre et le carry du décaleur ne sont pas réalisés, conformément au guide (§1.4).
