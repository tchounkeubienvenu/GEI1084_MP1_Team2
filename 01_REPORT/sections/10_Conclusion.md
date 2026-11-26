# 10. Conclusions et limites

Cette section porte sur la version `v1.0.0` du processeur.

## 10.1 Ce que nous avons obtenu

Le processeur du Lab 4 exécute maintenant CMP, les décalages LSL et LSR, et BL. Les 32 tests demandés par le guide réussissent, et le programme du Lab 4 donne toujours 20 instructions vérifiées sur 20.

## 10.2 Ce que nous retenons

Tous nos résultats attendus ont été calculés avant la simulation. Nous avons aussi vérifié que les suites échouent sur le processeur sans l'extension : la suite CMP échoue sur 21 cycles sur 23, et la suite SHIFT sur 27 cycles sur 32. Ces échecs montrent donc que les tests détectent bien l'absence de chaque extension.

Un test de branchement doit comparer le PC. En effet, le défaut d'extension de signe laissait tous les registres corrects, parce que la mémoire d'instructions relisait quand même le bon mot. Seule la comparaison du PC à chaque cycle l'a montré (section 7.6).

Quand la condition d'un BL est fausse, le PC peut être juste alors que R14 est écrasé. Notre test B6 relit donc R14 après le BL. Le document E3 montre ce défaut sur une copie volontairement fausse du processeur.

L'indicateur C ne se lit pas comme un signe. En effet, après une soustraction, C = 1 veut dire qu'il n'y a pas eu d'emprunt : le test C4 a un résultat négatif et pourtant C = 1 (section 3.6).

La branche du décalage était partie d'une ancienne version de la branche principale, et sa fusion a produit un conflit dans quatre fichiers. Nous avons ensuite adopté une règle : mettre chaque branche à jour avant de commencer à travailler, puis avant d'ouvrir une pull request.

La version de l'outil compte aussi : le testbench du programme du Lab 4 ne se compile pas dans Vivado 2017.4. Nous avons donc fait la régression finale avec une seule version, Vivado 2022.2.

## 10.3 Les limites du processeur

- Les décalages ASR, ROR et RRX et le décalage par registre ne sont pas réalisés. Avec ces codages, l'opérande passe sans être décalé (section 4.8).
- Le décaleur ne produit pas de retenue (section 4.3). Un LSR #0 laisse l'opérande inchangé (section 4.8).
- BX et BLX ne sont pas réalisés. Le retour d'un sous-programme se fait par `ADD R15, R14, #0`.
- La PC logic lit RegW, le signal pris avant la logique conditionnelle. Un CMP codé avec un champ Rd égal à 15 changerait donc le PC. Ce codage n'est pas valide en ARM (section 3.7).
- La mémoire d'instructions contient 32 mots. Un programme de test ne peut donc pas dépasser 32 instructions.

## 10.4 Les limites de la vérification

- Le modèle de référence a été écrit par l'équipe. Une erreur présente à la fois dans le modèle et dans le code VHDL ne serait pas détectée. Les valeurs les plus délicates ont donc aussi été vérifiées à la main (section 7.8).
- Les registres ne sont pas des sorties du processeur. Nous vérifions leur contenu en les relisant avec une instruction, par exemple `ADD Rx, R14, #0` pour R14.
- La mémoire de données n'est pas observée directement. Ses écritures sont vérifiées par une relecture.
- Pendant le reset, seul le PC est remis à zéro, et l'instruction de l'adresse 0 s'exécute déjà. Nos programmes de test en tiennent compte (section 7.8).
