# THIRD_PARTY_AND_PROVENANCE — GEI1084 MP1, Team 2

Ce fichier répond à E4.2 (tableau de provenance). Il recense l'origine de chaque catégorie d'artefact du dépôt,
qui l'a créé, s'il a été modifié, et ce que l'équipe a le droit d'en faire.

Sources utilisées pour établir la provenance :
- énoncé du Devoir | Laboratoire 4 (GEI1084, A26), section « Fichiers fournis » et Annexe A ;
- énoncé du mini-projet 1 (Guide étudiant GEI1084 MP1, A26) ;
- historique Git du dépôt (tags `baseline-lab4`, `tache1-schema`, `tache2-cmp`, branches `feat/*`) ;
- mentions de source déjà présentes dans les schémas (Harris & Harris, *Digital Design and Computer Architecture, ARM Edition*).

> Les membres de l'équipe ne sont pas juristes. Lorsque les droits ne sont pas établis par un document écrit,
> nous les considérons comme **non acquis** (voir E4_Licence_Diffusion.md).

## Tableau de provenance

| Artefact | Origine | Créé par l'équipe ? | Modifié ? | Statut de redistribution | L'équipe peut-elle le licencier ? | Action requise |
|---|---|---|---|---|---|---|
| HDL baseline Lab 4 — blocs écrits par l'équipe (`alu32_flags`, `maindec`, `aludec`, `condcheck`, `condlogic`, `imem`, `datapath`, `top_lab4`, registres, mux…) | Écrits par l'équipe dans les Labs 1 à 4, en suivant l'architecture monocycle du manuel Harris & Harris (ch. 7) présentée au cours | Oui (structure et noms inspirés du manuel) | Oui (MP1) | Interne au cours ; diffusion publique possible seulement pour le code réellement écrit par l'équipe | Oui pour l'écriture propre à l'équipe ; non pour ce qui reproduirait le code du manuel | Attribuer la source d'architecture (Harris & Harris, ch. 7) dans les en-têtes et le README ; vérifier qu'aucun fichier n'est une copie textuelle du manuel avant toute diffusion publique |
| `adder.vhd` | Fourni par l'enseignant (Annexe A.1 de l'énoncé du Lab 4, « bloc de référence fourni, comme dans l'énoncé original ») | Non | Non | Non établi (matériel de cours, issu de l'énoncé original) | Non | Conserver avec la mention « fourni par l'enseignant, GEI1084 » ; exclure de toute diffusion publique |
| Déclaration d'entité `extend` | Fournie par l'enseignant (Annexe A.2) ; architecture écrite par l'équipe | Partiellement (architecture seulement) | Non (MP1) | Entité : non établi ; architecture : équipe | Architecture seulement | Mentionner que l'interface vient de l'énoncé |
| `Instructions.txt`, `ExpectedData.txt` (Lab 4) | Fournis par l'enseignant (« Fichiers fournis ») | Non | Non | Non établi (matériel de cours) | Non | Conserver pour la régression R1-R7 ; exclure de toute diffusion publique |
| Modifications CMP HDL (`aludec`, `condlogic`, `top_lab4`) | Équipe (tag `tache2-cmp`) | Oui | — | Équipe | Oui | Indiquer « MP1 : CMP » en commentaire (déjà fait dans le code) |
| Modifications Shift HDL (`shifter.vhd`, `datapath.vhd`) | Équipe (branche `feat/shift`) | Oui | — | Équipe | Oui | Aucune, sauf vérification de non-copie |
| Modifications BL HDL (`maindec`, `datapath`, `top_lab4`) | Équipe (branche `feat/bl`) | Oui | — | Équipe | Oui | À confirmer lorsque le code BL est fusionné |
| Ajouts testbench (`tb_mp1`, `tb_shift`, `tb_debug_essai1`, fichiers d'instructions et de résultats attendus MP1, `gen_tests.py`) | Équipe | Oui | — | Équipe | Oui | Aucune |
| Diagrammes (`05_ARCHITECTURE/`) | Schéma de base dessiné par l'équipe (tag `tache1-schema`), **adapté** des figures 7.13, 7.14 et 7.16 de Harris & Harris ; schémas Shift, BL et intégré dérivés de ce schéma, générés avec une IAg puis vérifiés par l'équipe (voir AI_USE_DECLARATION.md) | Oui (dessin) ; architecture représentée d'après le manuel | Oui | Usage interne et académique avec attribution ; diffusion publique à éviter tant que le statut d'une adaptation de figure n'est pas vérifié | Dessin seulement, pas l'architecture du manuel | Conserver la mention « adapté de Harris & Harris, fig. 7.13, 7.14, 7.16 » sur chaque figure (déjà présente) |
| Code externe éventuel | Aucun code externe intégré à ce jour | — | — | — | — | Si un code externe est ajouté : l'inscrire ici avec sa licence avant intégration |
| README, rapport, documents E2-E7, présentation | Équipe, avec assistance IAg (niveau 4 autorisé) | Oui | — | Équipe | Oui | Citer les sources (manuel, énoncés) dans les références ; déclarer l'usage IAg |
| Contenu assisté par IAg | Claude (Anthropic) et tout autre outil déclaré par les membres : schémas Shift, BL et intégré, tableau d'impact, documents E4 (niveau 4 autorisé par le guide MP1, section 2) | Oui (sorties vérifiées et intégrées par l'équipe) | Oui | Équipe | Oui | Déclarer chaque usage dans `00_README/AI_USE_DECLARATION.md` (outil, activités, vérification) |
| Énoncés et guides du cours (PDF MP1, Lab 4, gabarits de remise) | Enseignant, UQTR | Non | Non | Non établi (matériel de cours) | Non | Ne pas inclure dans le dépôt public ; y faire référence seulement |

## Points à confirmer par l'équipe

1. Aucun fichier HDL du dossier `02_HDL/baseline_lab4/` n'a été copié tel quel du manuel ou du site compagnon du manuel. Si c'est le cas pour un fichier, changer sa ligne : « Créé par l'équipe : Non », « Peut licencier : Non ».
2. Les fichiers `flag_logic.vhd`, `mux2.vhd`, `mux4.vhd`, `flopr.vhd`, `flopenr.vhd`, `adder_n.vhd` ont bien été écrits par l'équipe (et non fournis par l'enseignant).
