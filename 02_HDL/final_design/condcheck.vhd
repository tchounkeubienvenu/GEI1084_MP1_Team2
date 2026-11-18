library IEEE; use IEEE.STD_LOGIC_1164.all;

entity condcheck is
  port(Cond:   in  STD_LOGIC_VECTOR(3 downto 0);
       Flags:  in  STD_LOGIC_VECTOR(3 downto 0);   -- N Z C V
       CondEx: out STD_LOGIC);
end;

architecture behave of condcheck is
  signal N, Z, C, V, ge: STD_LOGIC;
begin
  N <= Flags(3); Z <= Flags(2); C <= Flags(1); V <= Flags(0);
  ge <= N xnor V;                                   -- 1 si N = V

  process(Cond, N, Z, C, V, ge) begin
    case Cond is
      when "0000" => CondEx <= Z;                            -- EQ : egal
      when "0001" => CondEx <= not Z;                        -- NE : different
      when "0010" => CondEx <= C;                            -- CS/HS : retenue (>= non signe)
      when "0011" => CondEx <= not C;                        -- CC/LO : pas de retenue (< non signe)
      when "0100" => CondEx <= N;                            -- MI : negatif
      when "0101" => CondEx <= not N;                        -- PL : positif ou nul
      when "0110" => CondEx <= V;                            -- VS : debordement
      when "0111" => CondEx <= not V;                        -- VC : pas de debordement
      when "1000" => CondEx <= C and not Z;                  -- HI : > non signe
      when "1001" => CondEx <= not (C and not Z);            -- LS : <= non signe
      when "1010" => CondEx <= ge;                           -- GE : >= signe
      when "1011" => CondEx <= not ge;                       -- LT : < signe
      when "1100" => CondEx <= (not Z) and ge;               -- GT : > signe
      when "1101" => CondEx <= not ((not Z) and ge);         -- LE : <= signe
      when "1110" => CondEx <= '1';                          -- AL : toujours
      when others => CondEx <= '0';                          -- 1111 : hors table, rien n'est execute
    end case;
  end process;
end;
