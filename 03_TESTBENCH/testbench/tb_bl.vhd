-- GEI1084 - Mini-projet 1 - Lance la suite BL (B1 a B8) avec tb_mp1.
-- Dans Vivado : set_property top tb_bl [get_filesets sim_1]
-- Les fichiers BL_instr.txt et BL_attendu.txt doivent etre a cote du fichier .xpr.
entity tb_bl is
end;

architecture sim of tb_bl is
begin
  t: entity work.tb_mp1
       generic map(FICHIER_INSTR   => "../../../../BL_instr.txt",
                   FICHIER_ATTENDU => "../../../../BL_attendu.txt",
                   SUITE           => "BL");
end;
