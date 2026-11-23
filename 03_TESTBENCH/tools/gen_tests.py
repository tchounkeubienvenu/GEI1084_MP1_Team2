"""Generation des programmes de test et des resultats attendus du mini-projet 1.

Pour chaque suite : <SUITE>_instr.txt (programme binaire lu par imem.vhd)
                    <SUITE>_attendu.txt (attendus cycle par cycle lus par tb_mp1.vhd)
                    <SUITE>_listing.txt (programme lisible : adresse, code, assembleur, ID de test)
Les attendus sont calcules par le modele de reference isa.py AVANT la simulation (guide, §8.2).
Usage : python3 gen_tests.py <dossier_sortie>
"""
import os
import sys
import isa
from isa import dp, mem, br_to

R0, R1, R2, R3, R4, R5, R6, R7, R8, R9 = range(10)


def suite_cmp():
    """C1-C7 (C5 dans la suite SHIFT : il faut le decalage pour construire 0x80000000)."""
    P = []   # (code, assembleur, ID)
    a = lambda w, txt, i="--": P.append((w, txt, i))
    a(dp("ADD", R1, R7, ("#", 5)),  "ADD   R1, R7, #5")
    a(dp("ADD", R2, R7, ("#", 5)),  "ADD   R2, R7, #5")
    a(dp("CMP", 0, R1, ("R", R2)),  "CMP   R1, R2        ; 5 - 5 = 0", "C1")
    a(dp("ADD", R1, R7, ("#", 9)),  "ADD   R1, R7, #9    ; Flags de C1 visibles : 0110", "C1")
    a(dp("ADD", R2, R7, ("#", 4)),  "ADD   R2, R7, #4")
    a(dp("CMP", 0, R1, ("R", R2)),  "CMP   R1, R2        ; 9 - 4 = 5", "C2")
    a(dp("CMP", 0, R2, ("R", R1)),  "CMP   R2, R1        ; Flags de C2 : 0010 ; 4 - 9 = -5", "C3")
    a(dp("SUB", R3, R7, ("#", 1)),  "SUB   R3, R7, #1    ; Flags de C3 : 1000 ; R3 = 0xFFFFFFFF", "C3")
    a(dp("ADD", R4, R7, ("#", 1)),  "ADD   R4, R7, #1")
    a(dp("CMP", 0, R3, ("R", R4)),  "CMP   R3, R4        ; 0xFFFFFFFF - 1 : C = 1 (pas d'emprunt), N = 1", "C4")
    a(dp("ADD", R0, R7, ("#", 0x5A)), "ADD   R0, R7, #0x5A ; Flags de C4 : 1010 ; R0 = 0x5A", "C4")
    a(dp("ADD", R3, R7, ("#", 0xAB)), "ADD   R3, R7, #0xAB ; R3 = 0xAB (valeur distinctive)")
    a(dp("CMP", 0, R1, ("R", R2)),  "CMP   R1, R2        ; aucune ecriture : RegWrite = 0", "C6")
    a(dp("ADD", R5, R0, ("#", 0)),  "ADD   R5, R0, #0    ; lit R0 (champ Rd de CMP) : 0x5A", "C6")
    a(dp("ADD", R6, R3, ("#", 0)),  "ADD   R6, R3, #0    ; lit R3 : 0xAB", "C6")
    a(dp("ADD", R1, R7, ("#", 7)),  "ADD   R1, R7, #7")
    a(dp("ADD", R2, R7, ("#", 7)),  "ADD   R2, R7, #7")
    a(dp("CMP", 0, R1, ("R", R2)),  "CMP   R1, R2        ; 7 - 7 : Z = 1", "C7")
    a(dp("ADD", R3, R3, ("#", 1), "EQ"), "ADDEQ R3, R3, #1    ; executee : R3 = 0xAC", "C7")
    a(dp("ADD", R3, R3, ("#", 1), "NE"), "ADDNE R3, R3, #1    ; ignoree : RegWrite = 0", "C7")
    a(dp("ADD", R8, R3, ("#", 0)),  "ADD   R8, R3, #0    ; lit R3 : 0xAC", "C7")
    a(dp("CMP", 0, R1, ("R", R7), "NE"), "CMPNE R1, R7        ; condition fausse : flags inchanges", "C7")
    a(dp("ADD", R9, R7, ("#", 0)),  "ADD   R9, R7, #0    ; Flags toujours 0110", "C7")
    return P


SUITES = {"CMP": (suite_cmp, dict(cmp=True, shift=False, bl=False, sext=False))}


def generate(out, name, stage):
    P = SUITES[name][0]()
    prog = [w for w, _, _ in P]
    tr, R, F = isa.run(prog, len(P), **stage)
    # le programme est lineaire : le cycle k execute l'instruction k
    ids = [i for _, _, i in P]
    assert [t["PC"] for t in tr] == [4 * k for k in range(len(P))]
    isa.write_program(os.path.join(out, f"{name}_instr.txt"), prog)
    isa.write_expected(os.path.join(out, f"{name}_attendu.txt"), tr, ids, name)
    with open(os.path.join(out, f"{name}_listing.txt"), "w", newline="\r\n") as f:
        f.write(f"Suite {name} - programme et resultats attendus (modele de reference)\n")
        f.write("Adr   Code      ID    Assembleur                                                              ALUResult NZCV avant RW\n")
        for k, ((w, txt, i), t) in enumerate(zip(P, tr)):
            f.write(f"{4*k:04X}  {w:08X}  {i:<4}  {txt:<70}  {t['ALUResult']:08X}  "
                    f"{isa.flags_str(t['Flags'])}       {t['RegWrite']}\n")
        f.write("Registres a la fin : " + " ".join(f"R{k}={v:X}" for k, v in enumerate(R[:15])) + "\n")
    return P, tr


if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for name, (_, stage) in SUITES.items():
        generate(out, name, stage)
        print("suite", name, "generee")
