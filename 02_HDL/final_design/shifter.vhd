library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity shifter is
  port(
    A:     in  STD_LOGIC_VECTOR(31 downto 0); -- Opérande à décaler (RD2 = Rm)
    Sh:    in  STD_LOGIC_VECTOR(1 downto 0);  -- Type de décalage : 00 = LSL, 01 = LSR
    Shamt: in  STD_LOGIC_VECTOR(4 downto 0);  -- Quantité de décalage : 0 à 31
    RegSh: in  STD_LOGIC;                     -- Instr(4) : 1 = décalage par registre
    Y:     out STD_LOGIC_VECTOR(31 downto 0)  -- Résultat du décalage vers le mux ALUSrc
  );
end;

architecture behave of shifter is
begin

  process(A, Sh, Shamt, RegSh)
    variable n: natural range 0 to 31;
  begin

    -- Au début de la simulation, Instr peut contenir des valeurs inconnues.
    -- Dans ce cas, on utilise une quantité de décalage égale à zéro.
    if is_X(Shamt) then
      n := 0;
    else
      n := to_integer(unsigned(Shamt));
    end if;

    -- Décalage logique vers la gauche (LSL)
    if RegSh = '0' and Sh = "00" then
      Y <= std_logic_vector(shift_left(unsigned(A), n));

    -- Décalage logique vers la droite (LSR)
    elsif RegSh = '0' and Sh = "01" then
      Y <= std_logic_vector(shift_right(unsigned(A), n));

    -- Les autres types de décalage ne sont pas pris en charge.
    -- On conserve donc la valeur originale de l'opérande.
    else
      Y <= A;

    end if;

  end process;

end;