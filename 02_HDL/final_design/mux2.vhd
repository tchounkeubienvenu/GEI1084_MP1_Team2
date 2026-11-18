library IEEE; use IEEE.STD_LOGIC_1164.all;

entity mux2 is
  generic(width: integer := 32);                        -- largeur des donnees
  port(d0, d1: in  STD_LOGIC_VECTOR(width-1 downto 0);  -- les deux entrees
       s:      in  STD_LOGIC;                           -- selection : 0 -> d0, 1 -> d1
       y:      out STD_LOGIC_VECTOR(width-1 downto 0)); -- sortie
end;

architecture synth of mux2 is
begin
  y <= d1 when s = '1' else d0;   -- la forme "when s = '1'" est celle de VHDL-93 (diapo 81)
end;
