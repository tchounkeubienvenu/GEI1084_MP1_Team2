-- GEI1084 - Mini-projet 1 - Lance la suite REG (regression du Lab 4 : R1, R2, R3, R4, R5, R6, R7) avec tb_mp1.
-- Dans Vivado : set_property top tb_reg [get_filesets sim_1]
-- Les fichiers REG_instr.txt et REG_attendu.txt doivent etre a cote du fichier .xpr.
-- Fichiers generes par 03_TESTBENCH/tools/gen_tests.py (Blandine, Tache5).
entity tb_reg is
end;

architecture sim of tb_reg is
begin
  t: entity work.tb_mp1
       generic map(FICHIER_INSTR   => "../../../../REG_instr.txt",
                   FICHIER_ATTENDU => "../../../../REG_attendu.txt",
                   SUITE           => "REG");
end;
