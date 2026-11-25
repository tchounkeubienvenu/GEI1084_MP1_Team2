# E4 — Licence, attribution et pratique professionnelle de diffusion — Team 2

Ce document couvre E4.3 à E4.6. Le tableau de provenance (E4.2) est dans `THIRD_PARTY_AND_PROVENANCE.md`.

## 1. Attribution et redistribution (E4.3)

Le dépôt contient quatre catégories d'artefacts qui n'ont pas le même statut.

| Catégorie | Exemples | Ce que nous faisons |
|---|---|---|
| Matériel fourni par le cours | `adder.vhd`, entité `extend`, `Instructions.txt`, `ExpectedData.txt`, énoncés PDF | **Attribution** (« fourni par l'enseignant, GEI1084, UQTR, A26 ») ; conservé dans le dépôt privé pour la reproductibilité ; **exclu de toute diffusion publique** |
| Architecture du manuel | Datapath et contrôleur monocycle de Harris & Harris, ch. 7 ; figures 7.13, 7.14, 7.16 | **Attribution** dans chaque figure, dans le README et dans le rapport. Nous ne revendiquons pas l'architecture, seulement notre implémentation et notre dessin |
| Travail de l'équipe | HDL des Labs 1-4 écrit par l'équipe, extensions CMP / Shift / BL, bancs de test, scripts, rapport | Propriété de l'équipe ; licenciable (section 3) |
| Contenu produit avec une IAg | Schémas Shift / BL / intégré, tableau d'impact, textes | Déclaré dans `00_README/AI_USE_DECLARATION.md` ; vérifié par l'équipe avant intégration ; traité comme travail de l'équipe |

Règles appliquées :
- **Conservation des mentions** : un fichier fourni garde son origine en en-tête ; on ne la remplace jamais par les noms de l'équipe.
- **Pas de revendication non établie** : un fichier fourni ou une figure adaptée n'est jamais placé sous la licence de l'équipe.
- **Exclusion plutôt que pari** : si un doute persiste sur un fichier, il reste hors de toute version publique.

## 2. Stratégie de diffusion (E4.4)

| Option | Avantages | Problèmes pour notre dépôt | Verdict |
|---|---|---|---|
| A. Dépôt public complet | Visibilité maximale, portfolio | Publierait `adder.vhd`, les fichiers d'instructions et de résultats, les énoncés et des figures adaptées d'un manuel, dont les droits **ne sont pas établis**. Publierait aussi une solution réutilisable par d'autres cohortes | Rejeté |
| B. Sous-ensemble public | Montre le travail réellement détenu par l'équipe | Demande un tri fichier par fichier et des instructions pour obtenir les fichiers exclus ; le HDL de base suit de près la structure du manuel | Possible plus tard, après tri |
| C. Dépôt complet privé / restreint | Correction et traçabilité complètes (enseignant et équipe) ; aucun droit présumé | Pas de visibilité publique | **Retenu** |

**Choix : option C pour la remise, avec l'option B comme évolution possible.**

Justification par la provenance : plusieurs artefacts nécessaires à la reproduction (bloc `adder.vhd`, fichiers de test du Lab 4, figures adaptées) ne nous appartiennent pas et leur statut de redistribution n'est pas établi. Un dépôt privé, partagé seulement avec l'enseignant, permet de remettre un projet reproductible sans redistribuer ces éléments. Si un membre veut plus tard un portfolio public, il publiera un **sous-ensemble** limité aux lignes « Peut licencier : Oui » du tableau de provenance. Les fichiers exclus seront remplacés par une note : « fichier fourni dans le cadre du cours GEI1084, non redistribué ».

## 3. Choix de licence (E4.5)

**Licence choisie : MIT**, appliquée **uniquement aux fichiers créés par l'équipe** (lignes « Peut licencier : Oui » du tableau de provenance).

| Aspect | Ce que prévoit la licence MIT |
|---|---|
| Permissions | Utiliser, copier, modifier, fusionner, publier, distribuer, sous-licencier et vendre le logiciel |
| Condition (attribution) | La mention de copyright et le texte de la licence doivent accompagner toute copie ou partie substantielle |
| Exclusion de garantie | Le logiciel est fourni « tel quel », sans garantie ; les auteurs ne sont pas responsables des dommages |
| **Portée** | Seulement les fichiers listés comme créés par l'équipe. Elle **ne couvre pas** `adder.vhd`, l'entité `extend`, `Instructions.txt`, `ExpectedData.txt`, les énoncés, ni l'architecture du manuel représentée dans les figures |

Pourquoi MIT plutôt qu'une autre licence : elle est courte, connue et permissive, et elle exige seulement de garder la mention d'auteur. Une licence BSD aurait le même effet pratique. Une licence copyleft (GPL) imposerait aux réutilisateurs de publier leurs modifications, ce qui n'apporte rien à un projet académique.

Mise en œuvre de la portée : un fichier `LICENSE` à la racine **ne suffit pas**, car il laisserait croire que tout le dépôt est sous MIT. Nous ajoutons donc :
- dans `LICENSE`, une ligne d'en-tête : « S'applique uniquement aux fichiers listés comme créés par l'équipe dans 06_ENGINEERING_PRACTICE/E4_Provenance_License/THIRD_PARTY_AND_PROVENANCE.md » ;
- dans chaque fichier fourni, un en-tête « Fourni par l'enseignant, GEI1084 — non couvert par la licence de l'équipe ».

## 4. Cas imposé : HDL public sans licence claire (E4.6)

**Scénario.** Nous trouvons sur un dépôt public un module HDL utile (par exemple un shifter), sans fichier de licence.

**Pourquoi « visible publiquement » ne veut pas dire « libre à copier ».**
- Le droit d'auteur protège un code dès sa création, sans enregistrement. Sans licence, l'auteur garde tous ses droits par défaut : copier, modifier ou redistribuer demande sa permission.
- La visibilité sur GitHub permet de consulter le code (et de le « forker » sur la plateforme), mais ne donne pas le droit de l'intégrer, de le relicencier ou de le remettre comme travail évalué.
- Copier ce code dans un projet noté poserait aussi un problème d'intégrité académique, en plus du problème de droits.

**Comment vérifier les droits.**
1. Chercher un fichier `LICENSE`, `COPYING` ou `NOTICE`, une mention dans le README, et des en-têtes de licence dans les fichiers.
2. Vérifier si le code est lui-même copié d'une autre source (manuel, autre dépôt) qui aurait sa propre licence.
3. Si rien n'est trouvé : écrire à l'auteur pour demander une licence ou une autorisation écrite, et conserver la réponse.

**Si l'incertitude demeure.** Nous **n'intégrons pas** le code. Nous pouvons nous en servir comme référence d'idées générales, puis faire une **réimplémentation indépendante** à partir de la spécification (ici, l'énoncé MP1 et le manuel), et la documenter. Le code externe n'est jamais copié dans le dépôt.

**Dans notre projet.** Aucun code externe n'a été intégré : le shifter (`shifter.vhd`) a été écrit par l'équipe à partir de l'énoncé.

## 5. Déclaration d'utilisation de l'IAg

La déclaration complète est dans `00_README/AI_USE_DECLARATION.md`. Conformément au niveau 4 autorisé par le guide MP1 (section 2), elle indique l'outil, les activités réalisées et la vérification faite par l'équipe.

**Remarque.** Le modèle `AI_USE_DECLARATION_FR.md` fourni dans le dossier étudiant est celui du **niveau 1**. Il contredit le guide officiel (niveau 4). Nous avons suivi le guide, qui est l'énoncé officiel selon le README du dossier étudiant.
