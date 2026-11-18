library IEEE; use IEEE.STD_LOGIC_1164.all; use IEEE.NUMERIC_STD.all;

entity adder_n is
  generic(N: integer := 32);                   -- largeur
  port(a, b: in  STD_LOGIC_VECTOR(N-1 downto 0);
       cin:  in  STD_LOGIC;                    -- retenue d'entree
       s:    out STD_LOGIC_VECTOR(N-1 downto 0);   -- somme
       cout: out STD_LOGIC);                   -- retenue de sortie
end;

architecture synth of adder_n is
  signal cin_u:  UNSIGNED(0 downto 0);  -- cin vu comme un nombre de 1 bit
  signal result: UNSIGNED(N downto 0);  -- N+1 bits : le bit N recoit la retenue de sortie
begin
  cin_u(0) <= cin;
  result   <= ('0' & unsigned(a)) + ('0' & unsigned(b)) + cin_u;  -- a + b + cin sur N+1 bits
  s        <= std_logic_vector(result(N-1 downto 0));             -- les N bits de poids faible
  cout     <= result(N);                                          -- le bit de poids fort
end;
