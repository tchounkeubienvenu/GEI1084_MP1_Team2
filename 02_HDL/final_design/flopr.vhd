library IEEE; use IEEE.STD_LOGIC_1164.all;

entity flopr is
  generic(width: integer := 32);
  port(CLK, Reset: in  STD_LOGIC;
       D:          in  STD_LOGIC_VECTOR(width-1 downto 0);
       Q:          out STD_LOGIC_VECTOR(width-1 downto 0));
end;

architecture asynchronous of flopr is
begin
  process(CLK, Reset) begin
    if Reset = '1' then
      Q <= (others => '0');            -- au demarrage, PC = 0 : premiere instruction a l'adresse 0
    elsif rising_edge(CLK) then
      Q <= D;
    end if;
  end process;
end;
