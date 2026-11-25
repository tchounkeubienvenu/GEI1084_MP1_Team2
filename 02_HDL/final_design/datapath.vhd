library IEEE; use IEEE.STD_LOGIC_1164.all;

entity datapath is
  port(CLK, Reset:  in  STD_LOGIC;
       Instr:       in  STD_LOGIC_VECTOR(31 downto 0);   -- vient de la memoire d'instructions
       PCSrc:       in  STD_LOGIC;                       -- 1 : PCNext = Result
       MemtoReg:    in  STD_LOGIC;                       -- 0 : ALUResult, 1 : ReadData
       MemWrite:    in  STD_LOGIC;                       -- 1 : ecrire en memoire
       ALUControl:  in  STD_LOGIC_VECTOR(1 downto 0);    -- 00 +, 01 -, 10 AND, 11 OR
       ALUSrc:      in  STD_LOGIC;                       -- 0 : RD2, 1 : ExtImm
       ImmSrc:      in  STD_LOGIC_VECTOR(1 downto 0);    -- mode de Extend
       RegWrite:    in  STD_LOGIC;                       -- 1 : ecrire dans le Register File
       RegSrc:      in  STD_LOGIC_VECTOR(1 downto 0);    -- (0) : RA1 = 15 ; (1) : RA2 = Rd
       Link:        in  STD_LOGIC;
       PC:          out STD_LOGIC_VECTOR(31 downto 0);   -- adresse de l'instruction courante
       ALUFlags:    out STD_LOGIC_VECTOR(3 downto 0);    -- N Z C V de l'ALU (vers condlogic)
       -- sorties d'observation
       PCPlus8:     out STD_LOGIC_VECTOR(31 downto 0);
       SrcA, SrcB:  out STD_LOGIC_VECTOR(31 downto 0);
       ALUResult:   out STD_LOGIC_VECTOR(31 downto 0);
       Result:      out STD_LOGIC_VECTOR(31 downto 0);   -- valeur renvoyee vers WD3 et vers PCNext
       WriteData:   out STD_LOGIC_VECTOR(31 downto 0));  -- donnee envoyee a WD de la memoire (= RD2)
end;

architecture struct of datapath is
  component mux2
    generic(width: integer);
    port(d0, d1: in  STD_LOGIC_VECTOR(width-1 downto 0);
         s:      in  STD_LOGIC;
         y:      out STD_LOGIC_VECTOR(width-1 downto 0));
  end component;
  component flopr
    generic(width: integer);
    port(CLK, Reset: in  STD_LOGIC;
         D:          in  STD_LOGIC_VECTOR(width-1 downto 0);
         Q:          out STD_LOGIC_VECTOR(width-1 downto 0));
  end component;
  component adder
    port(a, b: in  STD_LOGIC_VECTOR(31 downto 0);
         y:    out STD_LOGIC_VECTOR(31 downto 0));
  end component;
  component regfile
    port(CLK:          in  STD_LOGIC;
         RegWrite:     in  STD_LOGIC;
         RA1, RA2, A3: in  STD_LOGIC_VECTOR(3 downto 0);
         WD3, R15:     in  STD_LOGIC_VECTOR(31 downto 0);
         RD1, RD2:     out STD_LOGIC_VECTOR(31 downto 0));
  end component;
  component extend
    port(Instr:  in  STD_LOGIC_VECTOR(23 downto 0);
         ImmSrc: in  STD_LOGIC_VECTOR(1 downto 0);
         ExtImm: out STD_LOGIC_VECTOR(31 downto 0));
  end component;
  component dmem
    port(CLK, MemWrite: in  STD_LOGIC;
         A, WD:         in  STD_LOGIC_VECTOR(31 downto 0);
         RD:            out STD_LOGIC_VECTOR(31 downto 0));
  end component;
  component shifter                                       -- Tache 3 : decaleur LSL / LSR
    port(A:     in  STD_LOGIC_VECTOR(31 downto 0);
         Sh:    in  STD_LOGIC_VECTOR(1 downto 0);
         Shamt: in  STD_LOGIC_VECTOR(4 downto 0);
         RegSh: in  STD_LOGIC;
         Y:     out STD_LOGIC_VECTOR(31 downto 0));
  end component;
  component alu32_flags
    port(A, B:       in  STD_LOGIC_VECTOR(31 downto 0);
         ALUControl: in  STD_LOGIC_VECTOR(1 downto 0);
         Result:     out STD_LOGIC_VECTOR(31 downto 0);
         ALUFlags:   out STD_LOGIC_VECTOR(3 downto 0));
  end component;

  -- signaux internes, nommes comme sur la figure 7.13 du livre
  signal PC_i, PCNext, PCPlus4, PCPlus8_i:        STD_LOGIC_VECTOR(31 downto 0);
  signal RA1, RA2:                                STD_LOGIC_VECTOR(3 downto 0);
  signal SrcA_i, SrcB_i, WriteData_i, ExtImm:     STD_LOGIC_VECTOR(31 downto 0);
  signal ALUResult_i, ReadData, Result_i:         STD_LOGIC_VECTOR(31 downto 0);
  signal ShiftedRD2:                              STD_LOGIC_VECTOR(31 downto 0);   -- Tache 3 : Rm apres le decalage
  signal Regdestination: STD_LOGIC_VECTOR(3 downto 0);
  signal Donneeaecrire: STD_LOGIC_VECTOR(31 downto 0);
begin
  -- 1) chemin du PC (Lab 4)
  pcmux:  mux2 generic map(32) port map(PCPlus4, Result_i, PCSrc, PCNext);   -- (d0, d1, s, y)
  pcreg:  flopr generic map(32) port map(CLK, Reset, PCNext, PC_i);          -- (CLK, Reset, D, Q)
  pcadd1: adder port map(PC_i, X"00000004", PCPlus4);                        -- PCPlus4 = PC + 4
  pcadd2: adder port map(PCPlus4, X"00000004", PCPlus8_i);                   -- PCPlus8 = PCPlus4 + 4

  -- 2) adresses de lecture du Register File
  ra1mux: mux2 generic map(4) port map(Instr(19 downto 16), "1111", RegSrc(0), RA1);
  ra2mux: mux2 generic map(4) port map(Instr(3 downto 0), Instr(15 downto 12), RegSrc(1), RA2);

  -- 3) Register File : A3 = Instr(15:12), WD3 = Result, R15 = PCPlus8
  --  PC+4 dans R14 au lieu de Result dans Rd
  muxregistre: mux2 generic map(4) port map(Instr(15 downto 12), "1110", Link, Regdestination);
  muxdonnee: mux2 generic map(32) port map(Result_i, PCPlus4, Link, Donneeaecrire);
  rf: regfile port map(CLK, RegWrite, RA1, RA2, Regdestination, Donneeaecrire, PCPlus8_i,
                       SrcA_i, WriteData_i);   -- (CLK, RegWrite, RA1, RA2, A3, WD3, R15, RD1, RD2)

  -- 4) extension de l'immediat et choix du 2e operande
  ext:     extend port map(Instr(23 downto 0), ImmSrc, ExtImm);
  -- Tache 3 : RD2 passe dans le decaleur avant le mux ALUSrc.
  --   L'immediat (ExtImm) ne passe pas par le decaleur.
  --   WriteData (la donnee de STR) reste RD2 sans decalage.
  dec:     shifter port map(WriteData_i, Instr(6 downto 5), Instr(11 downto 7), Instr(4), ShiftedRD2);
                            -- (A, Sh, Shamt, RegSh, Y)
  srcbmux: mux2 generic map(32) port map(ShiftedRD2, ExtImm, ALUSrc, SrcB_i);

  -- 5) ALU du Laboratoire 1
  alu: alu32_flags port map(SrcA_i, SrcB_i, ALUControl, ALUResult_i, ALUFlags);

  -- 6) memoire de donnees et choix du resultat
  dm:     dmem port map(CLK, MemWrite, ALUResult_i, WriteData_i, ReadData);
  resmux: mux2 generic map(32) port map(ALUResult_i, ReadData, MemtoReg, Result_i);

  -- sorties
  PC        <= PC_i;
  PCPlus8   <= PCPlus8_i;
  SrcA      <= SrcA_i;
  SrcB      <= SrcB_i;
  ALUResult <= ALUResult_i;
  Result    <= Result_i;
  WriteData <= WriteData_i;
end;
