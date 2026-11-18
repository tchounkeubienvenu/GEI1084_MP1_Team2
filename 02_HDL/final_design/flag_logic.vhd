library IEEE; use IEEE.STD_LOGIC_1164.all;

entity flag_logic is
  port(ALUControl:      in  STD_LOGIC_VECTOR(1 downto 0);
       A31, B31, Sum31: in  STD_LOGIC;                      -- bits de signe de A, B et Sum
       Cout:            in  STD_LOGIC;                      -- retenue de sortie de l'additionneur
       Result:          in  STD_LOGIC_VECTOR(31 downto 0);  -- resultat de l'ALU
       ALUFlags:        out STD_LOGIC_VECTOR(3 downto 0));  -- N Z C V
end;

architecture synth of flag_logic is
  signal N, Z, C, V: STD_LOGIC;
begin
  N <= Result(31);                               -- Negative : bit de signe du resultat
  Z <= '1' when Result = X"00000000" else '0';   -- Zero : tous les bits du resultat a 0
  C <= Cout and not ALUControl(1);               -- Carry : retenue, seulement en addition/soustraction
  V <= not ALUControl(1)                         -- oVerflow : addition ou soustraction ...
       and (A31 xor Sum31)                       -- ... A et Sum de signes opposes ...
       and not (A31 xor B31 xor ALUControl(0));  -- ... A, B de meme signe (+) ou de signes opposes (-)
  ALUFlags <= N & Z & C & V;                     -- dans l'ordre N, Z, C, V
end;
