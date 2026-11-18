library IEEE; use IEEE.STD_LOGIC_1164.all;

entity pclogic is
  port(Rd:           in  STD_LOGIC_VECTOR(3 downto 0);   -- registre destination, Instr(15:12)
       Branch, RegW: in  STD_LOGIC;
       PCS:          out STD_LOGIC);                     -- 1 : le PC doit prendre Result (si CondEx = 1)
end;

architecture behave of pclogic is
  signal RdEst15: STD_LOGIC;                             -- 1 si Rd = R15
begin
  RdEst15 <= '1' when Rd = "1111" else '0';
  PCS     <= (RdEst15 and RegW) or Branch;
end;
