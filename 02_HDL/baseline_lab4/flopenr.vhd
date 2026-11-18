library IEEE; use IEEE.STD_LOGIC_1164.all;

entity flopenr is
  generic(width: integer := 2);
  port(CLK, Reset, EN: in  STD_LOGIC;
       D:              in  STD_LOGIC_VECTOR(width-1 downto 0);
       Q:              out STD_LOGIC_VECTOR(width-1 downto 0));
end;

architecture asynchronous of flopenr is
begin
  process(CLK, Reset) begin
    if Reset = '1' then
      Q <= (others => '0');            -- reset asynchrone : prioritaire sur l'horloge
    elsif rising_edge(CLK) then
      if EN = '1' then
        Q <= D;                        -- ecriture autorisee
      end if;                          -- EN = '0' : Q garde sa valeur (c'est voulu : registre)
    end if;
  end process;
end;
