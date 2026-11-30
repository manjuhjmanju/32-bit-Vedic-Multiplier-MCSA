#=====================================================
# synth.tcl  -  Genus synthesis, vedic_32x32_mcsa, GPDK045 (45 nm)
# Run inside the folder that has mcsl.v and constraints.sdc:
#     genus -f synth.tcl
#=====================================================

# reports folder (no error if it already exists)
exec mkdir -p reports

# 45 nm library : SVT cells, slow corner, 1.2 V
set_db library /home/install/FOUNDRY/lan/flow/t1u1/reference_libs/GPDK045/gsclib045_svt_v4.4/gsclib045/timing/slow_vdd1v2_basicCells.lib

# read + elaborate (top module name, not the file name)
read_hdl mcsl.v
elaborate vedic_32x32_mcsa
check_design -unresolved

# constraints
read_sdc constraints.sdc

# synthesis
syn_generic
syn_map
syn_opt

# reports
report_area   > reports/area.rpt
report_timing > reports/timing.rpt
report_power  > reports/power.rpt
report_gates  > reports/gates.rpt

# gate-level netlist
write_hdl > vedic_32x32_mcsa_netlist.v

puts "Synthesis completed for vedic_32x32_mcsa"
