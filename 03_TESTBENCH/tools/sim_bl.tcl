# GEI1084 MP1 - Tache4 (BL) : simulations de la branche feat/bl dans Vivado.
# Usage, dans la console Tcl de Vivado (le chemin du depot sans espace) :
#   set etiquette avant_extend          ;# optionnel : ajoute au nom des journaux
#   set avec_e3 0                       ;# optionnel : 0 = ne pas lancer la version defectueuse de E3
#   source C:/Users/zongo/OneDrive/Documents/architecture/GEI1084_MP1_Team2/03_TESTBENCH/tools/sim_bl.tcl
# Le projet Vivado est cree A COTE du depot (dossier vivado_bl), jamais dedans.
# Suites : BL (B1-B8), puis non-regression SHIFT, CMP, REG, DEBUG et programme du Lab 4.
# Journaux : 04_RESULTS/BL/vivado_<suite>_<etiquette>.log et 04_RESULTS/BL/BILAN_<etiquette>.txt

if {![info exists etiquette]} { set etiquette "feat-bl" }
if {![info exists avec_e3]}   { set avec_e3 1 }

set depot [file normalize [file join [file dirname [info script]] .. ..]]
set res   [file join $depot 04_RESULTS BL]
set tb    [file join $depot 03_TESTBENCH]
file mkdir $res

proc projet {dir nom hdl_files} {
    global tb
    catch {close_sim -force}
    catch {close_project}
    create_project $nom $dir -force
    add_files -norecurse $hdl_files
    add_files -fileset sim_1 -norecurse [glob [file join $tb testbench *.vhd]]
    set_property file_type {VHDL 2008} [get_files *.vhd]
    foreach f [concat [glob [file join $tb instructions *.txt]] \
                      [glob [file join $tb instructions baseline_lab4 *.txt]] \
                      [glob [file join $tb expected_results *_attendu.txt]]] {
        file copy -force $f $dir
    }
    update_compile_order -fileset sim_1
}

proc lancer {dir nom top journal} {
    set_property top $top [get_filesets sim_1]
    if {[catch {launch_simulation} err]} {
        catch {close_sim -force}
        return "$top : NON LANCEE (erreur de compilation ou d'elaboration, voir la console Tcl)"
    }
    run all
    close_sim
    file copy -force [file join $dir $nom.sim sim_1 behav xsim simulate.log] $journal
    set f [open $journal r]; set txt [read $f]; close $f
    if {[string match "*VALIDATION REUSSIE*" $txt]} { return "$top : REUSSIE" }
    return "$top : ECHEC (voir [file tail $journal])"
}

# 1) version de la branche (02_HDL/final_design)
set d1 [file normalize [file join $depot .. vivado_bl]]
projet $d1 bl_sim [glob [file join $depot 02_HDL final_design *.vhd]]
set bilan {}
foreach {top suite} {tb_bl BL tb_shift SHIFT tb_cmp CMP tb_reg REG tb_debug DEBUG tb_top_lab4 LAB4} {
    lappend bilan [lancer $d1 bl_sim $top [file join $res vivado_${suite}_${etiquette}.log]]
}
close_project

# 2) version defectueuse de E3 : condlogic et top_lab4 remplaces par les copies de reproduction
if {$avec_e3} {
    set e3 [file join $depot 06_ENGINEERING_PRACTICE E3_Released_Defect reproduction]
    set hdl {}
    foreach f [glob [file join $depot 02_HDL final_design *.vhd]] {
        if {[file tail $f] ni {condlogic.vhd top_lab4.vhd}} { lappend hdl $f }
    }
    lappend hdl [file join $e3 condlogic_defaut_E3.vhd] [file join $e3 top_lab4_defaut_E3.vhd]
    set d2 [file normalize [file join $depot .. vivado_e3]]
    projet $d2 e3_sim $hdl
    lappend bilan "E3 (echec attendu) -> [lancer $d2 e3_sim tb_bl [file join $depot 06_ENGINEERING_PRACTICE E3_Released_Defect vivado_E3_defaut_B6_ECHEC.log]]"
    close_project
}

puts "=================== BILAN ($etiquette) ==================="
foreach l $bilan { puts $l }
set f [open [file join $res BILAN_${etiquette}.txt] w]; puts $f [join $bilan "\n"]; close $f
unset etiquette avec_e3
