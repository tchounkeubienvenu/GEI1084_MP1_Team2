# 3. Ajout de l'instruction CMP

Cette section présente la première extension, l'instruction CMP, ajoutée pendant la Tâche2.

## 3.1 Ce que CMP doit faire

L'instruction CMP compare deux opérandes. Pour cela, elle calcule la différence Rn − Src2, met à jour les quatre indicateurs N, Z, C et V, puis jette le résultat. Aucun registre n'est donc écrit. Comme toute instruction ARM, CMP respecte aussi sa condition : si la condition est fausse, rien ne change, pas même les indicateurs.

Le guide impose le codage du cours : une instruction de traitement de données avec Funct(4 downto 1) = 1010 et S = 1. Par exemple, `CMP R1, R2` s'écrit 0xE1510002. Le champ Rd vaut 0, car il n'est pas utilisé.

## 3.2 Ce que faisait le processeur du Lab 4

Avant toute modification, nous avons exécuté la suite de tests CMP sur le processeur du Lab 4. Le décodeur ALU ne connaissait pas le code 1010. Il tombait donc dans le cas `when others` et gardait ses valeurs par défaut : une addition (ALUControl = 00) et aucun indicateur à sauver (FlagW = 00). Le décodeur principal, de son côté, voyait une instruction de traitement de données ordinaire, et il activait RegW.

Par conséquent, trois choses étaient fausses. D'abord, le processeur faisait une addition là où CMP demande une soustraction. Ensuite, il écrivait la somme dans R0 (le champ Rd de CMP). Enfin, il ne mettait jamais les indicateurs à jour. Sur la base, la suite CMP a ainsi échoué sur 21 cycles sur 23. Cette exécution est notre preuve « avant » : chacun des six tests de la suite y a au moins un cycle en erreur.

## 3.3 Réponses aux questions du guide (§7.2)

1. Quelle opération ALU existante est réutilisée ? La soustraction, avec ALUControl = 01. C'est exactement l'opération de SUB : l'ALU calcule Rn + (non Src2) + 1. Aucun comparateur n'est donc ajouté, car l'ALU du laboratoire 1 calcule déjà la différence et les quatre indicateurs.

2. Quels indicateurs sont affectés ? Les quatre : N, Z, C et V. Le décodeur ALU donne donc FlagW = 11. Un SUBS modifie d'ailleurs les mêmes indicateurs.

3. Pourquoi faut-il supprimer l'écriture dans le banc de registres ? Parce que la différence n'est pas un résultat architectural de CMP. En effet, si elle était écrite, le registre désigné par le champ Rd (R0 en pratique) serait écrasé, alors que le programme ne l'a pas demandé. Le test C6 vérifie ce point.

4. Quelle information de contrôle doit différer d'un SUB ordinaire ? Un SUBS et un CMP produisent les mêmes signaux ALUControl = 01 et FlagW = 11. La seule différence est donc l'écriture du résultat. C'est pourquoi nous avons ajouté un signal NoWrite, produit par le décodeur ALU, qui vaut 1 pour CMP et 0 pour toutes les autres instructions. La logique conditionnelle s'en sert ensuite pour bloquer RegWrite. C'est la solution de l'exemple 7.2 du manuel de Harris et Harris (section 7.3.3, figure 7.16 et tableau 7.4, pages 402 à 404).

5. Que deviennent les indicateurs si la condition est fausse ? Ils ne changent pas. En effet, la logique conditionnelle du Lab 4 calcule déjà FlagWrite = FlagW · CondEx. Si CondEx = 0, alors FlagWrite = 00 et les registres des indicateurs gardent leur valeur. CMP profite ainsi de ce mécanisme sans aucun changement. Le dernier cas du test C7 (CMPNE avec Z = 1) le montre : les indicateurs restent à 0110.

6. Quels blocs restent inchangés ? Tout le chemin de données (`datapath.vhd` et ses blocs : ALU, banc de registres, Extend, mémoires, multiplexeurs, chemin du PC), le décodeur principal, la PC logic, `condcheck` et les registres des indicateurs. Au total, trois fichiers seulement sont modifiés : `aludec.vhd`, `condlogic.vhd` et `top_lab4.vhd`, qui relie le nouveau signal.

## 3.4 Modules touchés

| Module | Changement | Pourquoi |
|---|---|---|
| `aludec.vhd` | Nouvelle sortie NoWrite ; nouveau cas `when "1010"` avec S = 1 : ALUControl = 01, FlagW = 11, NoWrite = 1 | Reconnaître CMP et donner ses commandes |
| `condlogic.vhd` | Nouvelle entrée NoWrite ; RegWrite = RegW · CondEx · ¬NoWrite | Bloquer l'écriture de Rd pour CMP |
| `top_lab4.vhd` | Nouveau signal NoWrite entre `aludec` et `condlogic` | Relier les deux modules |

## 3.5 Extraits HDL

Décodeur ALU (`aludec.vhd`) :

```vhdl
when "1010" =>                       -- MP1 : CMP (S = 1)
  if Funct(0) = '1' then
    ALUControl <= "01";              -- meme soustraction que SUB : Rn - Src2
    FlagW      <= "11";              -- N, Z, C et V sont mis a jour
    NoWrite    <= '1';               -- le resultat n'est pas ecrit dans Rd
  end if;
```

Logique conditionnelle (`condlogic.vhd`) :

```vhdl
RegWrite <= RegW and CondEx_i and not NoWrite;
```

Enfin, la valeur par défaut `NoWrite <= '0'`, placée en tête du processus, garantit que toutes les autres instructions écrivent normalement leur résultat.

## 3.6 Validation

Les résultats attendus ont été calculés avant la simulation, avec un modèle de référence écrit à partir de la sémantique ARM (`03_TESTBENCH/tools/isa.py`). Ce modèle reproduit d'abord exactement les 20 résultats du Lab 4, ce qui confirme qu'il décrit bien notre processeur. Ensuite, le testbench `tb_mp1` compare, à chaque cycle, sept signaux : PC, ALUResult, WriteData, Flags, RegWrite, MemWrite et PCSrc.

| Test | Situation | Attendu | Observé | Statut |
|---|---|---|---|---|
| C1 | R1 = 5, R2 = 5 | Différence 0 ; NZCV = 0110 ; RegWrite = 0 | Conforme | PASS |
| C2 | R1 = 9, R2 = 4 | Différence 5 ; NZCV = 0010 | Conforme | PASS |
| C3 | R2 = 4, R1 = 9 | Différence 0xFFFFFFFB ; NZCV = 1000 | Conforme | PASS |
| C4 | R3 = 0xFFFFFFFF, R4 = 1 | Différence 0xFFFFFFFE ; NZCV = 1010 (C = 1, pas d'emprunt, alors que N = 1) | Conforme | PASS |
| C5 | 0x80000000 − 1 | La constante 0x80000000 demande le décalage : le test est dans la suite SHIFT | Conforme (section 4.7) | PASS |
| C6 | R0 = 0x5A, R3 = 0xAB, puis CMP | RegWrite = 0 ; R0 et R3 relus intacts | Conforme | PASS |
| C7 | CMP R1, R2 avec 7 et 7, puis ADDEQ, ADDNE, puis CMPNE | ADDEQ exécutée (R3 = 0xAC) ; ADDNE ignorée ; CMPNE ignorée et indicateurs inchangés | Conforme | PASS |

Le résultat du test C4 surprend à première vue : il est négatif (N = 1), et pourtant C = 1. En effet, pour une soustraction, C = 1 signifie qu'il n'y a pas eu d'emprunt : vu comme un nombre non signé, 0xFFFFFFFF est plus grand que 1. La même comparaison donne donc « plus petit » en signé (LT) et « plus grand » en non signé (HI). Ce test distingue ainsi un processeur qui calcule C correctement d'un processeur qui recopierait le bit de signe.

Enfin, après l'ajout de CMP, le programme du Lab 4 donne toujours 20 instructions vérifiées sur 20, sans erreur.

Les preuves sont dans `04_RESULTS/CMP/` (journaux de simulation et captures), dans `03_TESTBENCH/instructions/CMP_listing.txt` et dans `03_TESTBENCH/expected_results/CMP_attendu.txt`.

## 3.7 Limite connue

La PC logic n'a pas été modifiée. Elle calcule PCS = ((Rd = 15) · RegW) + Branch à partir de RegW, le signal pris avant la logique conditionnelle : NoWrite n'y agit donc pas. Par conséquent, un CMP codé avec un champ Rd égal à 15 activerait PCS. Cependant, ce codage n'est pas valide en ARM (le champ Rd de CMP doit valoir 0), et l'assembleur ne le produit pas. C'est pourquoi nous avons gardé la structure du manuel et noté cette limite.
