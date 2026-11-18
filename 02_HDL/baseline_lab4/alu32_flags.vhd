-- GEI1084 - Devoir 1, Exercice 2 : ALU 32 bits avec drapeaux N, Z, C, V
-- Structure de la Figure 5.17 de [1] (Cours 03, diapo 37) : l'ALU de l'exercice 1
-- (mux2 + adder + mux4) plus le sous-module flag_logic.
library IEEE; use IEEE.STD_LOGIC_1164.all;

entity alu32_flags is
  port(A, B:       in  STD_LOGIC_VECTOR(31 downto 0);
       ALUControl: in  STD_LOGIC_VECTOR(1 downto 0);
       Result:     out STD_LOGIC_VECTOR(31 downto 0);
       ALUFlags:   out STD_LOGIC_VECTOR(3 downto 0));   -- N Z C V
end;

architecture struct of alu32_flags is
  -- declaration des sous-modules utilises
  component mux2
    generic(width: integer);
    port(d0, d1: in  STD_LOGIC_VECTOR(width-1 downto 0);
         s:      in  STD_LOGIC;
         y:      out STD_LOGIC_VECTOR(width-1 downto 0));
  end component;
  component adder_n
    generic(N: integer);
    port(a, b: in  STD_LOGIC_VECTOR(N-1 downto 0);
         cin:  in  STD_LOGIC;
         s:    out STD_LOGIC_VECTOR(N-1 downto 0);
         cout: out STD_LOGIC);
  end component;
  component mux4
    generic(width: integer);
    port(d0, d1, d2, d3: in  STD_LOGIC_VECTOR(width-1 downto 0);
         s:              in  STD_LOGIC_VECTOR(1 downto 0);
         y:              out STD_LOGIC_VECTOR(width-1 downto 0));
  end component;
  component flag_logic
    port(ALUControl:      in  STD_LOGIC_VECTOR(1 downto 0);
         A31, B31, Sum31: in  STD_LOGIC;
         Cout:            in  STD_LOGIC;
         Result:          in  STD_LOGIC_VECTOR(31 downto 0);
         ALUFlags:        out STD_LOGIC_VECTOR(3 downto 0));
  end component;

  -- signaux internes, nommes comme sur la figure
  signal notB, CondInvB, Sum, AandB, AorB: STD_LOGIC_VECTOR(31 downto 0);
  signal Res:  STD_LOGIC_VECTOR(31 downto 0);  -- copie du resultat : un port "out" ne se relit pas (diapo 84)
  signal Cout: STD_LOGIC;                      -- retenue de sortie, utilisee par le drapeau C
begin
  notB  <= not B;      -- B inverse
  AandB <= A and B;    -- porte AND
  AorB  <= A or B;     -- porte OR

  -- inversion conditionnelle de B : ALUControl(0) = 1 en soustraction
  binv:  mux2  generic map(32) port map(B, notB, ALUControl(0), CondInvB);   -- (d0, d1, s, y)

  -- additionneur : Sum = A + CondInvB + ALUControl(0), retenue dans Cout
  add:   adder_n generic map(32) port map(A, CondInvB, ALUControl(0), Sum, Cout);  -- (a, b, cin, s, cout)

  -- choix du resultat
  rsel:  mux4  generic map(32) port map(Sum, Sum, AandB, AorB, ALUControl, Res);  -- (d0, d1, d2, d3, s, y)

  -- drapeaux
  flags: flag_logic port map(ALUControl, A(31), B(31), Sum(31), Cout, Res, ALUFlags);  -- (ALUControl, A31, B31, Sum31, Cout, Result, ALUFlags)

  Result <= Res;
end;
