library IEEE; use IEEE.STD_LOGIC_1164.all;

entity extend is
  port(Instr:  in  STD_LOGIC_VECTOR(23 downto 0);   -- les 24 bits de poids faible de l'instruction
       ImmSrc: in  STD_LOGIC_VECTOR(1 downto 0);    -- choix du mode
       ExtImm: out STD_LOGIC_VECTOR(31 downto 0));  -- immediat etendu a 32 bits
end;

architecture synth of extend is
begin
  with ImmSrc select ExtImm <=
    X"000000" & Instr(7 downto 0)          when "00",     -- Imm8  : 24 zeros + 8 bits
    X"00000"  & Instr(11 downto 0)         when "01",     -- Imm12 : 20 zeros + 12 bits
    "000000"  & Instr(23 downto 0) & "00"  when "10",     -- Imm24 : 6 zeros + 24 bits + 2 zeros (x4)
    X"00000000"                            when others;   -- "11" : mode non utilise
end;
