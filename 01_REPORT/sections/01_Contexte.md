# 1. Contexte et objectifs

Notre rapport présente le travail ce notre équipe 2 pour le mini-projet 1 du cours GEI1084.

## 1.1 Le point de départ

Ce mini-projet est la suite directe du laboratoire 4, que nous appelons « Lab 4 » dans ce rapport. Au Lab 4, nous avons en effet réalisé et validé un processeur ARM monocycle. Ce processeur exécute les instructions ADD, SUB, AND, ORR, LDR, STR et B, avec l'exécution conditionnelle. Il est décrit à la section 2.

Le guide nous demande de faire évoluer ce processeur sans le remplacer. Nous sommes donc partis de notre propre code du Lab 4, que nous avons gardé intact dans le dossier `02_HDL/baseline_lab4/`. Ainsi, toutes les modifications sont faites dans une copie, le dossier `02_HDL/final_design/`.

## 1.2 Ce qu'il fallait ajouter

Le mini-projet nous demande trois extensions :

- l'instruction CMP, qui compare deux valeurs et met à jour les indicateurs, sans écrire de registre ;
- un deuxième opérande registre décalé, vers la gauche (LSL) ou vers la droite (LSR), pour les instructions ADD, SUB, AND et ORR ;
- l'instruction BL, un branchement qui garde l'adresse de retour dans le registre R14.

Il fallait aussi montrer, par une régression, que les fonctions du Lab 4 marchent toujours après ces ajouts.

Certaines fonctions sont hors de la portée du projet (guide, section 1.4) : les décalages ASR, ROR et RRX, le décalage par registre, la retenue issue du décaleur, BX, BLX, les exceptions et le pipeline. Nous ne les avons donc pas réalisées.

## 1.3 Notre démarche

Nous avons ajouté les extensions une par une, dans l'ordre du guide : CMP, puis le décalage, puis BL. Pour chaque extension, nous avons suivi les mêmes étapes :

1. Lire le code du Lab 4 pour trouver les blocs à réutiliser et les blocs à modifier.
2. Écrire un programme de test et calculer ses résultats attendus avant la simulation, avec un modèle de référence.
3. Vérifier que ce programme échoue sur le processeur sans l'extension. Nous l'avons fait par simulation pour CMP et pour le décalage, et avec le modèle de référence pour BL.
4. Modifier le processeur, puis vérifier que le programme réussit.
5. Relancer les anciens tests, pour vérifier que rien n'a été cassé.

Pourquoi l'étape 3 ? Elle sert à vérifier les tests eux-mêmes : en effet, un programme qui réussirait aussi sans l'extension ne prouverait rien.

## 1.4 L'organisation de l'équipe

L'équipe compte cinq membres. Chacun a une partie technique et un document de pratique de l'ingénierie.

| Membre | Partie technique | Document |
|---|---|---|
| Bienvenu | Instruction CMP, intégration du dépôt, régression finale | E1 et E2 |
| Paniol | Décalage LSL et LSR | E5 |
| Owen | Instruction BL et extension de signe | E3 |
| Blandine | Vérification, régression du Lab 4 et cas de diagnostic | E6 |
| Olivier | Schémas d'architecture et tableau d'impact des modules | E4 |

Chaque membre a aussi écrit sa propre proposition pour E7. Le travail s'est fait dans un dépôt Git. D'abord, la base du Lab 4 et CMP ont été placés dans la branche principale. Ensuite, chaque membre a travaillé sur sa propre branche, et son travail est entré dans la branche principale par une pull request. Le détail des contributions et des relectures est dans le document E2.

## 1.5 Le plan du rapport

La section 2 décrit le processeur du Lab 4. Les sections 3, 4 et 5 présentent CMP, le décalage et BL, et la section 6 le processeur intégré. La section 7 porte sur la vérification, la régression et un cas de diagnostic. La section 8 explique comment refaire nos simulations, la section 9 résume les documents E2 à E7, et enfin la section 10 donne nos conclusions et les limites du travail.
