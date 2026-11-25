"""Génération des programmes de test et des résultats attendus du mini-projet 1.

Pour chaque suite : <SUITE>_instr.txt (programme binaire lu par imem.vhd)
                    <SUITE>_attendu.txt (résultats attendus cycle par cycle lus par tb_mp1.vhd)
                    <SUITE>_listing.txt (programme lisible : adresse, code, assembleur, ID de test)
Les résultats attendus sont calculés par le modèle de référence isa.py AVANT la simulation (guide, §8.2).
Usage : python3 gen_tests.py <dossier_sortie>
"""
import os
import sys
import isa
from isa import dp, mem, br_to

R0, R1, R2, R3, R4, R5, R6, R7, R8, R9 = range(10)
R10, R11, R12, R13, R14 = range(10, 15)


def suite_cmp():
    """C1-C7 (C5 dans la suite SHIFT : le décalage est requis pour construire 0x80000000)."""
    P = []   # (code, assembleur, ID)
    a = lambda w, txt, i="--": P.append((w, txt, i))
    a(dp("ADD", R1, R7, ("#", 5)),  "ADD   R1, R7, #5")
    a(dp("ADD", R2, R7, ("#", 5)),  "ADD   R2, R7, #5")
    a(dp("CMP", 0, R1, ("R", R2)),  "CMP   R1, R2        ; 5 - 5 = 0", "C1")
    a(dp("ADD", R1, R7, ("#", 9)),  "ADD   R1, R7, #9    ; Drapeaux de C1 visibles : 0110", "C1")
    a(dp("ADD", R2, R7, ("#", 4)),  "ADD   R2, R7, #4")
    a(dp("CMP", 0, R1, ("R", R2)),  "CMP   R1, R2        ; 9 - 4 = 5", "C2")
    a(dp("CMP", 0, R2, ("R", R1)),  "CMP   R2, R1        ; Drapeaux de C2 : 0010 ; 4 - 9 = -5", "C3")
    a(dp("SUB", R3, R7, ("#", 1)),  "SUB   R3, R7, #1    ; Drapeaux de C3 : 1000 ; R3 = 0xFFFFFFFF", "C3")
    a(dp("ADD", R4, R7, ("#", 1)),  "ADD   R4, R7, #1")
    a(dp("CMP", 0, R3, ("R", R4)),  "CMP   R3, R4        ; 0xFFFFFFFF - 1 : C = 1 (pas d'emprunt), N = 1", "C4")
    a(dp("ADD", R0, R7, ("#", 0x5A)), "ADD   R0, R7, #0x5A ; Drapeaux de C4 : 1010 ; R0 = 0x5A", "C4")
    a(dp("ADD", R3, R7, ("#", 0xAB)), "ADD   R3, R7, #0xAB ; R3 = 0xAB (valeur distinctive)")
    a(dp("CMP", 0, R1, ("R", R2)),  "CMP   R1, R2        ; aucune écriture : RegWrite = 0", "C6")
    a(dp("ADD", R5, R0, ("#", 0)),  "ADD   R5, R0, #0    ; lit R0 (champ Rd de CMP) : 0x5A", "C6")
    a(dp("ADD", R6, R3, ("#", 0)),  "ADD   R6, R3, #0    ; lit R3 : 0xAB", "C6")
    a(dp("ADD", R1, R7, ("#", 7)),  "ADD   R1, R7, #7")
    a(dp("ADD", R2, R7, ("#", 7)),  "ADD   R2, R7, #7")
    a(dp("CMP", 0, R1, ("R", R2)),  "CMP   R1, R2        ; 7 - 7 : Z = 1", "C7")
    a(dp("ADD", R3, R3, ("#", 1), "EQ"), "ADDEQ R3, R3, #1    ; exécutée : R3 = 0xAC", "C7")
    a(dp("ADD", R3, R3, ("#", 1), "NE"), "ADDNE R3, R3, #1    ; ignorée : RegWrite = 0", "C7")
    a(dp("ADD", R8, R3, ("#", 0)),  "ADD   R8, R3, #0    ; lit R3 : 0xAC", "C7")
    a(dp("CMP", 0, R1, ("R", R7), "NE"), "CMPNE R1, R7        ; condition fausse : drapeaux inchangés", "C7")
    a(dp("ADD", R9, R7, ("#", 0)),  "ADD   R9, R7, #0    ; Drapeaux toujours 0110", "C7")
    return P


def suite_shift():
    """S1-S10 et C5 (Tâche 3). R7 = 0 n'est jamais écrit : il sert de zéro.
    32 instructions : la mémoire d'instructions est pleine (32 mots)."""
    P = []
    a = lambda w, txt, i="--": P.append((w, txt, i))
    # Construction de 0x12345678 (seul un immédiat de 8 bits existe : assemblage octet par octet)
    a(dp("ADD", R1, R7, ("#", 0x12)), "ADD   R1, R7, #0x12")
    a(dp("ADD", R2, R7, ("#", 0x34)), "ADD   R2, R7, #0x34")
    a(dp("ORR", R1, R2, ("R", R1), sh="LSL", shamt=8), "ORR   R1, R2, R1, LSL #8   ; R1 = 0x1234")
    a(dp("ADD", R2, R7, ("#", 0x56)), "ADD   R2, R7, #0x56")
    a(dp("ORR", R1, R2, ("R", R1), sh="LSL", shamt=8), "ORR   R1, R2, R1, LSL #8   ; R1 = 0x123456")
    a(dp("ADD", R2, R7, ("#", 0x78)), "ADD   R2, R7, #0x78")
    a(dp("ORR", R1, R2, ("R", R1), sh="LSL", shamt=8), "ORR   R1, R2, R1, LSL #8   ; R1 = 0x12345678")
    # S1 : LSL #0 renvoie exactement la valeur d'origine
    a(dp("ADD", R3, R7, ("R", R1), sh="LSL", shamt=0), "ADD   R3, R7, R1, LSL #0   ; 0x12345678 inchangé", "S1")
    # S2 : LSL #1
    a(dp("ADD", R2, R7, ("#", 3)), "ADD   R2, R7, #3")
    a(dp("ADD", R4, R7, ("R", R2), sh="LSL", shamt=1), "ADD   R4, R7, R2, LSL #1   ; 3 << 1 = 6", "S2")
    # S3 : LSL multibit et shamt = 31 (cas encouragé par le guide)
    a(dp("ADD", R5, R7, ("#", 3)), "ADD   R5, R7, #3")
    a(dp("ADD", R5, R7, ("R", R2), sh="LSL", shamt=4), "ADD   R5, R7, R2, LSL #4   ; 3 << 4 = 0x30", "S3")
    a(dp("ADD", R9, R7, ("#", 1)), "ADD   R9, R7, #1")
    a(dp("ADD", R10, R7, ("R", R9), sh="LSL", shamt=31), "ADD   R10, R7, R9, LSL #31 ; 1 << 31 = 0x80000000", "S3")
    # S4 : LSR ordinaire
    a(dp("ADD", R6, R7, ("#", 0x20)), "ADD   R6, R7, #0x20")
    a(dp("ADD", R8, R7, ("R", R6), sh="LSR", shamt=1), "ADD   R8, R7, R6, LSR #1   ; 0x20 >> 1 = 0x10", "S4")
    # S5 : LSR avec MSB = 1 : des zéros entrent à gauche (0xC0000000 = erreur ASR)
    a(dp("ADD", R11, R7, ("R", R10), sh="LSR", shamt=1), "ADD   R11, R7, R10, LSR #1 ; 0x80000000 >> 1 = 0x40000000", "S5")
    a(dp("SUB", R12, R7, ("#", 1)), "SUB   R12, R7, #1          ; R12 = 0xFFFFFFFF")
    a(dp("ADD", R13, R7, ("R", R12), sh="LSR", shamt=4), "ADD   R13, R7, R12, LSR #4 ; 0x0FFFFFFF (ASR donnerait 0xFFFFFFFF)", "S5")
    # S6 : tous les bits à 1 sortent du mot
    a(dp("ADD", R13, R7, ("R", R10), s=1, sh="LSL", shamt=1), "ADDS  R13, R7, R10, LSL #1 ; 0x80000000 << 1 = 0 : Z = 1", "S6")
    a(dp("ADD", R13, R7, ("R", R9), sh="LSR", shamt=1), "ADD   R13, R7, R9, LSR #1  ; Drapeaux de S6 : 0100 ; 1 >> 1 = 0", "S6")
    # C5 : dépassement signé (reporté de la suite CMP)
    a(dp("CMP", 0, R10, ("R", R9)), "CMP   R10, R9              ; 0x80000000 - 1 = 0x7FFFFFFF", "C5")
    a(dp("ADD", R13, R7, ("#", 1), "VS"), "ADDVS R13, R7, #1          ; Drapeaux de C5 : 0011 (V = 1, N = 0) : exécutée", "C5")
    a(dp("ADD", R13, R7, ("#", 2), "MI"), "ADDMI R13, R7, #2          ; N = 0 : ignorée (V ne se lit pas sur le signe)", "C5")
    # S7 : AND avec opérande décalé
    a(dp("ADD", R12, R7, ("#", 0xFF)), "ADD   R12, R7, #0xFF")
    a(dp("AND", R13, R1, ("R", R12), sh="LSL", shamt=8), "AND   R13, R1, R12, LSL #8 ; 0x12345678 AND 0xFF00 = 0x5600", "S7")
    # S8 : ORR avec opérande décalé
    a(dp("ORR", R13, R12, ("R", R12), sh="LSL", shamt=8), "ORR   R13, R12, R12, LSL #8 ; 0xFF OR 0xFF00 = 0xFFFF", "S8")
    # S9 : opérations sur registre non décalé (chemin du Lab 4)
    a(dp("ADD", R13, R1, ("R", R2)), "ADD   R13, R1, R2          ; 0x12345678 + 3 = 0x1234567B", "S9")
    a(dp("SUB", R13, R1, ("R", R2)), "SUB   R13, R1, R2          ; 0x12345678 - 3 = 0x12345675", "S9")
    # S10 : chemin immédiat. Les bits 11:4 de ces instructions ressemblent à un champ de décalage
    #       (Rm = R1, LSL #1) : si le décaleur touchait l'immédiat ou la donnée de STR, le résultat changerait.
    a(dp("ADD", R13, R7, ("#", 0x81)), "ADD   R13, R7, #0x81       ; SrcB = ExtImm = 0x81", "S10")
    a(mem("STR", R1, R7, 0x80), "STR   R1, [R7, #0x80]      ; WriteData = 0x12345678 (non décalé)", "S10")
    a(mem("LDR", R14, R7, 0x80), "LDR   R14, [R7, #0x80]     ; adresse 0x80 = ExtImm", "S10")
    a(dp("ADD", R13, R14, ("#", 0)), "ADD   R13, R14, #0         ; relit R14 = 0x12345678", "S10")
    return P


SUITES = {"CMP": (suite_cmp, dict(cmp=True, shift=False, bl=False, sext=False)),
          "SHIFT": (suite_shift, dict(cmp=True, shift=True, bl=False, sext=False))}


def generate(out, name, stage):
    P = SUITES[name][0]()
    prog = [w for w, _, _ in P]
    tr, R, F = isa.run(prog, len(P), **stage)
    # Le programme est linéaire : le cycle k exécute l'instruction k
    ids = [i for _, _, i in P]
    assert [t["PC"] for t in tr] == [4 * k for k in range(len(P))]
    isa.write_program(os.path.join(out, f"{name}_instr.txt"), prog)
    isa.write_expected(os.path.join(out, f"{name}_attendu.txt"), tr, ids, name)
    with open(os.path.join(out, f"{name}_listing.txt"), "w", newline="\r\n") as f:
        f.write(f"Suite {name} - programme et résultats attendus (modèle de référence)\n")
        f.write("Adr   Code      ID    Assembleur                                                              ALUResult NZCV avant RW\n")
        for k, ((w, txt, i), t) in enumerate(zip(P, tr)):
            f.write(f"{4*k:04X}  {w:08X}  {i:<4}  {txt:<70}  {t['ALUResult']:08X}  "
                    f"{isa.flags_str(t['Flags'])}       {t['RegWrite']}\n")
        f.write("Registres à la fin : " + " ".join(f"R{k}={v:X}" for k, v in enumerate(R[:15])) + "\n")
    return P, tr


if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for name, (_, stage) in SUITES.items():
        generate(out, name, stage)
        print("suite", name, "générée")