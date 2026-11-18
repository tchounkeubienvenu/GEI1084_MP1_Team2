library IEEE; use IEEE.STD_LOGIC_1164.all; use IEEE.NUMERIC_STD.all;

entity regfile is
  port(CLK:          in  STD_LOGIC;
       RegWrite:     in  STD_LOGIC;                       -- autorise l'ecriture
       RA1, RA2, A3: in  STD_LOGIC_VECTOR(3 downto 0);    -- adresses : lecture 1, lecture 2, ecriture
       WD3, R15:     in  STD_LOGIC_VECTOR(31 downto 0);   -- donnee a ecrire ; R15 = PCPlus8
       RD1, RD2:     out STD_LOGIC_VECTOR(31 downto 0));  -- donnees lues
end;

architecture behave of regfile is
  -- 16 mots de 32 bits, tous initialises a 0
  type ramtype is array (15 downto 0) of STD_LOGIC_VECTOR(31 downto 0);
  signal mem: ramtype := (others => (others => '0'));
begin
  -- ecriture : seulement sur front montant, et seulement si RegWrite = '1'
  process(CLK) begin
    if rising_edge(CLK) then
      if RegWrite = '1' then
        mem(to_integer(unsigned(A3))) <= WD3;
      end if;
    end if;
  end process;

  -- lectures asynchrones : R15 se lit comme PC + 8 (Lab 4)
  -- (avant le reset, t = 0, une adresse peut valoir 'U' : on rend alors 0, sans avertissement)
  RD1 <= R15 when RA1 = "1111" else (others => '0') when is_X(RA1) else mem(to_integer(unsigned(RA1)));
  RD2 <= R15 when RA2 = "1111" else (others => '0') when is_X(RA2) else mem(to_integer(unsigned(RA2)));
end;
