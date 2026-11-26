# 9. Pratique de l'ingénierie : documents E2 à E7

Les documents complets sont dans `06_ENGINEERING_PRACTICE/`. Cette section dit, pour chacun, ce qu'il contient et ce que l'équipe a décidé.

## 9.1 E2 : contribution de l'équipe et intégration

Chaque membre a une partie technique et un document (tableau de la section 1.4). Le travail est entré dans la branche principale par six pull requests : deux pour la vérification, une pour le décalage, une pour BL, une pour la régression de la version intégrée et une pour les documents E5 et E7 de Paniol.

Le problème d'intégration retenu pour E2 est le conflit Git du décalage (section 6.5). En effet, la branche du décalage était partie d'une ancienne version de la branche principale, et sa fusion a touché quatre fichiers partagés. Paniol a ensuite résolu le conflit en gardant les deux contributions. Deux captures de cette fusion sont dans `06_ENGINEERING_PRACTICE/E2_Team_Contribution/`.

## 9.2 E3 : réponse à un défaut déjà publié

Le guide impose un scénario : une version publiée où un BL dont la condition est fausse ne branche pas, mais écrase quand même R14. Notre processeur n'a jamais eu ce défaut. Owen l'a donc reproduit sur une copie volontairement fausse de deux fichiers, `condlogic.vhd` et `top_lab4.vhd`, gardée dans `06_ENGINEERING_PRACTICE/E3_Released_Defect/reproduction/`. Dans cette copie, le signal Link s'ajoute à RegWrite par un OU placé après CondEx.

Sur la copie fausse, la suite BL échoue sur 4 cycles sur 25, tous liés au test B6. Pourtant, aucun de ces écarts ne porte sur le PC : un testbench qui ne comparerait que le PC ne verrait donc rien. Le document E3 donne ensuite la cause, la correction, les tests à relancer, la marche à suivre pour les versions (l'étiquette de la version touchée reste en place, la correction sort sous une nouvelle étiquette) et l'avis aux utilisateurs.

## 9.3 E4 : provenance, licence et diffusion

Le fichier `THIRD_PARTY_AND_PROVENANCE.md` donne l'origine de chaque catégorie de fichiers du dépôt. Quatre éléments ne viennent pas de l'équipe : le bloc `adder.vhd`, la déclaration d'entité de `extend`, et les fichiers `Instructions.txt` et `ExpectedData.txt`. Ils ont été fournis avec l'énoncé du Lab 4. Nos schémas sont adaptés des figures du manuel de Harris et Harris, et chaque schéma le dit.

Comme les droits sur ces éléments ne sont pas établis, Olivier recommande de garder le dépôt complet privé. Par conséquent, la licence MIT est retenue pour les seuls fichiers écrits par l'équipe. Le document traite aussi le cas imposé d'un module HDL public sans licence : sans licence claire, nous ne l'intégrons pas.

## 9.4 E5 : risque de configuration du FPGA

Paniol étudie un contrôleur connecté qui règle l'élément chauffant d'un réservoir. Le programme compare la température à une limite avec CMP, puis écrit l'ordre de chauffe par un STR conditionnel. Si une personne non autorisée installe une configuration FPGA modifiée, le même programme peut écrire cet ordre alors que la condition l'interdit.

Le document compare quatre familles de mesures et les classe par rôle. D'abord, la protection primaire est un bitstream chiffré et authentifié. Ensuite s'y ajoutent la fermeture du JTAG en production, une mise à jour signée et vérifiée avant activation, et le retour à une image connue bonne. Enfin, si une mise à jour échoue, les sorties vers l'actionneur restent inactives.

## 9.5 E6 : coût d'un produit construit autour du processeur

Blandine estime le coût d'un nœud connecté construit autour de notre processeur, pour environ 1000 unités par an. Tous les montants sont en dollars américains. Le coût non récurrent est estimé à 33 400 $. Avec un FPGA XC7A35T, le coût récurrent est de 44,84 $ par unité, dont 77 % pour le FPGA seul : la cible de 30 $ n'est donc pas atteinte.

Le coût effectif par unité dépend beaucoup du volume. Il est de 378,84 $ pour 100 unités, de 78,24 $ pour 1000 et de 51,52 $ pour 5000. C'est pourquoi le document compare quatre alternatives et recommande un FPGA plus petit, le XC7A12T, qui ramène le coût récurrent estimé à 22,78 $. Cependant, cette recommandation a une condition : vérifier, avec le rapport d'utilisation de Vivado, que le processeur tient dans ce FPGA avec au moins 30 % de marge.

## 9.6 E7 : propositions individuelles

Chaque membre a écrit sa propre proposition, avant la comparaison en équipe.

| Membre | Proposition |
|---|---|
| Bienvenu | Bloquer et signaler les instructions que le processeur ne reconnaît pas |
| Paniol | Mesurer le coût du décaleur sur un FPGA Artix-7 et le vérifier par un test exhaustif |
| Owen | Ajouter au testbench un moniteur qui vérifie à chaque cycle les règles valables pour tout programme |
| Blandine | Bloquer toute écriture tant que le reset est actif |
