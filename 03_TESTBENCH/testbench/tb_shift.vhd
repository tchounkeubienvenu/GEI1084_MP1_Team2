--Lance la suite SHIFT (S1 à S10, et C5) avec tb_mp1.

entity tb_shift is
end;

architecture sim of tb_shift is
begin
  t: entity work.tb_mp1
       generic map(FICHIER_INSTR   => "../../../../SHIFT_instr.txt",
                   FICHIER_ATTENDU => "../../../../SHIFT_attendu.txt",
                   SUITE           => "SHIFT");
end;