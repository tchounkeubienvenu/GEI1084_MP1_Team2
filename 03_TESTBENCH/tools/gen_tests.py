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

R0, R1, R2, R3, R4, R5, R6, R7, R8, R9, R10, R11, R12 = range(13)
R13, R14 = 13, 14   # Tache3 (SHIFT)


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
    a(dp("ADD", R3, R7, ("R", R1), sh="LSL", shamt=0), "ADD   R3, R7, R1, LSL #0   ; 0x12345678 inchange", "S1")
    # S2 : LSL #1
    a(dp("ADD", R2, R7, ("#", 3)), "ADD   R2, R7, #3")
    a(dp("ADD", R4, R7, ("R", R2), sh="LSL", shamt=1), "ADD   R4, R7, R2, LSL #1   ; 3 << 1 = 6", "S2")
    # S3 : LSL multibit et shamt = 31 (cas encouragé par le guide)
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
    a(dp("ADD", R13, R7, ("R", R9), sh="LSR", shamt=1), "ADD   R13, R7, R9, LSR #1  ; Flags de S6 : 0100 ; 1 >> 1 = 0", "S6")
    # C5 : dépassement signé (reporté de la suite CMP)
    a(dp("CMP", 0, R10, ("R", R9)), "CMP   R10, R9              ; 0x80000000 - 1 = 0x7FFFFFFF", "C5")
    a(dp("ADD", R13, R7, ("#", 1), "VS"), "ADDVS R13, R7, #1          ; Flags de C5 : 0011 (V = 1, N = 0) : executee", "C5")
    a(dp("ADD", R13, R7, ("#", 2), "MI"), "ADDMI R13, R7, #2          ; N = 0 : ignoree (V ne se lit pas sur le signe)", "C5")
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
    a(mem("STR", R1, R7, 0x80), "STR   R1, [R7, #0x80]      ; WriteData = 0x12345678 (non decale)", "S10")
    a(mem("LDR", R14, R7, 0x80), "LDR   R14, [R7, #0x80]     ; adresse 0x80 = ExtImm", "S10")
    a(dp("ADD", R13, R14, ("#", 0)), "ADD   R13, R14, #0         ; relit R14 = 0x12345678", "S10")
    return P


def suite_reg():
    """R1-R7 : regression de la base du Lab 4 (Blandine, Tache5).
    Le programme n'utilise que des instructions du Lab 4 (operandes registre non decales,
    branchement vers l'avant) : ses resultats attendus sont les memes a toutes les etapes
    du projet (base, CMP, decalage, BL, extension de signe). gen_tests.py le verifie.
    Les valeurs sont choisies pour que chaque test distingue une bonne implementation
    d'une erreur plausible (voir les commentaires)."""
    P = []
    a = lambda w, txt, i="--": P.append((w, txt, i))
    # preparation : deux motifs ou ADD, AND et ORR donnent trois resultats differents
    a(dp("ADD", R1, R7, ("#", 0xCC)), "ADD   R1, R7, #0xCC ; R1 = 0xCC = 1100 1100")
    a(dp("ADD", R2, R7, ("#", 0xAA)), "ADD   R2, R7, #0xAA ; R2 = 0xAA = 1010 1010")
    # R1 : arithmetique registre
    a(dp("ADD", R3, R1, ("R", R2)), "ADD   R3, R1, R2    ; 0xCC + 0xAA = 0x176 (retenue vers le bit 8)", "R1")
    a(dp("SUB", R4, R2, ("R", R1)), "SUB   R4, R2, R1    ; 0xAA - 0xCC = 0xFFFFFFDE ; S = 0 : flags inchanges", "R1")
    a(dp("SUB", R5, R1, ("R", R2), s=1), "SUBS  R5, R1, R2    ; 0xCC - 0xAA = 0x22 ; NZCV <- 0010", "R1")
    # R2 : logique registre
    a(dp("AND", R6, R1, ("R", R2)), "AND   R6, R1, R2    ; 0x88 ; flags de SUBS visibles : 0010", "R2")
    a(dp("ORR", R8, R1, ("R", R2)), "ORR   R8, R1, R2    ; 0xEE", "R2")
    a(dp("AND", R9, R1, ("R", R7), s=1), "ANDS  R9, R1, R7    ; 0 ; N,Z <- 0,1 ; C,V gardes (FlagW = 10)", "R2")
    a(dp("ADD", R10, R8, ("#", 0)), "ADD   R10, R8, #0   ; relit R8 = 0xEE ; NZCV = 0110 (C garde a 1)", "R2")
    # R3 : immediats (ADD, SUB, AND, ORR) ; Imm8 = 0xFF doit etre etendu par des zeros
    a(dp("ADD", R11, R7, ("#", 0xFF)), "ADD   R11, R7, #0xFF ; 0x000000FF (pas 0xFFFFFFFF)", "R3")
    a(dp("SUB", R12, R11, ("#", 0x10)), "SUB   R12, R11, #0x10 ; 0xEF", "R3")
    a(dp("AND", R11, R12, ("#", 0x3C)), "AND   R11, R12, #0x3C ; 0xEF & 0x3C = 0x2C", "R3")
    a(dp("ORR", R11, R11, ("#", 0x41)), "ORR   R11, R11, #0x41 ; 0x2C | 0x41 = 0x6D", "R3")
    # R5 : STR (adresse = Rn + Imm12, donnee = Rd)
    a(mem("STR", R1, R7, 0x14), "STR   R1, [R7, #0x14] ; mem[0x14] <- 0xCC ; MemWrite = 1, RegWrite = 0", "R5")
    a(mem("STR", R2, R7, 0x18), "STR   R2, [R7, #0x18] ; mem[0x18] <- 0xAA", "R5")
    # R4 : LDR (relecture d'une valeur ecrite par R5)
    a(mem("LDR", R12, R7, 0x14), "LDR   R12, [R7, #0x14] ; R12 <- mem[0x14] ; adresse 0x14", "R4")
    a(dp("ADD", R9, R12, ("#", 0)), "ADD   R9, R12, #0   ; relit R12 : 0xCC (donnee chargee)", "R4")
    # R6 : execution conditionnelle sans BL (condition signee LT/GE, ecritures registre et memoire)
    a(dp("SUB", R9, R2, ("R", R1), s=1), "SUBS  R9, R2, R1    ; 0xAA - 0xCC < 0 : NZCV <- 1000", "R6")
    a(dp("ADD", R9, R9, ("#", 1), "LT"), "ADDLT R9, R9, #1    ; N != V : executee, R9 = 0xFFFFFFDF", "R6")
    a(dp("ADD", R9, R9, ("#", 1), "GE"), "ADDGE R9, R9, #1    ; N != V : ignoree, RegWrite = 0", "R6")
    a(mem("STR", R1, R7, 0x18, "GE"), "STRGE R1, [R7, #0x18] ; ignoree : MemWrite = 0, mem[0x18] garde 0xAA", "R6")
    a(dp("ADD", R8, R9, ("#", 0)), "ADD   R8, R9, #0    ; relit R9 : 0xFFFFFFDF (ADDGE sans effet)", "R6")
    a(mem("LDR", R10, R7, 0x18), "LDR   R10, [R7, #0x18] ; R10 <- mem[0x18]", "R6")
    a(dp("ADD", R10, R10, ("#", 0)), "ADD   R10, R10, #0  ; relit R10 : 0xAA (STRGE sans effet)", "R6")
    # R7 : branchement ordinaire B (non pris, puis pris vers l'avant)
    a(isa.br_to(4 * len(P), 0x70, "GE"), "BGE   0x70          ; N != V : non pris, PCSrc = 0, PC suivant = PC + 4", "R7")
    a(isa.br_to(4 * len(P), 0x70), "B     0x70          ; pris : cible = PC + 8 + 4 x 2 = 0x70, PCSrc = 1", "R7")
    a(dp("ADD", R0, R7, ("#", 0x11)), "ADD   R0, R7, #0x11 ; sautee : ne doit jamais s'executer", "R7")
    a(dp("ADD", R0, R7, ("#", 0x22)), "ADD   R0, R7, #0x22 ; sautee : ne doit jamais s'executer", "R7")
    a(dp("ADD", R1, R0, ("#", 0)), "ADD   R1, R0, #0    ; adresse 0x70 ; relit R0 : 0 (les deux ADD sautees)", "R7")
    assert 4 * (len(P) - 1) == 0x70
    return P


def suite_debug():
    """Cas de diagnostic (Blandine, Tache5) : branchement vers l'arriere.
    Les attendus sont ceux d'un processeur correct (extension de signe de Imm24).
    Sur la base du Lab 4, extend remplit les 6 bits de poids fort avec des zeros :
    le test echoue sur le PC (voir 04_RESULTS/DEBUG_CASE/)."""
    P = []
    a = lambda w, txt, i="--": P.append((w, txt, i))
    # Imm8 = 0x20 : le champ Instr(3:0) vaut 0 et WriteData lit R0, jamais ecrit (voir verifier_reset)
    a(dp("ADD", R1, R7, ("#", 0x20)), "ADD   R1, R7, #0x20")
    a(isa.br_to(0x04, 0x10), "B     0x10          ; vers l'avant", "DBG")
    a(dp("ADD", R2, R2, ("#", 1)), "ADD   R2, R2, #1    ; cible du branchement arriere", "DBG")
    a(isa.br_to(0x0C, 0x14), "B     0x14          ; vers l'avant", "DBG")
    a(isa.br_to(0x10, 0x08), "B     0x08          ; vers l'ARRIERE : Imm24 = 0xFFFFFC (-4 mots)", "DBG")
    a(dp("ADD", R3, R2, ("#", 0)), "ADD   R3, R2, #0    ; relit R2 : 1", "DBG")
    return P

def suite_bl():
    """B1-B8 (Owen, Tache4). SUB1 en 0x30, SUB2 en 0x20, retour par ADD R15, R14, #0.
    R7 = 0 donc ADD Rx, R14, #0 sert de temoin pour voir R14 dans ALUResult.
    Pas de decalage dans ce programme."""
    P = []
    a = lambda w, txt, i="--": P.append((w, txt, i))
    a(dp("ADD", R14, R7, ("#", 0x5A)), "ADD   R14, R7, #0x5A ; R14 = 0x5A")
    a(br_to(0x04, 0x0C), "B     0x0C           ; B normal, RegWrite = 0", "B1")
    a(dp("ADD", R1, R7, ("#", 0xEE)), "ADD   R1, R7, #0xEE  ; sautee")
    a(dp("ADD", R5, R14, ("#", 0)), "ADD   R5, R14, #0    ; temoin : R14 = 0x5A, B ne l'a pas touche", "B1")
    a(br_to(0x10, 0x30, link=True), "BL    SUB1 (0x30)    ; R14 <- 0x14", "B2")
    a(dp("ADD", R6, R14, ("#", 0)), "ADD   R6, R14, #0    ; retour de SUB1 : R14 = 0x14", "B8")
    a(br_to(0x18, 0x48), "B     0x48           ; on passe les sous-programmes")
    a(dp("ADD", R1, R7, ("#", 0xEE)), "ADD   R1, R7, #0xEE  ; jamais execute")
    a(dp("ADD", R10, R14, ("#", 0)), "SUB2: ADD R10, R14, #0 ; temoin : 0x4C apres B4, 0x5C apres B5", "B45")
    a(dp("ADD", 15, R14, ("#", 0)), "      ADD R15, R14, #0 ; retour", "B45")
    a(dp("ADD", R1, R7, ("#", 0xEE)), "ADD   R1, R7, #0xEE  ; jamais execute")
    a(dp("ADD", R1, R7, ("#", 0xEE)), "ADD   R1, R7, #0xEE  ; jamais execute")
    a(dp("ADD", R8, R14, ("#", 0)), "SUB1: ADD R8, R14, #0  ; temoin : 0x14 = PC+4 du BL (PC+8 donnerait 0x18)", "B3")
    a(dp("ADD", R9, R7, ("#", 0x33)), "      ADD R9, R7, #0x33 ; ecriture normale apres BL", "B7")
    a(dp("ADD", R11, R9, ("#", 0)), "      ADD R11, R9, #0  ; temoin : R9 = 0x33", "B7")
    a(dp("ADD", R12, R14, ("#", 0)), "      ADD R12, R14, #0 ; temoin : R14 = 0x14, pas ecrase", "B7")
    a(dp("ADD", 15, R14, ("#", 0)), "      ADD R15, R14, #0 ; retour a 0x14", "B8")
    a(dp("ADD", R1, R7, ("#", 0xEE)), "ADD   R1, R7, #0xEE  ; jamais execute")
    a(br_to(0x48, 0x20, link=True), "BL    SUB2 (0x20)    ; vers l'arriere, Imm24 = 0xFFFFF4 ; R14 <- 0x4C", "B4")
    a(dp("ADD", R1, R7, ("#", 7)), "ADD   R1, R7, #7")
    a(dp("ADD", R2, R7, ("#", 7)), "ADD   R2, R7, #7")
    a(dp("CMP", 0, R1, ("R", R2)), "CMP   R1, R2         ; Z = 1")
    a(br_to(0x58, 0x20, "EQ", link=True), "BLEQ  SUB2 (0x20)    ; condition vraie : saut, R14 <- 0x5C", "B5")
    a(dp("SUB", R14, R7, ("#", 1)), "SUB   R14, R7, #1    ; R14 = 0xFFFFFFFF", "B6")
    a(br_to(0x60, 0x20, "NE", link=True), "BLNE  SUB2 (0x20)    ; condition fausse : PC+4, R14 garde 0xFFFFFFFF", "B6")
    a(dp("ADD", R3, R14, ("#", 0)), "ADD   R3, R14, #0    ; temoin : 0xFFFFFFFF (pas 0x64)", "B6")
    a(br_to(0x68, 0x68), "B     .              ; fin, boucle sur place")
    return P


# nom : (programme, etape du processeur pour les attendus, nombre de cycles ou None = un par instruction)
SUITES = {"CMP":   (suite_cmp,   dict(cmp=True, shift=False, bl=False, sext=False), None),
          "SHIFT": (suite_shift, dict(cmp=True, shift=True,  bl=False, sext=False), None),
          "REG":   (suite_reg,   dict(cmp=True, shift=False, bl=False, sext=False), 27),
          "DEBUG": (suite_debug, dict(cmp=True, shift=False, bl=False, sext=True),  6),
          "BL":    (suite_bl,    dict(cmp=True, shift=True,  bl=True,  sext=True),  25)}

# suites dont les attendus ne doivent pas dependre de l'etape du projet (regression)
INVARIANTES = ("REG",)


def toutes_les_etapes():
    for cmp in (False, True):
        for shift in (False, True):
            for bl in (False, True):
                for sext in (False, True):
                    yield dict(cmp=cmp, shift=shift, bl=bl, sext=sext)


def verifier_reset(P, name):
    """Pendant le reset (0 a 22 ns), seul le PC est remis a 0 : l'instruction de l'adresse 0
    s'execute deja aux fronts de 5 ns et 15 ns et peut ecrire son registre destination avant
    le premier cycle verifie (20 ns). Si elle relit ce registre (Rn, ou le champ Instr(3:0)
    qui alimente WriteData), le cycle 1 observe ne correspond plus au modele, qui part de
    registres a 0. Defaut de methode decouvert sur la suite DEBUG (Tache5) : on l'interdit."""
    w = P[0][0]
    op = (w >> 26) & 3
    ecrit = op == 0 or (op == 1 and (w >> 20) & 1)          # traitement de donnees ou LDR
    if ecrit:
        rd, rn, rm = (w >> 12) & 15, (w >> 16) & 15, w & 15
        assert rd not in (rn, rm), (f"suite {name} : l'instruction 0 ecrit R{rd} et le relit ; "
                                    "elle s'execute deja pendant le reset (voir verifier_reset)")


def generate(out, name, stage):
    func, _, n_cycles = SUITES[name]
    P = func()
    verifier_reset(P, name)
    prog = [w for w, _, _ in P]
    n = len(P) if n_cycles is None else n_cycles
    tr, R, F = isa.run(prog, n, **stage)
    if n_cycles is None:
        # le programme est lineaire : le cycle k execute l'instruction k
        assert [t["PC"] for t in tr] == [4 * k for k in range(len(P))]
    if name in INVARIANTES:
        for st in toutes_les_etapes():
            assert isa.run(prog, n, **st)[0] == tr, f"suite {name} : attendus differents a l'etape {st}"
    # l'ID d'un cycle est celui de l'instruction executee a ce cycle
    ids = [P[(t["PC"] >> 2) % len(P)][2] if t["PC"] < 4 * len(P) else "--" for t in tr]
    isa.write_program(os.path.join(out, f"{name}_instr.txt"), prog)
    isa.write_expected(os.path.join(out, f"{name}_attendu.txt"), tr, ids, name)
    executee = {}
    for t in tr:
        executee.setdefault(t["PC"], t)
    with open(os.path.join(out, f"{name}_listing.txt"), "w", newline="\r\n") as f:
        f.write(f"Suite {name} - programme et resultats attendus (modele de reference)\n")
        f.write("Adr   Code      ID    Assembleur                                                              ALUResult NZCV avant RW\n")
        for k, (w, txt, i) in enumerate(P):
            t = executee.get(4 * k)
            if t is None:
                f.write(f"{4*k:04X}  {w:08X}  {i:<4}  {txt:<70}  (non executee)\n")
            else:
                f.write(f"{4*k:04X}  {w:08X}  {i:<4}  {txt:<70}  {t['ALUResult']:08X}  "
                        f"{isa.flags_str(t['Flags'])}       {t['RegWrite']}\n")
        if n_cycles is not None:
            f.write("Ordre d'execution (PC par cycle) : " + " ".join(f"{t['PC']:02X}" for t in tr) + "\n")
        f.write("Registres a la fin : " + " ".join(f"R{k}={v:X}" for k, v in enumerate(R[:15])) + "\n")
    return P, tr


if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for name, (_, stage, _) in SUITES.items():
        generate(out, name, stage)
        print("suite", name, "generee")
