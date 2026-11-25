-- GEI1084 - Mini-projet 1 - Lance la suite DEBUG (cas de diagnostic : branchement vers l'arriere) avec tb_mp1.
-- Dans Vivado : set_property top tb_debug [get_filesets sim_1]
-- Les fichiers DEBUG_instr.txt et DEBUG_attendu.txt doivent etre a cote du fichier .xpr.
-- Fichiers generes par 03_TESTBENCH/tools/gen_tests.py (Blandine, Tache5).
entity tb_debug is
end;

architecture sim of tb_debug is
begin
  t: entity work.tb_mp1
       generic map(FICHIER_INSTR   => "../../../../DEBUG_instr.txt",
                   FICHIER_ATTENDU => "../../../../DEBUG_attendu.txt",
                   SUITE           => "DEBUG");
end;
