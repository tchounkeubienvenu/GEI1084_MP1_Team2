-- E3 : copie volontairement defectueuse de 02_HDL/final_design/condlogic.vhd (reproduction du defaut publie)
library IEEE; use IEEE.STD_LOGIC_1164.all;

entity condlogic is
  port(CLK, Reset:       in  STD_LOGIC;
       Cond:             in  STD_LOGIC_VECTOR(3 downto 0);   -- Instr(31:28)
       ALUFlags:         in  STD_LOGIC_VECTOR(3 downto 0);   -- N Z C V calcules par l'ALU
       FlagW:            in  STD_LOGIC_VECTOR(1 downto 0);   -- du decodeur ALU (Lab 3)
       PCS, RegW, MemW:  in  STD_LOGIC;                      -- de la PC logic et du decodeur principal
       NoWrite:          in  STD_LOGIC;                      -- MP1 : du decodeur ALU, 1 pour CMP
       Link:             in  STD_LOGIC;                      -- E3 : signal BL, ajoute dans la version defectueuse
       PCSrc, RegWrite:  out STD_LOGIC;                      -- commandes finales vers le datapath
       MemWrite:         out STD_LOGIC;
       -- sorties d'observation (chronogramme)
       Flags:            out STD_LOGIC_VECTOR(3 downto 0);   -- flags sauvegardes
       CondEx:           out STD_LOGIC;
       FlagWrite:        out STD_LOGIC_VECTOR(1 downto 0));
end;

architecture struct of condlogic is
  component flopenr
    generic(width: integer);
    port(CLK, Reset, EN: in  STD_LOGIC;
         D:              in  STD_LOGIC_VECTOR(width-1 downto 0);
         Q:              out STD_LOGIC_VECTOR(width-1 downto 0));
  end component;
  component condcheck
    port(Cond:   in  STD_LOGIC_VECTOR(3 downto 0);
         Flags:  in  STD_LOGIC_VECTOR(3 downto 0);
         CondEx: out STD_LOGIC);
  end component;
  signal Flags_i:     STD_LOGIC_VECTOR(3 downto 0);
  signal CondEx_i:    STD_LOGIC;
  signal FlagWrite_i: STD_LOGIC_VECTOR(1 downto 0);
begin
  -- registres de flags : un enable pour N,Z et un autre pour C,V (Exercice 1a)
  flagreg1: flopenr generic map(2) port map(CLK, Reset, FlagWrite_i(1), ALUFlags(3 downto 2), Flags_i(3 downto 2));
  flagreg0: flopenr generic map(2) port map(CLK, Reset, FlagWrite_i(0), ALUFlags(1 downto 0), Flags_i(1 downto 0));
            -- (CLK, Reset, EN, D, Q)

  -- condition de l'instruction courante, evaluee avec les flags sauvegardes
  cc: condcheck port map(Cond, Flags_i, CondEx_i);

  -- FlagWrite = FlagW et (CondEx, CondEx) : les flags ne changent que si l'instruction s'execute
  FlagWrite_i <= FlagW and (CondEx_i & CondEx_i);

  -- masquage conditionnel des ecritures
  -- MP1 (CMP) : NoWrite bloque l'ecriture du Register File, comme a la figure 7.16 de [1]
  -- E3 : VERSION DEFECTUEUSE (ne pas utiliser). Le terme "or Link" ecrit R14 meme si CondEx = 0.
  RegWrite <= (RegW and CondEx_i and not NoWrite) or Link;
  MemWrite <= MemW and CondEx_i;
  PCSrc    <= PCS  and CondEx_i;

  -- sorties d'observation
  Flags     <= Flags_i;
  CondEx    <= CondEx_i;
  FlagWrite <= FlagWrite_i;
end;
