# Tableau d'impact des modules — GEI1084 MP1, Team 2

Ce tableau relie chaque module VHDL de `02_HDL/final_design/` aux trois extensions (CMP, Shift, BL).
Il correspond aux schémas de `05_ARCHITECTURE/` (CMP, SHIFT, BL, final_integrated).

Légende : **M** = modifié par l'extension · **N** = nouveau · **R** = réutilisé sans modification · — = non concerné

## Tableau principal

| Module | Rôle Lab 4 | Action MP1 | CMP | Shift | BL | Détail de la modification |
|---|---|---|---|---|---|---|
| `alu32_flags` (ALU) | existant | inchangé | R | R | R | CMP réutilise la soustraction (ALUControl = 01) ; BL réutilise l'addition PC+8 + ExtImm du branchement B |
| `aludec` (ALU decoder) | existant | modifié | M | — | — | Nouveau cas `Funct(4:1) = 1010` avec S = 1 : ALUControl = 01, FlagW = 11, nouvelle sortie `NoWrite = 1` |
| `maindec` (Main decoder) | existant | modifié | — | — | M | Nouvelle entrée `Instr(24)` (bit L) et nouvelle sortie `BL` = 1 si Op = 10 et L = 1 ; RegW = 1 pour BL (B garde RegW = 0) |
| `condlogic` (Condition logic) | existant | modifié | M | — | R | Nouvelle entrée `NoWrite` ; `RegWrite = RegW · CondEx · ¬NoWrite`. BL réutilise sans changement le masquage par CondEx de RegWrite et PCSrc |
| `datapath` | existant | modifié | — | M | M | Shift : instance `dec` entre `WriteData_i` (RD2) et `srcbmux`. BL : ajout de `wa3mux` et `wd3mux` devant le banc de registres |
| `regfile` (Register file) | existant | inchangé (entrées A3/WD3 désormais alimentées par des mux) | — | — | R | Le module n'est pas modifié ; seules ses entrées A3 et WD3 viennent de `wa3mux` / `wd3mux` |
| `shifter` | absent | nouveau | — | N | — | LSL / LSR immédiat combinatoire : A = RD2, Sh = Instr(6:5), Shamt = Instr(11:7), RegSh = Instr(4), Y = `ShiftedRD2` |
| `pclogic` (PC logic) | existant | inchangé | — | — | R | Le Branch de maindec produit déjà PCS pour B ; BL l'utilise tel quel |
| PC (`flopr`), `adder` ×2 | existant | inchangé | — | — | R | PCPlus4 est maintenant aussi envoyé à `wd3mux` ; PCPlus8 reste la lecture de R15 |
| `top_lab4` (contrôleur + câblage) | existant | modifié | M | — | M | CMP : signal `NoWrite`, ports ajoutés aux composants `aludec` et `condlogic`, port maps `ad` et `cl`. BL : `Instr_i(24)` envoyé à `md` (maindec), signal `BL` vers le datapath |

## Mux du datapath

| Instance | Statut | Entrées | Sélection | Extension |
|---|---|---|---|---|
| `srcbmux` | existant, entrée 0 modifiée | 0 : `ShiftedRD2` (avant : `WriteData_i`) · 1 : `ExtImm` (inchangé) | `ALUSrc` | Shift |
| `wa3mux` | nouveau (`mux2`, 4 bits) | 0 : `Instr(15:12)` · 1 : `"1110"` (R14) | `BL` | BL |
| `wd3mux` | nouveau (`mux2`, 32 bits) | 0 : `Result_i` · 1 : `PCPlus4` | `BL` | BL |
| `pcmux` | existant, inchangé | 0 : `PCPlus4` · 1 : `Result_i` (toujours direct, pas via `wd3mux`) | `PCSrc` | — |
| `resmux`, `ra1mux`, `ra2mux` | existants, inchangés | — | — | — |

## Modules inchangés

`imem`, `dmem`, `extend`, `condcheck`, `flopenr` (registres de flags), `flag_logic`, `mux2`, `mux4`, `adder_n`, `regfile`, `alu32_flags`, `pclogic`.

## Chemins préservés (à revalider par la régression R1-R7)

- Chemin immédiat : `ExtImm → srcbmux (entrée 1) → SrcB` — non touché par le shifter.
- Donnée de STR : `WriteData_i → dmem (WD)` — non décalée.
- Branchement ordinaire B : `R15 = PC+8 → ALU + ExtImm → Result_i → pcmux` — réutilisé par BL ; B ne modifie jamais R14 (BL = 0, RegW = 0).
- Exécution conditionnelle : `CondEx` masque toujours FlagWrite, RegWrite, MemWrite et PCSrc pour toutes les instructions.
