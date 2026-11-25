-- E3 : copie de 02_HDL/final_design/top_lab4.vhd qui relie Link a condlogic_defaut_E3.vhd
library IEEE; use IEEE.STD_LOGIC_1164.all;

entity top_lab4 is
  generic(FICHIER_INSTR: string := "../../../../Instructions.txt");
  port(CLK, Reset:  in  STD_LOGIC;
       -- sorties comparees par le testbench
       ALUResult:   out STD_LOGIC_VECTOR(31 downto 0);
       WriteData:   out STD_LOGIC_VECTOR(31 downto 0);
       -- sorties d'observation (chronogramme et console)
       PC, Instr:   out STD_LOGIC_VECTOR(31 downto 0);
       PCPlus8:     out STD_LOGIC_VECTOR(31 downto 0);
       Result:      out STD_LOGIC_VECTOR(31 downto 0);
       ALUFlags:    out STD_LOGIC_VECTOR(3 downto 0);   -- N Z C V calcules par l'ALU
       Flags:       out STD_LOGIC_VECTOR(3 downto 0);   -- N Z C V sauvegardes
       FlagW:       out STD_LOGIC_VECTOR(1 downto 0);
       FlagWrite:   out STD_LOGIC_VECTOR(1 downto 0);
       CondEx:      out STD_LOGIC;
       RegWrite:    out STD_LOGIC;
       MemWrite:    out STD_LOGIC;
       PCSrc:       out STD_LOGIC);
end;

architecture struct of top_lab4 is
  component imem
    generic(FICHIER: string);
    port(A:  in  STD_LOGIC_VECTOR(31 downto 0);
         RD: out STD_LOGIC_VECTOR(31 downto 0));
  end component;
  component maindec
    port(Op:             in  STD_LOGIC_VECTOR(1 downto 0);
         Funct5, Funct0: in  STD_LOGIC;
         L:              in  STD_LOGIC;
         Branch:         out STD_LOGIC;
         MemtoReg:       out STD_LOGIC;
         MemW:           out STD_LOGIC;
         ALUSrc:         out STD_LOGIC;
         ImmSrc:         out STD_LOGIC_VECTOR(1 downto 0);
         RegW:           out STD_LOGIC;
         RegSrc:         out STD_LOGIC_VECTOR(1 downto 0);
         ALUOp:          out STD_LOGIC;
         Link:           out STD_LOGIC);
  end component;
  component aludec
    port(ALUOp:      in  STD_LOGIC;
         Funct:      in  STD_LOGIC_VECTOR(4 downto 0);
         ALUControl: out STD_LOGIC_VECTOR(1 downto 0);
         FlagW:      out STD_LOGIC_VECTOR(1 downto 0);
         NoWrite:    out STD_LOGIC);
  end component;
  component pclogic
    port(Rd:           in  STD_LOGIC_VECTOR(3 downto 0);
         Branch, RegW: in  STD_LOGIC;
         PCS:          out STD_LOGIC);
  end component;
  component condlogic
    port(CLK, Reset:      in  STD_LOGIC;
         Cond:            in  STD_LOGIC_VECTOR(3 downto 0);
         ALUFlags:        in  STD_LOGIC_VECTOR(3 downto 0);
         FlagW:           in  STD_LOGIC_VECTOR(1 downto 0);
         PCS, RegW, MemW: in  STD_LOGIC;
         NoWrite:         in  STD_LOGIC;
         Link:            in  STD_LOGIC;                      -- E3 : version defectueuse
         PCSrc, RegWrite: out STD_LOGIC;
         MemWrite:        out STD_LOGIC;
         Flags:           out STD_LOGIC_VECTOR(3 downto 0);
         CondEx:          out STD_LOGIC;
         FlagWrite:       out STD_LOGIC_VECTOR(1 downto 0));
  end component;
  component datapath
    port(CLK, Reset:  in  STD_LOGIC;
         Instr:       in  STD_LOGIC_VECTOR(31 downto 0);
         PCSrc:       in  STD_LOGIC;
         MemtoReg:    in  STD_LOGIC;
         MemWrite:    in  STD_LOGIC;
         ALUControl:  in  STD_LOGIC_VECTOR(1 downto 0);
         ALUSrc:      in  STD_LOGIC;
         ImmSrc:      in  STD_LOGIC_VECTOR(1 downto 0);
         RegWrite:    in  STD_LOGIC;
         RegSrc:      in  STD_LOGIC_VECTOR(1 downto 0);
         Link:        in  STD_LOGIC;
         PC:          out STD_LOGIC_VECTOR(31 downto 0);
         ALUFlags:    out STD_LOGIC_VECTOR(3 downto 0);
         PCPlus8:     out STD_LOGIC_VECTOR(31 downto 0);
         SrcA, SrcB:  out STD_LOGIC_VECTOR(31 downto 0);
         ALUResult:   out STD_LOGIC_VECTOR(31 downto 0);
         Result:      out STD_LOGIC_VECTOR(31 downto 0);
         WriteData:   out STD_LOGIC_VECTOR(31 downto 0));
  end component;

  signal PC_i, Instr_i:                                     STD_LOGIC_VECTOR(31 downto 0);
  signal SrcA, SrcB:                                        STD_LOGIC_VECTOR(31 downto 0);
  signal Branch, MemtoReg, MemW, ALUSrc, RegW, ALUOp, PCS:  STD_LOGIC;
  signal ImmSrc, RegSrc, ALUControl, FlagW_i:               STD_LOGIC_VECTOR(1 downto 0);
  signal ALUFlags_i:                                        STD_LOGIC_VECTOR(3 downto 0);
  signal PCSrc_i, RegWrite_i, MemWrite_i:                   STD_LOGIC;
  signal NoWrite:                                           STD_LOGIC;   -- MP1 : CMP
  signal Link:                                              STD_LOGIC;   -- MP1 : BL
begin
  -- 1) memoire d'instructions : l'adresse est le PC
  im: imem generic map(FICHIER_INSTR) port map(PC_i, Instr_i);

  -- 2) decodeurs du Lab 3 : Op = Instr(27:26), Funct = Instr(25:20), Rd = Instr(15:12)
  --    MP1 (BL) : le bit L = Instr(24) distingue B de BL
  md: maindec port map(Instr_i(27 downto 26), Instr_i(25), Instr_i(20), Instr_i(24),
                       Branch, MemtoReg, MemW, ALUSrc, ImmSrc, RegW, RegSrc, ALUOp, Link);
  ad: aludec  port map(ALUOp, Instr_i(24 downto 20), ALUControl, FlagW_i, NoWrite);
  pl: pclogic port map(Instr_i(15 downto 12), Branch, RegW, PCS);

  -- 3) logique conditionnelle (Lab 4) : Cond = Instr(31:28)
  cl: condlogic port map(CLK, Reset, Instr_i(31 downto 28), ALUFlags_i, FlagW_i, PCS, RegW, MemW, NoWrite, Link,
                         PCSrc_i, RegWrite_i, MemWrite_i, Flags, CondEx, FlagWrite);

  -- 4) datapath avec le chemin du PC
  dp: datapath port map(CLK, Reset, Instr_i, PCSrc_i, MemtoReg, MemWrite_i, ALUControl, ALUSrc,
                        ImmSrc, RegWrite_i, RegSrc, Link,
                        PC_i, ALUFlags_i, PCPlus8, SrcA, SrcB, ALUResult, Result, WriteData);

  -- sorties d'observation
  PC       <= PC_i;
  Instr    <= Instr_i;
  ALUFlags <= ALUFlags_i;
  FlagW    <= FlagW_i;
  RegWrite <= RegWrite_i;
  MemWrite <= MemWrite_i;
  PCSrc    <= PCSrc_i;
end;
