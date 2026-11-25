-- GEI1084 - Mini-projet 1 - Rejoue l'ESSAI 1 du cas de diagnostic (Blandine, Tache5).
-- Ancienne premiere instruction ADD R1, R7, #1 (0xE2871001) : elle s'execute deja pendant le reset
-- et relit R1 sur WriteData -> cycle 1 en erreur (artefact du test, voir DEBUG_CASE.md, section 2.1).
-- Fichiers : 04_RESULTS/DEBUG_CASE/essai1/DEBUG_essai1_instr.txt et DEBUG_essai1_attendu.txt,
-- a copier a cote du fichier .xpr. Dans Vivado : set_property top tb_debug_essai1 [get_filesets sim_1]
entity tb_debug_essai1 is
end;

architecture sim of tb_debug_essai1 is
begin
  t: entity work.tb_mp1
       generic map(FICHIER_INSTR   => "../../../../DEBUG_essai1_instr.txt",
                   FICHIER_ATTENDU => "../../../../DEBUG_essai1_attendu.txt",
                   SUITE           => "DEBUG essai 1");
end;
