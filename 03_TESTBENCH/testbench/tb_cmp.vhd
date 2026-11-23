-- GEI1084 - Mini-projet 1 - Lance la suite CMP (C1, C2, C3, C4, C6, C7) avec tb_mp1.
-- Dans Vivado : set_property top tb_cmp [get_filesets sim_1]
-- Les fichiers CMP_instr.txt et CMP_attendu.txt doivent etre a cote du fichier .xpr.
entity tb_cmp is
end;

architecture sim of tb_cmp is
begin
  t: entity work.tb_mp1
       generic map(FICHIER_INSTR   => "../../../../CMP_instr.txt",
                   FICHIER_ATTENDU => "../../../../CMP_attendu.txt",
                   SUITE           => "CMP");
end;
