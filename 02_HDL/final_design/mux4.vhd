library IEEE; use IEEE.STD_LOGIC_1164.all;

entity mux4 is
  generic(width: integer := 32);                                -- largeur des donnees
  port(d0, d1, d2, d3: in  STD_LOGIC_VECTOR(width-1 downto 0);  -- les quatre entrees
       s:              in  STD_LOGIC_VECTOR(1 downto 0);        -- selection sur 2 bits
       y:              out STD_LOGIC_VECTOR(width-1 downto 0)); -- sortie
end;

architecture synth of mux4 is
begin
  with s select y <=
    d0 when "00",
    d1 when "01",
    d2 when "10",
    d3 when others;   -- "others" couvre "11" et les valeurs non binaires (U, X...)
end;
