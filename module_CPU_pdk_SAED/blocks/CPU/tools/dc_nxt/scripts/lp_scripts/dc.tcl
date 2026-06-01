## Run Script

####################################################
# Setup logic and physical libraries               #
####################################################
set hdlin_enable_upf_compatible_naming true 
saif_map -start 

source scripts/setup.tcl

analyze -f verilog "code_generator.v  counter.v  my_design.v  sum_acc.v flag_generator.v"
elaborate my_design 
link
current_design my_design

############################################
## Timing Constraints                      # 
############################################
source -echo ./scripts/MY_DESIGN.con


compile_ultra -spg  -no_autoungroup -gate_clock
report_clock_gating -ungated 

############################################
## Repeat the above step till design       #
#constrining and execute the below command # 
############################################

identify_clock_gating 

## Task 1 - Clock Gating; Repeat the previous steps till 
#design costrints and apply CG settings    #
############################################
source -echo ./scripts/clock_gating.tcl
compile_ultra -spg  -no_autoungroup -gate_clock
report_clock_gating -ungated

##################################################################################
##Repeat the above flow with compile_clock_gating_through_hierarchy variable true#
#compile the design and report ungated registers #
##################################################################################
set compile_clock_gating_through_hierarchy true
compile_ultra -spg  -no_autoungroup -gate_clock
report_clock_gating -ungated
 
##############################################################
## Task 2 - Power Analysis. Repeat the above step till clock #
#gating setup  and then perform the below steps              #
##############################################################
source -echo ./scripts/power_analysis.tcl
compile_ultra -spg  -no_autoungroup -gate_clock
report_clock_gating -ungated
report_activity -driver 

############################################
## Task 3 - Optimization                   #
############################################
# Task 3.2 - Enable power optimization here#

set_qor_strategy -metric total_power

# Compile the design.
#  Add -gate_clock to enables clock gate insertion
#  Add -no_autoungroup to prevent autoungroup. 
#  Add -spg to use Synopsys Physical Guidence flow.

compile_ultra -spg -no_autoungroup -gate_clock
report_clock_gating -ungated


############################################
## Task 4 - Full Flow                      #
############################################
source -echo ./scripts/insert_dft.tcl

compile_ultra -spg  -no_autoungroup -incr 
report_clock_gating -ungated
############################################
## Task 5 - Reporting                      #
############################################
report_power
get_switching_activity [all_inputs]
# If infer_switching_activity was used, then the RTL SAIF must be used before reporting power.
# Read SAIF file to make a fair power comparision between runs
# read_saif -input $SAIF_FILE -instance_name $INSTANCE_NAME -auto_map_names 
#Question 17#
set_switching_activity [get_port SE] -static_probability 0 -toggle_rate 0
set_switching_activity [get_port SI*] -static_probability 0 -toggle_rate 0
#####OR#########
#set_case_analysis 0 [get_port SI[1]]
#set_case_analysis 0 [get_port SI[0]]
#set_case_analysis 0 [get_port SE]
compile_ultra -spg  -no_autoungroup -incr 
report_clock_gating -ungated
report_power
get_switching_activity [all_inputs]
set_ideal_network [all_fanout -clock_tree -flat]
report_power
############################################
## Task 5 - Reporting                      #
############################################
#report_power
#get_switching_activity [all_inputs]
# If infer_switching_activity was used, then the RTL SAIF must be used before reporting power.
# Read SAIF file to make a fair power comparision between runs
# read_saif -input $SAIF_FIL
#Task 5 - Reporting
#source -echo ./.solutions/reporting.tcl

#change_names -rule verilog -hier

############################################
## Task 6 - Exporting Files                #
############################################
change_names -rule verilog -hier
saif_map -write_map ./results/primepower_dc.saif.map  -type primepowe

############################################
## Task 7 - Power Comparison 		   #
############################################
infer_switching_activity -sci_based all -apply 

############################################
## Task 8 - Optional: PrimePower	   #
############################################
extract_rc -estimate  
update_timing 
write_sdc ../results/constraints_dc.sdc
write_file -format verilog -output ../results/netlist_dc.v -hierarchy
write_parasitics -output ../results/parasitics_dc.spef 
redirect -file ../reports/report_power.final.rpt -tee {report_power -nosplit}
source -echo ./scripts/pwr.tcl 
#Task 6.1 - Mapping file
#saif_map -write_map ../results/primepower_dc.saif.map  -type primepower
#return

