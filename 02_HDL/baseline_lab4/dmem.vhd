library IEEE; use IEEE.STD_LOGIC_1164.all; use IEEE.NUMERIC_STD.all;

entity dmem is
  port(CLK, MemWrite: in  STD_LOGIC;                       -- MemWrite = '1' : ecrire
       A, WD:         in  STD_LOGIC_VECTOR(31 downto 0);   -- adresse (ALUResult) et donnee a ecrire (RD2)
       RD:            out STD_LOGIC_VECTOR(31 downto 0));  -- donnee lue (ReadData)
end;

architecture behave of dmem is
  -- 64 mots de 32 bits, tous initialises a 0
  type ramtype is array (63 downto 0) of STD_LOGIC_VECTOR(31 downto 0);
  signal mem: ramtype := (others => (others => '0'));
begin
  -- ecriture : seulement sur front montant, et seulement si MemWrite = '1'
  process(CLK) begin
    if rising_edge(CLK) then
      if MemWrite = '1' then
        mem(to_integer(unsigned(A(5 downto 0)))) <= WD;
      end if;
    end if;
  end process;

  -- lecture asynchrone : 6 bits d'adresse suffisent pour 64 mots (2^6 = 64)
  -- Lab 4 : avant le reset (t = 0), A peut valoir 'U' : on rend alors 0, sans avertissement.
  RD <= mem(to_integer(unsigned(A(5 downto 0)))) when not is_X(A(5 downto 0)) else (others => '0');
end;
