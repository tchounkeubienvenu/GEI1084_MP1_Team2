"""Assembleur et modele de reference du processeur ARM monocycle (Lab 4 et extensions MP1).

Le modele reproduit le comportement du HDL cycle par cycle, a l'etape voulue :
  cmp   : CMP supporte (NoWrite, FlagW = 11)
  shift : deuxieme operande registre decale (LSL, LSR)
  bl    : Branch with Link (R14 <- PC+4)
  sext  : extension de signe de Imm24 (sinon : zeros, comme la base Lab 4)
Pour chaque cycle, il donne les signaux visibles au niveau superieur :
PC, Instr, ALUResult, WriteData, Flags (sauvegardes avant l'instruction), RegWrite, MemWrite, PCSrc.
"""

COND = {"EQ": 0, "NE": 1, "CS": 2, "HS": 2, "CC": 3, "LO": 3, "MI": 4, "PL": 5, "VS": 6, "VC": 7,
        "HI": 8, "LS": 9, "GE": 10, "LT": 11, "GT": 12, "LE": 13, "AL": 14, "": 14}
CMD = {"AND": 0b0000, "SUB": 0b0010, "ADD": 0b0100, "ORR": 0b1100, "CMP": 0b1010}
M32 = 0xFFFFFFFF


# ------------------------------------------------------------------ assembleur
def dp(op, rd, rn, src, cond="", s=0, sh=None, shamt=0):
    """Traitement de donnees. src = ('#', imm8) ou ('R', rm). sh = 'LSL' / 'LSR' / None."""
    c = CMD[op]
    if op == "CMP":
        s, rd = 1, 0                         # CMP : S = 1 et Rd = 0 (SBZ)
    w = COND[cond] << 28 | c << 21 | s << 20 | rn << 16 | rd << 12
    if src[0] == "#":
        assert 0 <= src[1] < 256
        w |= 1 << 25 | src[1]
    else:
        t = {"LSL": 0, "LSR": 1, None: 0}[sh]
        assert 0 <= shamt < 32
        w |= shamt << 7 | t << 5 | src[1]
    return w


def mem(op, rd, rn, imm12, cond=""):
    """LDR / STR avec deplacement immediat positif : [Rn, #imm12]."""
    L = 1 if op == "LDR" else 0
    return COND[cond] << 28 | 0x05800000 | L << 20 | rn << 16 | rd << 12 | (imm12 & 0xFFF)


def br(offset_words, cond="", link=False):
    """B / BL : offset en mots, relatif a PC+8."""
    return COND[cond] << 28 | (0xB if link else 0xA) << 24 | (offset_words & 0xFFFFFF)


def br_to(pc, target, cond="", link=False):
    """B / BL vers une adresse cible."""
    off = (target - (pc + 8))
    assert off % 4 == 0
    return br(off // 4, cond, link)


# ------------------------------------------------------------------ modele
def cond_ok(c, f):
    n, z, cy, v = f
    t = [z, not z, cy, not cy, n, not n, v, not v, cy and not z, not (cy and not z),
         n == v, n != v, (not z) and n == v, not ((not z) and n == v), True, False]
    return bool(t[c])


def alu(a, b, ctrl):
    """ALU du Lab 1 : 00 +, 01 -, 10 AND, 11 OR. Retourne (resultat, N, Z, C, V)."""
    if ctrl in (0, 1):
        bb = (~b & M32) if ctrl == 1 else b
        s = a + bb + ctrl
        r, c = s & M32, (s >> 32) & 1
        a31, b31, s31 = a >> 31, b >> 31, r >> 31
        v = int((a31 != s31) and not (a31 ^ b31 ^ ctrl))
    else:
        r = (a & b) if ctrl == 2 else (a | b)
        c = v = 0
    return r, r >> 31, int(r == 0), c, v


def shifter(x, sh, shamt):
    if sh == 0:
        return (x << shamt) & M32
    if sh == 1:
        return x >> shamt                    # logique : zeros a gauche
    return x                                 # ASR / ROR : hors portee, operande inchange


def run(prog, n_cycles, cmp=True, shift=True, bl=True, sext=True, regs=None):
    R = [0] * 16 if regs is None else list(regs)
    F = [0, 0, 0, 0]
    M = {}
    pc = 0
    rom = (list(prog) + [0] * 32)[:32]
    trace = []
    for _ in range(n_cycles):
        ins = rom[(pc >> 2) & 31]
        cond, op = ins >> 28, (ins >> 26) & 3
        rn, rd, rm = (ins >> 16) & 15, (ins >> 12) & 15, ins & 15
        rd_val = lambda r: (pc + 8) & M32 if r == 15 else R[r]
        ce = cond_ok(cond, F)
        branch = memw = memtoreg = nowrite = link = 0
        regw = 0
        flagw = (0, 0)
        ctrl = 0
        a3 = rd
        if op == 0:                          # traitement de donnees
            I, cmd, S = (ins >> 25) & 1, (ins >> 21) & 15, (ins >> 20) & 1
            regw = 1
            a = rd_val(rn)
            rd2 = rd_val(rm)
            if I:
                b = ins & 0xFF
            else:
                b = shifter(rd2, (ins >> 5) & 3, (ins >> 7) & 31) if shift and not (ins >> 4) & 1 else rd2
            if cmd == 0b0100:
                ctrl, flagw = 0, (S, S)
            elif cmd == 0b0010:
                ctrl, flagw = 1, (S, S)
            elif cmd == 0b0000:
                ctrl, flagw = 2, (S, 0)
            elif cmd == 0b1100:
                ctrl, flagw = 3, (S, 0)
            elif cmd == 0b1010 and S and cmp:
                ctrl, flagw, nowrite = 1, (1, 1), 1
            wd = rd2
        elif op == 1:                        # LDR / STR
            L = (ins >> 20) & 1
            a, b = rd_val(rn), ins & 0xFFF
            if L:
                regw, memtoreg = 1, 1
                wd = rd_val(rm)
            else:
                memw = 1
                wd = rd_val(rd)
        elif op == 2:                        # B / BL
            imm = ins & 0xFFFFFF
            if sext and imm >> 23:
                imm |= 0xFF000000
            a, b = (pc + 8) & M32, (imm << 2) & M32
            branch = 1
            wd = rd_val(rm)
            if bl and (ins >> 24) & 1:
                link, regw, a3 = 1, 1, 14
        else:
            a = b = wd = 0
        res, n, z, c, v = alu(a, b, ctrl)
        rdata = M.get(res & 0x3F, 0)
        result = rdata if memtoreg else res
        pcs = int((rd == 15 and regw and not link) or branch)
        regwrite = int(regw and ce and not nowrite)
        memwrite = int(memw and ce)
        pcsrc = int(pcs and ce)
        trace.append(dict(PC=pc, Instr=ins, ALUResult=res, WriteData=wd, Flags=F[:],
                          RegWrite=regwrite, MemWrite=memwrite, PCSrc=pcsrc, CondEx=int(ce)))
        # mises a jour au front montant
        if ce and flagw[0]:
            F[0], F[1] = n, z
        if ce and flagw[1]:
            F[2], F[3] = c, v
        if memwrite:
            M[res & 0x3F] = wd
        if regwrite:
            R[a3] = ((pc + 4) & M32) if link else result
        pc = result if pcsrc else (pc + 4) & M32
    return trace, R, F


# ------------------------------------------------------------------ fichiers
def write_program(path, prog):
    with open(path, "w", newline="\r\n") as f:
        f.write("\n".join(format(w, "032b") for w in prog) + "\n")


def flags_str(F):
    return "".join(str(x) for x in F)


def write_expected(path, trace, ids, suite):
    """Format a colonnes fixes lu par tb_mp1.vhd :
    ID(4) masque(7) PC ALUResult WriteData NZCV RegWrite MemWrite PCSrc"""
    lines = [f"# Resultats attendus - suite {suite} - genere par gen_tests.py (modele de reference isa.py)",
             "# ID   masque  PC       ALUResult WriteData NZCV RW MW PS"]
    for t, i in zip(trace, ids):
        lines.append(f"{i:<4} 1111111 {t['PC']:08X} {t['ALUResult']:08X} {t['WriteData']:08X} "
                     f"{flags_str(t['Flags'])} {t['RegWrite']} {t['MemWrite']} {t['PCSrc']}")
    with open(path, "w", newline="\r\n") as f:
        f.write("\n".join(lines) + "\n")
