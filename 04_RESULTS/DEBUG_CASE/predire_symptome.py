"""Cas de diagnostic (Blandine, Tache5) : prediction de la sortie console de tb_debug
sur le processeur actuel (extend SANS extension de signe) et sur le processeur corrige.
Usage (depuis ce dossier) : python3 predire_symptome.py
Ecrit DEBUG_prediction.txt."""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "03_TESTBENCH", "tools"))
import isa          # noqa: E402
import gen_tests    # noqa: E402

CHAMPS = ("PC", "ALUResult", "WriteData", "Flags", "RegWrite", "MemWrite", "PCSrc")


def ligne(n, t, att, ident):
    s = (f"{ident:<4} cycle {n} : PC={t['PC']:08X} Instr={t['Instr']:08X} ALUResult={t['ALUResult']:08X} "
         f"WriteData={t['WriteData']:08X} NZCV={isa.flags_str(t['Flags'])} CondEx={t['CondEx']} "
         f"RegWrite={t['RegWrite']} MemWrite={t['MemWrite']} PCSrc={t['PCSrc']}")
    err = False
    for k in CHAMPS:
        if t[k] != att[k]:
            err = True
            v = isa.flags_str(att[k]) if k == "Flags" else (f"{att[k]:08X}" if k in ("PC", "ALUResult", "WriteData") else str(att[k]))
            s += f" | {'NZCV' if k == 'Flags' else k} attendu {v}"
    return s + ("  ERREUR" if err else "  OK"), err


def main():
    P = gen_tests.suite_debug()
    prog = [w for w, _, _ in P]
    ids = {4 * k: i for k, (_, _, i) in enumerate(P)}
    base = dict(cmp=True, shift=False, bl=False)
    att, Ra, _ = isa.run(prog, 6, sext=True, **base)
    out = ["Cas de diagnostic - prediction de la console de tb_debug (modele de reference isa.py)", ""]
    for titre, sext in (("AVANT correction : extend remplit Imm24 avec des zeros (final_design actuel)", False),
                        ("APRES correction : extend_corrige.vhd (extension de signe)", True)):
        tr, R, _ = isa.run(prog, 6, sext=sext, **base)
        out.append(f"===== {titre} =====")
        nerr = 0
        for n, (t, a) in enumerate(zip(tr, att), 1):
            s, e = ligne(n, t, a, ids.get(t["PC"] & 0x7F, "--"))
            nerr += e
            out.append(s)
        out.append(f"=> {nerr} cycle(s) en erreur ; registres a la fin : R1={R[1]:X} R2={R[2]:X} R3={R[3]:X}")
        out.append("")
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "DEBUG_prediction.txt"), "w", newline="\r\n") as f:
        f.write("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main()
