-- MP1 - Tache4 (BL) : extension de signe de Imm24 pour les branchements vers l'arriere (B et BL).
-- Reprend la correction trouvee par Blandine dans le cas de diagnostic (04_RESULTS/DEBUG_CASE/extend_corrige.vhd) :
-- seule la ligne du mode "10" change, les 6 bits de poids fort recopient le bit de signe Instr(23).
library IEEE; use IEEE.STD_LOGIC_1164.all;

entity extend is
  port(Instr:  in  STD_LOGIC_VECTOR(23 downto 0);   -- les 24 bits de poids faible de l'instruction
       ImmSrc: in  STD_LOGIC_VECTOR(1 downto 0);    -- choix du mode
       ExtImm: out STD_LOGIC_VECTOR(31 downto 0));  -- immediat etendu a 32 bits
end;

architecture synth of extend is
  signal Signe6: STD_LOGIC_VECTOR(5 downto 0);      -- 6 copies du bit de signe de Imm24
begin
  Signe6 <= (others => Instr(23));

  with ImmSrc select ExtImm <=
    X"000000" & Instr(7 downto 0)          when "00",     -- Imm8  : 24 zeros + 8 bits
    X"00000"  & Instr(11 downto 0)         when "01",     -- Imm12 : 20 zeros + 12 bits
    Signe6    & Instr(23 downto 0) & "00"  when "10",     -- Imm24 : 6 bits de signe + 24 bits + 2 zeros (x4)
    X"00000000"                            when others;   -- "11" : mode non utilise
end;
